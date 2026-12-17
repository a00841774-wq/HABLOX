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

-- A city far below the floating room, seen around it and through the windows.
local city = World3D.buildCity(state.grid)
city.Parent = worldFolder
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

----------------------------------------------------------------------------
-- Mood lighting and a day/night cycle
----------------------------------------------------------------------------

local Lighting = game:GetService("Lighting")
local DAY_LENGTH = 8 * 60 -- seconds for one full day and night

local function ensure(className: string, name: string): any
	local existing = Lighting:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = Lighting
	return inst
end

Lighting.ClockTime = 17.2 -- start at sunset
Lighting.Brightness = 2
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.5
Lighting.ShadowSoftness = 0.6
Lighting.GlobalShadows = true

local atmosphere = ensure("Atmosphere", "HabloxAtmosphere")
atmosphere.Density = 0.32
atmosphere.Offset = 0.1
atmosphere.Haze = 1.4
atmosphere.Glare = 0.4

local bloom = ensure("BloomEffect", "HabloxBloom")
bloom.Intensity = 0.35
bloom.Size = 28
bloom.Threshold = 1.6

local grade = ensure("ColorCorrectionEffect", "HabloxColor")
grade.Saturation = 0.12
grade.Contrast = 0.06

-- Colours through the day: night (purple-blue), dawn/dusk (orange), day.
local function lerpColor(a: Color3, b: Color3, t: number): Color3
	return a:Lerp(b, math.clamp(t, 0, 1))
end
local NIGHT_AMBIENT = Color3.fromRGB(78, 70, 110)
local DAY_AMBIENT = Color3.fromRGB(120, 112, 104)
local NIGHT_HAZE = Color3.fromRGB(40, 36, 80)
local DUSK_HAZE = Color3.fromRGB(255, 150, 110)
local DAY_HAZE = Color3.fromRGB(190, 215, 240)

local function applyTimeOfDay(clock: number)
	-- day = 1 at noon, 0 at night; dusk = 1 around sunrise and sunset
	local day = math.clamp((math.cos((clock - 12) / 24 * 2 * math.pi) + 0.25) / 1.1, 0, 1)
	local dusk = math.max(0, 1 - math.abs(clock - 18) / 1.6) + math.max(0, 1 - math.abs(clock - 6) / 1.6)
	Lighting.Ambient = lerpColor(NIGHT_AMBIENT, DAY_AMBIENT, day)
	Lighting.OutdoorAmbient = lerpColor(Color3.fromRGB(100, 92, 150), Color3.fromRGB(150, 150, 150), day)
	local haze = lerpColor(NIGHT_HAZE, DAY_HAZE, day)
	haze = lerpColor(haze, DUSK_HAZE, dusk)
	atmosphere.Color = haze
	atmosphere.Decay = lerpColor(Color3.fromRGB(30, 24, 60), Color3.fromRGB(120, 110, 140), day)
	grade.TintColor = lerpColor(Color3.fromRGB(235, 225, 255), Color3.fromRGB(255, 246, 236), day)
end

task.spawn(function()
	while true do
		local dt = task.wait(0.25)
		Lighting.ClockTime = (Lighting.ClockTime + dt * 24 / DAY_LENGTH) % 24
		applyTimeOfDay(Lighting.ClockTime)
	end
end)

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
	-- Dice start showing a 1; everything else starts "off".
	local item: RoomRules.Item = { id = nextItemId, type = typeId, x = x, y = y, rot = rot, state = if typeId == "dice" then 1 else 0 }
	nextItemId += 1
	state.items[item.id] = item
	buildItemModel(item)
	return item
end

-- Starter pieces (the 2D set, plus a jukebox and a drink machine).
addItem("rug", 5, 5, 0)
addItem("sofa", 4, 4, 1)
addItem("table", 6, 4, 0)
addItem("chair", 7, 4, 1)
addItem("lamp", 9, 3, 0)
addItem("plant", 0, 3, 0)
addItem("plant", 3, 0, 0)
addItem("chair", 1, 1, 0)
addItem("chair", 2, 1, 2)
addItem("jukebox", 6, 0, 1)
addItem("vending", 8, 0, 1)
addItem("dice", 8, 6, 0)
addItem("teleporter", 0, 9, 0)
addItem("teleporter", 9, 9, 0)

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
	blockedSince: number?, -- when someone started blocking our next tile
	onArrive: (() -> ())?, -- something to do when this walk ends (use a piece)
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

-- One person per tile: the tiles other people stand on (or are stepping onto).
local function othersTiles(userId: number): { [number]: boolean }
	local set = {}
	for otherId, other in pairs(state.avatars) do
		if otherId ~= userId then
			set[Pathfinder.key(other.x, other.y)] = true
		end
	end
	return set
end

