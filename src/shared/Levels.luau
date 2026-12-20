-- Hotel Level: it goes up as you spend time in the hotel, and every level
-- brings Monies. Some levels also bring a piece of furniture that can't be
-- bought anywhere (Furniture defs with `earn = <level>`).
-- The server keeps the points; clients only read this to draw the bar.

local Furniture = require(script.Parent.Furniture)

local Levels = {}

-- The last level with something of its own. After it the levels go on for
-- ever, all the same size and with the same Monies, so it never just stops.
Levels.MAX = 30

-- Points for the things that earn them.
Levels.XP = {
	minutes = 15, -- every five minutes in the hotel (double with company)
	daily = 40, -- the first visit of a day
	buy = 5, -- a piece from the shop
	crate = 5, -- a crate opened
	room = 20, -- a new room opened
	host = 5, -- somebody new came into your suite
	visit = 5, -- you went into somebody's suite
	game = 5, -- won at the game table against a person
	care = 4, -- fed, played with or patted your own pet (each once a day)
	pet = 10, wish = 10, -- petted the hotel cat (once a day)
}

-- Monies for coming back: the 1st, 2nd, 3rd... day somebody visits (then it
-- stays). The days are counted for ever and never start over.
Levels.DAILY_MONIES = { 100, 150, 200, 250, 300, 400, 500 }
-- Days on one stay card.
Levels.CARD = 28
-- Every 7th day also brings this crate, free.
Levels.WEEK_CRATE = "gold"

-- Points needed to go from `level` to the next one.
function Levels.need(level: number): number
	return 60 + 30 * (math.min(level, Levels.MAX) - 1)
end

-- Level, points into it, and points it takes, for a total of points.
function Levels.at(xp: number): (number, number, number)
	local level = 1
	while xp >= Levels.need(level) do
		xp -= Levels.need(level)
		level += 1
	end
	return level, xp, Levels.need(level)
end

-- Monies for reaching a level.
function Levels.monies(level: number): number
	return 100 + 50 * math.min(level, Levels.MAX)
end

-- Every level also opens a free crate: a golden one every 5th level.
function Levels.crate(level: number): string
	return if level % 5 == 0 then "gold" else "wood"
end

-- The pieces that come with reaching a level.
local pieces: { [number]: { string } } = {}
for _, id in ipairs(Furniture.order) do
	local level = Furniture.defs[id].earn
	if level then
		pieces[level] = pieces[level] or {}
		table.insert(pieces[level], id)
	end
end
function Levels.pieces(level: number): { string }
	return pieces[level] or {}
end

-- Every level that brings a piece, in order: { level, typeId }.
function Levels.road(): { { level: number, typeId: string } }
	local road = {}
	for level = 2, Levels.MAX do
		for _, id in ipairs(Levels.pieces(level)) do
			table.insert(road, { level = level, typeId = id })
		end
	end
	return road
end

return Levels
