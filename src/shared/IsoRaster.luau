--!strict
-- Draws simple 3D boxes as isometric pixel art into a pixel grid.
-- This is what makes the placeholder floor, walls and furniture.
-- A pixel grid is a plain table, so it can be tested outside Roblox and
-- turned into Frames by the client (see PixelSprite).

local Iso = require(script.Parent.Iso)

export type PixelGrid = {
	width: number,
	height: number,
	-- Where the world point (0, 0, 0) lands, in pixels from the top-left.
	ox: number,
	oy: number,
	-- pixels[row][col], 1-based. A colour is 0xRRGGBB; nil = see-through.
	pixels: { [number]: { [number]: number } },
}

export type Options = {
	outline: number?, -- colour of a 1px outline around the shape
	keepOrder: boolean?, -- draw boxes in the given order instead of sorting
	faceShade: { number }?, -- brightness of { top, left face, right face }
}

local IsoRaster = {}

function IsoRaster.shade(color: number, factor: number): number
	local r = math.clamp(math.floor(((color // 65536) % 256) * factor + 0.5), 0, 255)
	local g = math.clamp(math.floor(((color // 256) % 256) * factor + 0.5), 0, 255)
	local b = math.clamp(math.floor((color % 256) * factor + 0.5), 0, 255)
	return r * 65536 + g * 256 + b
end

local function insideConvex(px: number, py: number, poly: { { number } }): boolean
	local sign = 0
	local n = #poly
	for i = 1, n do
		local a = poly[i]
		local b = poly[(i % n) + 1]
		local cross = (b[1] - a[1]) * (py - a[2]) - (b[2] - a[2]) * (px - a[1])
		if cross ~= 0 then
			local s = if cross > 0 then 1 else -1
			if sign == 0 then
				sign = s
			elseif s ~= sign then
				return false
			end
		end
	end
	return true
end

local function polyArea(poly: { { number } }): number
	local area = 0
	local n = #poly
	for i = 1, n do
		local a = poly[i]
		local b = poly[(i % n) + 1]
		area += a[1] * b[2] - b[1] * a[2]
	end
	return math.abs(area) / 2
end

-- The visible faces of a box (top, +y face = left on screen, +x face = right on screen).
local function faces(box: { number }): { { { number } } }
	local u0, v0, z0, u1, v1, z1 = box[1], box[2], box[3], box[4], box[5], box[6]
	local function p(u: number, v: number, z: number): { number }
		local x, y = Iso.project(u, v, z)
		return { x, y }
	end
	return {
		{ p(u0, v0, z1), p(u1, v0, z1), p(u1, v1, z1), p(u0, v1, z1) },
		{ p(u0, v1, z0), p(u1, v1, z0), p(u1, v1, z1), p(u0, v1, z1) },
		{ p(u1, v0, z0), p(u1, v1, z0), p(u1, v1, z1), p(u1, v0, z1) },
	}
end

-- boxes: { { u0, v0, z0, u1, v1, z1, color }, ... }
function IsoRaster.render(boxes: { { number } }, options: Options?): PixelGrid
	local opts: Options = options or {}
	local shadeOf = opts.faceShade or { 1, 0.82, 0.66 }

	local list = table.clone(boxes)
	if not opts.keepOrder then
		table.sort(list, function(a: { number }, b: { number })
			local da = a[1] + a[4] + a[2] + a[5]
			local db = b[1] + b[4] + b[2] + b[5]
			if math.abs(da - db) > 1e-6 then
				return da < db
			end
			return a[3] < b[3]
		end)
	end

	-- Bounds of everything, in art pixels.
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local projected = {}
	for i, box in ipairs(list) do
		local f = faces(box)
		projected[i] = f
		for _, face in ipairs(f) do
			for _, pt in ipairs(face) do
				minX = math.min(minX, pt[1])
				minY = math.min(minY, pt[2])
				maxX = math.max(maxX, pt[1])
				maxY = math.max(maxY, pt[2])
			end
		end
	end
	if minX == math.huge then
		return { width = 0, height = 0, ox = 0, oy = 0, pixels = {} }
	end

	local pad = if opts.outline then 1 else 0
	local left = math.floor(minX) - pad
	local top = math.floor(minY) - pad
	local width = math.ceil(maxX) + pad - left
	local height = math.ceil(maxY) + pad - top

	local pixels: { [number]: { [number]: number } } = {}
	for row = 1, height do
		pixels[row] = {}
	end

	for i, box in ipairs(list) do
		local color = box[7]
		for faceIndex, face in ipairs(projected[i]) do
			if polyArea(face) > 0.01 then
				local fill = IsoRaster.shade(color, shadeOf[faceIndex])
				local fx0, fy0, fx1, fy1 = math.huge, math.huge, -math.huge, -math.huge
				for _, pt in ipairs(face) do
					fx0 = math.min(fx0, pt[1])
					fy0 = math.min(fy0, pt[2])
					fx1 = math.max(fx1, pt[1])
					fy1 = math.max(fy1, pt[2])
				end
				for row = math.max(1, math.floor(fy0) - top), math.min(height, math.ceil(fy1) - top + 1) do
					local cy = top + row - 0.5
					for col = math.max(1, math.floor(fx0) - left), math.min(width, math.ceil(fx1) - left + 1) do
						local cx = left + col - 0.5
						if insideConvex(cx, cy, face) then
							pixels[row][col] = fill
						end
					end
				end
			end
		end
	end

	if opts.outline then
		local outline = opts.outline
		local toPaint: { { number } } = {}
		for row = 1, height do
			for col = 1, width do
				if pixels[row][col] == nil then
					local near = (pixels[row - 1] and pixels[row - 1][col])
						or (pixels[row + 1] and pixels[row + 1][col])
						or pixels[row][col - 1]
						or pixels[row][col + 1]
					if near then
						table.insert(toPaint, { row, col })
					end
				end
			end
		end
		for _, rc in ipairs(toPaint) do
			pixels[rc[1]][rc[2]] = outline
		end
	end

	return {
		width = width,
		height = height,
		ox = -left,
		oy = -top,
		pixels = pixels,
	}
end

return IsoRaster
