--!strict
-- Looks through somebody's rooms for a new signature room (shared/Signature),
-- keeps the list and hands over the rewards.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Polish = require(Shared.Polish)
local Rules = require(Shared.Signature)
local Sets = require(Shared.Sets)
local PlayerStore = require(script.Parent.PlayerStore)

local Signature = {}

-- close = the style nearest to its next medal, next = that medal, pieces and
-- cosy = how far that room is.
export type Found = { signed: { [string]: any }, rooms: { [string]: number }, close: string?, next: number, pieces: number, cosy: number }

-- Call after the open rooms were put in the save. ctx: remote, giveXp, sendBag.
function Signature.check(player: Player, ctx: any): Found?
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return nil
	end
	local data = profile.data :: any
	if type(data.signed) ~= "table" then
		data.signed = {}
	end
	local signed = data.signed
	local out: Found = { signed = signed, rooms = {}, close = nil, next = 1, pieces = 0, cosy = 0 }
	local fresh: { { set: Sets.Set, medal: number } } = {}
	-- What every room holds: per medal the pieces that count, and how cosy.
	local rooms: { { counts: { { [string]: number } }, cosy: number } } = {}
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" and next(room.items) then
			local items, counts = {}, {}
			for i, item in ipairs(room.items) do
				items[i] = { type = item.type, stars = Polish.stars(data.polish, item.type) }
			end
			for i, medal in ipairs(Rules.MEDALS) do
				counts[i] = Rules.count(room.items, data.polish, medal.polish)
			end
			table.insert(rooms, { counts = counts, cosy = Rules.cosy(items) })
		end
	end
	local xp, bestAt = 0, 0
	for _, set in ipairs(Sets.LIST) do
		local have = Rules.medal(signed, set.id)
		for _, room in ipairs(rooms) do
			while have < #Rules.MEDALS and (room.counts[have + 1][set.id] or 0) >= Rules.need(set, have + 1) and room.cosy >= Rules.MEDALS[have + 1].cosy do
				have += 1
				signed[set.id] = have
				profile.dirty = true
				xp += Rules.MEDALS[have].xp
				table.insert(fresh, { set = set, medal = have })
			end
		end
		-- How far the next one is.
		if have < #Rules.MEDALS then
			local need = Rules.need(set, have + 1)
			for _, room in ipairs(rooms) do
				local n = room.counts[have + 1][set.id] or 0
				out.rooms[set.id] = math.max(out.rooms[set.id] or 0, n)
				local at = math.min(n, need) / need + room.cosy / 100
				if n > 0 and at > bestAt then
					bestAt = at
					out.close, out.next, out.pieces, out.cosy = set.id, have + 1, n, room.cosy
				end
			end
		end
	end
	local total = 0
	for _ in pairs(signed) do
		total += 1
	end
	-- What the total brings. The number paid is kept, so it comes once.
	local paid = if type(data.signedPaid) == "number" then data.signedPaid else 0
	local pieces: { string } = {}
	for i = paid + 1, #Rules.REWARDS do
		local reward = Rules.REWARDS[i]
		if total >= (reward[1] :: number) then
			data.signedPaid = i
			profile.dirty = true
			table.insert(data.stored, reward[2])
			table.insert(pieces, reward[2] :: string)
		end
	end
	if #pieces > 0 then
		ctx.sendBag(player)
	end
	local medals, news = {}, {}
	for id in pairs(signed) do
		medals[id] = Rules.medal(signed, id)
	end
	for _, one in ipairs(fresh) do
		table.insert(news, { name = one.set.name, medal = one.medal })
	end
	ctx.remote:FireClient(player, "signature", { signed = medals, rooms = out.rooms, fresh = news, pieces = pieces })
	if xp > 0 then
		ctx.giveXp(player, xp)
	end
	return out
end

return Signature
