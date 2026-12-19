-- HABLOX server (3D version): the single source of truth for every room.
-- Players keep their own Roblox avatars. Clients only *ask* (walk here,
-- place this); the server checks every request, moves the avatar one tile
-- at a time along its own path, and builds furniture in the world.
--
-- Rooms: the public "lounge", plus one room per player ("home:<userId>")
-- that is saved with DataStores. Rooms sit side by side in the world, far
-- apart, and a room is only built while someone is in it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Pathfinder = require(Shared.Pathfinder)
local Furniture = require(Shared.Furniture)
local World3D = require(Shared.World3D)
local Body = require(Shared.Body)
local RoomStore = require(script.Parent.RoomStore)

Players.CharacterAutoLoads = true

local remote = Instance.new("RemoteEvent")
remote.Name = "HabloxRemote"
remote.Parent = ReplicatedStorage

local WALK_SPEED = 10
local LOUNGE_ID = "lounge"
local SAVE_EVERY = 10 -- seconds between saves of changed rooms

----------------------------------------------------------------------------
-- The world folder, and hiding the Baseplate
----------------------------------------------------------------------------

local worldFolder = Instance.new("Folder")
worldFolder.Name = "Hablox"
local roomsFolder = Instance.new("Folder")
roomsFolder.Name = "Rooms"
roomsFolder.Parent = worldFolder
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
	-- Reuse what the place already has: two of the same effect would fight.
	local existing = Lighting:FindFirstChildOfClass(className)
	if existing then
		return existing
	end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = Lighting
	return inst
end

Lighting.ClockTime = 17.2 -- start at sunset
Lighting.Brightness = 1.5
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.5
Lighting.ShadowSoftness = 0.6
Lighting.GlobalShadows = true

local atmosphere = ensure("Atmosphere", "HabloxAtmosphere")
atmosphere.Density = 0 -- no haze: everything around the rooms is plain black
atmosphere.Haze = 0
atmosphere.Glare = 0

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
local NIGHT_AMBIENT = Color3.fromRGB(104, 92, 104)
local DAY_AMBIENT = Color3.fromRGB(122, 112, 104)
local NIGHT_HAZE = Color3.fromRGB(40, 36, 80)
local DUSK_HAZE = Color3.fromRGB(255, 150, 110)
local DAY_HAZE = Color3.fromRGB(190, 215, 240)

local function applyTimeOfDay(clock: number)
	-- day = 1 at noon, 0 at night; dusk = 1 around sunrise and sunset
	local day = math.clamp((math.cos((clock - 12) / 24 * 2 * math.pi) + 0.25) / 1.1, 0, 1)
	local dusk = math.max(0, 1 - math.abs(clock - 18) / 1.6) + math.max(0, 1 - math.abs(clock - 6) / 1.6)
	Lighting.Ambient = lerpColor(NIGHT_AMBIENT, DAY_AMBIENT, day)
	Lighting.OutdoorAmbient = lerpColor(Color3.fromRGB(96, 84, 112), Color3.fromRGB(138, 130, 120), day)
	local haze = lerpColor(NIGHT_HAZE, DAY_HAZE, day)
	haze = lerpColor(haze, DUSK_HAZE, dusk)
	atmosphere.Color = haze
	atmosphere.Decay = lerpColor(Color3.fromRGB(30, 24, 60), Color3.fromRGB(120, 110, 140), day)
	grade.TintColor = lerpColor(Color3.fromRGB(255, 238, 226), Color3.fromRGB(255, 246, 234), day)
end

task.spawn(function()
	while true do
		local dt = task.wait(0.25)
		Lighting.ClockTime = (Lighting.ClockTime + dt * 24 / DAY_LENGTH) % 24
		applyTimeOfDay(Lighting.ClockTime)
	end
end)

----------------------------------------------------------------------------
-- Rooms
----------------------------------------------------------------------------

type Room = {
	id: string,
	name: string,
	ownerId: number?, -- nil for public rooms
	slot: number, -- where in the world it's built
	state: RoomRules.State,
	folder: Folder,
	itemsFolder: Folder,
	models: { [number]: Model },
	nextItemId: number,
	dirty: boolean, -- changed since the last save
}

