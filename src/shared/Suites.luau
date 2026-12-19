--!strict
-- A player's suite: one or more rooms joined by doors, on up to three floors.
-- This module only works on plain data (what gets saved). The server builds
-- the rooms in the world from it.
--
-- Every room has an entrance in its left wall (wall "x", column 0). Extra
-- doors lead to rooms that were added later. They can be in any of the four
-- sides: the two back walls ("x" and "z"), or the two open front sides
-- ("fx" = the far end of every row, "fz" = the last row), where a door
-- stands by itself on the edge of the floor.
-- Room 1's entrance leads out of the suite; another room's entrance leads
-- back to the room it was added from.

local Layouts = require(script.Parent.Layouts)
local RoomGrid = require(script.Parent.RoomGrid)

local Suites = {}

Suites.START_SIZE = 8
Suites.MAX_SIZE = 14
Suites.MAX_ROOMS = 6
Suites.MAX_FLOORS = 3 -- the ground floor and two above it
Suites.OUT = 0 -- "to" of the door that leaves the suite

export type SavedItem = { type: string, x: number, y: number, rot: number, state: number, z: number? }
-- A door's tile is x, y. (Doors saved before rooms could have any shape only
-- have `at`: walls "x" and "fx": at = y; "z" and "fz": at = x.)
export type SavedDoor = { wall: string, at: number, to: number, x: number?, y: number? }

Suites.WALLS = { "x", "z", "fx", "fz" }

-- Does `at` count along x for this wall? (Otherwise along y.)
local function alongX(wall: string): boolean
	return wall == "z" or wall == "fz"
end
export type RoomData = {
	id: number,
	floor: number, -- 0, 1 or 2
	parent: number, -- the room its entrance leads to (OUT for room 1)
	steps: number, -- how many rows were added to it
	heights: { string }, -- a heightmap, like the ones in Layouts
	entrance: number, -- y of the entrance in the left wall
	entranceX: number?, -- x of its tile (nil = 0)
	doors: { SavedDoor },
	items: { SavedItem },
	look: any?, -- walls and floor (shared/Looks); nil = a new room's plain look
	vibe: any?, -- music, lighting and party effects (shared/Looks)
	balcony: boolean?, -- outdoors: a fixed floor with a railing, over the city
	closed: string?, -- its door was taken away: the wall it was on. The room waits, saved.
}
export type Suite = { rooms: { RoomData } }

local function flat(size: number): { string }
	local rows = {}
	for _ = 1, size do
		table.insert(rows, string.rep("0", size))
	end
	return rows
end

function Suites.new(): Suite
	local home = Layouts.home
	return {
		rooms = {
			{
				id = 1,
				floor = 0,
				parent = Suites.OUT,
				steps = 0,
				heights = table.clone(home.heightmap),
				entrance = home.door.y,
				doors = {},
				items = {},
			},
		},
	}
end

function Suites.room(suite: Suite, id: number): RoomData?
	for _, room in ipairs(suite.rooms) do
		if room.id == id then
			return room
		end
	end
	return nil
end

-- Can this room be walked to? Not when its door, or the door of a room on
-- the way to it, was taken away.
function Suites.isOpen(suite: Suite, room: RoomData): boolean
	local at: RoomData? = room
	for _ = 1, 20 do
		if not at or at.closed then
			return false
		elseif at.parent == Suites.OUT then
			return true
		end
		at = Suites.room(suite, at.parent)
	end
	return false
end

function Suites.openCount(suite: Suite): number
	local n = 0
	for _, room in ipairs(suite.rooms) do
		if Suites.isOpen(suite, room) then
			n += 1
		end
	end
	return n
end

-- The wall across from the main room's entrance is the outside of the
-- building: a door there opens onto the balcony.
Suites.BALCONY_WALL = "fx"
function Suites.isBalconySpot(from: RoomData, wall: string): boolean
	return from.parent == Suites.OUT and wall == Suites.BALCONY_WALL
end

-- The suite's balcony, if it has one (open or put away).
function Suites.balcony(suite: Suite): RoomData?
	for _, room in ipairs(suite.rooms) do
		if room.balcony then
			return room
		end
	end
	return nil
