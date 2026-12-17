-- HABLOX server: the single source of truth for the room.
-- Clients only *ask* (walk here, place this); the server checks every
-- request, updates the room and tells everyone what happened.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Pathfinder = require(Shared.Pathfinder)
local Furniture = require(Shared.Furniture)
local AvatarArt = require(Shared.AvatarArt)

-- No 3D characters: everyone is a 2D pixel avatar.
Players.CharacterAutoLoads = false

local remote = Instance.new("RemoteEvent")
remote.Name = "HabloxRemote"
remote.Parent = ReplicatedStorage

local LAYOUT_ID = "lounge"

local state: RoomRules.State = {
	grid = RoomGrid.load(LAYOUT_ID),
	items = {},
	avatars = {},
}

type Walker = { path: { { number } }, nextStepAt: number, moving: boolean }
local walkers: { [number]: Walker } = {}
local nextItemId = 1

local function broadcast(kind: string, data: any)
	remote:FireAllClients(kind, data)
end

local function addItem(typeId: string, x: number, y: number, rot: number): RoomRules.Item?
	local def = Furniture.defs[typeId]
	if not def or not RoomRules.canPlace(state, def, x, y, rot) then
		return nil
	end
	local item: RoomRules.Item = { id = nextItemId, type = typeId, x = x, y = y, rot = rot, state = 0 }
	nextItemId += 1
	state.items[item.id] = item
	return item
end

-- A few starter pieces so the room isn't empty.
addItem("rug", 5, 5, 0)
addItem("sofa", 4, 4, 1)
addItem("table", 6, 4, 0)
addItem("chair", 7, 4, 1)
addItem("lamp", 9, 3, 0)
addItem("plant", 0, 3, 0)
addItem("plant", 3, 0, 0)
addItem("chair", 1, 1, 0)
addItem("chair", 2, 1, 2)

----------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------

local function itemList(): { RoomRules.Item }
	local list = {}
	for _, item in pairs(state.items) do
		table.insert(list, item)
	end
	return list
end

local function avatarList(): { RoomRules.Avatar }
	local list = {}
	for _, avatar in pairs(state.avatars) do
		table.insert(list, avatar)
	end
	return list
end

