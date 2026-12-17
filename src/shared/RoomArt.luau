--!strict
-- Placeholder art for the room itself: the floor tiles and the two back
-- walls, described as boxes for IsoRaster to draw.

local Config = require(script.Parent.Config)
local RoomGrid = require(script.Parent.RoomGrid)
local IsoRaster = require(script.Parent.IsoRaster)

local RoomArt = {}

-- Floor colour per height level.
local FLOOR_COLORS: { [number]: number } = { [0] = 0xd9b48a, [1] = 0xb486c9, [2] = 0x8fc1a9 }
local WALL_COLOR = 0xb8d4f0
local DOOR_COLOR = 0x1a1424
RoomArt.FURNI_OUTLINE = 0x22181c

function RoomArt.floorBoxes(grid: RoomGrid.Grid): { { number } }
	local boxes: { { number } } = {}
	local maxH = 0
	RoomGrid.forEachTile(grid, function(_x, _y, h)
		maxH = math.max(maxH, h)
	end)
	local top = Config.WALL_HEIGHT + maxH * Config.STEP_HEIGHT
	local bottom = -Config.FLOOR_THICKNESS
	local T = 0.25 -- wall thickness in tiles

	-- Back-left wall: along the first tile of each row.
	if RoomGrid.exists(grid, 0, 0) then
		table.insert(boxes, { -T, -T, bottom, 0, 0, top, WALL_COLOR })
	end
	for y = 0, grid.depth - 1 do
		for x = 0, grid.width - 1 do
			local h = RoomGrid.height(grid, x, y)
			if h then
				if x == grid.door.x and y == grid.door.y then
					local doorTop = h * Config.STEP_HEIGHT + 44
					table.insert(boxes, { x - T, y, bottom, x, y + 1, doorTop, DOOR_COLOR })
					table.insert(boxes, { x - T, y, doorTop, x, y + 1, top, WALL_COLOR })
				else
					table.insert(boxes, { x - T, y, bottom, x, y + 1, top, WALL_COLOR })
				end
				break
			end
		end
	end
	-- Back-right wall: along the first tile of each column.
	for x = 0, grid.width - 1 do
		for y = 0, grid.depth - 1 do
			if RoomGrid.exists(grid, x, y) then
				table.insert(boxes, { x, y - T, bottom, x + 1, y, top, WALL_COLOR })
				break
			end
		end
	end

	-- Tiles, back to front. Each tile is a slab (its top shows as thin grid
	-- lines) with a slightly smaller top drawn over it.
	local tiles: { { number } } = {}
	RoomGrid.forEachTile(grid, function(x, y, h)
		table.insert(tiles, { x, y, h })
	end)
	table.sort(tiles, function(a: { number }, b: { number })
		if a[1] + a[2] ~= b[1] + b[2] then
			return a[1] + a[2] < b[1] + b[2]
		end
		return a[3] < b[3]
	end)
	for _, t in ipairs(tiles) do
		local x, y, h = t[1], t[2], t[3]
		local color = FLOOR_COLORS[h] or FLOOR_COLORS[0]
		local zt = h * Config.STEP_HEIGHT
		table.insert(boxes, { x, y, bottom, x + 1, y + 1, zt, IsoRaster.shade(color, 0.85) })
		table.insert(boxes, { x + 0.07, y + 0.07, zt, x + 1, y + 1, zt, color })
	end
	return boxes
end

return RoomArt
