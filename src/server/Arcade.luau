-- The arcade: starts and checks the games, pays a few Monies, and keeps the
-- week's best scores of the whole hotel (every server).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Games = require(Shared.Games)

local PlayerStore = require(script.Parent.PlayerStore)
local Passport = require(script.Parent.Passport)
local Daily = require(script.Parent.Daily)

local Arcade = {}

local STORE = "HabloxArcade_"
local WEEK = 7 * 86400
local TOP = 5
local READ_EVERY = 240 -- seconds

local remote: RemoteEvent
local hooks: any = nil
local notice: (Player, string, { [string]: any }?) -> ()

type Best = { userId: number, name: string, score: number }
local boards: { [string]: { Best } } = {}
local waiting: { [string]: { [number]: number } } = {}
local boardWeek = 0
local playing: { [number]: { game: string, since: number } } = {}
local names: { [number]: string } = {}

local function thisWeek(): number
	return os.time() // WEEK
end

local function nameOf(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	if player then
		return player.DisplayName
	end
	if not names[userId] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		names[userId] = if ok then name else "Guest"
	end
	return names[userId]
end

-- This player's bests, this week's and ever, and today's paid games.
local function state(data: any): any
	local mine = data.arcade
	if type(mine) ~= "table" or type(mine.best) ~= "table" or type(mine.week) ~= "table" then
		mine = { best = {}, week = {}, weekOf = thisWeek(), day = 0, paid = 0 }
		data.arcade = mine
	end
	if mine.weekOf ~= thisWeek() then
		mine.week, mine.weekOf = {}, thisWeek()
	end
	local today = os.time() // 86400
	if mine.day ~= today then
		mine.day, mine.paid = today, 0
	end
	return mine
end

local function put(id: string, userId: number, name: string, score: number)
	local list = boards[id] or {}
	boards[id] = list
	local at = nil
	for i, entry in ipairs(list) do
		if entry.userId == userId then
			at = i
		end
	end
	if at then
		list[at].score = math.max(list[at].score, score)
		list[at].name = name
	else
		table.insert(list, { userId = userId, name = name, score = score })
	end
	table.sort(list, function(a, b)
		return a.score > b.score
	end)
	list[TOP + 1] = nil
end

local function read()
	local week = thisWeek()
	if week ~= boardWeek then
		boardWeek, boards, waiting = week, {}, {}
	end
	for _, info in ipairs(Games.LIST) do
		local store
		local ok, err = pcall(function()
			store = DataStoreService:GetOrderedDataStore(STORE .. info.id .. "_" .. week)
			for userId, score in pairs(waiting[info.id] or {}) do
				waiting[info.id][userId] = nil
				store:UpdateAsync(tostring(userId), function(old)
					return if type(old) == "number" and old >= score then nil else score
				end)
			end
			local list = {}
			for _, entry in ipairs(store:GetSortedAsync(false, TOP):GetCurrentPage()) do
				local userId = tonumber(entry.key)
				if userId and entry.value > 0 then
					table.insert(list, { userId = userId, name = nameOf(userId), score = entry.value })
				end
			end
			boards[info.id] = list
		end)
		if not ok then
			warn("[HABLOX] Arcade scores: " .. tostring(err))
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local profile = PlayerStore.get(player.UserId)
			local score = profile and state(profile.data).week[info.id]
			if score then
				put(info.id, player.UserId, player.DisplayName, score)
			end
		end
	end
end

-- The boards, for the wall of the arcade and the machines.
function Arcade.scores(): { [string]: { { name: string, score: number } } }
	local out = {}
	for _, info in ipairs(Games.LIST) do
		local list = {}
		for i, entry in ipairs(boards[info.id] or {}) do
			list[i] = { name = entry.name, score = entry.score }
		end
		out[info.id] = list
	end
	return out
end

local function tellRoom(room: any)
	hooks.broadcast(room, "arcadeScores", Arcade.scores())
end

-- Somebody walked in.
function Arcade.entered(player: Player)
	remote:FireClient(player, "arcadeScores", Arcade.scores())
end

function Arcade.install(actions: any, uses: any, remoteEvent: RemoteEvent, noticeFn: any, given: any)
	remote, notice, hooks = remoteEvent, noticeFn, given

	-- At a machine: step in front of it and switch it on.
	function uses.game(player: Player, room: any, avatar: any, item: any)
		local def = hooks.defs[item.type]
		local function open()
			local profile = PlayerStore.get(player.UserId)
			if not profile then
				return
			end
			local mine = state(profile.data)
			remote:FireClient(player, "arcade", { game = def.game, best = mine.best[def.game] or 0, left = Games.PAID_A_DAY - mine.paid, top = Arcade.scores()[def.game] })
		end
		local x, y = hooks.frontOf(room, avatar, item)
		if not x or not y then
			notice(player, "game.busy")
			return
		end
		if avatar.x == x and avatar.y == y and not hooks.walking(player) then
			hooks.faceMachine(room, avatar, item)
			open()
			return
		end
		hooks.walkThen(room, avatar, x, y, function()
			hooks.faceMachine(room, avatar, item)
			open()
		end)
	end

	function actions.arcadeStart(player: Player, data: any)
		local info = type(data) == "table" and Games.get(data.game)
		if info then
			playing[player.UserId] = { game = info.id, since = os.clock() }
		end
	end

	function actions.arcadeDone(player: Player, data: any)
		local run = playing[player.UserId]
		local profile = PlayerStore.get(player.UserId)
		playing[player.UserId] = nil
		if not run or not profile or type(data) ~= "table" or type(data.score) ~= "number" or data.score ~= data.score then
			return
		end
		local info = Games.get(run.game) :: Games.Game
		local took = os.clock() - run.since
		local score = math.floor(math.clamp(data.score, 0, math.min(info.top, took * info.perSecond + 2)))
		if took < info.least then
			return
		end
		local mine = state(profile.data)
		local isBest = score > (mine.best[info.id] or 0)
		if isBest then
			mine.best[info.id] = score
		end
		if score > (mine.week[info.id] or 0) then
			mine.week[info.id] = score
			waiting[info.id] = waiting[info.id] or {}
			waiting[info.id][player.UserId] = score
			put(info.id, player.UserId, player.DisplayName, score)
		end
		local pay = 0
		if mine.paid < Games.PAID_A_DAY then
			pay = Games.pay(info, score)
			if pay > 0 then
				mine.paid += 1
				hooks.giveCoins(player, pay)
			end
		end
		profile.dirty = true
		Daily.count(player, "arcade")
		Passport.stamp(player, "arcade")
		remote:FireClient(player, "arcadeResult", { game = info.id, score = score, best = mine.best[info.id] or 0, isBest = isBest, pay = pay, left = Games.PAID_A_DAY - mine.paid, top = Arcade.scores()[info.id] })
		local room = hooks.roomOf(player)
		if room then
			tellRoom(room)
			if isBest and score > 0 then
				hooks.broadcast(room, "arcadeBest", { name = player.DisplayName, userId = player.UserId, game = info.id, score = score })
			end
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		playing[player.UserId] = nil
	end)

	task.spawn(function()
		while true do
			read()
			task.wait(READ_EVERY)
		end
	end)
end

return Arcade