end

-- A saved room waiting for a door in `from`: the one that was on this wall
-- if there is one, else the one put away last.
function Suites.waiting(suite: Suite, from: RoomData, wall: string?): RoomData?
	local found: RoomData? = nil
	local outside = wall ~= nil and Suites.isBalconySpot(from, wall)
	for _, room in ipairs(suite.rooms) do
		if room.closed and room.parent == from.id and (room.balcony == true) == outside and (not found or room.closed == wall or found.closed ~= wall) then
			found = room
		end
	end
	return found
end

-- How many doors stand in the suite (every room but the first has one,
-- unless it was taken away).
function Suites.doorCount(suite: Suite): number
	local n = 0
	for _, room in ipairs(suite.rooms) do
		if room.parent ~= Suites.OUT and not room.closed then
			n += 1
		end
	end
	return n
end

function Suites.size(room: RoomData): (number, number)
	return #room.heights[1], #room.heights
end

-- The tile in front of a door in `wall`, `at` tiles along it.
function Suites.doorTile(room: RoomData, wall: string, at: number): (number, number)
	local w, d = Suites.size(room)
	if wall == "z" then
		return at, 0
	elseif wall == "fz" then
		return at, d - 1
	elseif wall == "fx" then
		return w - 1, at
	end
	return 0, at
end

-- Which side an edge tile belongs to (a corner counts for one side only),
-- or nil for a tile in the middle of the room.
function Suites.wallOf(room: RoomData, x: number, y: number): (string?, number?)
	local w, d = Suites.size(room)
	if x < 0 or y < 0 or x >= w or y >= d then
		return nil, nil
	elseif y == 0 and x > 0 then
		return "z", x
	elseif x == 0 and y > 0 then
		return "x", y
	elseif x == w - 1 and y > 0 then
		return "fx", y
	elseif y == d - 1 and x > 0 then
		return "fz", x
	end
	return nil, nil
end

-- The shape the server and the clients build a grid from.
function Suites.layout(suite: Suite, room: RoomData): Layouts.Layout
	local function kindOf(to: number): string
		local other = Suites.room(suite, to)
		if not other then
			return "out"
		elseif other.floor > room.floor then
			return "up"
		elseif other.floor < room.floor then
			return "down"
		end
		return "room"
	end
	local doors: { Layouts.Door } = {
		{ x = room.entranceX or 0, y = room.entrance, wall = "x", to = room.parent, kind = kindOf(room.parent) },
	}
	for _, d in ipairs(room.doors) do
		local x, y = Suites.tileOfDoor(room, d)
		table.insert(doors, {
			x = x,
			y = y,
			wall = d.wall,
			to = d.to,
			kind = kindOf(d.to),
		})
	end
	return { name = "Suite", heightmap = room.heights, door = { x = room.entranceX or 0, y = room.entrance }, doors = doors, style = if room.balcony then "balcony" else "plain", look = room.look }
end

-- Sides are named after the grid: "+x", "-x", "+y", "-y".
function Suites.canGrow(room: RoomData, side: string): boolean
	local w, d = Suites.size(room)
	if side == "+x" or side == "-x" then
		return w < Suites.MAX_SIZE
	elseif side == "+y" or side == "-y" then
		return d < Suites.MAX_SIZE
	end
	return false
end

