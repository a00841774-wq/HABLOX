--!strict
-- Room shapes, written as heightmaps.
--   Each line is one row of tiles (y), each character one tile (x).
--   0-9 = a floor tile at that height level, x = no tile.
--   Row 0 sits against the back-right wall, column 0 against the back-left wall.
-- door = the tile where players appear (it gets a doorway in the left wall).

-- A door you can walk through: the tile in front of it, the wall it's in
-- ("x" = back-left, "z" = back-right), where it leads, and what kind it is:
-- inside a suite "room", "up", "down" or "out" (to = room number); in the
-- hotel "lift", "suite" (to = door spot), "lounge", "lobby" or "street".
export type Door = { x: number, y: number, wall: string, to: number, kind: string }

export type Layout = {
	name: string,
	heightmap: { string },
	door: { x: number, y: number },
	doors: { Door }?,
	style: string?, -- how floor and walls look: "lobby", "hall", or nil for a cosy room
}

local Layouts: { [string]: Layout } = {}

Layouts.lounge = {
	name = "Sunset Lounge",
	heightmap = {
		"1111000000",
		"1111000000",
		"1111000000",
		"0000000000",
		"0000000000",
		"0000000000",
		"0000000000",
		"0000000000",
		"0000000000",
		"0000000000",
	},
	door = { x = 0, y = 6 },
	doors = { { x = 0, y = 6, wall = "x", to = 1, kind = "lobby" } },
}

-- Where everyone arrives: reception, the elevator and the front doors.
Layouts.lobby = {
	name = "Lobby",
	heightmap = table.create(12, string.rep("0", 14)),
	door = { x = 0, y = 8 },
	doors = {
		{ x = 0, y = 8, wall = "x", to = 3, kind = "street" },
		{ x = 0, y = 3, wall = "x", to = 0, kind = "lift" },
		{ x = 11, y = 0, wall = "z", to = 2, kind = "lounge" },
	},
	style = "lobby",
}

-- Every player's own room starts with this shape.
Layouts.home = {
	name = "Home",
	heightmap = {
		"11000000",
		"11000000",
		"00000000",
		"00000000",
		"00000000",
		"00000000",
		"00000000",
		"00000000",
	},
	door = { x = 0, y = 4 },
}

return Layouts
