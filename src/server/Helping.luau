--!strict
-- Building together: the host of a lounge lets a guest help arrange it. A
-- helper can move, turn and nudge what is already there, and nothing else:
-- the bag, the shop, the doors and the colours stay the host's. It lasts for
-- this visit, only while the host is in the room too, and the host can put
-- everything a helper moved back with one press.

local Players = game:GetService("Players")

local Helping = {}

type Place = { x: number, y: number, rot: number, nx: number?, ny: number? }

local ctx: any = nil
local who: { [number]: { [number]: boolean } } = {} -- host -> their helpers
local moved: { [any]: { [any]: Place } } = {} -- room -> piece -> where the host had it

local function tellHost(ownerId: number)
	local owner = Players:GetPlayerByUserId(ownerId)
	if not owner then
		return
	end
	local list = {}
	for userId in pairs(who[ownerId] or {}) do
		local helper = Players:GetPlayerByUserId(userId)
		if helper then
			table.insert(list, { userId = userId, name = helper.DisplayName })
		end
	end
	local room = ctx.roomOf(ownerId)
	local back = room ~= nil and moved[room] ~= nil and next(moved[room]) ~= nil
	ctx.remote:FireClient(owner, "helpers", { list = list, back = back })
end

-- May this player arrange the room they are in, as a helper?
function Helping.may(player: Player, room: any): boolean
	local theirs = room.ownerId and who[room.ownerId]
	return theirs ~= nil and theirs[player.UserId] == true and ctx.roomOf(room.ownerId) == room
end

local function stop(ownerId: number, userId: number)
	local theirs = who[ownerId]
	if not theirs or not theirs[userId] then
		return
	end
	theirs[userId] = nil
	if not next(theirs) then
		who[ownerId] = nil
	end
	local helper = Players:GetPlayerByUserId(userId)
	local room = helper and ctx.roomOf(userId)
	if helper then
		if room and room.ownerId == ownerId then
			ctx.stopEditing(helper, room)
		end
		ctx.remote:FireClient(helper, "helping", { on = false })
	end
	tellHost(ownerId)
end

-- Somebody changed rooms: helpers who leave stop helping, and nobody goes on
-- arranging a room its host walked out of.
function Helping.moved(player: Player, room: any)
	local userId = player.UserId
	for ownerId, theirs in pairs(table.clone(who)) do
		if theirs[userId] and room.ownerId ~= ownerId then
			stop(ownerId, userId)
		end
	end
	for helperId in pairs(who[userId] or {}) do
		local helper = Players:GetPlayerByUserId(helperId)
		local at = helper and ctx.roomOf(helperId)
		if helper and at and at ~= room then
			ctx.stopEditing(helper, at)
		end
	end
	if who[userId] then
		tellHost(userId)
	end
end

function Helping.left(userId: number)
	for helperId in pairs(table.clone(who[userId] or {})) do
		stop(userId, helperId)
	end
	for ownerId in pairs(table.clone(who)) do
		stop(ownerId, userId)
	end
end

-- The room is put away: nothing left to put back.
function Helping.closed(room: any)
	moved[room] = nil
end

-- Called just before a piece moves. A helper's first move remembers where
-- the host had it; when the host moves it, that is its new place.
function Helping.before(player: Player, room: any, item: any)
	if room.ownerId == player.UserId then
		if moved[room] then
			moved[room][item] = nil
		end
		return
	end
	local places = moved[room] or {}
	moved[room] = places
	local first = next(places) == nil
	if not places[item] then
		places[item] = { x = item.x, y = item.y, rot = item.rot, nx = item.nx, ny = item.ny }
	end
	if first then
		tellHost(room.ownerId)
	end
end

local function putBack(room: any)
	local places = moved[room]
	if not places then
		return
	end
	-- A piece may stand where another one has to go, so go round again for as
	-- long as something still finds its place.
	local again = true
	while again do
		again = false
		for item, at in pairs(places) do
			if room.state.items[item.id] ~= item then
				places[item] = nil -- (the host put it away meanwhile)
			elseif ctx.putAt(room, item, at) then
				places[item] = nil
				again = true
			end
		end
	end
	moved[room] = nil
end

function Helping.install(actions: any, context: any)
	ctx = context
	function actions.help(player: Player, data: any)
		local room = ctx.roomOf(player.UserId)
		if type(data) ~= "table" or not room or room.ownerId ~= player.UserId or not room.data then
			return
		end
		if data.back == true then
			putBack(room)
			tellHost(player.UserId)
			return
		end
		local guest = type(data.userId) == "number" and Players:GetPlayerByUserId(data.userId)
		if not guest or guest == player then
			return
		end
		if data.on ~= true then
			stop(player.UserId, guest.UserId)
		elseif ctx.roomOf(guest.UserId) == room then
			local theirs = who[player.UserId] or {}
			who[player.UserId] = theirs
			theirs[guest.UserId] = true
			ctx.remote:FireClient(guest, "helping", { on = true, name = player.DisplayName })
			tellHost(player.UserId)
		end
	end
end

return Helping
