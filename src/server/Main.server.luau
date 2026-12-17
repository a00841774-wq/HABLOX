-- HABLOX server (3D version): the single source of truth for the room.
-- Players keep their own Roblox avatars. Clients only *ask* (walk here,
-- place this); the server checks every request, moves the avatar one tile
-- at a time along its own path, and builds furniture in the world.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Pathfinder = require(Shared.Pathfinder)
local Furniture = require(Shared.Furniture)
local World3D = require(Shared.World3D)

Players.CharacterAutoLoads = true

local remote = Instance.new("RemoteEvent")
remote.Name = "HabloxRemote"
remote.Parent = ReplicatedStorage

local LAYOUT_ID = "lounge"
local WALK_SPEED = 10

local state: RoomRules.State = {
	grid = RoomGrid.load(LAYOUT_ID),
	items = {},
	avatars = {},
}

----------------------------------------------------------------------------
-- The world: room, furniture folder, and hiding the Baseplate
----------------------------------------------------------------------------

local worldFolder = Instance.new("Folder")
worldFolder.Name = "Hablox"
local roomModel = World3D.buildRoom(state.grid)
roomModel.Parent = worldFolder
local itemsFolder = Instance.new("Folder")
itemsFolder.Name = "Items"
itemsFolder.Parent = worldFolder

-- A dark "void" far below the floating room.
local void = Instance.new("Part")
void.Name = "Void"
void.Anchored = true
void.CanCollide = false
void.CanQuery = false
void.Size = Vector3.new(2048, 1, 2048)
void.Position = World3D.ORIGIN - Vector3.new(0, 80, 0)
void.Color = Color3.fromRGB(11, 15, 26)
void.Material = Enum.Material.SmoothPlastic
void.Parent = worldFolder
worldFolder.Parent = Workspace

-- The Baseplate template has a grey floor and a spawn pad we don't use.
for _, name in ipairs({ "Baseplate", "SpawnLocation" }) do
	local p = Workspace:FindFirstChild(name)
	if p and p:IsA("BasePart") then
		p.Transparency = 1
		p.CanCollide = false
		p.CanQuery = false
		for _, d in ipairs(p:GetDescendants()) do
			if d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = 1
			end
		end
	end
end

-- Midday sun, so the walls don't throw big shadows across the floor.
game:GetService("Lighting").ClockTime = 12

local itemModels: { [number]: Model } = {}
local nextItemId = 1

local function buildItemModel(item: RoomRules.Item)
	local old = itemModels[item.id]
	if old then
		old:Destroy()
	end
	local model = World3D.buildItem(state.grid, item.type, item.x, item.y, item.rot, item.state)
	model:SetAttribute("ItemId", item.id)
	model.Parent = itemsFolder
	itemModels[item.id] = model
end

local function addItem(typeId: string, x: number, y: number, rot: number): RoomRules.Item?
	local def = Furniture.defs[typeId]
	if not def or not RoomRules.canPlace(state, def, x, y, rot) then
		return nil
	end
	local item: RoomRules.Item = { id = nextItemId, type = typeId, x = x, y = y, rot = rot, state = 0 }
	nextItemId += 1
	state.items[item.id] = item
	buildItemModel(item)
	return item
end

-- Same starter pieces as the 2D version.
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

local function broadcast(kind: string, data: any)
	remote:FireAllClients(kind, data)
end

local function list<T>(map: { [number]: T }): { T }
	local out = {}
	for _, v in pairs(map) do
		table.insert(out, v)
	end
	return out
end