local rooms: { [string]: Room } = {}
local avatarRoom: { [number]: Room } = {} -- userId -> the room they're in
local away: { [number]: RoomRules.Avatar } = {} -- people in edit mode: their avatar, out of the room
local usedSlots: { [number]: boolean } = {}

local function freeSlot(): number
	local slot = 0
	while usedSlots[slot] do
		slot += 1
	end
	usedSlots[slot] = true
	return slot
end

local function list<T>(map: { [number]: T }): { T }
	local out = {}
	for _, v in pairs(map) do
		table.insert(out, v)
	end
	return out
end

local function countOf(map: { [any]: any }): number
	local n = 0
	for _ in pairs(map) do
		n += 1
	end
	return n
end

-- Nobody here, not even someone editing?
local function isEmpty(room: Room): boolean
	for _, theirs in pairs(avatarRoom) do
		if theirs == room then
			return false
		end
	end
	return true
end

-- Sends a message to everyone in one room (also those editing it).
local function broadcast(room: Room, kind: string, data: any)
	for userId, theirs in pairs(avatarRoom) do
		local player = theirs == room and Players:GetPlayerByUserId(userId)
		if player then
			remote:FireClient(player, kind, data)
		end
	end
end

local function buildItemModel(room: Room, item: RoomRules.Item)
	local old = room.models[item.id]
	if old then
		old:Destroy()
	end
	local model = World3D.buildItem(room.state.grid, item.type, item.x, item.y, item.rot, item.state)
	model:SetAttribute("ItemId", item.id)
	model.Parent = room.itemsFolder
	room.models[item.id] = model
end

local function addItem(room: Room, typeId: string, x: number, y: number, rot: number, itemState: number?): RoomRules.Item?
	local def = Furniture.defs[typeId]
	if not def or not RoomRules.canPlace(room.state, def, x, y, rot) then
		return nil
	end
	-- Dice start showing a 1; everything else starts "off".
	local item: RoomRules.Item = {
		id = room.nextItemId,
		type = typeId,
		x = x,
		y = y,
		rot = rot,
		state = itemState or (if typeId == "dice" then 1 else 0),
	}
	room.nextItemId += 1
	room.state.items[item.id] = item
	buildItemModel(room, item)
	return item
end

local function createRoom(id: string, name: string, layoutId: string, ownerId: number?): Room
	local slot = freeSlot()
	local grid = RoomGrid.load(layoutId)
	grid.origin = World3D.originForSlot(slot)
	local folder = Instance.new("Folder")
	folder.Name = id
	folder:SetAttribute("RoomName", name)
	local roomModel = World3D.buildRoom(grid)
	roomModel.Parent = folder
	local itemsFolder = Instance.new("Folder")
	itemsFolder.Name = "Items"
	itemsFolder.Parent = folder
	folder.Parent = roomsFolder
	local room: Room = {
		id = id,
		name = name,
		ownerId = ownerId,
		slot = slot,
		state = { grid = grid, items = {}, avatars = {} },
		folder = folder,
		itemsFolder = itemsFolder,
		models = {},
		nextItemId = 1,
		dirty = false,
	}
	rooms[id] = room
	return room
end

-- What gets written to the DataStore for a room.
local function snapshotForSave(room: Room): RoomStore.SavedRoom
	local items = {}
	local sorted = list(room.state.items)
	table.sort(sorted, function(a, b)
		return a.id < b.id
	end)
	for _, item in ipairs(sorted) do
		table.insert(items, { type = item.type, x = item.x, y = item.y, rot = item.rot, state = item.state })
	end
	return { version = 1, items = items }
end

local function saveRoom(room: Room)
	if room.ownerId and room.dirty then
		room.dirty = false
		if not RoomStore.save(room.ownerId, snapshotForSave(room)) then
			room.dirty = RoomStore.isAvailable() -- try again later if it might work
		end
	end
end

local function homeId(userId: number): string
	return "home:" .. tostring(userId)
end