-- Adds one row of tiles, copying the height of the edge it grows from.
-- Returns how far everything already in the room moves on the grid (the
-- tiles are counted from the back corner, so a new back row shifts them).
function Suites.grow(room: RoomData, side: string): (number, number)
	assert(Suites.canGrow(room, side), "can't grow that way")
	local rows = room.heights
	local dx, dy = 0, 0
	if side == "+x" or side == "-x" then
		for i, row in ipairs(rows) do
			rows[i] = if side == "+x" then row .. string.sub(row, -1) else string.sub(row, 1, 1) .. row
		end
		dx = if side == "-x" then 1 else 0
	elseif side == "+y" then
		table.insert(rows, rows[#rows])
	else
		table.insert(rows, 1, rows[1])
		dy = 1
	end
	room.steps += 1
	room.entrance += dy
	for _, door in ipairs(room.doors) do
		door.at += if alongX(door.wall) then dx else dy
	end
	for _, item in ipairs(room.items) do
		item.x += dx
		item.y += dy
	end
	return dx, dy
end

-- Where a new door could go: a free tile by a back wall, not right next to
-- another door, as close to the middle of the wall as possible.
-- `blocked(x, y)` says if something stands on a tile.
function Suites.doorSpot(suite: Suite, room: RoomData, blocked: (number, number) -> boolean): (string?, number?)
	local w, d = Suites.size(room)
	local grid = RoomGrid.fromLayout(Suites.layout(suite, room))
	local bestWall: string?, bestAt: number?, bestScore = nil, nil, math.huge
	local function try(wall: string, at: number, x: number, y: number, length: number, penalty: number)
		if not RoomGrid.exists(grid, x, y) or blocked(x, y) then
			return
		end
		for _, door in ipairs(grid.doors) do
			if math.max(math.abs(door.x - x), math.abs(door.y - y)) < 2 then
				return
			end
		end
		-- Furniture just in front of a door would hide it from the camera.
		local hidden = 0
		for i = 0, 2 do
			for j = 0, 2 do
				if i + j > 0 and blocked(x + i, y + j) then
					hidden += 3
				end
			end
		end
		local score = math.abs(at - (length - 1) / 2) + penalty + hidden
		if score < bestScore then
			bestWall, bestAt, bestScore = wall, at, score
		end
	end
	for x = 1, w - 1 do
		try("z", x, x, 0, w, 0)
	end
	for y = 1, d - 1 do
		try("x", y, 0, y, d, 5) -- rather the right wall: it has no entrance
	end
	return bestWall, bestAt
end

-- The tile a saved door stands on.
function Suites.tileOfDoor(room: RoomData, door: SavedDoor): (number, number)
	if door.x and door.y then
		return door.x, door.y
	end
	return Suites.doorTile(room, door.wall, door.at)
end

-- The level of a tile (-1 sunken, 0 the floor, 1 raised), or nil for no tile.
function Suites.level(room: RoomData, x: number, y: number): number?
	local row = room.heights[y + 1]
	local ch = row and x >= 0 and string.sub(row, x + 1, x + 1) or ""
	return tonumber(ch) or (if ch == "a" then -1 else nil)
end

function Suites.count(room: RoomData): number
	local n = 0
	for _, row in ipairs(room.heights) do
		n += #string.gsub(row, "x", "")
	end
	return n
end

-- Can a door stand on this tile, in this side of the room? A door in a back
-- wall needs the first tile of its row ("x") or column ("z"), where the wall
-- is; one in an open front side needs the last tile ("fx", "fz").
local function sideOpen(has: (number, number) -> boolean, wall: string, x: number, y: number): boolean
	if not has(x, y) then
		return false
	end
	for i = 1, Suites.MAX_SIZE do
		if wall == "x" and has(x - i, y) or wall == "fx" and has(x + i, y) or wall == "z" and has(x, y - i) or wall == "fz" and has(x, y + i) then
			return false
		end
	end
	return true
end

-- The sides of a tile a door could go in.
function Suites.openSides(room: RoomData, x: number, y: number): { string }
	local sides = {}
	for _, wall in ipairs(Suites.WALLS) do
		if sideOpen(function(tx, ty)
			return Suites.level(room, tx, ty) ~= nil
		end, wall, x, y) then
			table.insert(sides, wall)
		end
	end
	return sides
end

-- Why a door can't go in this spot, or nil if it can: the owner picked it.
function Suites.whyNoDoor(suite: Suite, room: RoomData, wall: any, x: any, y: any, blocked: (number, number) -> boolean): string?
	if type(wall) ~= "string" or type(x) ~= "number" or type(y) ~= "number" or x % 1 ~= 0 or y % 1 ~= 0 then
		return "notice.cantDo"
	end
	if room.balcony then
		return "notice.balconyDoor"
	end
	if not table.find(Suites.openSides(room, x, y), wall) then
		return "notice.doorCorner"
	end
	local balcony = Suites.balcony(suite)
	if Suites.isBalconySpot(room, wall) and balcony and not balcony.closed then
		return "notice.oneBalcony"
	end
	if blocked(x, y) then
		return "notice.doorBlocked"
	end
	if math.max(math.abs(x - (room.entranceX or 0)), math.abs(y - room.entrance)) < 2 then
		return "notice.doorClose"
	end
	for _, door in ipairs(room.doors) do
		local dx, dy = Suites.tileOfDoor(room, door)
		if math.max(math.abs(dx - x), math.abs(dy - y)) < 2 then
			return "notice.doorClose"
		end
	end
	return nil
end

----------------------------------------------------------------------------
-- Floor tiles: a room can have any shape that fits in MAX_SIZE x MAX_SIZE
----------------------------------------------------------------------------

Suites.MIN_TILES = 16
Suites.LEVELS = { -1, 0, 1 }

export type TileEdit = { heights: { string }, dx: number, dy: number, added: number, removed: number, changed: number }

-- Works out what adding ("add") or taking away ("remove") the tiles between
-- two corners would do, without changing anything. Returns why it can't be
-- done, or the new shape. Adding over tiles that are there sets their level.
-- `blocked(x, y)` says if furniture or a person is on a tile.
function Suites.editTiles(room: RoomData, mode: string, x0: number, y0: number, x1: number, y1: number, level: number, blocked: (number, number) -> boolean): (string?, TileEdit?)
	local M = Suites.MAX_SIZE
	x0, x1 = math.min(x0, x1), math.max(x0, x1)
	y0, y1 = math.min(y0, y1), math.max(y0, y1)
	if (mode ~= "add" and mode ~= "remove") or not table.find(Suites.LEVELS, level) then
		return "notice.cantDo", nil
	end
	if x0 < -M or y0 < -M or x1 > 2 * M or y1 > 2 * M or x1 - x0 >= M or y1 - y0 >= M then
		return "notice.maxSize", nil
	end
	local w, d = Suites.size(room)
	local cells: { [number]: { [number]: number } } = {}
	local function get(x: number, y: number): number?
		return cells[y] and cells[y][x]
	end
	for y = 0, d - 1 do
		cells[y] = {}
		for x = 0, w - 1 do
			cells[y][x] = Suites.level(room, x, y) :: any
		end
	end
	local doors = { { wall = "x", x = room.entranceX or 0, y = room.entrance } }
	for _, door in ipairs(room.doors) do
		local dx, dy = Suites.tileOfDoor(room, door)
		table.insert(doors, { wall = door.wall, x = dx, y = dy })
	end
	local added, removed, changed = 0, 0, 0
	for y = y0, y1 do
		for x = x0, x1 do
			local now = get(x, y)
			if mode == "add" and now == nil then
				cells[y] = cells[y] or {}
				cells[y][x] = level
				added += 1
			elseif mode == "add" and now ~= level then
				if blocked(x, y) then
					return "notice.tilesBusy", nil
				end
				cells[y][x] = level
				changed += 1
			elseif mode == "remove" and now ~= nil then
				if blocked(x, y) then
					return "notice.tilesBusy", nil
				end
				for _, door in ipairs(doors) do
					if door.x == x and door.y == y then
						return "notice.tilesDoor", nil
					end
				end
				cells[y][x] = nil
				removed += 1
			end
		end
	end
	if added + removed + changed == 0 then
		return "notice.tilesNothing", nil
	end
	-- What is left: its size, and whether every tile can still be walked to.
	local minX, maxX, minY, maxY, total = math.huge, -math.huge, math.huge, -math.huge, 0
	for y, row in pairs(cells) do
		for x in pairs(row) do
			minX, maxX, minY, maxY = math.min(minX, x), math.max(maxX, x), math.min(minY, y), math.max(maxY, y)
			total += 1
		end
	end
	if total < Suites.MIN_TILES then
		return "notice.tilesFew", nil
	elseif maxX - minX >= M or maxY - minY >= M then
		return "notice.maxSize", nil
	end
	for _, door in ipairs(doors) do
		if not sideOpen(function(x, y)
			return get(x, y) ~= nil
		end, door.wall, door.x, door.y) then
			return "notice.tilesDoor", nil
		end
	end
	local reached = 1
	local seen = { [doors[1].x .. "," .. doors[1].y] = true }
	local queue = { { doors[1].x, doors[1].y } }
	while #queue > 0 do
		local at = table.remove(queue) :: { number }
		local here = get(at[1], at[2]) :: number
		for _, step in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
			local nx, ny = at[1] + step[1], at[2] + step[2]
			local there = get(nx, ny)
			local key = nx .. "," .. ny
			if there and not seen[key] and math.abs(there - here) <= 1 then
				seen[key] = true
				reached += 1
				table.insert(queue, { nx, ny })
			end
		end
	end
	if reached < total then
		return "notice.tilesApart", nil
	end
	local rows = {}
	for y = minY, maxY do
		local row = {}
		for x = minX, maxX do
			local h = get(x, y)
			table.insert(row, if h == nil then "x" elseif h < 0 then "a" else tostring(h))
		end
		table.insert(rows, table.concat(row))
	end
	return nil, { heights = rows, dx = -minX, dy = -minY, added = added, removed = removed, changed = changed }
end

-- Makes the room that shape. Everything in it moves with the floor.
function Suites.applyTiles(room: RoomData, edit: TileEdit)
	for _, door in ipairs(room.doors) do
		local x, y = Suites.tileOfDoor(room, door)
		door.x, door.y = x + edit.dx, y + edit.dy
		door.at = if door.wall == "z" or door.wall == "fz" then door.x :: number else door.y :: number
	end
	room.entranceX = (room.entranceX or 0) + edit.dx
	room.entrance += edit.dy
	room.heights = edit.heights
	for _, item in ipairs(room.items) do
		item.x += edit.dx
		item.y += edit.dy
	end
end

-- Why a room can't be added here, or nil if it can. kind = "room" or "up".
function Suites.whyNoRoom(suite: Suite, from: RoomData, kind: string): string?
	if kind ~= "room" and kind ~= "up" then
		return "notice.cantDo"
	elseif Suites.openCount(suite) >= Suites.MAX_ROOMS then
		return "notice.maxRooms"
	elseif kind == "up" and from.floor + 1 >= Suites.MAX_FLOORS then
		return "notice.topFloor"
	end
	return nil
end

function Suites.addRoom(suite: Suite, from: RoomData, kind: string, wall: string, x: number, y: number): RoomData
	local id = 1
	for _, room in ipairs(suite.rooms) do
		id = math.max(id, room.id + 1)
	end
	local outside = Suites.isBalconySpot(from, wall)
	local room: RoomData = {
		id = id,
		floor = from.floor + (if kind == "up" and not outside then 1 else 0),
		parent = from.id,
		steps = 0,
		heights = flat(Suites.START_SIZE),
		entrance = Suites.START_SIZE // 2,
		doors = {},
		items = {},
	}
	if outside then
		-- As big as the main room is today, and it stays that size.
		local w, d = Suites.size(from)
		w, d = math.max(w, 6), math.max(d, 6)
		local rows = {}
		for _ = 1, d do
			table.insert(rows, string.rep("0", w))
		end
		room.heights = rows
		room.entrance = d // 2
		room.balcony = true
	end
	table.insert(suite.rooms, room)
	table.insert(from.doors, { wall = wall, at = if wall == "z" or wall == "fz" then x else y, to = id, x = x, y = y })
	return room
end

-- Takes the door at this tile away. The room behind it stays saved, with
-- everything in it. Returns that room, or nil if no such door.
function Suites.closeDoor(suite: Suite, from: RoomData, x: number, y: number): RoomData?
	for i, door in ipairs(from.doors) do
		local dx, dy = Suites.tileOfDoor(from, door)
		if dx == x and dy == y then
			table.remove(from.doors, i)
			local behind = Suites.room(suite, door.to)
			if behind then
				behind.closed = door.wall
			end
			return behind
		end
	end
	return nil
end

-- A door goes up again in front of a saved room.
function Suites.reopen(from: RoomData, room: RoomData, wall: string, x: number, y: number)
	room.closed = nil
	table.insert(from.doors, { wall = wall, at = if wall == "z" or wall == "fz" then x else y, to = room.id, x = x, y = y })
end

return Suites
