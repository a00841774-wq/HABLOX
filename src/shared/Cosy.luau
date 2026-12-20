--!strict
-- The cosy score: how well a lounge is decorated, out of five stars. It only
-- looks at what is in the room, so everyone who walks in sees the same stars.
-- No reward hangs on it; it is a goal to decorate towards and a thing to show.

local Furniture = require(script.Parent.Furniture)
local Rarity = require(script.Parent.Rarity)

local Cosy = {}

-- Points needed for one to five stars (out of 100).
Cosy.STARS = { 15, 35, 55, 72, 88 }

local KINDS = { "seats", "tables", "decor", "lights" }

export type Result = { points: number, stars: number, hint: string? }

-- items = anything with a `type` field. hint = the text key of the next idea.
function Cosy.score(items: { [any]: any }): Result
	local pieces = 0
	local types: { [string]: boolean } = {}
	local different = 0
	local kinds: { [string]: number } = {}
	local shine = 0
	for _, item in pairs(items) do
		local def = type(item) == "table" and Furniture.defs[item.type]
		if def and def.category and Rarity.ownable(item.type) then
			pieces += 1
			if not types[item.type] then
				types[item.type] = true
				different += 1
				-- Rarer pieces shine more, once per kind of piece.
				shine += Rarity.RANK[Rarity.of(item.type).id] - 1 + ((item.stars or 1) - 1)
			end
			local kind = if def.category == "party" or def.category == "fun" then "fun" else def.category
			kinds[kind] = (kinds[kind] or 0) + 1
		end
	end
	local points = math.min(pieces, 15) -- a full room: up to 15
	points += math.min(different, 12) * 2.5 -- variety: up to 30
	for _, kind in ipairs(KINDS) do -- somewhere to sit, a table, decoration, light: 8 each
		if kinds[kind] then
			points += 8
		end
	end
	if kinds.fun then -- something to do: 8
		points += 8
	end
	points += math.min(shine, 15) -- rare things: up to 15
	points = math.floor(math.min(points, 100))
	local stars = 0
	for i, need in ipairs(Cosy.STARS) do
		if points >= need then
			stars = i
		end
	end
	local hint: string? = nil
	if stars < 5 then
		if not kinds.seats then
			hint = "cosy.hint.seats"
		elseif not kinds.lights then
			hint = "cosy.hint.lights"
		elseif not kinds.tables then
			hint = "cosy.hint.tables"
		elseif not kinds.decor then
			hint = "cosy.hint.decor"
		elseif not kinds.fun then
			hint = "cosy.hint.fun"
		elseif different < 12 then
			hint = "cosy.hint.variety"
		elseif pieces < 15 then
			hint = "cosy.hint.more"
		else
			hint = "cosy.hint.rare"
		end
	end
	return { points = points, stars = stars, hint = hint }
end

return Cosy
