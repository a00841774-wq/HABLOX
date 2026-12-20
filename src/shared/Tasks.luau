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
	{ id = "wish", need = 1 }, -- make a wish at the lobby fountain
	{ id = "arcade", need = 2 }, -- play games in the arcade
	{ id = "dance", need = 30 }, -- seconds on the dance floor
	{ id = "drink", need = 1 }, -- a drink from the juice lounge
	{ id = "swing", need = 15 }, -- seconds on a garden swing
	{ id = "picture", need = 3 }, -- look at pictures in the gallery
	{ id = "snack", need = 1 }, -- something from the cinema's counter
	{ id = "stars", need = 1 }, -- look through the rooftop telescope
}

-- Where a task is done, for its Go button (nil = anywhere).
Tasks.WHERE = {
	gift = "lobby", pet = "lobby", wish = "lobby",
	arcade = "venue:arcade", dance = "venue:dance", drink = "venue:juice", swing = "venue:garden",
	picture = "venue:gallery", snack = "venue:cinema", stars = "venue:roof",
} :: { [string]: string }
-- No task ever needs another player (Miguel's rule): visiting and liking
-- suites still pay Hotel Level points, but they are never a daily task.

-- The three tasks of `userId` on `day` (days since 1970).
-- (`solo` is no longer used; every task can be done alone.)
function Tasks.today(userId: number, day: number, _solo: boolean?): { Task }
	local random = Random.new(userId % 1000003 + day * 7919)
	local alone = table.clone(ALONE)
	for i = #alone, 2, -1 do
		local j = random:NextInteger(1, i)
		alone[i], alone[j] = alone[j], alone[i]
	end
	return { alone[1], alone[2], alone[3] }
end

return Tasks
