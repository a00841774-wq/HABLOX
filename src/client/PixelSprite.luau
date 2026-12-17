--!strict
-- Turns a pixel grid into Roblox GUI objects.
--
-- Each run of same-coloured pixels becomes one Frame, and runs that line up
-- across rows are merged into rectangles, so a sprite costs tens of Frames,
-- not thousands. No image upload is needed for placeholder art.
--
-- When real art exists (see Shared/Art), fromSheet shows it as one
-- ImageLabel with crisp Pixelated resampling instead.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local IsoRaster = require(Shared.IsoRaster)
local Art = require(Shared.Art)

local PixelSprite = {}

local colorCache: { [number]: Color3 } = {}
local function toColor3(c: number): Color3
	local cached = colorCache[c]
	if not cached then
		cached = Color3.fromRGB((c // 65536) % 256, (c // 256) % 256, c % 256)
		colorCache[c] = cached
	end
	return cached
end
PixelSprite.toColor3 = toColor3

export type Options = {
	transparency: number?,
	zIndex: number?,
	tint: number?, -- replace every colour with this one (used for the red "can't place" ghost)
}

-- Builds a Frame holding the sprite. Its size is the grid size in screen
-- pixels; place it with PixelSprite.offset().
function PixelSprite.fromGrid(grid: IsoRaster.PixelGrid, pixelSize: number, options: Options?): Frame
	local opts: Options = options or {}
	local container = Instance.new("Frame")
	container.Name = "Sprite"
	container.BackgroundTransparency = 1
	container.BorderSizePixel = 0
	container.Size = UDim2.fromOffset(grid.width * pixelSize, grid.height * pixelSize)
	container.ZIndex = opts.zIndex or 1

	-- open[key] = rectangle that is still growing downwards
	local open: { [string]: { number } } = {}
	local finished: { { number } } = {}

	for row = 1, grid.height do
		local line = grid.pixels[row] or {}
		local seen: { [string]: boolean } = {}
		local col = 1
		while col <= grid.width do
			local c = line[col]
			if c then
				local startCol = col
				while col + 1 <= grid.width and line[col + 1] == c do
					col += 1
				end
				local key = startCol .. ":" .. col .. ":" .. c
				seen[key] = true
				local rect = open[key]
				if rect then
					rect[4] += 1
				else
					open[key] = { startCol, row, col - startCol + 1, 1, c }
				end
			end
			col += 1
		end
		for key, rect in pairs(open) do
			if not seen[key] then
				table.insert(finished, rect)
				open[key] = nil
			end
		end
	end
	for _, rect in pairs(open) do
		table.insert(finished, rect)
	end

	for _, rect in ipairs(finished) do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = toColor3(opts.tint or rect[5])
		f.BackgroundTransparency = opts.transparency or 0
		f.Position = UDim2.fromOffset((rect[1] - 1) * pixelSize, (rect[2] - 1) * pixelSize)
		f.Size = UDim2.fromOffset(rect[3] * pixelSize, rect[4] * pixelSize)
		f.ZIndex = opts.zIndex or 1
		f.Parent = container
	end
	return container
end

-- Shows one frame of an uploaded sprite sheet.
function PixelSprite.fromSheet(sheet: Art.Sheet, frameKey: string, pixelSize: number, options: Options?): ImageLabel?
	local cell = sheet.frames[frameKey]
	if not cell then
		return nil
	end
	local opts: Options = options or {}
	local img = Instance.new("ImageLabel")
	img.Name = "Sprite"
	img.BackgroundTransparency = 1
	img.Image = sheet.image
	img.ResampleMode = Enum.ResamplerMode.Pixelated
	img.ImageRectOffset = Vector2.new(cell[1] * sheet.frameWidth, cell[2] * sheet.frameHeight)
	img.ImageRectSize = Vector2.new(sheet.frameWidth, sheet.frameHeight)
	img.Size = UDim2.fromOffset(sheet.frameWidth * pixelSize, sheet.frameHeight * pixelSize)
	img.ImageTransparency = opts.transparency or 0
	if opts.tint then
		img.ImageColor3 = toColor3(opts.tint)
	end
	img.ZIndex = opts.zIndex or 1
	return img
end

-- A grid that matches a sheet's frame box (used for click testing of
-- uploaded art, where every pixel inside the box counts).
function PixelSprite.boxGrid(sheet: Art.Sheet): IsoRaster.PixelGrid
	local pixels = {}
	for row = 1, sheet.frameHeight do
		local line = {}
		for col = 1, sheet.frameWidth do
			line[col] = 0
		end
		pixels[row] = line
	end
	return {
		width = sheet.frameWidth,
		height = sheet.frameHeight,
		ox = sheet.originX,
		oy = sheet.originY,
		pixels = pixels,
	}
end

return PixelSprite
