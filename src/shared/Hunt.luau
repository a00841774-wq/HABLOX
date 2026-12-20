--!strict
-- The lost keys: every half hour the bellhop loses five room keys somewhere
-- in the hotel, for ten minutes. Everybody looks for their own five, so
-- nobody can take one away, and a hunt missed is simply followed by another.

local Venues = require(script.Parent.Venues)

local Hunt = {}

Hunt.EVERY, Hunt.LASTS = 30 * 60, 10 * 60 -- seconds
Hunt.KEYS = 5
Hunt.A_DAY = 3 -- hunts a day that pay; after that the keys stay away
Hunt.MONIES, Hunt.ALL_MONIES, Hunt.ALL_XP = 15, 75, 20
Hunt.CRATE = "wood" -- for the first full hunt of the day

-- The hunt going on at `now` (nil between two), and the seconds it has left.
function Hunt.at(now: number): (number?, number)
	local into = now % Hunt.EVERY
	if into >= Hunt.LASTS then
		return nil, 0
	end
	return now // Hunt.EVERY, Hunt.LASTS - into
end

-- The rooms the keys of this hunt are in: five different ones.
function Hunt.rooms(round: number): { string }
	local ids = { "lobby" }
	for _, venue in ipairs(Venues.LIST) do
		table.insert(ids, venue.id)
	end
	local random = Random.new(round * 7919)
	for i = #ids, 2, -1 do
		local j = random:NextInteger(1, i)
		ids[i], ids[j] = ids[j], ids[i]
	end
	return { table.unpack(ids, 1, Hunt.KEYS) }
end

return Hunt
