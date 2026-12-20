--!strict
-- Runs the open houses (shared/OpenHouse). One ends when its time is up,
-- when the host closes it, or when the host walks out: nobody's lounge
-- stands open behind their back. Guests who are in may stay.

local Players = game:GetService("Players")

local Rules = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").OpenHouse)
local Staff = require(script.Parent.Staff)

local OpenHouse = {}

type Open = { idea: string, ends: number }

local ctx: any = nil
local open: { [number]: Open } = {}
local told: { [number]: number } = {} -- when everybody last heard about this host

-- What a lounge is open for (nil = it is not), and the seconds left.
function OpenHouse.of(userId: number): (string?, number)
	local o = open[userId]
	if not o or not Staff.on("hosting") or Staff.isClosed(userId) then
		return nil, 0
	end
	return o.idea, math.max(0, o.ends - os.time())
end

local function close(userId: number, key: string?)
	local o = open[userId]
	if not o then
		return
	end
	open[userId] = nil
	ctx.paintDoor(userId)
	local host = Players:GetPlayerByUserId(userId)
	if host and key then
		ctx.notice(host, key)
	end
end

function OpenHouse.moved(player: Player, room: any)
	if room.ownerId ~= player.UserId then
		close(player.UserId, "open.left")
	end
end

function OpenHouse.left(userId: number)
	open[userId] = nil
	told[userId] = nil
end

function OpenHouse.install(actions: { [string]: (Player, any) -> () }, theCtx: any)
	ctx = theCtx

	actions.openHouse = function(player: Player, data: any)
		local userId = player.UserId
		local idea = type(data) == "table" and data.idea
		if not idea then
			close(userId, "open.closed")
			actions.suite(player, nil)
			return
		end
		if not table.find(Rules.IDEAS, idea) or not Staff.on("hosting") or Staff.isClosed(userId) then
			return
		end
		local room = ctx.roomOf(userId)
		if not room or room.ownerId ~= userId then
			return
		end
		local was = open[userId]
		local mine: Open = { idea = idea, ends = if was then was.ends else os.time() + Rules.MINUTES * 60 }
		open[userId] = mine
		ctx.paintDoor(userId)
		actions.suite(player, nil)
		if not was then
			task.delay(Rules.MINUTES * 60, function()
				local now = open[userId]
				if now and now.ends <= os.time() + 1 then
					close(userId, "open.over")
				end
			end)
		end
		if os.time() - (told[userId] or 0) > 15 * 60 then
			told[userId] = os.time()
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and ctx.welcome(other, userId) then
					ctx.remote:FireClient(other, "openHouse", { id = ctx.homeId(userId), name = player.DisplayName, idea = idea })
				end
			end
		end
	end
end

return OpenHouse
