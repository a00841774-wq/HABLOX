--!strict
-- Signature rooms: a room done in one style, and cosy too. Each style goes
-- from bronze to silver to gold, and what is earned stays for ever, also when
-- the room changes later. So there is always a next round: a new style, or an
-- old one again with more pieces and more stars on them (shared/Polish).

local Cosy = require(script.Parent.Cosy)
local Polish = require(script.Parent.Polish)
local Sets = require(script.Parent.Sets)

local Signature = {}

-- need = different pieces of the style in one room, polish = the stars each
-- of those has at least, cosy = how cosy the room is, xp = Hotel Level points.
export type Medal = { id: string, need: number, polish: number, cosy: number, xp: number }
Signature.MEDALS = {
	{ id = "bronze", need = 6, polish = 1, cosy = 3, xp = 60 },
	{ id = "silver", need = 8, polish = 2, cosy = 4, xp = 120 },
	{ id = "gold", need = 10, polish = 3, cosy = 5, xp = 240 },
} :: { Medal }

-- The medal somebody has for a style: 0 (none) to 3 (gold).
function Signature.medal(signed: any, setId: string): number
	local n = type(signed) == "table" and signed[setId]
	return if type(n) == "number" then math.clamp(math.floor(n), 0, #Signature.MEDALS) elseif n then 1 else 0
end

-- Styles signed -> a piece that can't be had any other way.
Signature.REWARDS = { { 1, "sigplaque" }, { 5, "sigmodel" }, { 10, "sigdesk" }, { 20, "sigwall" }, { 30, "sigkey" } }

-- Small styles ask for all they have.
function Signature.need(set: Sets.Set, medal: number): number
	return math.min(Signature.MEDALS[medal].need, #set.pieces)
end

-- The different pieces of each style among `items`, by style id. polish =
-- the saved stars; only pieces with at least `least` of them count.
function Signature.count(items: { [any]: any }, polish: any, least: number): { [string]: number }
	local seen: { [string]: boolean } = {}
	local count: { [string]: number } = {}
	for _, item in pairs(items) do
		local set = Sets.of(item.type)
		if set and not seen[item.type] and (least <= 1 or Polish.stars(polish, item.type) >= least) then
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