-- Gets a room, building it if nobody is in it yet. Homes are loaded from
-- the DataStore (or get a few starter pieces the first time).
local function getRoom(id: string): Room?
	local existing = rooms[id]
	if existing then
		return existing
	end
	if id == LOUNGE_ID then
		local room = createRoom(LOUNGE_ID, "Sunset Lounge", "lounge", nil)
		addItem(room, "rug", 5, 5, 0)
		addItem(room, "sofa", 4, 4, 1)
		addItem(room, "table", 6, 4, 0)
		addItem(room, "chair", 7, 4, 1)
		addItem(room, "lamp", 9, 3, 0, 1)
		addItem(room, "plant", 0, 3, 0)
		addItem(room, "plant", 3, 0, 0)
		addItem(room, "chair", 1, 1, 0)
		addItem(room, "chair", 2, 1, 2)
		addItem(room, "fireplace", 4, 0, 1, 1)
		addItem(room, "logbasket", 6, 0, 0)
		addItem(room, "bookshelf", 0, 4, 0)
		addItem(room, "jukebox", 0, 7, 0)
		addItem(room, "vending", 8, 0, 1)
		addItem(room, "dice", 8, 6, 0)
		addItem(room, "teleporter", 0, 9, 0)
		addItem(room, "teleporter", 9, 9, 0)
		return room
	end
	local userId = tonumber(string.match(id, "^home:(%-?%d+)$"))
	local owner = userId and Players:GetPlayerByUserId(userId)
	if not userId or not owner then
		return nil -- only the homes of people who are here can be visited
	end
	local saved = RoomStore.load(userId)
	if rooms[id] then
		return rooms[id] -- built by someone else while we were loading
	end
	local room = createRoom(id, owner.DisplayName .. "'s room", "home", userId)
	if saved then
		for _, s in ipairs(saved.items) do
			if type(s) == "table" and type(s.type) == "string" then
				addItem(room, s.type, tonumber(s.x) or 0, tonumber(s.y) or 0, tonumber(s.rot) or 0, tonumber(s.state))
			end
		end
	else
		addItem(room, "rug", 3, 3, 0)
		addItem(room, "sofa", 2, 2, 1)
		addItem(room, "lamp", 7, 0, 0, 1)
		addItem(room, "fireplace", 3, 0, 1, 1)
		addItem(room, "bookshelf", 0, 5, 0)
		addItem(room, "plant", 0, 0, 0)
	end
	return room
end

-- Nobody left in a room: save it and take it down (the lounge stays).
local function maybeUnload(room: Room)
	if rooms[room.id] ~= room or room.id == LOUNGE_ID or not isEmpty(room) then
		return
	end
	saveRoom(room)
	if rooms[room.id] ~= room or not isEmpty(room) then
		return -- someone came in (or it closed) while we were saving
	end
	rooms[room.id] = nil
	usedSlots[room.slot] = nil
	room.folder:Destroy()
end

local function canEdit(player: Player, room: Room): boolean
	if room.ownerId == nil then
		return Config.PUBLIC_ROOMS_EDITABLE
	end
	return room.ownerId == player.UserId
end

task.spawn(function()
	while true do
		task.wait(SAVE_EVERY)
		for _, room in pairs(rooms) do
			saveRoom(room)
		end
	end
end)

game:BindToClose(function()
	for _, room in pairs(rooms) do
		saveRoom(room)
	end
end)

-- Chat stays inside a room: only people in the same room see a message.
task.spawn(function()
	local channels = TextChatService:WaitForChild("TextChannels", 30)
	local general = channels and channels:WaitForChild("RBXGeneral", 30)
	if general and general:IsA("TextChannel") then
		general.ShouldDeliverCallback = function(message: TextChatMessage, target: TextSource)
			local source = message.TextSource
			if not source then
				return true
			end
			return avatarRoom[source.UserId] == avatarRoom[target.UserId]
		end
	end
end)

----------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------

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

-- Characters are anchored: we move them, physics doesn't. The server picks
-- each tile and sends the step a moment before the last one ends; every
-- screen then glides through the steps without stopping (client/Walk).
type Walker = {
	path: { { number } },
	moving: boolean, -- in the middle of a walk
	endAt: number, -- when the step we sent last is finished
	nextAt: number, -- when the next step may be sent
	blockedSince: number?, -- when someone started blocking our next tile
	onArrive: (() -> ())?, -- something to do when this walk ends (use a piece)
}
local STEP_LEAD = 0.18 -- seconds a step is sent ahead, to hide network delay
local walkers: { [number]: Walker } = {}

