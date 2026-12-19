--!strict
-- What growing a suite costs. Every step costs a little more than the last
-- (about 12% for a row of tiles, about 15% for a room), never a big jump.
-- The server charges these prices; the client only shows them.

local Pricing = {}

-- The 1st, 2nd, 3rd... row added to a room (8 x 8 to 14 x 14 is 12 steps).
Pricing.GROW = { 100, 110, 125, 140, 155, 175, 195, 220, 250, 275, 310, 350 }

-- The 2nd, 3rd, 4th... room of a suite.
Pricing.ROOM = { 500, 575, 660, 760, 875, 1005, 1155, 1330, 1530 }

Pricing.COINS_PER_CREDIT = 10

-- Price of the next row, when `steps` rows were already added to the room.
function Pricing.grow(steps: number): number?
	return Pricing.GROW[steps + 1]
end

-- Price of one more room, when the suite has `count` rooms already.
function Pricing.room(count: number): number?
	return Pricing.ROOM[count]
end

-- Floor tiles, one at a time. A tile costs 10 Monies while the room is small
-- and a little more as it gets big (26 for the very last one), so a huge
-- room costs about what it always did and a few extra tiles cost almost
-- nothing. `count` = tiles the room has now, `n` = tiles to add.
-- Taking tiles away gives back exactly what they would cost to add again.
function Pricing.tiles(count: number, n: number): number
	local total = 0
	for i = 0, n - 1 do
		total += 10 + math.max(0, count + i - 64) // 8
	end
	return total
end

function Pricing.inCredits(coins: number): number
	return math.floor(coins / Pricing.COINS_PER_CREDIT + 0.5)
end

return Pricing
