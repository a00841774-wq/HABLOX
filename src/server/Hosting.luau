--!strict
-- Having people over is worth something: guests stamp your guestbook, your
-- tip jar fills while they hang out, and when you come back to your lounge
-- you are told what happened while you were out.
--
-- Stamps are picked from a fixed list, so nobody types anything.

local Players = game:GetService("Players")

local PlayerStore = require(script.Parent.PlayerStore)
local Staff = require(script.Parent.Staff)
local OpenHouse = require(script.Parent.OpenHouse)
local OPEN_TIPS = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").OpenHouse).TIPS

local Hosting = {}

Hosting.STAMPS = 8 -- how many different stamps there are
local BOOK_SIZE = 30 -- the guestbook keeps the newest ones
local TIP_EVERY = 120 -- seconds between tips
local HOST_TIP, GUEST_TIP, AWAY_TIP = 5, 2, 2 -- Monies per guest, each time
local HOST_CAP, GUEST_CAP = 300, 120 -- Monies a day
local STAMP_XP, STAMPED_XP = 5, 15

local remote: RemoteEvent
local notice: any
local hooks: any

local function today(): number
	return os.time() // 86400
end

local function isInt(v: any): boolean
	return type(v) == "number" and v == v and v % 1 == 0
end

-- What piled up while the owner was out of their lounge.
local function awayOf(data: any): any
	local away = data.away
	if type(away) ~= "table" then
		away = {}
		data.away = away
	end
	for _, k in ipairs({ "visits", "likes", "stamps", "tips" }) do
		if not isInt(away[k]) or away[k] < 0 then
			away[k] = 0
		end
	end
	return away
end

local function bookOf(data: any): { any }
	if type(data.guestbook) ~= "table" then
		data.guestbook = {}
	end
	return data.guestbook
end

-- Today's tips so far; starts again each day.
local function tipsOf(data: any): any
	local tips = data.tips
	if type(tips) ~= "table" or tips.day ~= today() or not isInt(tips.host) or not isInt(tips.guest) then
		tips = { day = today(), host = 0, guest = 0 }
		data.tips = tips
	end
	return tips
end

local function isHome(player: Player): boolean
	return hooks.roomOwner(player) == player.UserId
end

-- Something happened in a lounge: remembered if its owner is out.
local function note(ownerId: number, what: string, amount: number)
	local owner = PlayerStore.get(ownerId)
	local host = Players:GetPlayerByUserId(ownerId)
	if owner and not (host and isHome(host)) then
		local away = awayOf(owner.data)
		away[what] += amount
		owner.dirty = true
	end
end

function Hosting.visited(guest: Player, hostId: number)
	if guest.UserId ~= hostId then
		note(hostId, "visits", 1)
	end
end

function Hosting.liked(hostId: number)
	note(hostId, "likes", 1)
end

