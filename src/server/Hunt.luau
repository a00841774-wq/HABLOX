--!strict
-- Runs the lost keys hunt (shared/Hunt): when it starts and ends, where each
-- key lies, who found which, and what it pays.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Hunt = require(Shared.Hunt)
local Pathfinder = require(Shared.Pathfinder)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local PlayerStore = require(script.Parent.PlayerStore)

local Server = {}

local ctx: any = nil
local round: number? = nil
local spots: { [number]: { x: number, y: number } } = {} -- key -> its tile, this round

local function at(): (number?, number)
	local shift = if RunService:IsStudio() then tonumber(Workspace:GetAttribute("HuntShift")) or 0 else 0 -- (to try it out)
	return Hunt.at(os.time() + shift)
end

-- What this player found in this round; nil when they had their hunts today.
local function pageOf(player: Player): any
	local profile = PlayerStore.get(player.UserId)
	if not profile or not round then
		return nil
	end
	local data = profile.data :: any
	local today = os.time() // 86400
	if type(data.hunt) ~= "table" or data.hunt.day ~= today or type(data.hunt.got) ~= "table" then
		data.hunt = { day = today, full = 0, round = round, got = {} }
		profile.dirty = true
	end
	local page = data.hunt
	if page.round ~= round then
		if page.full >= Hunt.A_DAY then
			return nil
		end
		page.round, page.got = round, {}
		profile.dirty = true
	end
	return page
end

-- A free tile of the room that can be walked to, the same for everybody.
local function spotOf(key: number, room: any): { x: number, y: number }?
	if spots[key] then
		return spots[key]
	end
	local state = room.state
	local free: { { number } } = {}
	local Vip = require(game:GetService("ReplicatedStorage").Shared.Robux)
	RoomGrid.forEachTile(state.grid, function(x: number, y: number)
		if not (room.id == "lobby" and Vip.inCorner(x, y)) and RoomRules.isWalkable(state, x, y) and not RoomGrid.doorAt(state.grid, x, y) and RoomRules.itemAt(state, x, y) == nil then
			table.insert(free, { x, y })
		end
	end)
	table.sort(free, function(a, b)
		return a[1] * 1000 + a[2] < b[1] * 1000 + b[2]
	end)
	local random = Random.new((round or 0) * 31 + key)
	local door = state.grid.door
	for _ = 1, 40 do
		local t = free[random:NextInteger(1, math.max(#free, 1))]
		-- Not right at the door: looking for it is the fun.
		if t and math.abs(t[1] - door.x) + math.abs(t[2] - door.y) >= 4 then
			local path = Pathfinder.find(state, door.x, door.y, t[1], t[2])
			if path and #path > 0 then
				spots[key] = { x = t[1], y = t[2] }
				return spots[key]
			end
		end
	end
	return nil
end

-- Tells a player how their hunt stands, and where the key in this room is.
function Server.send(player: Player, extra: any?)
	local _, left = at()
	local page = pageOf(player)
	if not round or not page then
		ctx.remote:FireClient(player, "hunt", { on = false })
		return
	end
	local rooms = Hunt.rooms(round)
	local room = ctx.roomOf(player.UserId)
	local here, got, hint = nil, 0, nil
	for key, roomId in ipairs(rooms) do
		if page.got[key] then
			got += 1
		elseif room and room.id == roomId then
			local spot = spotOf(key, room)
			if spot then
				here = { key = key, x = spot.x, y = spot.y }
			end
		elseif not hint then
			hint = roomId
		end
	end
	local data = { on = true, left = left, got = got, all = #rooms, here = here, hint = hint }
	for k, v in pairs(extra or {}) do
		(data :: any)[k] = v
	end
	ctx.remote:FireClient(player, "hunt", data)
end

local function take(player: Player, key: number)
	local profile = PlayerStore.get(player.UserId)
	local page = pageOf(player)
	if not profile or not page or not round or page.got[key] then
		return
	end
	page.got[key] = true
	profile.dirty = true
	ctx.giveCoins(player, Hunt.MONIES)
	local n = 0
	for i = 1, Hunt.KEYS do
		if page.got[i] then
			n += 1
		end
	end
	local full = n == Hunt.KEYS
	Server.send(player, { found = true, full = full, crate = full and page.full == 0 })
	if full then
		page.full += 1
		ctx.giveCoins(player, Hunt.ALL_MONIES)
		ctx.giveXp(player, Hunt.ALL_XP)
		if page.full == 1 then
			task.delay(2.5, function()
				if player.Parent == Players then
					ctx.freeCrate(player, Hunt.CRATE)
				end
			end)
		end
	end
end

function Server.install(actions: any, context: any)
	ctx = context
	-- A key was pressed: walk over and pick it up.
	function actions.huntTake(player: Player)
		local room = ctx.roomOf(player.UserId)
		local avatar = room and room.state.avatars[player.UserId]
		local page = pageOf(player)
		if not avatar or not page or not round then
			return
		end
		local now = round
		for key, roomId in ipairs(Hunt.rooms(round)) do
			local spot = roomId == room.id and not page.got[key] and spotOf(key, room)
			if spot then
				ctx.walkThen(room, avatar, spot.x, spot.y, function()
					if round == now and ctx.roomOf(player.UserId) == room then
						take(player, key)
					end
				end)
			end
		end
	end
	task.spawn(function()
		while true do
			local now = at()
			if now ~= round then
				round, spots = now, {}
				for _, player in ipairs(Players:GetPlayers()) do
					if ctx.roomOf(player.UserId) then
						Server.send(player, { began = now ~= nil })
					end
				end
			end
			task.wait(2)
		end
	end)
end

return Server
