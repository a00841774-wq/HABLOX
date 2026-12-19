--!strict
-- Turns a heightmap layout into a grid you can ask questions about.

local Layouts = require(script.Parent.Layouts)

export type Grid = {
	width: number,
	depth: number,
	heights: { [number]: { [number]: number } }, -- heights[y][x], nil when no tile
	door: { x: number, y: number }, -- where people appear
	doors: { Layouts.Door }, -- doors you can walk through
	name: string,
	rugs: { Layouts.Rug },
	style: string?,
	look: any?, -- a player's room: its walls and floor (shared/Looks)
	origin: Vector3?, -- 3D only: where tile (0, 0) starts in the world (each room has its own spot)
}

local RoomGrid = {}

function RoomGrid.fromLayout(layout: Layouts.Layout): Grid
	local heights: { [number]: { [number]: number } } = {}
	local width = 0
	for y, line in ipairs(layout.heightmap) do
		local row: { [number]: number } = {}
		for x = 1, #line do
			local ch = string.sub(line, x, x)
			local h = tonumber(ch) or (if ch == "a" then -1 else nil) -- "a" = one step below the floor
			if h then
				-- Grid coordinates start at 0 so they match the documentation.
				row[x - 1] = h
			end
		end
		heights[y - 1] = row
		width = math.max(width, #line)
	end
	return {
		width = width,
		depth = #layout.heightmap,
		heights = heights,
		door = layout.door,
		doors = layout.doors or {},
		name = layout.name,
		rugs = layout.rugs or {},
		style = layout.style,
		look = layout.look,
	}
end

function RoomGrid.load(layoutId: string): Grid
	local layout = Layouts[layoutId]
	assert(layout, "Unknown layout " .. tostring(layoutId))
	return RoomGrid.fromLayout(layout)
end

-- Height of a tile, or nil when there is no tile there.
function RoomGrid.height(grid: Grid, x: number, y: number): number?
	local row = grid.heights[y]
	return row and row[x]
end

function RoomGrid.exists(grid: Grid, x: number, y: number): boolean
	return RoomGrid.height(grid, x, y) ~= nil
end

-- The door whose tile is (x, y), if any.
function RoomGrid.doorAt(grid: Grid, x: number, y: number): Layouts.Door?
	for _, door in ipairs(grid.doors) do
		if door.x == x and door.y == y then
			return door
		end
	end
	return nil
end

-- Calls fn(x, y, h) for every tile.
function RoomGrid.forEachTile(grid: Grid, fn: (number, number, number) -> ())
	for y = 0, grid.depth - 1 do
		for x = 0, grid.width - 1 do
			local h = RoomGrid.height(grid, x, y)
			if h then
				fn(x, y, h)
			end
		end
	end
end

return RoomGrid