local function walkTo(avatar: RoomRules.Avatar, gx: number, gy: number)
	local walker = walkers[avatar.userId]
	if not walker then
		return
	end
	walker.onArrive = nil -- a new walk cancels whatever we were going to do
	-- Walk around other people. If someone stands on the goal itself, head
	-- there anyway: we'll stop on the tile next to them.
	local avoid = othersTiles(avatar.userId)
	avoid[Pathfinder.key(gx, gy)] = nil
	local path = Pathfinder.find(state, avatar.x, avatar.y, gx, gy, avoid)
	if not path then
		return
	end
	walker.blockedSince = nil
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
				-- With more tiles to go, start the next step a little early so
				-- the walk glides through tiles instead of stopping on each one.
				local flat = (root.Position - walker.target) * Vector3.new(1, 0, 1)
				if flat.Magnitude < (if #walker.path > 0 then 1.8 else 0.6) then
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
						walker.path = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2], othersTiles(userId)) or {}
						nextTile = walker.path[1]
					end
					-- Someone standing on the next tile?
					if nextTile and othersTiles(userId)[Pathfinder.key(nextTile[1], nextTile[2])] then
						if #walker.path == 1 then
							-- They're on the spot we wanted: stop next to them.
							walker.path = {}
							walker.onArrive = nil
							nextTile = nil
						else
							walker.blockedSince = walker.blockedSince or now
							if now - walker.blockedSince > 0.4 then
								-- Walk around them, or give up after a few seconds.
								local goal = walker.path[#walker.path]
								local detour = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2], othersTiles(userId))
								if detour and #detour > 0 then
									walker.path = detour
									walker.blockedSince = nil
								elseif now - walker.blockedSince > 3 then
									walker.path = {}
								end
							end
							continue
						end
					end
					walker.blockedSince = nil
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
					local onArrive = walker.onArrive
					walker.onArrive = nil
					if onArrive then
						task.spawn(onArrive)
					end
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

----------------------------------------------------------------------------
-- Using furniture: walk up to it first, then do its thing
----------------------------------------------------------------------------

-- Walk to (gx, gy) and run `action` on arrival (right away if already there).
local function walkThen(avatar: RoomRules.Avatar, gx: number, gy: number, action: () -> ())
	local walker = walkers[avatar.userId]
	if not walker then
		return
	end
	if avatar.x == gx and avatar.y == gy and not walker.target and #walker.path == 0 then
		walker.onArrive = nil
		task.spawn(action)
		return
	end
	walkTo(avatar, gx, gy)
	if #walker.path > 0 or walker.target then
		walker.onArrive = action
	end
end

-- The closest free tile right next to a piece (or where we already stand).
local function tileNextTo(avatar: RoomRules.Avatar, item: RoomRules.Item): (number?, number?)
	local def = Furniture.defs[item.type]
	local covered = {}
	for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
		covered[Pathfinder.key(t[1], t[2])] = true
	end
	local others = othersTiles(avatar.userId)
	local best, bestLen = nil, math.huge
	for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
		for dy = -1, 1 do
			for dx = -1, 1 do
				local nx, ny = t[1] + dx, t[2] + dy
				local k = Pathfinder.key(nx, ny)
				if not covered[k] and not others[k] and RoomRules.isWalkable(state, nx, ny) then
					if nx == avatar.x and ny == avatar.y then
						return nx, ny
					end
					local path = Pathfinder.find(state, avatar.x, avatar.y, nx, ny, others)
					if path and #path < bestLen then
						best, bestLen = { nx, ny }, #path
					end
				end
			end
		end
	end
	if best then
		return best[1], best[2]
	end
	return nil, nil
end

-- Turn the avatar to look at a piece.
local function face(avatar: RoomRules.Avatar, item: RoomRules.Item)
	local _, root = humanoidOf(avatar.userId)
	if root then
		local target = World3D.tileCenter(state.grid, item.x, item.y)
		local pos = root.Position
		local look = Vector3.new(target.X, pos.Y, target.Z)
		if (look - pos).Magnitude > 0.1 then
			root.CFrame = CFrame.lookAt(pos, look)
		end
	end
end

local function setState(item: RoomRules.Item, value: number)
	if state.items[item.id] ~= item then
		return -- it was picked up meanwhile
	end
	item.state = value
	buildItemModel(item)
	broadcast("itemUpdate", item)
end

