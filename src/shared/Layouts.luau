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

-- A rug on the floor: its corner tile, size in tiles, and picture. A "runner"
-- repeats along its length.
export type Rug = { x: number, y: number, w: number, d: number, kind: string }

export type Layout = {
	name: string,
	heightmap: { string },
	door: { x: number, y: number },
	doors: { Door }?,
	rugs: { Rug }?,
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

-- Where everyone arrives, with room for a full server: reception and the big
-- fireplace at the back, a raised cafe on the right, elevators and the front
-- doors on the left, a library corner, and sofas around every rug.
local function lobbyMap(): { string }
	local rows = {}
	for y = 0, 23 do
		local row = ""
		for x = 0, 27 do
			row ..= if x >= 21 and y >= 18 then "x" elseif x >= 20 and y <= 6 then "1" else "0"
		end
		table.insert(rows, row)
	end
	return rows
end
Layouts.lobby = {
	name = "Lobby",
	heightmap = lobbyMap(),
	door = { x = 0, y = 13 },
	doors = {
		{ x = 0, y = 13, wall = "x", to = 3, kind = "street" },
		{ x = 0, y = 4, wall = "x", to = 0, kind = "lift" },
		{ x = 0, y = 6, wall = "x", to = 0, kind = "lift" },
		{ x = 18, y = 0, wall = "z", to = 2, kind = "lounge" },
	},
	rugs = {
		{ x = 1, y = 12, w = 9, d = 3, kind = "runner" },
		{ x = 11, y = 3, w = 7, d = 5, kind = "rugRed" },
		{ x = 2, y = 17, w = 7, d = 5, kind = "rugBlue" },
		{ x = 19, y = 9, w = 6, d = 6, kind = "rugChecker" },
		{ x = 12, y = 17, w = 7, d = 5, kind = "rugRed" },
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