local function newWalker(): Walker
	return { path = {}, moving = false, endAt = 0, nextAt = 0 }
end

local function humanoidOf(userId: number): (Humanoid?, BasePart?)
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	if not character then
		return nil, nil
	end
	return character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Puts the server's copy of a character where its avatar is.
local function syncBody(avatar: any)
	local _, root = humanoidOf(avatar.userId)
	if root and avatar.spot then
		local character = root.Parent :: Model
		root.Anchored = true
		root.CFrame = Body.frame(avatar.spot, avatar.look, Body.height(character, avatar.sit))
	end
end

-- Tells everyone in the room how an avatar moves next.
-- mode: "walk", "sit", "look" (turn on the spot) or "warp" (appear there).
local function pose(room: Room, avatar: any, mode: string, spot: Vector3, look: Vector3, time: number)
	avatar.spot, avatar.look = spot, look
	if mode ~= "look" then
		avatar.sit = mode == "sit"
	end
	broadcast(room, "move", {
		userId = avatar.userId,
		x = avatar.x,
		y = avatar.y,
		dir = avatar.dir,
		sit = avatar.sit,
		mode = mode,
		spot = spot,
		look = look,
		time = time,
	})
end

-- Where an avatar on tile (x, y) should be: on the seat there, or standing.
local function spotAt(room: Room, avatar: any, x: number, y: number): (string, Vector3, Vector3)
	local grid = room.state.grid
	local seat = RoomRules.seatAt(room.state, x, y)
	if seat then
		return "sit", World3D.seatSpot(grid, seat.type, x, y, seat.rot), World3D.FACING[seat.rot]
	end
	local item = RoomRules.itemAt(room.state, x, y)
	return "walk", World3D.standSpot(grid, x, y, item and item.type), avatar.look or World3D.FACING[avatar.dir]
end

-- Standing still: sit down if there's a seat here, stand up if there isn't.
local function settle(room: Room, avatar: any)
	local mode, spot, look = spotAt(room, avatar, avatar.x, avatar.y)
	if not avatar.spot or (avatar.spot - spot).Magnitude > 0.01 or avatar.sit ~= (mode == "sit") or (mode == "sit" and avatar.look ~= look) then
		pose(room, avatar, mode, spot, look, if mode == "sit" then 0 else 0.35)
	end
	local seat, def = RoomRules.seatAt(room.state, avatar.x, avatar.y)
	avatar.seatZ = if seat and def then def.seatHeight else 0
	if seat then
		avatar.dir = seat.rot
	end
	syncBody(avatar)
end

-- Furniture changed: re-check everyone who is standing still.
local function refreshSeated(room: Room)
	for userId, avatar in pairs(room.state.avatars) do
		local w = walkers[userId]
		if w and not w.moving and #w.path == 0 then
			settle(room, avatar)
		end
	end
end

-- One person per tile: the tiles other people stand on (or are stepping onto).
local function othersTiles(room: Room, userId: number): { [number]: boolean }
	local set = {}
	for otherId, other in pairs(room.state.avatars) do
		if otherId ~= userId then
			set[Pathfinder.key(other.x, other.y)] = true
		end
	end
	return set
end

