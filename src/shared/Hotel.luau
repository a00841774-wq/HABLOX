--!strict
-- The hotel around the suites: a lobby and hallways.
-- When a player first gets their suite, the hotel gives them the next free
-- address for good: 12 to a floor, numbered floor x 100 + door, so 1207 is the
-- 7th door on floor 12. The elevator is a floor picker that links them all.

local Layouts = require(script.Parent.Layouts)

local Hotel = {}

Hotel.DOORS = 12 -- suites on each floor
Hotel.LIFT = 0 -- "to" of every elevator door
Hotel.LOBBY = "lobby"

export type Home = { floor: number, spot: number }

function Hotel.hallId(floor: number): string
	return "hall:" .. floor
end

function Hotel.floorOf(roomId: string): number?
	return if roomId == Hotel.LOBBY then 0 else tonumber(string.match(roomId, "^hall:(%d+)$"))
end

-- Room numbers as in a real hotel: 101 is the first door on floor 1.
function Hotel.number(home: Home): number
	return home.floor * 100 + home.spot
end

-- The address of the n-th suite ever made (n = 1, 2, 3...), and back.
function Hotel.homeAt(n: number): Home
	return { floor = (n - 1) // Hotel.DOORS + 1, spot = (n - 1) % Hotel.DOORS + 1 }
end

function Hotel.indexOf(home: Home): number
	return (home.floor - 1) * Hotel.DOORS + home.spot
end

-- The highest floor, when `total` suites have been made (floor 1 always exists).
function Hotel.topFloor(total: number): number
	return math.max(1, math.ceil(total / Hotel.DOORS))
end

-- An L-shaped hallway, three tiles wide, so that every door is on one of
-- the two walls the camera sees. The elevator is by the corner.
local HALF = Hotel.DOORS / 2
local LENGTH = HALF * 2 + 3
function Hotel.hallLayout(floor: number): Layouts.Layout
	local rows = {}
	for y = 0, LENGTH - 1 do
		table.insert(rows, if y < 3 then string.rep("0", LENGTH) else "000" .. string.rep("x", LENGTH - 3))
	end
	local doors: { Layouts.Door } = { { x = 0, y = 1, wall = "x", to = Hotel.LIFT, kind = "lift" } }
	for spot = 1, Hotel.DOORS do
		if spot <= HALF then
			table.insert(doors, { x = spot * 2 + 1, y = 0, wall = "z", to = spot, kind = "suite" })
		else
			table.insert(doors, { x = 0, y = (spot - HALF) * 2 + 1, wall = "x", to = spot, kind = "suite" })
		end
	end
	return { name = "Floor " .. floor, heightmap = rows, door = { x = 0, y = 1 }, doors = doors, rugs = {
		-- one carpet: a corner piece, and a leg along each wall
		{ x = 0.3, y = 0.3, w = 2.4, d = 2.4, kind = "runnerCorner" },
		{ x = 2.7, y = 0.3, w = LENGTH - 2.7, d = 2.4, kind = "runner" },
		{ x = 0.3, y = 2.7, w = 2.4, d = LENGTH - 2.7, kind = "runner" },
	}, style = "hall" }
end

return Hotel
