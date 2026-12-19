--!strict
-- A player's suite: one or more rooms joined by doors, on up to three floors.
-- This module only works on plain data (what gets saved). The server builds
-- the rooms in the world from it.
--
-- Every room has an entrance in its left wall (wall "x", column 0). Extra
-- doors, in either back wall, lead to rooms that were added later.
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
export type SavedDoor = { wall: string, at: number, to: number } -- wall "x": at = y, wall "z": at = x
export type RoomData = {
	id: number,
	floor: number, -- 0, 1 or 2
	parent: number, -- the room its entrance leads to (OUT for room 1)
	steps: number, -- how many rows were added to it
	heights: { string }, -- a heightmap, like the ones in Layouts
	entrance: number, -- y of the entrance in the left wall
	doors: { SavedDoor },
	items: { SavedItem },
	look: any?, -- walls and floor (shared/Looks); nil = a new room's plain look
	vibe: any?, -- music, lighting and party effects (shared/Looks)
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

function Suites.size(room: RoomData): (number, number)
	return #room.heights[1], #room.heights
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
		{ x = 0, y = room.entrance, wall = "x", to = room.parent, kind = kindOf(room.parent) },
	}
	for _, d in ipairs(room.doors) do
		table.insert(doors, {
			x = if d.wall == "z" then d.at else 0,
			y = if d.wall == "z" then 0 else d.at,
			wall = d.wall,
			to = d.to,
			kind = kindOf(d.to),
		})
	end
	return { name = "Suite", heightmap = room.heights, door = { x = 0, y = room.entrance }, doors = doors, style = "plain", look = room.look }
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
		door.at += if door.wall == "z" then dx else dy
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

-- Why a room can't be added here, or nil if it can. kind = "room" or "up".
function Suites.whyNoRoom(suite: Suite, from: RoomData, kind: string): string?
	if kind ~= "room" and kind ~= "up" then
		return "notice.cantDo"
	elseif #suite.rooms >= Suites.MAX_ROOMS then
		return "notice.maxRooms"
	elseif kind == "up" and from.floor + 1 >= Suites.MAX_FLOORS then
		return "notice.topFloor"
	end
	return nil
end

function Suites.addRoom(suite: Suite, from: RoomData, kind: string, wall: string, at: number): RoomData
	local id = 1
	for _, room in ipairs(suite.rooms) do
		id = math.max(id, room.id + 1)
	end
	local room: RoomData = {
		id = id,
		floor = from.floor + (if kind == "up" then 1 else 0),
		parent = from.id,
		steps = 0,
		heights = flat(Suites.START_SIZE),
		entrance = Suites.START_SIZE // 2,
		doors = {},
		items = {},
	}
	table.insert(suite.rooms, room)
	table.insert(from.doors, { wall = wall, at = at, to = id })
	return room
end

return Suites