local function walkTo(room: Room, avatar: RoomRules.Avatar, gx: number, gy: number)
	local walker = walkers[avatar.userId]
	if not walker then
		return
	end
	walker.onArrive = nil -- a new walk cancels whatever we were going to do
	-- Someone already on that seat? Take the free place next to them.
	local taken = othersTiles(room, avatar.userId)
	local seat, def = RoomRules.seatAt(room.state, gx, gy)
	if seat and def and taken[Pathfinder.key(gx, gy)] then
		for _, t in ipairs(Furniture.tiles(def, seat.x, seat.y, seat.rot)) do
			if not taken[Pathfinder.key(t[1], t[2])] then
				gx, gy = t[1], t[2]
				break
			end
		end
	end
	-- Walk around other people. If someone stands on the goal itself, head
	-- there anyway: we'll stop on the tile next to them.
	local avoid = othersTiles(room, avatar.userId)
	avoid[Pathfinder.key(gx, gy)] = nil
	local path = Pathfinder.find(room.state, avatar.x, avatar.y, gx, gy, avoid)
	if not path then
		return
	end
	walker.blockedSince = nil
	walker.path = path
	if #path == 0 and not walker.moving then
		settle(room, avatar)
	end
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for userId, walker in pairs(walkers) do
		local room = avatarRoom[userId]
		local avatar = room and room.state.avatars[userId]
		if room and avatar and now >= walker.nextAt then
			local state = room.state
			do
				if #walker.path > 0 then
					local nextTile = walker.path[1]
					if not Pathfinder.canStep(state, avatar.x, avatar.y, nextTile[1], nextTile[2]) then
						local goal = walker.path[#walker.path]
						walker.path = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2], othersTiles(room, userId)) or {}
						nextTile = walker.path[1]
					end
					-- Someone standing on the next tile?
					if nextTile and othersTiles(room, userId)[Pathfinder.key(nextTile[1], nextTile[2])] then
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
								local detour = Pathfinder.find(state, avatar.x, avatar.y, goal[1], goal[2], othersTiles(room, userId))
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
						local dx, dy = nextTile[1] - avatar.x, nextTile[2] - avatar.y
						local wasSitting = avatar.sit
						avatar.dir = RoomRules.directionOf(dx, dy, avatar.dir)
						avatar.x, avatar.y = nextTile[1], nextTile[2]
						avatar.seatZ = 0
						local mode, spot, look = spotAt(room, avatar, avatar.x, avatar.y)
						if mode == "walk" then
							look = Vector3.new(dx, 0, dy).Unit
						end
						-- The same speed in every direction, so diagonals take longer.
						local time = math.sqrt(dx * dx + dy * dy) * World3D.TILE / WALK_SPEED
						if mode == "sit" then
							time *= 0.4 -- a step towards the seat, then straight onto it
						elseif wasSitting then
							time = math.max(time, 0.45)
						end
						walker.endAt = math.max(walker.endAt, now) + time
						walker.nextAt = walker.endAt - STEP_LEAD
						walker.moving = true
						pose(room, avatar, mode, spot, look, time)
					end
				elseif walker.moving and now >= walker.endAt then
					-- Just finished a walk.
					walker.moving = false
					settle(room, avatar)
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
-- Moving between rooms
----------------------------------------------------------------------------

local function sendSnapshot(player: Player, room: Room)
	remote:FireClient(player, "snapshot", {
		roomId = room.id,
		name = room.name,
		layout = if room.ownerId then "home" else "lounge",
		origin = room.state.grid.origin,
		canEdit = canEdit(player, room),
		mine = room.ownerId == player.UserId,
		saving = if room.ownerId then RoomStore.isAvailable() else nil,
		items = list(room.state.items),
		avatars = list(room.state.avatars),
	})
end

-- Puts a player's character on the room's door tile.
local function placeAtDoor(room: Room, avatar: any)
	local door = room.state.grid.door
	avatar.x, avatar.y, avatar.dir, avatar.seatZ = door.x, door.y, 0, 0
	pose(room, avatar, "warp", World3D.standSpot(room.state.grid, door.x, door.y), World3D.FACING[0], 0)
	syncBody(avatar)
end

local function enterRoom(player: Player, roomId: string): boolean
	local room = getRoom(roomId)
	if not room then
		return false
	end
	local userId = player.UserId
	local old = avatarRoom[userId]
	if old == room then
		return true
	end
	local avatar: RoomRules.Avatar
	if old then
		avatar = old.state.avatars[userId] or away[userId]
		old.state.avatars[userId] = nil
		away[userId] = nil
		broadcast(old, "leave", userId)
	else
		avatar = {
			userId = userId,
			name = player.DisplayName,
			figure = {},
			x = 0,
			y = 0,
			dir = 0,
			sit = false,
			seatZ = 0,
		}
	end
	local door = room.state.grid.door
	avatar.x, avatar.y, avatar.dir, avatar.sit, avatar.seatZ = door.x, door.y, 0, false, 0
	room.state.avatars[userId] = avatar
	avatarRoom[userId] = room
	walkers[userId] = newWalker()
	placeAtDoor(room, avatar)
	sendSnapshot(player, room)
	broadcast(room, "join", avatar)
	if old then
		maybeUnload(old)
	end
	if room.ownerId == userId and not RoomStore.isAvailable() then
		remote:FireClient(player, "notice", "Saving is off until the game is published (see README)")
	end
	return true