local function isInt(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n and math.abs(n) < 10000
end

-- Simple rate limit: a bucket of tokens per player that refills each second.
local buckets: { [Player]: { tokens: number, last: number } } = {}
local function allow(player: Player): boolean
	local now = os.clock()
	local b = buckets[player]
	if not b then
		b = { tokens = Config.ACTIONS_PER_SECOND, last = now }
		buckets[player] = b
	end
	b.tokens = math.min(Config.ACTIONS_PER_SECOND, b.tokens + (now - b.last) * Config.ACTIONS_PER_SECOND)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

-- Sit or stand everyone who isn't walking, depending on what's under them.
-- Called whenever furniture changes.
local function refreshSeated()
	for userId, avatar in pairs(state.avatars) do
		local w = walkers[userId]
		if w and not w.moving and #w.path == 0 then
			local seat, def = RoomRules.seatAt(state, avatar.x, avatar.y)
			local sit = seat ~= nil
			local dir = if seat then seat.rot else avatar.dir
			local seatZ = if def then def.seatHeight else 0
			if sit ~= avatar.sit or dir ~= avatar.dir or seatZ ~= avatar.seatZ then
				avatar.sit, avatar.dir, avatar.seatZ = sit, dir, seatZ
				broadcast("avatar", avatar)
			end
		end
	end
end

local function walkTo(avatar: RoomRules.Avatar, gx: number, gy: number)
	local walker = walkers[avatar.userId]
	if not walker then
		return
	end
	local path = Pathfinder.find(state, avatar.x, avatar.y, gx, gy)
	if not path then
		return
	end
	walker.path = path
	if #path == 0 and not walker.moving then
		refreshSeated()
	end
end

----------------------------------------------------------------------------
-- Requests from players
----------------------------------------------------------------------------

local actions = {}

function actions.hello(player: Player)
	remote:FireClient(player, "snapshot", {
		layout = LAYOUT_ID,
		items = itemList(),
		avatars = avatarList(),
	})
end

function actions.walk(player: Player, data: any)
	local avatar = state.avatars[player.UserId]
	if avatar and type(data) == "table" and isInt(data.x) and isInt(data.y) then
		walkTo(avatar, data.x, data.y)
	end
end

function actions.place(player: Player, data: any)
	if type(data) ~= "table" or type(data.type) ~= "string" then
		return
	end
	if not (isInt(data.x) and isInt(data.y) and isInt(data.rot)) then
		return
	end
	local count = 0
	for _ in pairs(state.items) do
		count += 1
	end
	if count >= Config.MAX_FURNITURE then
		remote:FireClient(player, "notice", "The room is full of furniture!")
		return
	end
	local item = addItem(data.type, data.x, data.y, data.rot)
	if item then
		broadcast("itemAdd", item)
		refreshSeated()
	else
		remote:FireClient(player, "notice", "Can't place that there")
	end
end

local function itemFrom(data: any): RoomRules.Item?
	if type(data) == "table" and isInt(data.id) then
		return state.items[data.id]
	end
	return nil
end

function actions.rotate(_player: Player, data: any)
	local item = itemFrom(data)
	if not item then
		return
	end
	local def = Furniture.defs[item.type]
	local rot = item.rot
	for _ = 1, #def.rotations do
		rot = Furniture.nextRotation(def, rot)
		if rot ~= item.rot and RoomRules.canPlace(state, def, item.x, item.y, rot, item.id) then
			item.rot = rot
			broadcast("itemUpdate", item)
			refreshSeated()
			return
		end
	end
end

function actions.pickup(_player: Player, data: any)
	local item = itemFrom(data)
	if not item then
		return
	end
	state.items[item.id] = nil
	broadcast("itemRemove", item.id)
	refreshSeated()
end

function actions.use(player: Player, data: any)
	local item = itemFrom(data)
	local avatar = state.avatars[player.UserId]
	if not item or not avatar then
		return
	end
	local def = Furniture.defs[item.type]
	if def.toggle then
		item.state = 1 - item.state
		broadcast("itemUpdate", item)
	elseif def.seat then
		-- Walk to the nearest free spot of the seat.
		local best, bestDist = nil, math.huge
		for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
			local d = math.abs(t[1] - avatar.x) + math.abs(t[2] - avatar.y)
			if d < bestDist then
				best, bestDist = t, d
			end
		end
		if best then
			walkTo(avatar, best[1], best[2])
		end
	end
end

remote.OnServerEvent:Connect(function(player: Player, action: any, data: any)
	if type(action) ~= "string" then
		return
	end
	local handler = actions[action]
	if handler and allow(player) then
		handler(player, data)
	end
end)

----------------------------------------------------------------------------
-- Players joining and leaving
----------------------------------------------------------------------------

local function onPlayerAdded(player: Player)
	local door = state.grid.door
	local avatar: RoomRules.Avatar = {
		userId = player.UserId,
		name = player.DisplayName,
		figure = AvatarArt.figureFor(player.UserId),
		x = door.x,
		y = door.y,
		dir = 0,
		sit = false,
		seatZ = 0,
	}
	state.avatars[player.UserId] = avatar
	walkers[player.UserId] = { path = {}, nextStepAt = 0, moving = false }
	broadcast("join", avatar)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

Players.PlayerRemoving:Connect(function(player)
	state.avatars[player.UserId] = nil
	walkers[player.UserId] = nil
	buckets[player] = nil
	broadcast("leave", player.UserId)
end)

----------------------------------------------------------------------------
-- Walking: one tile per STEP_TIME, checked against the room every step.
----------------------------------------------------------------------------

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for userId, walker in pairs(walkers) do
		local avatar = state.avatars[userId]
		if avatar and now >= walker.nextStepAt then
			if #walker.path > 0 then
				local nextTile = walker.path[1]
				if not Pathfinder.canStep(state, avatar.x, avatar.y, nextTile[1], nextTile[2]) then
					-- Something moved into the way: find a new route to the same goal.
					local goal = walker.path[#walker.path]
					walker.path = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2]) or {}
					nextTile = walker.path[1]
				end
				if nextTile then
					table.remove(walker.path, 1)
					avatar.dir = RoomRules.directionOf(nextTile[1] - avatar.x, nextTile[2] - avatar.y, avatar.dir)
					avatar.x, avatar.y = nextTile[1], nextTile[2]
					avatar.sit, avatar.seatZ = false, 0
					walker.moving = true
					walker.nextStepAt = now + Config.STEP_TIME
					broadcast("move", {
						userId = userId,
						x = avatar.x,
						y = avatar.y,
						dir = avatar.dir,
						time = Config.STEP_TIME,
					})
				end
			elseif walker.moving then
				-- Arrived: sit down if this is a seat.
				walker.moving = false
				local seat, def = RoomRules.seatAt(state, avatar.x, avatar.y)
				if seat and def then
					avatar.sit, avatar.dir, avatar.seatZ = true, seat.rot, def.seatHeight
				end
				broadcast("avatar", avatar)
			end
		end
	end
end)