-- Gives the player a drink to hold for a while.
local function giveDrink(player: Player)
	local character = player.Character
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if not character or not hand or not hand:IsA("BasePart") then
		return
	end
	local old = character:FindFirstChild("HabloxDrink")
	if old then
		old:Destroy()
	end
	local cup = Instance.new("Part")
	cup.Name = "HabloxDrink"
	cup.Shape = Enum.PartType.Cylinder
	cup.Size = Vector3.new(0.9, 0.55, 0.55)
	cup.Color = Color3.fromRGB(220, 60, 60)
	cup.Material = Enum.Material.SmoothPlastic
	cup.CanCollide = false
	cup.CanQuery = false
	cup.Massless = true
	local lid = Instance.new("Part")
	lid.Name = "Lid"
	lid.Shape = Enum.PartType.Cylinder
	lid.Size = Vector3.new(0.08, 0.6, 0.6)
	lid.Color = Color3.fromRGB(245, 245, 245)
	lid.CanCollide = false
	lid.CanQuery = false
	lid.Massless = true
	lid.Parent = cup
	-- Upright in the hand.
	local grip = hand.CFrame * CFrame.new(0, -hand.Size.Y / 2 - 0.1, -0.3) * CFrame.Angles(0, 0, math.pi / 2)
	cup.CFrame = grip
	lid.CFrame = grip * CFrame.new(0.47, 0, 0)
	local w1 = Instance.new("WeldConstraint")
	w1.Part0, w1.Part1 = hand, cup
	w1.Parent = cup
	local w2 = Instance.new("WeldConstraint")
	w2.Part0, w2.Part1 = cup, lid
	w2.Parent = lid
	cup.Parent = character
	task.delay(30, function()
		if cup.Parent then
			cup:Destroy()
		end
	end)
end

-- What each kind of piece does when used.
local uses = {}

function uses.toggle(_player: Player, _avatar: RoomRules.Avatar, item: RoomRules.Item)
	setState(item, 1 - item.state)
end

function uses.sit(_player: Player, avatar: RoomRules.Avatar, item: RoomRules.Item)
	local def = Furniture.defs[item.type]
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

function uses.roll(player: Player, avatar: RoomRules.Avatar, item: RoomRules.Item)
	local x, y = tileNextTo(avatar, item)
	if not x or not y then
		remote:FireClient(player, "notice", "Can't get to the dice")
		return
	end
	walkThen(avatar, x, y, function()
		if item.state == 0 or state.items[item.id] ~= item then
			return -- already rolling
		end
		face(avatar, item)
		setState(item, 0)
		task.wait(1.2)
		local number = math.random(1, 6)
		setState(item, number)
		broadcast("roll", { name = player.DisplayName, number = number, id = item.id })
	end)
end

function uses.vend(player: Player, avatar: RoomRules.Avatar, item: RoomRules.Item)
	local x, y = tileNextTo(avatar, item)
	if not x or not y then
		remote:FireClient(player, "notice", "Can't get to the machine")
		return
	end
	walkThen(avatar, x, y, function()
		face(avatar, item)
		broadcast("vend", { id = item.id })
		task.wait(0.8)
		giveDrink(player)
		remote:FireClient(player, "notice", "Enjoy your drink!")
	end)
end

function uses.teleport(player: Player, avatar: RoomRules.Avatar, item: RoomRules.Item)
	walkThen(avatar, item.x, item.y, function()
		if avatar.x ~= item.x or avatar.y ~= item.y or state.items[item.id] ~= item then
			return
		end
		-- The next booth in the room (by id, going round).
		local booths = {}
		for _, other in pairs(state.items) do
			if other.type == "teleporter" then
				table.insert(booths, other)
			end
		end
		table.sort(booths, function(a, b)
			return a.id < b.id
		end)
		if #booths < 2 then
			remote:FireClient(player, "notice", "Place a second booth to link them!")
			return
		end
		local index = table.find(booths, item) or 1
		local target = booths[(index % #booths) + 1]
		if othersTiles(avatar.userId)[Pathfinder.key(target.x, target.y)] then
			remote:FireClient(player, "notice", "Someone is in the other booth")
			return
		end
		setState(item, 1)
		setState(target, 1)
		broadcast("teleport", { from = item.id, to = target.id })
		task.wait(0.9)
		local _, root = humanoidOf(avatar.userId)
		if root and state.avatars[avatar.userId] == avatar then
			avatar.x, avatar.y = target.x, target.y
			local spot = World3D.tileCenter(state.grid, target.x, target.y) + Vector3.new(0, 3, 0)
			root.Parent:PivotTo(CFrame.new(spot) * root.CFrame.Rotation)
			broadcast("move", { userId = avatar.userId, x = avatar.x, y = avatar.y, dir = avatar.dir, time = 0 })
		end
		task.wait(0.5)
		setState(item, 0)
		setState(target, 0)
	end)
end

function actions.use(player: Player, data: any)
	local item = itemFrom(data)
	local avatar = state.avatars[player.UserId]
	if not item or not avatar then
		return
	end
	local def = Furniture.defs[item.type]
	local use = def.use or (if def.seat then "sit" elseif def.toggle then "toggle" else nil)
	local handler = use and uses[use]
	if handler then
		handler(player, avatar, item)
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
