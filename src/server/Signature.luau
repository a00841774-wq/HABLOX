--!strict
-- Looks through somebody's rooms for a new signature room (shared/Signature),
-- keeps the list and hands over the rewards.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Polish = require(Shared.Polish)
local Rules = require(Shared.Signature)
local Sets = require(Shared.Sets)
local PlayerStore = require(script.Parent.PlayerStore)

local Signature = {}

export type Found = { signed: { [string]: boolean }, rooms: { [string]: number }, close: string?, pieces: number, stars: number }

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
	local out: Found = { signed = signed, rooms = {}, close = nil, pieces = 0, stars = 0 }
	local fresh: { Sets.Set } = {}
	local bestAt = 0
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" then
			local count = Rules.count(room.items)
			local stars: number? = nil
			for _, set in ipairs(Sets.LIST) do
				local n, need = count[set.id] or 0, Rules.need(set)
				out.rooms[set.id] = math.max(out.rooms[set.id] or 0, n)
				if n > 0 and not signed[set.id] then
					if not stars then
						local items = {}
						for i, item in ipairs(room.items) do
							items[i] = { type = item.type, stars = Polish.stars(data.polish, item.type) }
						end
						stars = Rules.cosy(items)
					end
					if n >= need and (stars :: number) >= Rules.STARS then
						signed[set.id] = true
						profile.dirty = true
						table.insert(fresh, set)
					elseif n / need > bestAt then
						bestAt = n / need
						out.close, out.pieces, out.stars = set.id, n, stars :: number
					end
				end
			end
		end
	end
	if out.close and signed[out.close] then
		out.close = nil -- (another room of theirs did it)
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
	local names, ids = {}, {}
	for _, set in ipairs(fresh) do
		table.insert(names, set.name)
	end
	for id in pairs(signed) do
		table.insert(ids, id)
	end
	ctx.remote:FireClient(player, "signature", { signed = ids, rooms = out.rooms, fresh = names, pieces = pieces })
	if #fresh > 0 then
		ctx.giveXp(player, Rules.XP * #fresh)
	end
	return out
end

return Signature
