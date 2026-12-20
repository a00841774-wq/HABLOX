--!strict
-- Room pets (shared/Pets): adopting one, caring for it, and its tricks. The
-- server only keeps who it is and how good a friend it has become; each
-- screen moves it about (client/Pets).

local PlayerStore = require(script.Parent.PlayerStore)
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Levels = require(Shared.Levels)
local Rules = require(Shared.Pets)

local Pets = {}

local remote: RemoteEvent
local hooks: any
local lastDid: { [number]: number } = {}

local function today(): number
	return os.time() // 86400
end

local function count(v: any): number
	return if type(v) == "number" and v == v and v >= 0 then math.floor(v) else 0
end

-- This player's pet, put right if the save holds something odd.
local function petOf(userId: number): (any, any)
	local profile = PlayerStore.get(userId)
	if not profile then
		return nil, nil
	end
	local data = profile.data :: any
	local pet = data.pet
	local hearts = if type(pet) == "table" then count(pet.hearts) else 0
	local look = Rules.clean(pet, Rules.level(hearts))
	if not look then
		return nil, profile
	end
	pet.coat, pet.collar, pet.name, pet.hearts = look.coat, look.collar, look.name, hearts
	return pet, profile
end

-- What everybody in the lounge sees.
function Pets.seen(ownerId: number?): any
	local pet = ownerId and petOf(ownerId)
	if not pet then
		return nil
	end
	local cared = count(pet.born)
	for _, what in ipairs(Rules.CARE) do
		cared = math.max(cared, count(pet[what]))
	end
	return { kind = pet.kind, coat = pet.coat, collar = pet.collar, name = pet.name, owner = ownerId, sleepy = today() - cared >= Rules.NAP_AFTER }
end

-- What only its owner needs.
function Pets.send(player: Player)
	local pet = petOf(player.UserId)
	local done = {}
	if pet then
		for _, what in ipairs(Rules.CARE) do
			done[what] = pet[what] == today()
		end
	end
	remote:FireClient(player, "petMine", if pet then { look = Rules.clean(pet, Rules.level(pet.hearts)), hearts = pet.hearts, done = done } else nil)
end

-- Not more than about three things a second from one person.
local function tooFast(player: Player): boolean
	local now = os.clock()
	if now - (lastDid[player.UserId] or 0) < 0.35 then
		return true
	end
	lastDid[player.UserId] = now
	return false
end

function Pets.install(actions: { [string]: (Player, any) -> () }, theRemote: RemoteEvent, theHooks: any)
	remote, hooks = theRemote, theHooks

	actions.petMine = function(player: Player)
		Pets.send(player)
	end

	-- Bring one home, or change how it looks.
	actions.petLook = function(player: Player, data: any)
		local pet, profile = petOf(player.UserId)
		local look = Rules.clean(data, if pet then Rules.level(pet.hearts) else 1)
		if not look or not profile or tooFast(player) then
			return
		end
		local new = pet == nil
		if not pet then
			pet = { hearts = 0, born = today() }
			profile.data.pet = pet
		end
		pet.kind, pet.coat, pet.collar, pet.name = look.kind, look.coat, look.collar, look.name
		profile.dirty = true
		hooks.tellRoom(player.UserId, "pet", { pet = Pets.seen(player.UserId), new = new })
		Pets.send(player)
	end

	-- Feeding, playing and patting. Guests can pat it too, just for fun.
	actions.petCare = function(player: Player, what: any)
		local ownerId = hooks.petHere(player)
		if not ownerId or not table.find(Rules.CARE, what) or tooFast(player) then
			return
		end
		local pet, profile = petOf(ownerId)
		local mine = ownerId == player.UserId
		if not pet or (not mine and what ~= "pat") then
			return
		end
		local day = today()
		local heart = mine and pet[what] ~= day
		if heart then
			local before = Rules.level(pet.hearts)
			pet[what] = day
			pet.hearts += 1
			profile.dirty = true
			hooks.giveXp(player, Levels.XP.care)
			local level = Rules.level(pet.hearts)
			if level > before then
				remote:FireClient(player, "petLevel", level)
			end
			Pets.send(player)
		end
		hooks.tellRoom(ownerId, "petDo", { what = what, heart = heart, by = player.UserId })
	end

	actions.petTrick = function(player: Player, id: any)
		local pet = petOf(player.UserId)
		if not pet or hooks.petHere(player) ~= player.UserId or tooFast(player) then
			return
		end
		for _, trick in ipairs(Rules.TRICKS) do
			if trick.id == id and trick.level <= Rules.level(pet.hearts) then
				hooks.tellRoom(player.UserId, "petDo", { what = id, by = player.UserId })
			end
		end
	end
end

function Pets.left(userId: number)
	lastDid[userId] = nil
end

return Pets
