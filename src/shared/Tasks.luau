-- Three small things to do every day. Each pays Monies and Hotel Level
-- points; doing all three opens a free crate. Everybody gets their own
-- three, and they change at midnight (UTC).
-- The server keeps count; clients only read this to draw the list.

local Tasks = {}

Tasks.MONIES = 150 -- for each one
Tasks.XP = 20
Tasks.CRATE = "wood" -- for all three

export type Task = { id: string, need: number }

-- Things a player can always do alone.
local ALONE: { Task } = {
	{ id = "phrase", need = 3 }, -- say something with the wheel
	{ id = "gift", need = 1 }, -- open a lobby gift
	{ id = "place", need = 3 }, -- put furniture down
	{ id = "time", need = 3 }, -- 15 minutes in the hotel
	{ id = "crate", need = 1 }, -- open a crate from the store
	{ id = "game", need = 1 }, -- finish a game at a game table
	{ id = "pet", need = 1 }, -- pet the hotel cat in the lobby
}
-- Things that need somebody else. Only one of these a day.
local TOGETHER: { Task } = {
	{ id = "visit", need = 1 }, -- go into somebody's suite
	{ id = "like", need = 1 }, -- like somebody's suite
}

-- What the third task becomes for somebody with nobody else in the hotel,
-- so a quiet day can still be finished.
Tasks.SOLO = { id = "wish", need = 1 } :: Task -- make a wish at the lobby fountain

-- The three tasks of `userId` on `day` (days since 1970).
-- solo = they have nobody to do the third one with.
function Tasks.today(userId: number, day: number, solo: boolean?): { Task }
	local random = Random.new(userId % 1000003 + day * 7919)
	local alone = table.clone(ALONE)
	for i = #alone, 2, -1 do
		local j = random:NextInteger(1, i)
		alone[i], alone[j] = alone[j], alone[i]
	end
	local together = TOGETHER[random:NextInteger(1, #TOGETHER)]
	return { alone[1], alone[2], if solo then Tasks.SOLO else together }
end

return Tasks
