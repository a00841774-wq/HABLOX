--!strict
-- The phone's chats. Every conversation is a Roblox TextChannel, so Roblox
-- filters the words and applies each player's own chat settings:
--   HabloxHotel      everyone in this server
--   HabloxDM_a_b     two players (Roblox's direct chat rules apply)
--   HabloxGroup_n    a group a player made; others join by invitation
-- Nothing is saved: a conversation lives as long as its people are here.

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local Phone = {}

local MAX_GROUPS = 5 -- groups one player can be in
local MAX_MEMBERS = 12

type Group = {
	id: number,
	channel: TextChannel,
	members: { [number]: boolean },
	invited: { [number]: number }, -- who was asked, and by whom
	quick: { [number]: boolean }, -- members Roblox doesn't let write: ready-made replies only
}

local remote: RemoteEvent
local folder: Instance? = nil
local hotel: TextChannel? = nil
local dms: { [string]: TextChannel } = {}
local dmQuick: { [string]: boolean } = {} -- private chats with ready-made replies only
local groups: { [number]: Group } = {}
local nextGroup = 0
local QUICK = 8 -- phrase.1 .. 8 in shared/Text
local hooks: any = nil

local function channelsFolder(): Instance?
	if not folder then
		folder = TextChatService:WaitForChild("TextChannels", 30)
	end
	return folder
end

local function isUserId(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n
end

local function tell(player: Player, data: any)
	remote:FireClient(player, "phone", data)
end

-- Nobody gets phone messages from somebody they muted.
local function quiet(channel: TextChannel)
	channel.ShouldDeliverCallback = function(message: TextChatMessage, target: TextSource)
		local source = message.TextSource
		return not (source and hooks and hooks.muted and hooks.muted(target.UserId, source.UserId))
	end
end

local function add(channel: TextChannel, userId: number): boolean
	local ok, source = pcall(function()
		return channel:AddUserAsync(userId)
	end)
	return ok and source ~= nil
end

local function drop(channel: TextChannel, userId: number)
	for _, child in ipairs(channel:GetChildren()) do
		if child:IsA("TextSource") and child.UserId == userId then
			child:Destroy()
		end
	end
end

local function memberList(group: Group): { number }
	local list = {}
	for userId in pairs(group.members) do
		table.insert(list, userId)
	end
	table.sort(list)
	return list
end

local function groupCount(userId: number): number
	local n = 0
	for _, group in pairs(groups) do
		if group.members[userId] then
			n += 1
		end
	end
	return n
end

-- Tells every member who is in the group now.
local function announce(group: Group)
	local list = memberList(group)
	for _, userId in ipairs(list) do
		local member = Players:GetPlayerByUserId(userId)
		if member then
			tell(member, { kind = "group", id = group.id, channel = group.channel.Name, members = list, quick = group.quick[userId] })
		end
	end
end

local function leaveGroup(group: Group, userId: number)
	if not group.members[userId] then
		return
	end
	group.members[userId] = nil
	group.quick[userId] = nil
	drop(group.channel, userId)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		tell(player, { kind = "groupGone", id = group.id })
	end
	if next(group.members) == nil then
		for invitedId in pairs(group.invited) do
			local invited = Players:GetPlayerByUserId(invitedId)
			if invited then
				tell(invited, { kind = "inviteGone", id = group.id })
			end
		end
		group.channel:Destroy()
		groups[group.id] = nil
	else
		announce(group)
	end
end

local function dmKey(a: number, b: number): string
	return math.min(a, b) .. "_" .. math.max(a, b)
end

function Phone.install(actions: { [string]: (Player, any) -> () }, theRemote: RemoteEvent, notice: (Player, string, { [string]: any }?) -> (), theHooks: any)
	remote = theRemote
	hooks = theHooks

	-- Contacts: everybody in the hotel, where they are, and who is a friend.
	actions.phoneWho = function(player: Player)
		local list = {}
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				local place, enterId = hooks.whereIs(other)
				table.insert(list, { userId = other.UserId, place = place, enterId = enterId, friend = hooks.areFriends(player, other) })
			end
		end
		if player.Parent == Players then
			tell(player, { kind = "who", list = list })
		end
	end

	-- A postcard: "come to my suite".
	actions.phoneCome = function(player: Player, data: any)
		local other = type(data) == "table" and isUserId(data.userId) and Players:GetPlayerByUserId(data.userId)
		if not other or other == player then
			return
		end
		local suite = hooks.invite(player, other)
		if not suite then
			notice(player, "phone.cardWait")
			return
		end
		tell(other, { kind = "postcard", from = player.UserId, suite = suite })
		notice(player, "phone.cardSent", { name = other.DisplayName })
	end

	-- The guest taps the postcard.
	actions.phoneGo = function(player: Player, data: any)
		if type(data) == "table" and isUserId(data.userId) then
			hooks.accept(player, data.userId)
		end
	end

	-- Music: what plays in my room, and changing it.
	actions.phoneMusic = function(player: Player)
		tell(player, { kind = "song", song = hooks.songOf(player) })
	end
	actions.phoneSong = function(player: Player, data: any)
		if type(data) == "table" and type(data.song) == "string" and #data.song <= 40 then
			hooks.setSong(player, data.song)
			tell(player, { kind = "song", song = hooks.songOf(player) })
		end
	end

	-- Opens (or finds) the private chat with one other player.
	actions.phoneDm = function(player: Player, data: any)
		local otherId = type(data) == "table" and data.userId
		local other = isUserId(otherId) and Players:GetPlayerByUserId(otherId)
		local parent = channelsFolder()
		if not other or other == player or not parent then
			return
		end
		local key = dmKey(player.UserId, other.UserId)
		local channel = dms[key]
		if not channel then
			channel = Instance.new("TextChannel")
			channel.Name = "HabloxDM_" .. key
			quiet(channel)
			channel.Parent = parent
			-- Roblox decides whether these two may talk in private.
			local ok = pcall(function()
				channel:SetDirectChatRequester(player)
			end)
			-- If it says no (chat switched off, or these two may not write to
			-- each other), they still get the ready-made replies.
			local one = ok and add(channel, player.UserId)
			local two = one and add(channel, other.UserId)
			if not two then
				dmQuick[key] = true
			end
			dms[key] = channel
			tell(other, { kind = "dm", channel = channel.Name, with = player.UserId, quick = dmQuick[key] })
		end
		tell(player, { kind = "dm", channel = channel.Name, with = other.UserId, open = true, quick = dmQuick[key] })
	end

	-- Starts a group with only its maker in it.
	actions.phoneGroup = function(player: Player)
		local parent = channelsFolder()
		if not parent then
			return
		end
		if groupCount(player.UserId) >= MAX_GROUPS then
			notice(player, "phone.tooManyGroups")
			return
		end
		nextGroup += 1
		local channel = Instance.new("TextChannel")
		channel.Name = "HabloxGroup_" .. nextGroup
		quiet(channel)
		channel.Parent = parent
		local quick = not add(channel, player.UserId)
		local group: Group = { id = nextGroup, channel = channel, members = { [player.UserId] = true }, invited = {}, quick = { [player.UserId] = quick or nil } }
		groups[group.id] = group
		tell(player, { kind = "group", id = group.id, channel = channel.Name, members = memberList(group), open = true, quick = quick })
	end

	-- A member asks somebody to join.
	actions.phoneInvite = function(player: Player, data: any)
		local group = type(data) == "table" and isUserId(data.id) and groups[data.id]
		local other = type(data) == "table" and isUserId(data.userId) and Players:GetPlayerByUserId(data.userId)
		if not group or not other or not group.members[player.UserId] then
			return
		end
		if group.members[other.UserId] or group.invited[other.UserId] then
			return
		end
		if #memberList(group) >= MAX_MEMBERS then
			notice(player, "phone.groupFull")
			return
		end
		group.invited[other.UserId] = player.UserId
		tell(other, { kind = "invite", id = group.id, from = player.UserId, members = memberList(group) })
		notice(player, "phone.invited", { name = other.DisplayName })
	end

	-- Yes or no to an invitation.
	actions.phoneAnswer = function(player: Player, data: any)
		local group = type(data) == "table" and isUserId(data.id) and groups[data.id]
		if not group or not group.invited[player.UserId] then
			return
		end
		group.invited[player.UserId] = nil
		if data.yes ~= true then
			return
		end
		if groupCount(player.UserId) >= MAX_GROUPS then
			notice(player, "phone.tooManyGroups")
			return
		end
		if #memberList(group) >= MAX_MEMBERS then
			notice(player, "phone.groupFull")
			return
		end
		if not add(group.channel, player.UserId) then
			group.quick[player.UserId] = true
		end
		group.members[player.UserId] = true
		announce(group)
	end

	-- A ready-made reply ("Hi!", "Come in!"...) into a conversation. These
	-- are the hotel's own words, so they work for players Roblox doesn't
	-- let write, too.
	local lastQuick: { [number]: number } = {}
	actions.phoneQuick = function(player: Player, data: any)
		if type(data) ~= "table" or type(data.n) ~= "number" or data.n % 1 ~= 0 or data.n < 1 or data.n > QUICK then
			return
		end
		local now = os.clock()
		if now - (lastQuick[player.UserId] or -math.huge) < 1.2 then
			return
		end
		lastQuick[player.UserId] = now
		local function to(target: Player?, conv: string)
			if target and (target == player or not (hooks and hooks.muted and hooks.muted(target.UserId, player.UserId))) then
				tell(target, { kind = "quick", conv = conv, from = player.UserId, n = data.n })
			end
		end
		if data.to == "hotel" then
			for _, target in ipairs(Players:GetPlayers()) do
				to(target, "hotel")
			end
		elseif data.to == "dm" and isUserId(data.userId) then
			local other = Players:GetPlayerByUserId(data.userId)
			if other and other ~= player and dms[dmKey(player.UserId, other.UserId)] then
				to(player, "dm:" .. other.UserId)
				to(other, "dm:" .. player.UserId)
			end
		elseif data.to == "group" and isUserId(data.id) then
			local group = groups[data.id]
			if group and group.members[player.UserId] then
				for userId in pairs(group.members) do
					to(Players:GetPlayerByUserId(userId), "g:" .. group.id)
				end
			end
		end
	end

	actions.phoneLeave = function(player: Player, data: any)
		local group = type(data) == "table" and isUserId(data.id) and groups[data.id]
		if group then
			leaveGroup(group, player.UserId)
		end
	end
end

-- A player arrived: into the hotel-wide chat.
function Phone.join(player: Player)
	local parent = channelsFolder()
	if not parent then
		return
	end
	if not hotel then
		local channel = Instance.new("TextChannel")
		channel.Name = "HabloxHotel"
		quiet(channel)
		channel.Parent = parent
		hotel = channel
	end
	if hotel and player.Parent == Players then
		add(hotel, player.UserId)
	end
end

-- A player left: out of every conversation.
function Phone.leave(player: Player)
	local userId = player.UserId
	if hooks then
		hooks.forget(userId)
	end
	for _, group in pairs(groups) do
		group.invited[userId] = nil
		leaveGroup(group, userId)
	end
	for key, channel in pairs(dms) do
		local a, b = string.match(key, "^(%d+)_(%d+)$")
		if tonumber(a) == userId or tonumber(b) == userId then
			local otherId = if tonumber(a) == userId then tonumber(b) else tonumber(a)
			local other = otherId and Players:GetPlayerByUserId(otherId)
			if other then
				tell(other, { kind = "dmGone", with = userId })
			end
			channel:Destroy()
			dms[key] = nil
			dmQuick[key] = nil
		end
	end
end

return Phone
