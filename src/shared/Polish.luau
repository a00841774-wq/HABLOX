--!strict
-- Polish: pieces a player has twice (or more) give one kind of piece more
-- stars, up to five. It always works, it costs Monies only, and the stars
-- belong to the player: every copy in their rooms shines with them.

local Furniture = require(script.Parent.Furniture)
local Rarity = require(script.Parent.Rarity)

local Polish = {}

Polish.MAX = 5

-- Spare copies for star 2, 3, 4 and 5. Rare things are hard to find twice.
local SPARES: { [string]: { number } } = {
	common = { 1, 2, 3, 4 },
	uncommon = { 1, 2, 3, 4 },
	rare = { 1, 2, 2, 3 },
	epic = { 1, 1, 2, 2 },
}
local FEW = { 1, 1, 1, 1 } -- Legendary and up

function Polish.can(typeId: string): boolean
	return typeId ~= "door" and Rarity.ownable(typeId) and not Furniture.defs[typeId].earn
end

-- What the next star costs: spare copies and Monies (nil = all five are on).
function Polish.cost(typeId: string, stars: number): (number?, number?)
	if stars >= Polish.MAX or not Polish.can(typeId) then
		return nil, nil
	end
	local tier = Rarity.of(typeId)
	return (SPARES[tier.id] or FEW)[stars], math.max(5, math.floor(tier.price * 0.25 * stars / 5) * 5)
end

-- How many stars a save holds for a piece (1 for anything never polished).
function Polish.stars(saved: any, typeId: string): number
	local n = type(saved) == "table" and saved[typeId]
	return if type(n) == "number" then math.clamp(math.floor(n), 1, Polish.MAX) else 1
end

-- The stars written out: three of five is "★★★".
function Polish.text(stars: number): string
	return string.rep("★", stars)
end

return Polish