end

----------------------------------------------------------------------------
-- Edit mode: your avatar leaves the room while you move furniture around
----------------------------------------------------------------------------

-- Keeps a character out of sight, deep below the room.
local function park(player: Player)
	local _, root = humanoidOf(player.UserId)
	local avatar: any = away[player.UserId]
	if root and avatar and avatar.spot then
		root.Anchored = true
		root.CFrame = CFrame.new(avatar.spot - Vector3.new(0, 250, 0))
	end
end

local function startEditing(player: Player, room: Room)
	local userId = player.UserId
	local avatar = room.state.avatars[userId]
	if not avatar then
		return
	end
	walkers[userId] = newWalker() -- forget any walk we were on
	room.state.avatars[userId] = nil
	away[userId] = avatar
	broadcast(room, "leave", userId)
	park(player)
	remote:FireClient(player, "editing", true)
end

local function stopEditing(player: Player, room: Room)
	local userId = player.UserId
	local avatar: any = away[userId]
	if not avatar then
		return
	end
	away[userId] = nil
	-- Back where we were, or at the door if something is there now.
	if not RoomRules.isWalkable(room.state, avatar.x, avatar.y) or RoomRules.avatarOn(room.state, avatar.x, avatar.y) then
		local door = room.state.grid.door
		avatar.x, avatar.y, avatar.dir, avatar.look = door.x, door.y, 0, World3D.FACING[0]
	end
	local mode, spot, look = spotAt(room, avatar, avatar.x, avatar.y)
	avatar.spot, avatar.look, avatar.sit = spot, look, mode == "sit"
	room.state.avatars[userId] = avatar
	walkers[userId] = newWalker()
	settle(room, avatar)
	broadcast(room, "join", avatar)
	remote:FireClient(player, "editing", false)
end

----------------------------------------------------------------------------
-- Using furniture: walk up to it first, then do its thing
----------------------------------------------------------------------------

-- Walk to (gx, gy) and run `action` on arrival (right away if already there).
local function walkThen(room: Room, avatar: RoomRules.Avatar, gx: number, gy: number, action: () -> ())
	local walker = walkers[avatar.userId]
	if not walker then
		return
	end
	if avatar.x == gx and avatar.y == gy and not walker.moving and #walker.path == 0 then
		walker.onArrive = nil
		task.spawn(action)
		return
	end
	walkTo(room, avatar, gx, gy)
	if #walker.path > 0 or walker.moving then
		walker.onArrive = action
	end
end

-- The closest free tile right next to a piece (or where we already stand).
local function tileNextTo(room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item): (number?, number?)
	local def = Furniture.defs[item.type]
	local covered = {}
	for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
		covered[Pathfinder.key(t[1], t[2])] = true
	end
	local others = othersTiles(room, avatar.userId)
	local best, bestLen = nil, math.huge
	for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
		for dy = -1, 1 do
			for dx = -1, 1 do
				local nx, ny = t[1] + dx, t[2] + dy
				local k = Pathfinder.key(nx, ny)
				if not covered[k] and not others[k] and RoomRules.isWalkable(room.state, nx, ny) and not RoomRules.seatAt(room.state, nx, ny) then
					if nx == avatar.x and ny == avatar.y then
						return nx, ny
					end
					local path = Pathfinder.find(room.state, avatar.x, avatar.y, nx, ny, others)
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
local function face(room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item)
	local target = World3D.tileCenter(room.state.grid, item.x, item.y)
	local here = World3D.tileCenter(room.state.grid, avatar.x, avatar.y)
	local look = (target - here) * Vector3.new(1, 0, 1)
	if look.Magnitude > 0.1 then
		pose(room, avatar, "look", (avatar :: any).spot, look.Unit, 0.2)
		syncBody(avatar)
	end
end

local function setState(room: Room, item: RoomRules.Item, value: number)
	if room.state.items[item.id] ~= item then
		return -- it was picked up meanwhile
	end
	item.state = value
	buildItemModel(room, item)
	broadcast(room, "itemUpdate", item)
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
type UseHandler = (player: Player, room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item) -> ()
local uses: { [string]: UseHandler } = {}