local function sendBook(player: Player)
	local ownerId = hooks.roomOwner(player)
	local profile = PlayerStore.get(player.UserId)
	local owner = ownerId and PlayerStore.get(ownerId)
	if not ownerId or not profile or not owner or not Staff.on("hosting") then
		remote:FireClient(player, "guestbook", nil)
		return
	end
	local list = {}
	for i, entry in ipairs(bookOf(owner.data)) do
		if type(entry) == "table" and isInt(entry.s) then
			list[#list + 1] = { name = tostring(entry.n), stamp = entry.s, days = math.max(0, today() - (if isInt(entry.d) then entry.d else today())) }
		end
		if i >= BOOK_SIZE then
			break
		end
	end
	local did = profile.data.stamped
	local stamped = type(did) == "table" and did.day == today() and type(did.ids) == "table" and table.find(did.ids, ownerId) ~= nil
	remote:FireClient(player, "guestbook", { list = list, mine = ownerId == player.UserId, stamped = stamped })
end

-- The owner walked into their own lounge: tell them what they missed.
function Hosting.entered(player: Player, ownerId: number?)
	if ownerId ~= player.UserId then
		return
	end
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return
	end
	local away = awayOf(profile.data)
	-- After half a day or more, their pet has something to say too.
	local data = profile.data :: any
	local pet: any = nil
	if isInt(data.homeAt) and os.time() - data.homeAt > 12 * 3600 then
		pet = require(script.Parent.Pets).seen(ownerId)
	end
	data.homeAt = os.time()
	if away.visits + away.likes + away.stamps + away.tips > 0 or pet then
		local tips = away.tips
		remote:FireClient(player, "away", { visits = away.visits, likes = away.likes, stamps = away.stamps, tips = tips, pet = pet and { name = pet.name, sleepy = pet.sleepy } })
		profile.data.away = { visits = 0, likes = 0, stamps = 0, tips = 0 }
		profile.dirty = true
		if tips > 0 then
			hooks.giveCoins(player, tips)
		end
	end
end

function Hosting.install(actions: { [string]: (Player, any) -> () }, theRemote: RemoteEvent, theNotice: any, theHooks: any)
	remote, notice, hooks = theRemote, theNotice, theHooks

	actions.guestbook = function(player: Player)
		sendBook(player)
	end

	-- One stamp per lounge owner per day.
	actions.stamp = function(player: Player, data: any)
		local s = type(data) == "table" and data.s
		if not isInt(s) or s < 1 or s > Hosting.STAMPS or not Staff.on("hosting") then
			return
		end
		local ownerId = hooks.roomOwner(player)
		local profile = PlayerStore.get(player.UserId)
		local owner = ownerId and PlayerStore.get(ownerId)
		if not ownerId or ownerId == player.UserId or not profile or not owner then
			return
		end
		local did = profile.data.stamped
		if type(did) ~= "table" or did.day ~= today() or type(did.ids) ~= "table" then
			did = { day = today(), ids = {} }
			profile.data.stamped = did
		end
		if table.find(did.ids, ownerId) then
			return
		end
		table.insert(did.ids, ownerId)
		profile.dirty = true
		local book = bookOf(owner.data)
		table.insert(book, 1, { u = player.UserId, n = player.DisplayName, s = s, d = today() })
		while #book > BOOK_SIZE do
			table.remove(book)
		end
		owner.dirty = true
		note(ownerId, "stamps", 1)
		hooks.giveXp(player, STAMP_XP)
		local host = Players:GetPlayerByUserId(ownerId)
		if host then
			hooks.giveXp(host, STAMPED_XP)
			if isHome(host) then
				notice(host, "stamp.got", { name = player.DisplayName })
			end
		end
		for _, other in ipairs(Players:GetPlayers()) do
			if hooks.roomOwner(other) == ownerId then
				sendBook(other)
			end
		end
	end

	-- The tip jar: while guests hang out in a lounge, host and guests earn.
	task.spawn(function()
		while true do
			task.wait(TIP_EVERY)
			if Staff.on("hosting") then
				local guests: { [number]: { Player } } = {}
				for _, player in ipairs(Players:GetPlayers()) do
					local ownerId = hooks.roomOwner(player)
					if ownerId and ownerId ~= player.UserId and hooks.active(player) then
						guests[ownerId] = guests[ownerId] or {}
						table.insert(guests[ownerId], player)
					end
				end
				for ownerId, list in pairs(guests) do
					local owner = PlayerStore.get(ownerId)
					local host = Players:GetPlayerByUserId(ownerId)
					local times = if OpenHouse.of(ownerId) then OPEN_TIPS else 1 -- (an open house pays double)
					if owner and host then
						local tips = tipsOf(owner.data)
						if isHome(host) and hooks.active(host) then
							local amount = math.min(HOST_TIP * times * #list, HOST_CAP - tips.host)
							if amount > 0 then
								tips.host += amount
								hooks.giveCoins(host, amount)
								notice(host, "tip.host", { n = amount, g = #list })
							end
						else
							-- The owner is out: a smaller tip waits in the jar.
							local amount = math.min(AWAY_TIP * #list, HOST_CAP - tips.host)
							if amount > 0 then
								tips.host += amount
								awayOf(owner.data).tips += amount
								owner.dirty = true
							end
						end
					end
					for _, guest in ipairs(list) do
						local profile = PlayerStore.get(guest.UserId)
						if profile then
							local tips = tipsOf(profile.data)
							local amount = math.min(GUEST_TIP * times, GUEST_CAP - tips.guest)
							if amount > 0 then
								tips.guest += amount
								hooks.giveCoins(guest, amount)
							end
						end
					end
				end
			end
		end
	end)
end

return Hosting
