--!strict
-- Critters (shared/Critters): hatching eggs, and which ones walk with you.
-- The server rolls every egg. What everybody sees is one attribute on the
-- player, "Critters": "fox~gold:3,owl:1" (code:stage).

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Critters)
local PlayerStore = require(script.Parent.PlayerStore)
local Robux = require(script.Parent.Robux)

local Critters = {}

local ctx: any = nil
local random = Random.new()
local hatching: { [number]: boolean } = {}
local lastTap: { [number]: number } = {}

local function zoo(data: any): { [string]: number }
	if type(data.critters) ~= "table" then
		data.critters = {}
	end
	return data.critters
end

local function stageOf(player: Player, data: any, code: string): number?
	local kind = Rules.parse(code)
	if not kind then
		return nil
	elseif kind.pass then
		return if code == kind.id and Robux.has(player.UserId, kind.pass) then #Rules.SCALE else nil
	end
	local n = zoo(data)[code]
	return if n then Rules.stage(n) else nil
end

local function limit(player: Player): number
	return if Robux.has(player.UserId, "petplus") then Rules.FOLLOW[2] else Rules.FOLLOW[1]
end

-- Tells everybody who walks with this player, and the player what they have.
function Critters.send(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if not profile or not ctx then
		return
	end
	local data = profile.data :: any
	local walking, words = {}, {}
	if type(data.follow) == "table" then
		for _, code in ipairs(data.follow) do
			local stage = stageOf(player, data, code)
			if stage and #walking < limit(player) and not table.find(walking, code) then
				table.insert(walking, code)
				table.insert(words, code .. ":" .. stage)
			end
		end
	end
	player:SetAttribute("Critters", if #words > 0 then table.concat(words, ",") else nil)
	ctx.remote:FireClient(player, "critters", { zoo = Rules.clean(data.critters), follow = walking, limit = limit(player), free = data.freeEgg ~= true })
end

-- Puts one more in the save. Returns what the player's screen shows.
local function give(player: Player, data: any, id: string, coat: string?): any
	local code = Rules.code(id, coat)
	local mine = zoo(data)
	local before = mine[code] or 0
	mine[code] = before + 1
	local stage = Rules.stage(before + 1)
	-- The first one comes along by itself.
	if type(data.follow) ~= "table" then
		data.follow = {}
	end
	if #data.follow == 0 then
		table.insert(data.follow, code)
	end
	return { code = code, count = before + 1, stage = stage, fresh = before == 0, grew = before > 0 and stage > Rules.stage(before) }
end

function Critters.install(actions: { [string]: (Player, any) -> () }, theCtx: any)
	ctx = theCtx

	actions.critters = function(player: Player)
		Critters.send(player)
	end

	-- Hatches an egg. The very first Cosy Egg is a present.
	actions.egg = function(player: Player, data: any)
		local userId = player.UserId
		local egg = if type(data) == "table" and type(data.id) == "string" then Rules.EGG[data.id] else nil
		local profile = PlayerStore.get(userId)
		if not egg or not profile or hatching[userId] then
			return
		end
		hatching[userId] = true
		local save = profile.data :: any
		local gift = egg.id == "cosy" and save.freeEgg ~= true
		-- Monies can be had for Habloxs, so a paid egg follows Roblox's rules
		-- for paid random items, just like the crates.
		if not gift and not ctx.mayOpenCrates(player) then
			ctx.notice(player, "critter.notHere")
			hatching[userId] = nil
			return
		end
		if PlayerStore.get(userId) ~= profile or not (gift or ctx.pay(player, profile, egg.price)) then
			hatching[userId] = nil
			return
		end
		if gift then
			save.freeEgg = true
		end
		local id, coat = Rules.hatch(egg.id, random:NextNumber(), random:NextNumber())
		local got = give(player, save, id, coat)
		got.egg = egg.id
		profile.dirty = true
		ctx.sendWallet(player)
		ctx.remote:FireClient(player, "hatched", got)
		Critters.send(player)
		ctx.giveXp(player, 2)
		hatching[userId] = nil
		local tier = Rules.KIND[id].tier
		if tier == "legendary" or tier == "mythic" or coat == "rainbow" then
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player then
					ctx.notice(other, "critter.bigFind", { name = player.DisplayName, pet = Rules.title(got.code) })
				end
			end
		end
	end

	-- Come along, or stay at home. One too many: the first one goes home.
	actions.critterFollow = function(player: Player, data: any)
		local profile = PlayerStore.get(player.UserId)
		local code = type(data) == "table" and data.code
		if not profile or type(code) ~= "string" or not stageOf(player, profile.data, code) then
			return
		end
		local save = profile.data :: any
		local list = {}
		for _, other in ipairs(if type(save.follow) == "table" then save.follow else {}) do
			if stageOf(player, save, other) and not table.find(list, other) then
				table.insert(list, other)
			end
		end
		local at = table.find(list, code)
		if at then
			table.remove(list, at)
		else
			table.insert(list, code)
			while #list > limit(player) do
				table.remove(list, 1)
			end
		end
		save.follow = list
		profile.dirty = true
		Critters.send(player)
	end

	-- Somebody pressed a critter: it does its trick for everybody in the room.
	actions.critterTap = function(player: Player, data: any)
		if type(data) ~= "table" or type(data.userId) ~= "number" or type(data.slot) ~= "number" or os.clock() - (lastTap[player.UserId] or 0) < 1 then
			return
		end
		lastTap[player.UserId] = os.clock()
		ctx.tellRoomOf(player, "critterTrick", { userId = data.userId, slot = data.slot })
	end
end

Players.PlayerRemoving:Connect(function(player)
	hatching[player.UserId], lastTap[player.UserId] = nil, nil
end)

return Critters
