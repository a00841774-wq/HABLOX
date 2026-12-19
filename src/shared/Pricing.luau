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

function Pricing.inCredits(coins: number): number
	return math.floor(coins / Pricing.COINS_PER_CREDIT + 0.5)
end

return Pricing
