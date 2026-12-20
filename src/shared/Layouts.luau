--!strict
-- Room shapes, written as heightmaps.
--   Each line is one row of tiles (y), each character one tile (x).
--   0-9 = a floor tile at that height level, x = no tile.
--   Row 0 sits against the back-right wall, column 0 against the back-left wall.
-- door = the tile where players appear (it gets a doorway in the left wall).

-- A door you can walk through: the tile in front of it, the wall it's in
-- ("x" = back-left, "z" = back-right), where it leads, and what kind it is:
-- inside a suite "room", "up", "down" or "out" (to = room number); in the
-- hotel "lift", "suite" (to = door spot), "lobby" or "street".
export type Door = { x: number, y: number, wall: string, to: number, kind: string }

-- A rug on the floor: its corner tile, size in tiles, and picture. A "runner"
-- repeats along its length; a "runnerCorner" joins two of them, one going +x
-- and one going +y.
export type Rug = { x: number, y: number, w: number, d: number, kind: string }

export type Layout = {
	name: string,
	heightmap: { string },
	door: { x: number, y: number },
	doors: { Door }?,
	rugs: { Rug }?,
	style: string?, -- how floor and walls look: "lobby", "hall", "plain", or nil for a cosy room
	look: any?, -- a player's room: the walls and floor its owner chose (shared/Looks)
}

local Layouts: { [string]: Layout } = {}

-- Where everyone arrives, with room for a full server. Two wide walkways cross
-- at the fountain: one from the front doors, one to reception. Elevators at
-- the back left, a cafe one step up at the back right, the fireplace lounge one
-- step down at the front left, two matching sofa corners at the front right.
-- Tall things stand only along the two back walls, so nothing blocks the view.
local function lobbyMap(): { string }
	local rows = {}
	for y = 0, 23 do
		local row = ""
		for x = 0, 27 do
			row ..= if x >= 18 and y <= 7 then "2" elseif x <= 10 and y >= 14 and y <= 22 then "0" else "1"
		end
		table.insert(rows, row)
	end
	return rows
end
Layouts.lobby = {
	name = "Lobby",
	heightmap = lobbyMap(),
	door = { x = 0, y = 10 },
	doors = {
		{ x = 0, y = 10, wall = "x", to = 3, kind = "street" },
		{ x = 0, y = 11, wall = "x", to = 3, kind = "street" },
		{ x = 3, y = 0, wall = "z", to = 0, kind = "lift" },
		{ x = 6, y = 0, wall = "z", to = 0, kind = "lift" },
	},
	rugs = {
		{ x = 0.4, y = 9.5, w = 11.3, d = 3, kind = "runner" }, -- from the doors
		{ x = 3.5, y = 0.6, w = 3, d = 8.6, kind = "runner" }, -- to the elevators
		{ x = 12.5, y = 3.3, w = 3, d = 5.5, kind = "runner" }, -- to reception
		{ x = 12.5, y = 13.2, w = 3, d = 10.4, kind = "runner" }, -- between the sofas
		{ x = 16.3, y = 9.5, w = 11.3, d = 3, kind = "runner" }, -- past the cafe
		{ x = 12, y = 9, w = 4, d = 4, kind = "rugChecker" }, -- the fountain
		{ x = 2.6, y = 15, w = 7.8, d = 7, kind = "rugRed" }, -- the fireplace
		{ x = 16.5, y = 14.8, w = 5, d = 6.4, kind = "rugBlue" },
		{ x = 22.8, y = 15, w = 5, d = 6, kind = "rugRed" }, -- the VIP corner,
	},
	style = "lobby",
}

-- Every player's own room starts with this shape: flat and empty.
Layouts.home = {
	name = "Home",
	heightmap = {
		"00000000",
		"00000000",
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
