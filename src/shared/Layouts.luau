--!strict
-- Room shapes, written as heightmaps.
--   Each line is one row of tiles (y), each character one tile (x).
--   0-9 = a floor tile at that height level, x = no tile.
--   Row 0 sits against the back-right wall, column 0 against the back-left wall.
-- door = the tile where players appear (it gets a doorway in the left wall).

-- A door you can walk through: the tile in front of it, the wall it's in
-- ("x" = back-left, "z" = back-right), the suite room it leads to, and what
-- kind it is ("room", "up", "down" or "out").
export type Door = { x: number, y: number, wall: string, to: number, kind: string }

export type Layout = {
	name: string,
	heightmap: { string },
	door: { x: number, y: number },
	doors: { Door }?,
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
