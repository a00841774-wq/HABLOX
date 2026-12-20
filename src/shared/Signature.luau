--!strict
-- Signature rooms: a room done in one style, and cosy too. Each style can be
-- signed once and stays signed for ever, also when the room changes later,
-- so it is always worth starting the next room in a new style.

local Cosy = require(script.Parent.Cosy)
local Sets = require(script.Parent.Sets)

local Signature = {}

Signature.NEED = 6 -- different pieces of the style, in one room
Signature.STARS = 3 -- and at least this cosy
Signature.XP = 60 -- Hotel Level points for each

-- Styles signed -> a piece that can't be had any other way.
Signature.REWARDS = { { 1, "sigplaque" }, { 5, "sigmodel" }, { 10, "sigdesk" }, { 20, "sigwall" }, { 30, "sigkey" } }

-- Small styles ask for all they have.
function Signature.need(set: Sets.Set): number
	return math.min(Signature.NEED, #set.pieces)
end

-- The different pieces of each style among `items`, by style id.
function Signature.count(items: { [any]: any }): { [string]: number }
	local seen: { [string]: boolean } = {}
	local count: { [string]: number } = {}
	for _, item in pairs(items) do
		local set = Sets.of(item.type)
		if set and not seen[item.type] then
			seen[item.type] = true
			count[set.id] = (count[set.id] or 0) + 1
		end
	end
	return count
end

function Signature.cosy(items: { [any]: any }): number
	return Cosy.score(items).stars
end

-- The next reward for somebody who signed n styles: how many it takes, and
-- the piece. Nil when they have them all.
function Signature.next(n: number): (number?, string?)
	for _, reward in ipairs(Signature.REWARDS) do
		if reward[1] > n then
			return reward[1] :: number, reward[2] :: string
		end
	end
	return nil, nil
end

return Signature
