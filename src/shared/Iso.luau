--!strict
-- Isometric maths: turns tile/world positions into 2D art-pixel positions
-- on screen, and screen points back into tiles.
--
-- World axes: u (= tile x) goes down-right on screen, v (= tile y) goes
-- down-left, z goes straight up (in art pixels).

local Config = require(script.Parent.Config)
local RoomGrid = require(script.Parent.RoomGrid)

local Iso = {}

local HALF_W = Config.TILE_W / 2
local HALF_H = Config.TILE_H / 2

-- World point -> art pixels.
function Iso.project(u: number, v: number, z: number): (number, number)
	return (u - v) * HALF_W, (u + v) * HALF_H - z
end

-- Centre of the top of a tile, in art pixels (where an avatar's feet go).
function Iso.tileCenter(grid: RoomGrid.Grid, x: number, y: number): (number, number)
	local h = RoomGrid.height(grid, x, y) or 0
	return Iso.project(x + 0.5, y + 0.5, h * Config.STEP_HEIGHT)
end

-- Draw order for something standing on a tile: bigger = in front.
function Iso.depth(x: number, y: number): number
	return x + y
end

-- Which tile is under an art-pixel point? Returns nil when on no tile.
-- Higher and nearer tiles win, like in the real picture.
function Iso.pick(grid: RoomGrid.Grid, px: number, py: number): (number?, number?)
	local bestX: number?, bestY: number? = nil, nil
	local bestScore = -math.huge
	RoomGrid.forEachTile(grid, function(x, y, h)
		local cx, cy = Iso.project(x + 0.5, y + 0.5, h * Config.STEP_HEIGHT)
		local inside = math.abs(px - cx) / HALF_W + math.abs(py - cy) / HALF_H <= 1
		if inside then
			local score = (x + y) * 100 + h
			if score > bestScore then
				bestScore = score
				bestX, bestY = x, y
			end
		end
	end)
	return bestX, bestY
end

-- Bounding box of the whole room drawing in art pixels: minX, minY, maxX, maxY.
function Iso.roomBounds(grid: RoomGrid.Grid): (number, number, number, number)
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local maxH = 0
	RoomGrid.forEachTile(grid, function(_x, _y, h)
		maxH = math.max(maxH, h)
	end)
	local top = Config.WALL_HEIGHT + maxH * Config.STEP_HEIGHT
	RoomGrid.forEachTile(grid, function(x, y, _h)
		for _, c in ipairs({ { x, y }, { x + 1, y }, { x, y + 1 }, { x + 1, y + 1 } }) do
			for _, z in ipairs({ -Config.FLOOR_THICKNESS, top }) do
				local sx, sy = Iso.project(c[1], c[2], z)
				minX = math.min(minX, sx)
				minY = math.min(minY, sy)
				maxX = math.max(maxX, sx)
				maxY = math.max(maxY, sy)
			end
		end
	end)
	return minX - 8, minY - 8, maxX + 8, maxY + 8
end

return Iso
