--!strict
-- "Next up": the three things this player is closest to finishing. Small,
-- always there, and nothing is ever lost by leaving one alone.

local PlayerStore = require(script.Parent.PlayerStore)
local Collection = require(script.Parent.Collection)
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Cosy = require(Shared.Cosy)
local Designer = require(Shared.Designer)
local Furniture = require(Shared.Furniture)
local Levels = require(Shared.Levels)
local Polish = require(Shared.Polish)
local Rarity = require(Shared.Rarity)
local Sets = require(Shared.Sets)
local Signature = require(Shared.Signature)
local Theme = require(Shared.Theme)

local Goals = {}

export type Goal = { kind: string, id: string?, n: number, all: number }

-- The points behind the designer title: pieces found, whole styles, polish
-- stars, likes, and the cosiest lounge so far. Kept at its best, so selling
-- or moving things never takes a title away.
function Goals.designer(player: Player, count: number): (number, boolean)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return 0, false
	end
	local data = profile.data :: any
	local points = count * Designer.PIECE + (tonumber(data.likes) or 0) * Designer.LIKE
	for _, set in ipairs(Sets.LIST) do
		if Sets.have(set, data.found) == #set.pieces then
			points += Designer.SET
		end
	end
	for typeId in pairs(if type(data.polish) == "table" then data.polish else {}) do
		points += (Polish.stars(data.polish, typeId) - 1) * Designer.STAR
	end
	for id in pairs(if type(data.signed) == "table" then data.signed else {}) do
		points += Signature.medal(data.signed, id) * Designer.MEDAL
	end
	local cosy = 0
	for _, room in ipairs(data.suite.rooms) do
		if type(room) == "table" and type(room.items) == "table" then
			local items = {}
			for i, item in ipairs(room.items) do
				items[i] = { type = item.type, stars = Polish.stars(data.polish, item.type) }
			end
			cosy = math.max(cosy, Cosy.score(items).stars)
		end
	end
	points += cosy * Designer.COSY
	local best = math.max(points, tonumber(data.designer) or 0)
	local before = if data.designer then Designer.at(data.designer) else nil
	if best ~= data.designer then
		data.designer = best
		profile.dirty = true
	end
	local rank = Designer.at(best)
	player:SetAttribute("Designer", rank)
	return best, before ~= nil and rank > before
end

-- theme = pieces of the week's theme in their best room (nil when it's done);
-- signature = the room nearest to being a signature room (server/Signature).
function Goals.of(player: Player, theme: number?, signature: any): ({ Goal }, number?)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return {}
	end
	local count = Collection.scan(player)
	local data = profile.data :: any
	local list: { Goal } = {}
	local level, into, need = Levels.at(data.xp or 0)
	if need > 0 then
		table.insert(list, { kind = "level", id = tostring(level + 1), n = into, all = need })
	end
	local points, up = Goals.designer(player, count)
	local rank, from, to = Designer.at(points)
	if to then
		table.insert(list, { kind = "designer", id = tostring(rank + 1), n = points - from, all = to - from })
	end
	if theme and theme > 0 then
		table.insert(list, { kind = "theme", id = Theme.now(os.time()).name, n = theme, all = Theme.NEED })
	end
	for _, set in ipairs(Sets.LIST) do
		if signature and signature.close == set.id then
			local medal = Signature.MEDALS[signature.next]
			local need = Signature.need(set, signature.next)
			if signature.pieces < need then
				table.insert(list, { kind = medal.id, id = set.name, n = signature.pieces, all = need })
			else
				table.insert(list, { kind = "cosyroom", id = set.name, n = signature.cosy, all = medal.cosy })
			end
		end
	end
	local reward, done, whole = require(script.Parent.Season).next(data)
	if reward then
		table.insert(list, { kind = "season", id = tostring(reward), n = done, all = whole })
	end
	local step = Sets.MILESTONES[(data.foundPaid or 0) + 1]
	if step then
		table.insert(list, { kind = "book", id = tostring(step[2]), n = count, all = step[1] })
	end
	-- The style closest to done. With a tie, the one on sale soonest.
	local best: any, bestAt = nil, -1
	for _, set in ipairs(Sets.LIST) do
		local have = Sets.have(set, data.found)
		local at = have / #set.pieces - Rarity.styleWait(set.id, os.time()) / 1000
		if have < #set.pieces and Sets.out(set.pieces[1], os.time()) and (not best or at > bestAt) then
			best, bestAt = { kind = "set", id = set.id, n = have, all = #set.pieces }, at
		end
	end
	if best then
		table.insert(list, best)
	end
	-- The piece closest to its next star; the rarest of those that are ready.
	local shine: Goal?, shineAt = nil, -1
	for typeId, spares in pairs(Collection.allSpares(player)) do
		if spares > 0 and Furniture.defs[typeId] then
			local copies = Polish.cost(typeId, Polish.stars(data.polish, typeId))
			if copies then
				local at = math.min(spares / copies, 1) * 10 + Rarity.RANK[Rarity.of(typeId).id]
				if at > shineAt or (at == shineAt and shine and typeId < (shine.id :: string)) then
					shine, shineAt = { kind = "polish", id = typeId, n = math.min(spares, copies), all = copies }, at
				end
			end
		end
	end
	if shine then
		table.insert(list, shine)
	end
	table.sort(list, function(a, b)
		local fa, fb = a.n / a.all, b.n / b.all
		return if fa ~= fb then fa > fb else a.kind < b.kind
	end)
	while #list > 3 do
		table.remove(list)
	end
	return list, if up then rank else nil
end

return Goals