function uses.toggle(_player, room, _avatar, item)
	setState(room, item, 1 - item.state)
	room.dirty = true
end

function uses.sit(_player, room, avatar, item)
	local def = Furniture.defs[item.type]
	local best, bestDist = nil, math.huge
	local taken = othersTiles(room, avatar.userId)
	for _, t in ipairs(Furniture.tiles(def, item.x, item.y, item.rot)) do
		local d = math.abs(t[1] - avatar.x) + math.abs(t[2] - avatar.y)
		if d < bestDist and not taken[Pathfinder.key(t[1], t[2])] then
			best, bestDist = t, d
		end
	end
	if best then
		walkTo(room, avatar, best[1], best[2])
	end
end

function uses.roll(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not x or not y then
		remote:FireClient(player, "notice", "Can't get to the dice")
		return
	end
	walkThen(room, avatar, x, y, function()
		if item.state == 0 or room.state.items[item.id] ~= item then
			return -- already rolling
		end
		face(room, avatar, item)
		setState(room, item, 0)
		task.wait(1.2)
		local number = math.random(1, 6)
		setState(room, item, number)
		broadcast(room, "roll", { name = player.DisplayName, number = number, id = item.id })
	end)
end

function uses.vend(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not x or not y then
		remote:FireClient(player, "notice", "Can't get to the machine")
		return
	end
	walkThen(room, avatar, x, y, function()
		face(room, avatar, item)
		broadcast(room, "vend", { id = item.id })
		task.wait(0.8)
		giveDrink(player)
		remote:FireClient(player, "notice", "Enjoy your drink!")
	end)
end

function uses.teleport(player, room, avatar, item)
	walkThen(room, avatar, item.x, item.y, function()
		if avatar.x ~= item.x or avatar.y ~= item.y or room.state.items[item.id] ~= item then
			return
		end
		-- The next booth in the room (by id, going round).
		local booths = {}
		for _, other in pairs(room.state.items) do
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
		if othersTiles(room, avatar.userId)[Pathfinder.key(target.x, target.y)] then
			remote:FireClient(player, "notice", "Someone is in the other booth")
			return
		end
		setState(room, item, 1)
		setState(room, target, 1)
		broadcast(room, "teleport", { from = item.id, to = target.id })
		task.wait(0.9)
		if room.state.avatars[avatar.userId] == avatar then
			local walker = walkers[avatar.userId]
			if walker then
				walker.path, walker.moving = {}, false
			end
			avatar.x, avatar.y = target.x, target.y
			local _, spot, look = spotAt(room, avatar, target.x, target.y)
			pose(room, avatar, "warp", spot, look, 0)
			syncBody(avatar)
		end
		task.wait(0.5)
		setState(room, item, 0)
		setState(room, target, 0)
	end)
end

----------------------------------------------------------------------------
-- Requests from players
----------------------------------------------------------------------------

local actions = {}

function actions.hello(player: Player)
	local room = avatarRoom[player.UserId]
	if room then
		sendSnapshot(player, room)
	end
end

function actions.walk(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local avatar = room and room.state.avatars[player.UserId]
	if room and avatar and type(data) == "table" and isInt(data.x) and isInt(data.y) then
		walkTo(room, avatar, data.x, data.y)
	end
end

-- The room the player is in, if they may change its furniture.
local function ownRoom(player: Player): Room?
	local room = avatarRoom[player.UserId]
	if not room then
		return nil
	end
	if not canEdit(player, room) then
		remote:FireClient(player, "notice", "Only the owner can change this room")
		return nil
	end
	return room
end

-- The same, but only while they are in edit mode.
local function editableRoom(player: Player): Room?
	return if away[player.UserId] then ownRoom(player) else nil
end

function actions.edit(player: Player, data: any)
	if type(data) ~= "table" then
		return
	end
	if data.on == true then
		local room = ownRoom(player)
		if room then
			startEditing(player, room)
		end
	elseif avatarRoom[player.UserId] then
		stopEditing(player, avatarRoom[player.UserId])
	end
end

function actions.place(player: Player, data: any)
	if type(data) ~= "table" or type(data.type) ~= "string" then
		return
	end
	if not (isInt(data.x) and isInt(data.y) and isInt(data.rot)) then
		return
	end
	local room = editableRoom(player)
	if not room then
		return
	end
	if countOf(room.state.items) >= Config.MAX_FURNITURE then
		remote:FireClient(player, "notice", "The room is full of furniture!")
		return
	end
	local item = addItem(room, data.type, data.x, data.y, data.rot)
	if item then
		room.dirty = true
		broadcast(room, "itemAdd", item)
		refreshSeated(room)
	else
		remote:FireClient(player, "notice", "Can't place that there")
	end
end

local function itemFrom(room: Room, data: any): RoomRules.Item?
	if type(data) == "table" and isInt(data.id) then
		return room.state.items[data.id]
	end
	return nil
end

function actions.rotate(player: Player, data: any)
	local room = editableRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item then
		return
	end
	local def = Furniture.defs[item.type]
	local rot = item.rot
	for _ = 1, #def.rotations do
		rot = Furniture.nextRotation(def, rot)
		if rot ~= item.rot and RoomRules.canPlace(room.state, def, item.x, item.y, rot, item.id) then
			item.rot = rot
			room.dirty = true
			buildItemModel(room, item)
			broadcast(room, "itemUpdate", item)
			refreshSeated(room)
			return
		end
	end
end

function actions.pickup(player: Player, data: any)
	local room = editableRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item then
		return
	end
	room.state.items[item.id] = nil
	room.dirty = true
	if room.models[item.id] then
		room.models[item.id]:Destroy()
		room.models[item.id] = nil
	end
	broadcast(room, "itemRemove", item.id)
	refreshSeated(room)
end

function actions.use(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local item = room and itemFrom(room, data)
	local avatar = room and room.state.avatars[player.UserId]
	if not room or not item or not avatar then
		return
	end
	local def = Furniture.defs[item.type]
	local use = def.use or (if def.seat then "sit" elseif def.toggle then "toggle" else nil)
	local handler = use and uses[use]
	if handler then
		handler(player, room, avatar, item)
	end
end

-- The room browser: the lounge, your own room, and everyone else's here.
function actions.rooms(player: Player)
	local entries = {}
	local function add(id: string, name: string, mine: boolean)
		local room = rooms[id]
		table.insert(entries, {
			id = id,
			name = name,
			count = if room then countOf(room.state.avatars) else 0,
			mine = mine,
			here = avatarRoom[player.UserId] ~= nil and avatarRoom[player.UserId].id == id,
		})
	end
	add(LOUNGE_ID, "Sunset Lounge", false)
	add(homeId(player.UserId), "My room", true)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			add(homeId(other.UserId), other.DisplayName .. "'s room", false)
		end
	end
	remote:FireClient(player, "roomList", entries)
end

function actions.enter(player: Player, data: any)
	if type(data) ~= "table" or type(data.id) ~= "string" or #data.id > 40 then
		return
	end
	if not enterRoom(player, data.id) then
		remote:FireClient(player, "notice", "That room isn't open right now")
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
	character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	local room = avatarRoom[player.UserId]
	if not room then
		enterRoom(player, LOUNGE_ID)
		return
	end
	-- Respawned: back to the door of the same room.
	local avatar = room.state.avatars[player.UserId]
	if avatar then
		walkers[player.UserId] = newWalker()
		placeAtDoor(room, avatar)
	else
		park(player) -- still editing
	end
end

local function onPlayerAdded(player: Player)
	-- No WASD / thumbstick / jump: you move by clicking tiles.
	player.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
	player.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

getRoom(LOUNGE_ID)
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId
	local room = avatarRoom[userId]
	avatarRoom[userId] = nil
	walkers[userId] = nil
	away[userId] = nil
	buckets[player] = nil
	if room then
		room.state.avatars[userId] = nil
		broadcast(room, "leave", userId)
		maybeUnload(room)
	end
	-- Their own room closes once it's empty (it was saved above if it was open).
	local home = rooms[homeId(userId)]
	if home then
		saveRoom(home)
		-- Visitors are sent back to the lounge.
		for visitorId in pairs(home.state.avatars) do
			local visitor = Players:GetPlayerByUserId(visitorId)
			if visitor then
				enterRoom(visitor, LOUNGE_ID)
				remote:FireClient(visitor, "notice", "The owner left, so their room closed")
			end
		end
		maybeUnload(home)
	end
end)
