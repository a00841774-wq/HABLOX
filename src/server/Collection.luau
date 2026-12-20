--!strict
-- The collection book: every piece a player has ever held, kept even after
-- they sell it. Filling the book pays Monies at a few milestones.

local PlayerStore = require(script.Parent.PlayerStore)
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local Sets = require(Shared.Sets)

local Collection = {}

local remote: RemoteEvent
local notice: any
local hooks: any

-- Looks through the bag and every room for pieces not in the book yet.
-- Returns how many are in it now.
function Collection.scan(player: Player): number
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return 0
	end
	local data = profile.data :: any
	if type(data.found) ~= "table" then
		data.found = {}
	end
	local found = data.found
	local function see(typeId: any)
		if type(typeId) == "string" and not found[typeId] and Rarity.ownable(typeId) then
			found[typeId] = true
			profile.dirty = true
		end
	end
	for _, code in ipairs(data.stored) do
		see((Rarity.parse(code)))
	end
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" then
			for _, item in ipairs(room.items) do
				see(item.type)
			end
		end
	end
	local count = 0
	for typeId in pairs(found) do
		if Furniture.defs[typeId] then
			count += 1
		end
	end
	-- Milestones reached since last time.
	local paid = if type(data.foundPaid) == "number" then data.foundPaid else 0
	for i, step in ipairs(Sets.MILESTONES) do
		if i > paid and count >= step[1] then
			paid = i
			data.foundPaid = i
			profile.dirty = true
			if hooks then
				hooks.giveCoins(player, step[2])
				notice(player, "book.reward", { n = step[1], m = step[2] })
			end
		end
	end
	-- Sets finished since last time.
	if type(data.setsPaid) ~= "table" then
		data.setsPaid = {}
	end
	for _, set in ipairs(Sets.LIST) do
		if not data.setsPaid[set.id] and Sets.have(set, found) == #set.pieces then
			data.setsPaid[set.id] = true
			profile.dirty = true
			if hooks then
				hooks.giveCoins(player, Sets.REWARD)
				notice(player, "set.done", { name = set.name, m = Sets.REWARD })
			end
		end
	end
	return count
end

-- Plain copies in the bag that can be polished away, for every kind of
-- piece. One copy always stays: in a room, or else in the bag. Special
-- finishes are never used up.
function Collection.allSpares(player: Player): { [string]: number }
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return {}
	end
	local data = profile.data :: any
	local plain: { [string]: number }, kept: { [string]: boolean } = {}, {}
	for _, code in ipairs(data.stored) do
		local typeId = Rarity.parse(code)
		if typeId and code == typeId then
			plain[typeId] = (plain[typeId] or 0) + 1
		elseif typeId then
			kept[typeId] = true
		end
	end
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" then
			for _, item in ipairs(room.items) do
				kept[item.type] = true
			end
		end
	end
	for typeId, n in pairs(plain) do
		plain[typeId] = if kept[typeId] then n else n - 1
	end
	return plain
end

function Collection.spares(player: Player, typeId: string): number
	return Collection.allSpares(player)[typeId] or 0
end

function Collection.install(actions: any, theRemote: RemoteEvent, theNotice: any, theHooks: any)
	remote, notice, hooks = theRemote, theNotice, theHooks
	-- Only the list, for the Styles page of the shop.
	function actions.found(player: Player)
		Collection.scan(player)
		local profile = PlayerStore.get(player.UserId)
		if profile then
			local ids = {}
			for typeId in pairs((profile.data :: any).found) do
				table.insert(ids, typeId)
			end
			remote:FireClient(player, "found", ids)
		end
	end
	function actions.collection(player: Player)
		local count = Collection.scan(player)
		local profile = PlayerStore.get(player.UserId)
		if profile then
			local ids = {}
			for typeId in pairs((profile.data :: any).found) do
				table.insert(ids, typeId)
			end
			local spares = Collection.allSpares(player)
			remote:FireClient(player, "collection", { ids = ids, count = count, paid = (profile.data :: any).foundPaid or 0, stars = (profile.data :: any).polish or {}, spares = spares })
		end
	end
end

return Collection
