-- Hotel Level: it goes up as you spend time in the hotel, and every level
-- brings Monies. Some levels also bring a piece of furniture that can't be
-- bought anywhere (Furniture defs with `earn = <level>`).
-- The server keeps the points; clients only read this to draw the bar.

local Furniture = require(script.Parent.Furniture)

local Levels = {}

Levels.MAX = 30

-- Points for the things that earn them.
Levels.XP = {
	minutes = 10, -- every five minutes in the hotel (double with company)
	daily = 40, -- the first visit of a day
	buy = 5, -- a piece from the shop
	crate = 5, -- a crate opened
	room = 20, -- a new room opened
	host = 5, -- somebody new came into your suite
	visit = 5, -- you went into somebody's suite
	game = 5, -- won at the game table against a person
}

-- Monies for coming back: day 1, 2, 3... of a row of days (then it stays).
Levels.DAILY_MONIES = { 50, 60, 70, 80, 100, 120, 200 }

-- Points needed to go from `level` to the next one.
function Levels.need(level: number): number
	return 100 + 40 * (level - 1)
end

-- Level, points into it, and points it takes, for a total of points.
function Levels.at(xp: number): (number, number, number)
	local level = 1
	while level < Levels.MAX and xp >= Levels.need(level) do
		xp -= Levels.need(level)
		level += 1
	end
	if level >= Levels.MAX then
		return Levels.MAX, 0, 0
	end
	return level, xp, Levels.need(level)
end

-- Monies for reaching a level.
function Levels.monies(level: number): number
	return 50 + 25 * level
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
