--!strict
-- Keeping the hotel a nice place, and keeping it running:
--
--   * Players can mute somebody (they stop seeing what that person says or
--     sends), report somebody, and report a bug.
--   * Reports and bug notes go into an inbox that only founders can read.
--   * Founders can send somebody out of the game, ban and unban, and empty a
--     room (its furniture goes back to the owner's bag, nothing is lost).
--   * Switches: every big feature can be turned off for the whole game in a
--     moment, in every server, if something goes wrong.
--
-- Every founder action is checked on the server (server/Founder). Words a
-- player typed are passed through Roblox's text filter before a founder
-- sees them.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")

local Founder = require(script.Parent.Founder)
local PlayerStore = require(script.Parent.PlayerStore)

local Staff = {}

----------------------------------------------------------------------------
-- Switches
----------------------------------------------------------------------------

-- Every switch, in the order the founder sees them. All start on.
Staff.SWITCHES = { "shop", "crates", "phone", "invites", "visits", "games", "phrases", "gifts", "music", "reports", "hosting", "gifting", "contest" }

local SWITCH_STORE, SWITCH_KEY, SWITCH_TOPIC = "HabloxSwitches", "all", "HabloxSwitches"
local off: { [string]: boolean } = {}
local remote: RemoteEvent

function Staff.on(name: string): boolean
	return off[name] ~= true
end

local function switchList(): { [string]: boolean }
	local list = {}
	for _, name in ipairs(Staff.SWITCHES) do
		list[name] = off[name] ~= true
	end
	return list
end

local function takeSwitches(saved: any)
	if type(saved) ~= "table" then
		return
	end
	local changed = false
	for _, name in ipairs(Staff.SWITCHES) do
		local isOff = saved[name] == true
		if (off[name] == true) ~= isOff then
			off[name] = if isOff then true else nil
			changed = true
		end
	end
	if changed and remote then
		remote:FireAllClients("switches", switchList())
	end
end

local function readSwitches()
	local ok, saved = pcall(function()
		return DataStoreService:GetDataStore(SWITCH_STORE):GetAsync(SWITCH_KEY)
	end)
	if ok then
		takeSwitches(saved or {})
	end
end

----------------------------------------------------------------------------
-- The hotel's news: one line a founder writes, shown on the cinema's screen
----------------------------------------------------------------------------

local NEWS_KEY, NEWS_TOPIC, NEWS_LENGTH = "news", "HabloxNews", 120
local news: string? = nil

function Staff.news(): string?
	return news
end

local function readNews()
	local ok, saved = pcall(function()
		return DataStoreService:GetDataStore(SWITCH_STORE):GetAsync(NEWS_KEY)
	end)
	if ok then
		news = if type(saved) == "string" and saved ~= "" then saved else nil
	end
end

----------------------------------------------------------------------------
-- Lounges closed by the staff: only the owner may be inside until then
----------------------------------------------------------------------------

local CLOSED_STORE, CLOSED_TOPIC = "HabloxClosed", "HabloxClosed"
local closed: { [number]: number } = {} -- owner -> when it opens again (math.huge = until a founder says so)
local onClosed: (ownerId: number) -> () = function() end

function Staff.isClosed(ownerId: number): boolean
	return (closed[ownerId] or 0) > os.time()
end

local function takeClosed(ownerId: number, till: any)
	local before = Staff.isClosed(ownerId)
	closed[ownerId] = if type(till) ~= "number" then nil elseif till < 0 then math.huge else till
	if Staff.isClosed(ownerId) and not before then
		-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
		onClosed(ownerId)
	end
end

local function readClosed(ownerId: number)
	local ok, till = pcall(function()
		return DataStoreService:GetDataStore(CLOSED_STORE):GetAsync(tostring(ownerId))
	end)
	if ok then
		takeClosed(ownerId, till)
	end
end

----------------------------------------------------------------------------
-- The inbox (reports and bug notes)
----------------------------------------------------------------------------

local INBOX_STORE = "HabloxInbox"
local REASONS = 4 -- report.reason.1 .. 4 in shared/Text
local BUG_LENGTH = 300
local PAGE = 20

-- One list per kind ("report", "bug"), newest first, under one key. (Roblox
-- is slow to list fresh keys, so the notes don't get a key each.)
local KEEP = 60
local function post(kind: string, entry: any, _userIds: { number }): boolean
	entry.key = kind .. "/" .. string.sub(HttpService:GenerateGUID(false), 1, 8)
	local ok, err = pcall(function()
		DataStoreService:GetDataStore(INBOX_STORE):UpdateAsync(kind, function(old: any)
			local list = if type(old) == "table" then old else {}
			table.insert(list, 1, entry)
			while #list > KEEP do
				table.remove(list)
			end
			return list
		end)
	end)
	if not ok then
		warn("[HABLOX] Inbox: " .. tostring(err))
	end
	return ok
end

-- What a player typed, made safe to show to this reader.
local function filtered(text: string, authorId: number, readerId: number): string
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(text, authorId, Enum.TextFilterContext.PrivateChat):GetNonChatStringForUserAsync(readerId)
	end)
	return if ok and type(result) == "string" then result else "(Roblox could not show this text)"
end

local function readInbox(kind: string, readerId: number): { any }
	local list = {}
	local ok, err = pcall(function()
		local saved = DataStoreService:GetDataStore(INBOX_STORE):GetAsync(kind)
		for i, entry in ipairs(if type(saved) == "table" then saved else {}) do
			if i > PAGE then
				break
			end
			if type(entry) == "table" then
				if type(entry.text) == "string" and type(entry.from) == "number" then
					entry.text = filtered(entry.text, entry.from, readerId)
				end
				table.insert(list, entry)
			end
		end
	end)
	if not ok then
		warn("[HABLOX] Inbox: " .. tostring(err))
	end
	return list
end

----------------------------------------------------------------------------
-- Install
----------------------------------------------------------------------------

local function isUserId(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n and n > 0
end

-- hooks: where(player) -> string (the room they are in, for a report),
--        emptyRoom(founder) -> string? (owner's name, or nil if it isn't a suite room)
-- closeRoom(ownerId): sends every guest out of that owner's lounge
-- roomOwner(player) -> (userId?, name?): whose lounge they are standing in
function Staff.install(actions: { [string]: (Player, any) -> () }, theRemote: RemoteEvent, notice: (Player, string, { [string]: any }?) -> (), hooks: any)
	remote = theRemote
	onClosed = hooks.closeRoom

	task.spawn(function()
		readSwitches()
		readNews()
		pcall(function()
			MessagingService:SubscribeAsync(NEWS_TOPIC, readNews)
		end)
		pcall(function()
			MessagingService:SubscribeAsync(CLOSED_TOPIC, function(message)
				local data = message.Data
				if type(data) == "table" and isUserId(data.userId) and Players:GetPlayerByUserId(data.userId) then
					takeClosed(data.userId, data.till)
				end
			end)
		end)
		pcall(function()
			MessagingService:SubscribeAsync(SWITCH_TOPIC, function(message)
				takeSwitches(message.Data)
			end)
		end)
		while true do
			task.wait(90)
			readSwitches() -- in case a message was missed
		end
	end)

	local function toFounders(key: string, args: { [string]: any }?)
		for _, player in ipairs(Players:GetPlayers()) do
			if Founder.is(player) then
				notice(player, key, args)
			end
		end
	end

	-- Mute: the list lives in the save, so it holds next time too.
	actions.mute = function(player: Player, data: any)
		local profile = PlayerStore.get(player.UserId)
		if not profile or type(data) ~= "table" or not isUserId(data.userId) or data.userId == player.UserId then
			return
		end
		local list = profile.data.muted or {}
		profile.data.muted = list
		local at = table.find(list, data.userId)
		if data.on == true and not at and #list < 200 then
			table.insert(list, data.userId)
		elseif data.on ~= true and at then
			table.remove(list, at)
		end
		profile.dirty = true
		remote:FireClient(player, "muted", list)
	end

	local lastReport: { [number]: number } = {}
	local reportCount: { [number]: number } = {}
	actions.report = function(player: Player, data: any)
		if type(data) ~= "table" then
			return
		end
		-- A lounge is reported by standing in it: the server looks up whose it is.
		local ownerName: string? = nil
		if data.room == true then
			data.userId, ownerName = hooks.roomOwner(player)
		end
		if not isUserId(data.userId) or data.userId == player.UserId then
			return
		end
		local reason = data.reason
		if type(reason) ~= "number" or reason % 1 ~= 0 or reason < 1 or reason > REASONS then
			return
		end
		if not Staff.on("reports") then
			notice(player, "notice.closed")
			return
		end
		local now = os.clock()
		if now - (lastReport[player.UserId] or -math.huge) < 30 or (reportCount[player.UserId] or 0) >= 10 then
			notice(player, "report.slow")
			return
		end
		lastReport[player.UserId] = now
		reportCount[player.UserId] = (reportCount[player.UserId] or 0) + 1
		local target = Players:GetPlayerByUserId(data.userId)
		local sent = post("report", {
			at = os.time(),
			from = player.UserId,
			fromName = player.Name,
			about = data.userId,
			aboutName = if target then target.Name else ownerName or "?",
			room = if data.room == true then true else nil,
			reason = reason,
			where = hooks.where(player),
		}, { player.UserId, data.userId })
		notice(player, if sent then "report.sent" else "report.failed")
		if sent then
			toFounders("staff.newReport", { name = if target then target.Name else "?" })
		end
	end

	local lastBug: { [number]: number } = {}
	local bugCount: { [number]: number } = {}
	actions.bug = function(player: Player, data: any)
		if type(data) ~= "table" or type(data.text) ~= "string" then
			return
		end
		local text = string.sub(data.text, 1, BUG_LENGTH)
		if not string.find(text, "%S") then
			return
		end
		local now = os.clock()
		if now - (lastBug[player.UserId] or -math.huge) < 60 or (bugCount[player.UserId] or 0) >= 5 then
			notice(player, "report.slow")
			return
		end
		lastBug[player.UserId] = now
		bugCount[player.UserId] = (bugCount[player.UserId] or 0) + 1
		local sent = post("bug", {
			at = os.time(),
			from = player.UserId,
			fromName = player.Name,
			text = text,
			where = hooks.where(player),
			version = game.PlaceVersion,
			device = if type(data.device) == "string" then string.sub(data.device, 1, 20) else nil,
		}, { player.UserId })
		notice(player, if sent then "bug.sent" else "report.failed")
		if sent then
			toFounders("staff.newBug", { name = player.Name })
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		lastReport[player.UserId], reportCount[player.UserId] = nil, nil
		lastBug[player.UserId], bugCount[player.UserId] = nil, nil
		closed[player.UserId] = nil
	end)

	-- Everything below is for founders only.
	local staff: { [string]: (player: Player, data: any) -> () } = {}

	function staff.open(player)
		local list = {}
		for _, other in ipairs(Players:GetPlayers()) do
			table.insert(list, { userId = other.UserId, name = other.Name, display = other.DisplayName, where = hooks.where(other) })
		end
		remote:FireClient(player, "staff", { kind = "open", players = list, switches = switchList(), order = Staff.SWITCHES, news = news })
	end

	function staff.inbox(player, data)
		local kind = if data.box == "bug" then "bug" else "report"
		remote:FireClient(player, "staff", { kind = "inbox", box = kind, list = readInbox(kind, player.UserId) })
	end

	function staff.done(player, data)
		if type(data.key) ~= "string" or #data.key > 60 or not (string.find(data.key, "^report/") or string.find(data.key, "^bug/")) then
			return
		end
		local box = if string.find(data.key, "^bug/") then "bug" else "report"
		pcall(function()
			DataStoreService:GetDataStore(INBOX_STORE):UpdateAsync(box, function(old: any)
				if type(old) ~= "table" then
					return nil
				end
				for i, entry in ipairs(old) do
					if type(entry) == "table" and entry.key == data.key then
						table.remove(old, i)
						break
					end
				end
				return old
			end)
		end)
		staff.inbox(player, { box = if string.find(data.key, "^bug/") then "bug" else "report" })
	end

	function staff.switch(player, data)
		if type(data.name) ~= "string" or not table.find(Staff.SWITCHES, data.name) then
			return
		end
		local name, turnOff = data.name, data.on ~= true
		local saved: any = nil
		local ok = pcall(function()
			saved = DataStoreService:GetDataStore(SWITCH_STORE):UpdateAsync(SWITCH_KEY, function(old: any)
				local new = if type(old) == "table" then old else {}
				new[name] = if turnOff then true else nil
				return new
			end)
		end)
		if not ok then
			-- Roblox didn't take it: at least this server obeys.
			saved = {}
			for _, other in ipairs(Staff.SWITCHES) do
				saved[other] = off[other]
			end
			saved[name] = if turnOff then true else nil
		end
		takeSwitches(saved or {})
		pcall(function()
			MessagingService:PublishAsync(SWITCH_TOPIC, saved or {})
		end)
		remote:FireClient(player, "staff", { kind = "switches", switches = switchList(), saved = ok })
	end

	-- The line on the cinema's screen ("" takes it off). Everybody reads it, so
	-- it goes through Roblox's filter for everybody.
	function staff.news(player, data)
		if type(data.text) ~= "string" or utf8.len(data.text) == nil or utf8.len(data.text) > NEWS_LENGTH then
			return
		end
		local ok, err = pcall(function()
			local text = data.text
			if text ~= "" then
				text = TextService:FilterStringAsync(text, player.UserId):GetNonChatStringForBroadcastAsync()
			end
			DataStoreService:GetDataStore(SWITCH_STORE):SetAsync(NEWS_KEY, text)
			news = if text ~= "" then text else nil
		end)
		if ok then
			pcall(function()
				MessagingService:PublishAsync(NEWS_TOPIC, "new")
			end)
		else
			warn("[HABLOX] News: " .. tostring(err))
		end
		notice(player, if ok then "staff.newsSaved" else "staff.failed")
	end

	-- A user id from a name typed by the founder (for people who aren't here).
	function staff.find(player, data)
		if type(data.name) ~= "string" or #data.name < 3 or #data.name > 20 then
			return
		end
		local ok, userId = pcall(function()
			return Players:GetUserIdFromNameAsync(data.name)
		end)
		remote:FireClient(player, "staff", { kind = "found", name = data.name, userId = if ok then userId else nil })
	end

	function staff.kick(player, data)
		local target = isUserId(data.userId) and Players:GetPlayerByUserId(data.userId)
		if target and not Founder.is(target) then
			target:Kick("A member of the hotel staff sent you out. Please follow the rules when you come back.")
			notice(player, "staff.kicked", { name = target.Name })
		end
	end

	-- Closes somebody's lounge to guests in every server, or opens it again.
	function staff.close(player, data)
		local days = data.days
		if not isUserId(data.userId) or not (days == 0 or days == 1 or days == 7 or days == -1) then
			return
		end
		local till = if days == 0 then nil elseif days == -1 then -1 else os.time() + days * 86400
		local ok, err = pcall(function()
			local store = DataStoreService:GetDataStore(CLOSED_STORE)
			if till then
				store:SetAsync(tostring(data.userId), till)
			else
				store:RemoveAsync(tostring(data.userId))
			end
		end)
		if ok then
			takeClosed(data.userId, till)
			pcall(function()
				MessagingService:PublishAsync(CLOSED_TOPIC, { userId = data.userId, till = till })
			end)
		else
			warn("[HABLOX] Close: " .. tostring(err))
		end
		notice(player, if not ok then "staff.failed" elseif till then "staff.closed" else "staff.reopened")
	end

	local BAN_DAYS = { [1] = 1, [7] = 7, [-1] = -1 }
	function staff.ban(player, data)
		if not isUserId(data.userId) or not BAN_DAYS[data.days] then
			return
		end
		local target = Players:GetPlayerByUserId(data.userId)
		if (target and Founder.is(target)) or table.find(Founder.IDS, data.userId) then
			return
		end
		local ok, err = pcall(function()
			Players:BanAsync({
				UserIds = { data.userId },
				Duration = if data.days == -1 then -1 else data.days * 86400,
				DisplayReason = "You broke the rules of HABLOX. If you think this is a mistake, write to the creator of the game.",
				PrivateReason = "Banned in game by " .. player.Name .. " (" .. player.UserId .. ")",
				ExcludeAltAccounts = false,
				ApplyToUniverse = true,
			})
		end)
		if not ok then
			warn("[HABLOX] Ban: " .. tostring(err))
		end
		notice(player, if ok then "staff.banned" else "staff.failed")
	end

	function staff.unban(player, data)
		if not isUserId(data.userId) then
			return
		end
		local ok, err = pcall(function()
			Players:UnbanAsync({ UserIds = { data.userId }, ApplyToUniverse = true })
		end)
		if not ok then
			warn("[HABLOX] Unban: " .. tostring(err))
		end
		notice(player, if ok then "staff.unbanned" else "staff.failed")
	end

	-- The room the founder is standing in: everything back into its owner's bag.
	function staff.empty(player)
		local owner = hooks.emptyRoom(player)
		notice(player, if owner then "staff.emptied" else "staff.notSuite", { name = owner })
	end

	actions.staff = function(player: Player, data: any)
		if type(data) ~= "table" or type(data.what) ~= "string" or not Founder.is(player) then
			return
		end
		local handler = staff[data.what]
		if handler then
			handler(player, data)
		end
	end

	-- What a new arrival needs to know.
	function Staff.greet(player: Player)
		remote:FireClient(player, "switches", switchList())
		task.spawn(readClosed, player.UserId)
		local profile = PlayerStore.get(player.UserId)
		if profile and profile.data.muted then
			remote:FireClient(player, "muted", profile.data.muted)
		end
	end
end

-- Has `userId` muted `otherId`? (Then nothing from them should reach them.)
function Staff.hasMuted(userId: number, otherId: number): boolean
	local profile = PlayerStore.get(userId)
	local list = profile and profile.data.muted
	return list ~= nil and table.find(list, otherId) ~= nil
end

Staff.greet = function(_: Player) end :: (Player) -> ()

return Staff