local function isInt(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n and math.abs(n) < 10000
end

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

----------------------------------------------------------------------------
-- Walking and sitting
----------------------------------------------------------------------------

type Walker = {
	path: { { number } },
	target: Vector3?, -- the tile centre we're walking to right now
	deadline: number,
	resumeAt: number,
}
local walkers: { [number]: Walker } = {}

local function humanoidOf(userId: number): (Humanoid?, BasePart?)
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function seatPartAt(x: number, y: number): Seat?
	local item = RoomRules.seatAt(state, x, y)
	local model = item and itemModels[item.id]
	if not model then
		return nil
	end
	for _, s in ipairs(model:GetChildren()) do
		if s:IsA("Seat") and s:GetAttribute("TileX") == x and s:GetAttribute("TileY") == y then
			return s
		end
	end
	return nil
end

-- Sit down if standing on a seat, otherwise make sure we're standing.
local function settle(avatar: RoomRules.Avatar)
	local humanoid = humanoidOf(avatar.userId)
	local seat = seatPartAt(avatar.x, avatar.y)
	if humanoid and seat then
		if humanoid.SeatPart ~= seat then
			seat:Sit(humanoid)
		end
		local item, def = RoomRules.seatAt(state, avatar.x, avatar.y)
		avatar.sit, avatar.dir, avatar.seatZ = true, (item :: RoomRules.Item).rot, (def :: any).seatHeight
	else
		if humanoid and humanoid.Sit then
			humanoid.Sit = false
		end
		avatar.sit, avatar.seatZ = false, 0
	end
	broadcast("avatar", avatar)
end

-- Furniture changed: re-check everyone who is standing still.
local function refreshSeated()
	for userId, avatar in pairs(state.avatars) do
		local w = walkers[userId]
		if w and not w.target and #w.path == 0 then
			settle(avatar)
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
	if #path == 0 then
		if not walker.target then
			settle(avatar)
		end
		return
	end
	local humanoid = humanoidOf(avatar.userId)
	if humanoid and humanoid.Sit then
		-- Stand up first, then start walking a moment later.
		humanoid.Sit = false
		humanoid.Jump = true
		walker.resumeAt = os.clock() + 0.25
	end
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for userId, walker in pairs(walkers) do
		local avatar = state.avatars[userId]
		local humanoid, root = humanoidOf(userId)
		if avatar and humanoid and root and now >= walker.resumeAt then
			-- Reached the current tile (or took too long: snap there)?
			if walker.target then
				local flat = (root.Position - walker.target) * Vector3.new(1, 0, 1)
				if flat.Magnitude < 0.9 then
					walker.target = nil
				elseif now > walker.deadline then
					root.Parent:PivotTo(CFrame.new(walker.target + Vector3.new(0, 3, 0)) * root.CFrame.Rotation)
					walker.target = nil
				end
			end
			if not walker.target then
				if #walker.path > 0 then
					local nextTile = walker.path[1]
					if not Pathfinder.canStep(state, avatar.x, avatar.y, nextTile[1], nextTile[2]) then
						local goal = walker.path[#walker.path]
						walker.path = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2]) or {}
						nextTile = walker.path[1]
					end
					if nextTile then
						table.remove(walker.path, 1)
						local fromH = RoomGrid.height(state.grid, avatar.x, avatar.y) or 0
						local toH = RoomGrid.height(state.grid, nextTile[1], nextTile[2]) or 0
						avatar.dir = RoomRules.directionOf(nextTile[1] - avatar.x, nextTile[2] - avatar.y, avatar.dir)
						avatar.x, avatar.y = nextTile[1], nextTile[2]
						avatar.sit, avatar.seatZ = false, 0
						local target = World3D.tileCenter(state.grid, avatar.x, avatar.y)
						walker.target = target
						walker.deadline = now + 2
						humanoid:MoveTo(target)
						if toH > fromH then
							humanoid.Jump = true -- hop up the step
						end
						broadcast("move", { userId = userId, x = avatar.x, y = avatar.y, dir = avatar.dir, time = 0 })
						if #walker.path == 0 then
							walker.resumeAt = 0
						end
					else
						settle(avatar)
					end
				elseif walker.target == nil and walker.deadline > 0 then
					-- Just finished a walk.
					walker.deadline = 0
					settle(avatar)
				end
			end
		end
	end
end)

----------------------------------------------------------------------------
-- Requests from players
----------------------------------------------------------------------------

local actions = {}

function actions.hello(player: Player)
	remote:FireClient(player, "snapshot", {
		layout = LAYOUT_ID,
		items = list(state.items),
		avatars = list(state.avatars),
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
			buildItemModel(item)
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
	if itemModels[item.id] then
		itemModels[item.id]:Destroy()
		itemModels[item.id] = nil
	end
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
		buildItemModel(item)
		broadcast("itemUpdate", item)
	elseif def.seat then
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
-- Players joining, spawning and leaving
----------------------------------------------------------------------------

local function onCharacterAdded(player: Player, character: Model)
	local avatar = state.avatars[player.UserId]
	if not avatar then
		return
	end
	local door = state.grid.door
	avatar.x, avatar.y, avatar.sit, avatar.seatZ = door.x, door.y, false, 0
	walkers[player.UserId] = { path = {}, target = nil, deadline = 0, resumeAt = 0 }
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.WalkSpeed = WALK_SPEED
	humanoid.JumpHeight = 4
	local spawnAt = World3D.tileCenter(state.grid, door.x, door.y) + Vector3.new(0, 3, 0)
	character:PivotTo(CFrame.lookAt(spawnAt, spawnAt + World3D.FACING[0]))
	broadcast("avatar", avatar)
end

local function onPlayerAdded(player: Player)
	-- No WASD / thumbstick / jump: you move by clicking tiles.
	player.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
	player.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
	local door = state.grid.door
	state.avatars[player.UserId] = {
		userId = player.UserId,
		name = player.DisplayName,
		figure = {},
		x = door.x,
		y = door.y,
		dir = 0,
		sit = false,
		seatZ = 0,
	}
	walkers[player.UserId] = { path = {}, target = nil, deadline = 0, resumeAt = 0 }
	broadcast("join", state.avatars[player.UserId])
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end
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
