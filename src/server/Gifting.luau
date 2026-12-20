--!strict
-- Giving Monies or a piece of furniture to somebody in the same room.
--
-- Limits keep it a kindness and not a way to move wealth between accounts:
-- the giver must have reached GIFT_LEVEL, and there is a daily cap on both
-- Monies and pieces. Doors are never gifts (they are bought, one by one).

local PlayerStore = require(script.Parent.PlayerStore)
local Staff = require(script.Parent.Staff)
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local Levels = require(Shared.Levels)
local Config = require(Shared.Config)

local Gifting = {}

Gifting.LEVEL = 3 -- Hotel Level needed to give
Gifting.AMOUNTS = { 25, 100, 500 } -- Monies, the only amounts there are
Gifting.MONIES_A_DAY = 1000
Gifting.PIECES_A_DAY = 5
local LIST = 24 -- pieces shown to pick from

local function today(): number
	return os.time() // 86400
end

local function isInt(v: any): boolean
	return type(v) == "number" and v == v and v % 1 == 0 and v >= 0
end

-- What this player has given today.
local function given(data: any): { day: number, monies: number, pieces: number }
	local g = data.given
	if type(g) ~= "table" or g.day ~= today() or not isInt(g.monies) or not isInt(g.pieces) then
		g = { day = today(), monies = 0, pieces = 0 }
		data.given = g
	end
	return g
end

local function giftable(code: any): boolean
	local typeId = Rarity.parse(code)
	return typeId ~= nil and typeId ~= "door" and Furniture.defs[typeId] ~= nil
end

function Gifting.install(actions: any, remote: RemoteEvent, notice: any, hooks: any)
	local function sendList(player: Player)
		local profile = PlayerStore.get(player.UserId)
		if not profile then
			return
		end
		local g = given(profile.data)
		local codes, seen = {}, {}
		for _, code in ipairs(profile.data.stored) do
			if not seen[code] and giftable(code) and #codes < LIST then
				seen[code] = true
				table.insert(codes, code)
			end
		end
		local level = Levels.at(profile.data.xp or 0)
		remote:FireClient(player, "giftList", {
			codes = codes,
			monies = math.max(0, Gifting.MONIES_A_DAY - g.monies),
			pieces = math.max(0, Gifting.PIECES_A_DAY - g.pieces),
			locked = level < Gifting.LEVEL,
			level = Gifting.LEVEL,
		})
	end

	function actions.giftList(player: Player)
		if Staff.on("gifting") then
			sendList(player)
		end
	end

	function actions.giftTo(player: Player, data: any)
		if not Staff.on("gifting") or type(data) ~= "table" or not isInt(data.to) then
			return
		end
		local other = game:GetService("Players"):GetPlayerByUserId(data.to)
		local mine = PlayerStore.get(player.UserId)
		if not other or other == player or not mine or not hooks.sameRoom(player, other) then
			notice(player, "give.gone")
			return
		end
		local theirs = PlayerStore.get(other.UserId)
		if not theirs then
			notice(player, "give.gone")
			return
		end
		if Levels.at(mine.data.xp or 0) < Gifting.LEVEL then
			notice(player, "give.locked", { n = Gifting.LEVEL })
			return
		end
		local g = given(mine.data)
		if data.monies ~= nil then
			local amount = data.monies
			if not table.find(Gifting.AMOUNTS, amount) then
				return
			end
			if g.monies + amount > Gifting.MONIES_A_DAY then
				notice(player, "give.capMonies", { n = Gifting.MONIES_A_DAY })
				return
			end
			if mine.data.coins < amount then
				notice(player, "give.poor")
				return
			end
			mine.data.coins -= amount
			theirs.data.coins += amount
			g.monies += amount
			mine.dirty, theirs.dirty = true, true
			hooks.sendWallet(player)
			hooks.sendWallet(other)
			notice(player, "give.sentMonies", { n = amount, name = other.DisplayName })
			remote:FireClient(other, "given", { name = player.DisplayName, monies = amount })
		elseif type(data.code) == "string" then
			local at = table.find(mine.data.stored, data.code)
			if not at or not giftable(data.code) then
				return
			end
			if g.pieces + 1 > Gifting.PIECES_A_DAY then
				notice(player, "give.capPieces", { n = Gifting.PIECES_A_DAY })
				return
			end
			if #theirs.data.stored >= require(script.Parent.Robux).limit(theirs.userId, "bag") then
				notice(player, "give.full")
				return
			end
			table.remove(mine.data.stored, at)
			table.insert(theirs.data.stored, data.code)
			g.pieces += 1
			mine.dirty, theirs.dirty = true, true
			hooks.sendBag(player)
			hooks.sendBag(other)
			local typeId = Rarity.parse(data.code)
			local name = Furniture.defs[typeId :: string].name
			notice(player, "give.sentPiece", { piece = name, name = other.DisplayName })
			remote:FireClient(other, "given", { name = player.DisplayName, code = data.code })
		else
			return
		end
		sendList(player)
	end
end

return Gifting
