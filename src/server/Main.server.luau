-- HABLOX server (3D version): the single source of truth for every room.
-- Players keep their own Roblox avatars. Clients only *ask* (walk here,
-- place this); the server checks every request, moves the avatar one tile
-- at a time along its own path, and builds furniture in the world.
--
-- Rooms: the hotel's own ("lobby" and a hallway "hall:<floor>" for
-- every 12 players), plus every player's suite: one or more rooms
-- joined by doors ("home:<userId>:<room number>"), kept in their one save.
-- Rooms sit side by side in the world, far apart, and a room is only built
-- while someone is in it. Nobody enters a suite without permission.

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
local Polish = require(Shared.Polish)
local World3D = require(Shared.World3D)
local Body = require(Shared.Body)
local Layouts = require(Shared.Layouts)
local Suites = require(Shared.Suites)
local Access = require(Shared.Access)
local Pricing = require(Shared.Pricing)
local Hotel = require(Shared.Hotel)
local Venues = require(Shared.Venues)
local Gallery = require(script.Parent.Gallery)
local Rarity = require(Shared.Rarity)
local Levels = require(Shared.Levels)
local Phone = require(script.Parent.Phone)
local Staff = require(script.Parent.Staff)
local Crew = require(script.Parent.Crew)
local Floors = require(script.Parent.Floors)
local Arcade = require(script.Parent.Arcade)
local Daily = require(script.Parent.Daily)
local Hosting = require(script.Parent.Hosting)
local Gifting = require(script.Parent.Gifting)
local Collection = require(script.Parent.Collection)
local Founder = require(script.Parent.Founder)
local Looks = require(Shared.Looks)
local PlayerStore = require(script.Parent.PlayerStore)

Players.CharacterAutoLoads = true

local remote = Instance.new("RemoteEvent")
remote.Name = "HabloxRemote"
remote.Parent = ReplicatedStorage

local Robux = require(script.Parent.Robux)
local VipRules = require(Shared.Robux)
local WALK_SPEED = 10
local LOBBY_ID = Hotel.LOBBY
local RING_TIME = 60 -- seconds a visitor waits at the door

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
local DAY_LENGTH = 16 * 60 -- seconds for one full day and night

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
Lighting.Brightness = 0.8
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
grade.Saturation = 0.02
grade.Contrast = 0.06

-- Colours through the day: night (purple-blue), dawn/dusk (orange), day.
local function lerpColor(a: Color3, b: Color3, t: number): Color3
	return a:Lerp(b, math.clamp(t, 0, 1))
end
-- Bright enough to see the whole room by itself: seen from far away, or on
-- slow devices, Roblox skips the lamps' light, and the room must look the same.
local NIGHT_AMBIENT = Color3.fromRGB(202, 186, 178)
local NIGHT_HAZE = Color3.fromRGB(40, 36, 80)
local DUSK_HAZE = Color3.fromRGB(255, 150, 110)
local DAY_HAZE = Color3.fromRGB(190, 215, 240)

local function applyTimeOfDay(clock: number)
	-- day = 1 at noon, 0 at night; dusk = 1 around sunrise and sunset
	local day = math.clamp((math.cos((clock - 12) / 24 * 2 * math.pi) + 0.25) / 1.1, 0, 1)
	local dusk = math.max(0, 1 - math.abs(clock - 18) / 1.6) + math.max(0, 1 - math.abs(clock - 6) / 1.6)
	-- (Each screen sets its own Ambient, in client/Vibe: a room's owner may
	-- have chosen other lighting, and only the people in that room see it.)
	local haze = lerpColor(NIGHT_HAZE, DAY_HAZE, day)
	haze = lerpColor(haze, DUSK_HAZE, dusk)
	atmosphere.Color = haze
	atmosphere.Decay = lerpColor(Color3.fromRGB(30, 24, 60), Color3.fromRGB(120, 110, 140), day)
	grade.TintColor = lerpColor(Color3.fromRGB(255, 238, 226), Color3.fromRGB(255, 246, 234), day)
end

Lighting.Ambient = NIGHT_AMBIENT
Lighting.OutdoorAmbient = NIGHT_AMBIENT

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
	ownerId: number?, -- nil for public rooms
	ownerName: string?,
	data: Suites.RoomData?, -- the saved room this was built from
	vibe: Looks.Vibe?, -- a suite's music, lighting and party effects
	layout: Layouts.Layout,
	slot: number, -- where in the world it's built
	state: RoomRules.State,
	folder: Folder,
	itemsFolder: Folder,
	models: { [number]: Model },
	nextItemId: number,
}

local rooms: { [string]: Room } = {}
local avatarRoom: { [number]: Room } = {} -- userId -> the room they're in
local away: { [number]: RoomRules.Avatar } = {} -- people in edit mode: their avatar, out of the room
local usedSlots: { [number]: boolean } = {}
local homes: { [number]: Hotel.Home } = {} -- userId -> their door in a hallway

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
	local model = World3D.buildItem(room.state.grid, item.type, item.x, item.y, item.rot, item.state, item.z, item.tint)
	model:SetAttribute("ItemId", item.id)
	if (item.nx or 0) ~= 0 or (item.ny or 0) ~= 0 then
		local step = World3D.TILE / 4
		model:PivotTo(model:GetPivot() + Vector3.new((item.nx or 0) * step, 0, (item.ny or 0) * step))
	end
	if room.ownerId then
		World3D.dress(model, Rarity.of(item.type), item.finish and Rarity.FINISH[item.finish], item.type)
		local owner = PlayerStore.get(room.ownerId)
		if owner then
			item.stars = Polish.stars((owner.data :: any).polish, item.type)
		end
		World3D.polish(model, item.stars or 1)
	end
	model.Parent = room.itemsFolder
	room.models[item.id] = model
end

local function addItem(room: Room, typeId: string, x: number, y: number, rot: number, itemState: number?, finish: string?, serial: number?, tint: number?): RoomRules.Item?
	local def = Furniture.defs[typeId]
	if not def then
		return nil
	end
	local ok, _, z = RoomRules.canPlace(room.state, def, x, y, rot)
	if not ok then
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
		z = z or 0,
		finish = finish,
		serial = serial,
		tint = tint,
	}
	room.nextItemId += 1
	room.state.items[item.id] = item
	buildItemModel(room, item)
	return item
end

local function createRoom(id: string, layout: Layouts.Layout, owner: Player?, data: Suites.RoomData?): Room
	local slot = freeSlot()
	local grid = RoomGrid.fromLayout(layout)
	grid.origin = World3D.originForSlot(slot)
	local folder = Instance.new("Folder")
	folder.Name = id
	local roomModel = World3D.buildRoom(grid)
	roomModel.Parent = folder
	local itemsFolder = Instance.new("Folder")
	itemsFolder.Name = "Items"
	itemsFolder.Parent = folder
	folder.Parent = roomsFolder
	local room: Room = {
		id = id,
		ownerId = owner and owner.UserId,
		ownerName = owner and owner.DisplayName,
		data = data,
		layout = layout,
		slot = slot,
		state = { grid = grid, items = {}, avatars = {} },
		folder = folder,
		itemsFolder = itemsFolder,
		models = {},
		nextItemId = 1,
	}
	rooms[id] = room
	return room
end

----------------------------------------------------------------------------
-- The hotel: hallway doors and the concierge
----------------------------------------------------------------------------

-- When each room's song started, so it carries on from the same place for
-- people in the hallway and when the room is opened again.
local songClock: { [string]: { song: string, since: number } } = {}

-- Writes who lives behind a hallway door, if that hallway is built.
local function paintDoor(home: Hotel.Home)
	local hall = rooms[Hotel.hallId(home.floor)]
	if not hall then
		return
	end
	local label, access = tostring(Hotel.number(home)), nil
	for userId, theirs in pairs(homes) do
		local owner = theirs.floor == home.floor and theirs.spot == home.spot and Players:GetPlayerByUserId(userId)
		if owner then
			local profile = PlayerStore.get(userId)
			local mode = profile and profile.data.access.mode
			label ..= " " .. owner.DisplayName
			-- What the furniture in the suite is worth: rich rooms show.
			local worth = 0
			if profile then
				for _, saved in ipairs(profile.data.suite.rooms) do
					local live = rooms[string.format("home:%d:%d", userId, saved.id)]
					for _, item in (if live then live.state.items else saved.items) :: any do
						worth += Rarity.value(item.type, item.finish)
					end
				end
			end
			if worth > 0 then
				local short = if worth >= 1000000 then string.format("%.1fM", worth / 1000000) elseif worth >= 10000 then string.format("%dK", worth // 1000) else tostring(worth)
				label ..= "  (" .. short .. " worth)"
			end
			access = if mode == "everyone" then "in" elseif mode == "ask" or mode == "friends" then "ring" else "closed"
		end
	end
	World3D.setSuiteDoor(hall.folder, home.spot, label, access)
	-- Music and light come through the door of a suite whose first room has
	-- a song or a party on, for as long as its owner is in the hotel.
	local leak = nil
	for userId, theirs in pairs(homes) do
		if theirs.floor == home.floor and theirs.spot == home.spot and Players:GetPlayerByUserId(userId) then
			local id = string.format("home:%d:1", userId)
			local profile = PlayerStore.get(userId)
			local saved = profile and Suites.room(profile.data.suite, 1)
			local vibe = if rooms[id] then rooms[id].vibe elseif saved then Looks.cleanVibe(saved.vibe) else nil
			if vibe and (vibe.song ~= "" or Looks.isParty(vibe)) then
				-- The song's clock starts the first time anyone could hear it, and
				-- keeps running: in the room and out here it is the same moment.
				local clock = songClock[id]
				if not clock or clock.song ~= vibe.song then
					clock = { song = vibe.song, since = Workspace:GetServerTimeNow() }
					songClock[id] = clock
				end
				leak = { song = vibe.song, since = clock.since, mood = vibe.mood, party = Looks.isParty(vibe) }
			end
		end
	end
	World3D.setDoorLeak(hall.folder, home.spot, leak)
end

local function paintDoorOf(userId: number)
	local home = homes[userId]
	if home then
		paintDoor(home)
	end
end

-- The concierge behind the reception desk: a bellhop in our colours.
-- Makes the concierge wave or cheer (filled in once they are standing there).
local conciergeDoes: (name: string) -> () = function() end

local function addConcierge(room: Room, item: RoomRules.Item)
	local model = room.models[item.id]
	local does = model and Crew.add(model, item.id, "concierge", World3D.standSpot(room.state.grid, item.x, item.y), World3D.FACING[item.rot], function()
		return next(room.state.avatars) ~= nil
	end)
	if does then
		conciergeDoes = does
	end
end

-- Copies a live room's furniture into its owner's save data.
local function flushRoom(room: Room)
	if not room.data then
		return
	end
	local items = {}
	local sorted = list(room.state.items)
	table.sort(sorted, function(a, b)
		return a.id < b.id
	end)
	for _, item in ipairs(sorted) do
		table.insert(items, { type = item.type, x = item.x, y = item.y, rot = item.rot, state = item.state, z = if (item.z or 0) > 0 then item.z else nil, finish = item.finish, serial = item.serial, tint = item.tint, nx = if (item.nx or 0) ~= 0 then item.nx else nil, ny = if (item.ny or 0) ~= 0 then item.ny else nil })
	end
	room.data.items = items
end

PlayerStore.beforeSave = function(profile)
	for _, room in pairs(rooms) do
		if room.ownerId == profile.userId then
			flushRoom(room)
		end
	end
end

-- Something in this room changed: save its owner soon.
local function touch(room: Room)
	local profile = room.ownerId and PlayerStore.get(room.ownerId)
	if profile then
		profile.dirty = true
	end
end

local function homeId(userId: number, number: number?): string
	return string.format("home:%d:%d", userId, number or 1)
end

local LOBBY_FURNITURE = {
	-- reception, at the end of the walkway
	{ "desk", 10, 2, 1 },
	{ "desk", 14, 2, 1 },
	{ "concierge", 13, 1, 1 },
	-- the elevators, with the notice board between them
	{ "palm", 1, 0, 0 },
	{ "palm", 8, 0, 0 },
	{ "board", 4, 0, 1 },
	-- either side of the front doors
	{ "palm", 0, 8, 0 },
	{ "palm", 0, 13, 0 },
	{ "ghtumb", 0, 12, 0 },
	{ "ghtclock", 0, 3, 0 },
	{ "crincu", 0, 5, 0, 1 }, -- critter eggs
	{ "lobbyfountain", 13, 10, 0 },
	{ "ghtvase", 11, 8, 0 },
	{ "ghtvase", 16, 8, 0 },
	{ "ghtvase", 11, 13, 0 },
	{ "ghtvase", 16, 13, 0 },
	-- the fireplace lounge, one step down
	{ "hearth", 0, 17, 0, 1 },
	{ "shelfDark", 0, 14, 0 },
	{ "shelfDark", 0, 21, 0 },
	{ "ghtsofa", 4, 15, 1 },
	{ "ghtsofa", 7, 15, 1 },
	{ "ghtsofa", 4, 21, 3 },
	{ "ghtsofa", 7, 21, 3 },
	{ "ghtsofa", 9, 16, 2 },
	{ "ghtsofa", 9, 19, 2 },
	{ "ghttea", 5, 18, 1 },
	{ "ghtlamp", 10, 14, 0, 1 },
	{ "ghtlamp", 10, 22, 0, 1 },
	-- the cafe, one step up
	{ "ghttable", 20, 2, 0 },
	{ "ghtchair", 19, 2, 0 },
	{ "ghtchair", 21, 2, 2 },
	{ "ghttable", 25, 2, 0 },
	{ "ghtchair", 24, 2, 0 },
	{ "ghtchair", 26, 2, 2 },
	{ "ghttable", 20, 5, 0 },
	{ "ghtchair", 19, 5, 0 },
	{ "ghtchair", 21, 5, 2 },
	{ "ghttable", 25, 5, 0 },
	{ "ghtchair", 24, 5, 0 },
	{ "ghtchair", 26, 5, 2 },
	{ "vending", 27, 0, 1 },
	{ "ghtcafe", 22, 0, 1 },
	{ "ghthedge", 18, 0, 2 },
	{ "ghthedge", 18, 6, 2 },
	{ "ghthedge", 21, 7, 1 },
	{ "ghthedge", 24, 7, 1 },
}
for _, s in ipairs({
	-- a sofa corner
	{ "ghtsofa", 18, 15, 1 },
	{ "ghtsofa", 18, 20, 3 },
	{ "ghttea", 18, 17, 1 },
	{ "ghttea", 18, 18, 1 },
	{ "ghtwing", 17, 17, 0 },
	{ "ghtwing", 17, 18, 0 },
	{ "ghtwing", 20, 17, 2 },
	{ "ghtwing", 20, 18, 2 },
	-- the VIP corner, behind its ropes (shared/Robux, VIP_CORNER)
	{ "viprope", 22, 14, 1 },
	{ "viprope", 24, 14, 1 },
	{ "viprope", 26, 14, 1 },
	{ "viprope", 22, 15, 0 },
	{ "viprope", 22, 19, 0 },
	{ "vipcrown", 23, 15, 0 },
	{ "vipsofa", 24, 15, 1 },
	{ "viplamp", 26, 15, 1, 1 },
	{ "viptable", 24, 17, 1 },
	{ "vipchair", 27, 17, 2 },
	{ "vipchair", 27, 18, 2 },
	{ "vipsofa", 24, 20, 3 },
	{ "vipfount", 23, 20, 0 },
}) do
	table.insert(LOBBY_FURNITURE, s)
end
table.insert(LOBBY_FURNITURE, { "ghtlamp", 21, 14, 0, 1 })
table.insert(LOBBY_FURNITURE, { "gametable", 9, 5, 0 }) -- something to do together

-- Gets a room, building it if nobody is in it yet.
local function getRoom(id: string): Room?
	local existing = rooms[id]
	if existing then
		return existing
	end
	if id == LOBBY_ID then
		local room = createRoom(LOBBY_ID, Layouts.lobby)
		for _, s in ipairs(LOBBY_FURNITURE) do
			local item = addItem(room, s[1] :: any, s[2] :: any, s[3] :: any, s[4] :: any, s[5] :: any)
			if not item then
				warn("HABLOX: lobby furniture doesn't fit: " .. tostring(s[1]))
			elseif item.type == "concierge" then
				task.spawn(addConcierge, room, item)
			end
		end
		return room
	end
	local venue = Venues.get(id)
	if venue then
		local room = createRoom(id, venue.layout)
		room.vibe = Floors.vibe(venue)
		for _, f in ipairs(venue.furniture) do
			local item = addItem(room, f[1], f[2], f[3], f[4], f[5])
			if not item then
				warn("HABLOX: " .. id .. " furniture doesn't fit: " .. tostring(f[1]) .. " " .. f[2] .. "," .. f[3])
			end
		end
		Floors.opened(room, venue)
		return room
	end
	local floor = Hotel.floorOf(id)
	if floor then
		if floor < 1 or floor > Hotel.topFloor(PlayerStore.suites) then
			return nil
		end
		local room = createRoom(id, Hotel.hallLayout(floor))
		for spot = 1, Hotel.DOORS do
			paintDoor({ floor = floor, spot = spot })
		end
		return room
	end
	local who, which = string.match(id, "^home:(%-?%d+):(%d+)$")
	local userId, number = tonumber(who), tonumber(which)
	local owner = userId and Players:GetPlayerByUserId(userId)
	local profile = userId and PlayerStore.get(userId)
	if not owner or not profile or not number then
		return nil -- only the suites of people who are here can be visited
	end
	local data = Suites.room(profile.data.suite, number)
	if not data then
		return nil
	end
	local room = createRoom(id, Suites.layout(profile.data.suite, data), owner, data)
	room.vibe = Looks.cleanVibe(data.vibe)
	local clock = songClock[id]
	if not clock or clock.song ~= room.vibe.song then
		clock = { song = room.vibe.song, since = Workspace:GetServerTimeNow() }
		songClock[id] = clock
	end
	room.vibe.since = clock.since
	-- What stands on the floor first, then what stands on top of it.
	local saved = table.clone(data.items)
	table.sort(saved, function(a, b)
		return (a.z or 0) < (b.z or 0)
	end)
	for _, s in ipairs(saved) do
		local def = Furniture.defs[s.type]
		local added = addItem(room, s.type, s.x, s.y, s.rot, if def and def.use == "play" then 0 else s.state, s.finish, s.serial, if type(s.tint) == "number" and def and def.tint and Furniture.TINTS[s.tint] then s.tint else nil)
		if not added then
			table.insert(profile.data.stored, Rarity.code(s.type, s.finish, s.serial, s.tint)) -- no longer fits: back in the bag
		elseif def and Furniture.nudges(def) and (s.nx or s.ny) then
			local function quarter(v: any): number?
				return if v == 1 or v == -1 then v else nil
			end
			added.nx, added.ny = quarter(s.nx), quarter(s.ny)
			if added.nx or added.ny then
				buildItemModel(room, added)
			end
		end
	end
	profile.dirty = true
	if number == 1 then
		paintDoorOf(userId :: number)
	end
	return room
end

-- Nobody left in a room: keep its furniture and take it down (the lobby stays).
local function maybeUnload(room: Room)
	if rooms[room.id] ~= room or room.id == LOBBY_ID or not isEmpty(room) or (room :: any).keep then
		return
	end
	flushRoom(room)
	touch(room)
	require(script.Parent.Helping).closed(room)
	rooms[room.id] = nil
	usedSlots[room.slot] = nil
	room.folder:Destroy()
	if room.ownerId then
		paintDoorOf(room.ownerId) -- the hallway goes quiet
	end
end

local function canEdit(player: Player, room: Room): boolean
	if room.ownerId == nil then
		return false -- the hotel's own rooms
	end
	return room.ownerId == player.UserId
end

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
			return avatarRoom[source.UserId] == avatarRoom[target.UserId] and not Staff.hasMuted(target.UserId, source.UserId)
		end
	end
end)

----------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------

local function isId(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n
end

local function isInt(n: any): boolean
	return type(n) == "number" and n == n and math.floor(n) == n and math.abs(n) < 10000
end

-- A short message on one player's screen, in their language (shared/Text).
local function notice(player: Player, key: string, args: { [string]: any }?)
	remote:FireClient(player, "notice", { key = key, args = args })
end

local lastActive: { [number]: number } = {} -- when each player last did something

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
		local look = World3D.seatLook(seat, x, y)
		return "sit", World3D.seatSpot(grid, seat.type, x, y, seat.rot, seat.z, look), look
	end
	return "walk", World3D.standSpot(grid, x, y, RoomRules.liftAt(room.state, x, y)), avatar.look or World3D.FACING[avatar.dir]
end

-- Standing still: sit down if there's a seat here, stand up if there isn't.
local function settle(room: Room, avatar: any)
	local mode, spot, look = spotAt(room, avatar, avatar.x, avatar.y)
	if not avatar.spot or (avatar.spot - spot).Magnitude > 0.01 or avatar.sit ~= (mode == "sit") or (mode == "sit" and avatar.look ~= look) then
		pose(room, avatar, mode, spot, look, if mode == "sit" then 0 else 0.35)
	end
	local seat, def = RoomRules.seatAt(room.state, avatar.x, avatar.y)
	avatar.seatZ = if seat and def then def.seatHeight + (seat.z or 0) else 0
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
	-- The VIP corner of the lobby: closed for who isn't one (and never for
	-- somebody who is standing in it, so nobody can get stuck).
	local me = room.state.avatars[userId]
	if room.id == LOBBY_ID and me and not VipRules.inCorner(me.x, me.y) and not Robux.has(userId, "vip") then
		local c = VipRules.VIP_CORNER
		for y = c[2], c[4] do
			for x = c[1], c[3] do
				set[Pathfinder.key(x, y)] = true
			end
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
	if room.id == LOBBY_ID and VipRules.inCorner(gx, gy) and not VipRules.inCorner(avatar.x, avatar.y) and not Robux.has(avatar.userId, "vip") then
		local guest = Players:GetPlayerByUserId(avatar.userId)
		if guest then
			notice(guest, "vip.corner")
		end
		return
	end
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
						local time = math.sqrt(dx * dx + dy * dy) * World3D.TILE / (WALK_SPEED * if mode == "walk" and not wasSitting then Robux.speed(userId) else 1)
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

-- What a room of the hotel itself is called (nil for suites).
local function roomTitle(id: string): any
	if id == LOBBY_ID then
		return { key = "room.lobby" }
	end
	local venue = Venues.get(id)
	if venue then
		return { key = "room." .. venue.key }
	end
	local floor = Hotel.floorOf(id)
	return if floor then { key = "room.hall", args = { n = floor } } else nil
end

-- Everything the player owns that isn't standing in a room.
-- Doors are bought one by one, each a little dearer than the last: what
-- the next one costs (nil = owns every door there is), and how many are in
-- the bag.
local function doorsOf(profile: PlayerStore.Profile): (number?, number)
	local inBag = 0
	for _, code in ipairs(profile.data.stored) do
		if code == "door" then
			inBag += 1
		end
	end
	return Pricing.room(Suites.doorCount(profile.data.suite) + inBag + 1), inBag
end

local function sendBag(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if profile then
		local price, inBag = doorsOf(profile)
		local saved = 0
		for _, room in ipairs(profile.data.suite.rooms) do
			if room.closed then
				saved += 1
			end
		end
		remote:FireClient(player, "bag", profile.data.stored, { price = price, have = inBag, saved = saved })
		task.defer(Collection.scan, player) -- anything new goes in the collection book
	end
end

local function sendSnapshot(player: Player, room: Room)
	local profile = room.ownerId and PlayerStore.get(room.ownerId)
	sendBag(player)
	remote:FireClient(player, "snapshot", {
		roomId = room.id,
		ownerId = room.ownerId,
		ownerName = room.ownerName,
		title = roomTitle(room.id),
		address = room.ownerId and homes[room.ownerId] and Hotel.number(homes[room.ownerId]),
		number = room.data and room.data.id,
		floor = room.data and room.data.floor,
		layout = room.layout,
		vibe = room.vibe,
		pet = if room.data and room.data.id == 1 then require(script.Parent.Pets).seen(room.ownerId) else nil,
		origin = room.state.grid.origin,
		canEdit = canEdit(player, room) or require(script.Parent.Helping).may(player, room),
		mine = room.ownerId == player.UserId,
		-- For the owner: what the next row of tiles and the next room cost.
		tiles = if room.ownerId == player.UserId and room.data then Suites.count(room.data) else nil,
		saving = profile and profile.canSave,
		items = list(room.state.items),
		avatars = list(room.state.avatars),
	})
end

-- Ends the game table games somebody is in (filled in with the games, below).
local leaveGames: (userId: number) -> () = function() end

----------------------------------------------------------------------------
-- The first visit: a short guide from the lobby to a decorated room
--   1 get your key at the desk   2 take the elevator   3 find your door
--   4 open edit mode             5 put a piece down    6 press Done
----------------------------------------------------------------------------

local TOUR_DONE = 7
local TOUR_MONIES, TOUR_XP, TOUR_CRATE = 200, 30, "silver"
-- Pays for finishing the guide (filled in once the wallet exists, below).
local tourReward: (player: Player) -> () = function() end

local function sendTour(player: Player)
	local profile = PlayerStore.get(player.UserId)
	local home = homes[player.UserId]
	if profile then
		remote:FireClient(player, "tour", {
			step = profile.data.tour or 1,
			hints = profile.data.hints,
			number = home and Hotel.number(home),
			floor = home and home.floor,
			spot = home and home.spot,
		})
	end
end

-- Moves the guide on to `step` (never back).
local function tourTo(player: Player, step: number, onlyFrom: number?)
	local profile = PlayerStore.get(player.UserId)
	local now = profile and (profile.data.tour or 1)
	if not profile or not now or now >= TOUR_DONE or step <= now or (onlyFrom and now ~= onlyFrom) then
		return
	end
	profile.data.tour = step
	profile.dirty = true
	if step == TOUR_DONE then
		tourReward(player)
	end
	sendTour(player)
end

-- Puts a player's character by a door: the one that leads to room `from`,
-- or the room's entrance.
local function placeAtDoor(room: Room, avatar: any, from: number?)
	local grid = room.state.grid
	local x, y, dir = grid.door.x, grid.door.y, 0
	for _, door in ipairs(grid.doors) do
		if from and door.to == from then
			x, y, dir = door.x, door.y, if door.wall == "z" then 1 elseif door.wall == "fx" then 2 elseif door.wall == "fz" then 3 else 0
		end
	end
	avatar.x, avatar.y, avatar.dir, avatar.seatZ = x, y, dir, 0
	pose(room, avatar, "warp", World3D.standSpot(grid, x, y), World3D.FACING[dir], 0)
	syncBody(avatar)
end

-- Moves a player into a room. This does NOT check permission: go through
-- requestEnter for anything a player asks for.
local function enterRoom(player: Player, roomId: string, from: number?): boolean
	local room = getRoom(roomId)
	if not room or player.Parent ~= Players then
		return false
	end
	-- A lounge the staff closed: no way in, not by bell, pass or postcard.
	if room.ownerId and room.ownerId ~= player.UserId and Staff.isClosed(room.ownerId) and not Founder.is(player) then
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
		leaveGames(userId)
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
	avatar.sit = false
	room.state.avatars[userId] = avatar
	avatarRoom[userId] = room
	walkers[userId] = newWalker()
	placeAtDoor(room, avatar, from)
	sendSnapshot(player, room)
	broadcast(room, "join", avatar)
	Floors.moved(player, old, room)
	require(script.Parent.Helping).moved(player, room)
	require(script.Parent.OpenHouse).moved(player, room)
	require(script.Parent.Hunt).send(player)
	Gallery.entered(player, room.id)
	if room.id == "venue:arcade" then
		Arcade.entered(player)
	end
	if room.id == LOBBY_ID then
		task.delay(1.5, conciergeDoes, "wave")
	end
	local home = homes[userId]
	Hosting.entered(player, room.ownerId)
	if room.ownerId == userId then
		tourTo(player, 4)
	elseif home and Hotel.floorOf(room.id) == home.floor then
		tourTo(player, 3)
	end
	if old then
		-- A suite's door opened: the hallway gets a burst of what's inside.
		for _, pair in ipairs({ { old, room }, { room, old } }) do
			local hall, suite = pair[1], pair[2]
			local floor = Hotel.floorOf(hall.id)
			local home = suite.ownerId and homes[suite.ownerId]
			if floor and floor > 0 and home and home.floor == floor and suite.data and suite.data.id == 1 then
				broadcast(hall, "doorBurst", home.spot)
			end
		end
		maybeUnload(old)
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
	remote:FireClient(player, "editing", true, room.ownerId ~= userId)
	tourTo(player, 5)
end

-- What can be undone, per player (see actions.undo).
local undoStack: { [number]: { any } } = {}
local redoStack: { [number]: { any } } = {}
-- "undo" or "redo" while a step is being taken back or done again.
local replaying: string? = nil

local function stopEditing(player: Player, room: Room)
	local userId = player.UserId
	local avatar: any = away[userId]
	if not avatar then
		return
	end
	away[userId] = nil
	undoStack[userId] = nil
	redoStack[userId] = nil
	remote:FireClient(player, "undo", 0, 0)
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
	tourTo(player, TOUR_DONE, 6)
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

-- What each kind of piece does when used.
type UseHandler = (player: Player, room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item) -> ()
local uses: { [string]: UseHandler } = {}
local WISHES = 14 -- fortunes in Text ("wish.1" ...)

function uses.toggle(_player, room, _avatar, item)
	local states = Furniture.defs[item.type].states or 2
	setState(room, item, (item.state + 1) % states)
	touch(room)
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
	best = best or (if room.id == LOBBY_ID and VipRules.inCorner(item.x, item.y) then { item.x, item.y } else nil) -- (walkTo says why not)
	if best then
		walkTo(room, avatar, best[1], best[2])
	end
end

function uses.roll(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not x or not y then
		notice(player, "notice.noWay")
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
		notice(player, "notice.noWay")
		return
	end
	walkThen(room, avatar, x, y, function()
		face(room, avatar, item)
		broadcast(room, "vend", { id = item.id })
		task.wait(0.8)
		Floors.giveDrink(player, "cola")
		notice(player, "notice.drink")
	end)
end

----------------------------------------------------------------------------
-- The game table: three in a row. Two people play each other; somebody
-- alone plays the hotel. The board is the table's state, so everybody in
-- the room sees the pieces.
----------------------------------------------------------------------------

type Game = {
	room: Room,
	item: RoomRules.Item,
	board: { number }, -- nine cells: 0 empty, 1 red, 2 blue
	seats: { number }, -- userId of red and of blue (0 = the hotel)
	turn: number, -- 1 or 2
	over: boolean,
	moved: number, -- when the last piece went down
}
local games: { [RoomRules.Item]: Game } = {}
local GAME_LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } }
local GAME_IDLE = 45 -- seconds without a move before the table is free again
-- Hotel Level points for winning (filled in with the levels, below).
local gameWon: (winner: Player, loser: number) -> () = function() end

local function gameWinner(board: { number }): number?
	for _, line in ipairs(GAME_LINES) do
		local a = board[line[1]]
		if a ~= 0 and a == board[line[2]] and a == board[line[3]] then
			return a
		end
	end
	for _, cell in ipairs(board) do
		if cell == 0 then
			return nil
		end
	end
	return 0 -- full: nobody wins
end

local function gameState(board: { number }): number
	local value = 0
	for i, cell in ipairs(board) do
		value += cell * 3 ^ (i - 1)
	end
	return value
end

-- Tells both players (and only them) how the game stands.
local function sendGame(game: Game, result: number?)
	local names = {}
	for i, userId in ipairs(game.seats) do
		local player = userId ~= 0 and Players:GetPlayerByUserId(userId)
		names[i] = if player then player.DisplayName else ""
	end
	for _, userId in ipairs(game.seats) do
		local player = userId ~= 0 and Players:GetPlayerByUserId(userId)
		if player then
			remote:FireClient(player, "game", { id = game.item.id, board = game.board, seats = game.seats, names = names, turn = game.turn, result = result })
		end
	end
end

local function endGame(game: Game, result: number?)
	if games[game.item] ~= game then
		return
	end
	game.over = true
	sendGame(game, result or -1)
	if result then
		for seat = 1, 2 do
			local seated = Players:GetPlayerByUserId(game.seats[seat])
			if seated then
				Daily.count(seated, "game")
			end
		end
	end
	if result and result > 0 then
		local winner = Players:GetPlayerByUserId(game.seats[result])
		local name = if winner then winner.DisplayName else nil
		broadcast(game.room, "gameOver", { id = game.item.id, name = name })
		if winner then
			gameWon(winner, game.seats[3 - result])
		end
	elseif result == 0 then
		broadcast(game.room, "gameOver", { id = game.item.id })
	end
	-- The last board stays a moment, then the table is cleared.
	task.delay(if result then 3.5 else 0, function()
		if games[game.item] == game then
			games[game.item] = nil
			setState(game.room, game.item, 0)
		end
	end)
end

local function gamePlace(game: Game, cell: number)
	game.board[cell] = game.turn
	game.turn = 3 - game.turn
	game.moved = os.clock()
	setState(game.room, game.item, gameState(game.board))
	local result = gameWinner(game.board)
	if result then
		endGame(game, result)
		return
	end
	sendGame(game)
	if game.seats[game.turn] == 0 then
		-- The hotel plays: win if it can, block if it must, else the middle.
		task.delay(0.9, function()
			if games[game.item] ~= game or game.over or game.seats[game.turn] ~= 0 then
				return
			end
			local me, pick = game.turn, nil
			for _, who in ipairs({ me, 3 - me }) do
				for _, line in ipairs(GAME_LINES) do
					local mine, free = 0, nil
					for _, c in ipairs(line) do
						if game.board[c] == who then
							mine += 1
						elseif game.board[c] == 0 then
							free = c
						end
					end
					if mine == 2 and free and not pick then
						pick = free
					end
				end
			end
			if not pick and game.board[5] == 0 and math.random() < 0.7 then
				pick = 5
			end
			if not pick then
				local free = {}
				for c = 1, 9 do
					if game.board[c] == 0 then
						table.insert(free, c)
					end
				end
				pick = free[math.random(1, #free)]
			end
			gamePlace(game, pick)
		end)
	end
end

leaveGames = function(userId: number)
	for _, game in pairs(games) do
		if not game.over and table.find(game.seats, userId) then
			endGame(game)
		end
	end
end

function uses.play(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not x or not y then
		notice(player, "notice.noWay")
		return
	end
	if not Staff.on("games") then
		notice(player, "notice.switchedOff")
		return
	end
	walkThen(room, avatar, x, y, function()
		if room.state.items[item.id] ~= item then
			return
		end
		face(room, avatar, item)
		local game = games[item]
		if game and not game.over and os.clock() - game.moved > GAME_IDLE then
			endGame(game)
			game = nil
		end
		if game and not game.over then
			if table.find(game.seats, player.UserId) then
				sendGame(game) -- shows the board again
			elseif game.seats[2] == 0 then
				game.seats[2] = player.UserId -- takes over from the hotel
				game.moved = os.clock()
				sendGame(game)
			else
				notice(player, "notice.gameBusy")
			end
			return
		elseif game then
			return -- just finished: the table clears in a moment
		end
		local new: Game = { room = room, item = item, board = table.create(9, 0), seats = { player.UserId, 0 }, turn = 1, over = false, moved = os.clock() }
		games[item] = new
		setState(room, item, 0)
		sendGame(new)
	end)
end

function uses.talk(player, room, avatar, item)
	if item.type == "concierge" then
		-- Guests talk to the concierge across the desk.
		for _, other in pairs(room.state.items) do
			if other.type == "desk" and math.abs(other.x + 1.5 - item.x) <= 2 then
				item = other
			end
		end
	end
	local front = item.y + 1 -- the desk faces +y
	local x = math.clamp(avatar.x, item.x, item.x + 3)
	walkThen(room, avatar, x, front, function()
		face(room, avatar, item)
		broadcast(room, "talk", { id = item.id })
		local home = homes[player.UserId]
		local profile = PlayerStore.get(player.UserId)
		if profile and (profile.data.tour or 1) == 1 then
			tourTo(player, 2) -- the guide says where the suite is
		elseif home then
			notice(player, "notice.welcome", { n = Hotel.number(home), floor = home.floor })
		end
	end)
end

function uses.read(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if x and y then
		walkThen(room, avatar, x, y, function()
			face(room, avatar, item)
			-- The hotel's news: the season, what is new, and how busy it is.
			local month = tonumber(os.date("!%m")) or 6
			local snow = if Config.SNOW == "auto" then month == 12 or month <= 2 else Config.SNOW == "on"
			remote:FireClient(player, "news", { snow = snow, guests = #Players:GetPlayers() })
		end)
	end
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
			notice(player, "notice.secondBooth")
			return
		end
		local index = table.find(booths, item) or 1
		local target = booths[(index % #booths) + 1]
		if othersTiles(room, avatar.userId)[Pathfinder.key(target.x, target.y)] then
			notice(player, "notice.boothBusy")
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
-- Permission: who may come into a suite
----------------------------------------------------------------------------

type Ring = { ownerId: number, at: number }
local rings: { [number]: Ring } = {} -- visitor -> whose bell they rang
local lastRing: { [number]: number } = {}
local friendCache: { [string]: { at: number, yes: boolean } } = {}

-- Are they Roblox friends? (May yield the first time.)
local function areFriends(visitor: Player, ownerId: number): boolean
	local key = visitor.UserId .. ":" .. ownerId
	local known = friendCache[key]
	if known and os.clock() - known.at < 60 then
		return known.yes
	end
	local ok, yes = pcall(function()
		return visitor:IsFriendsWithAsync(ownerId)
	end)
	friendCache[key] = { at = os.clock(), yes = ok and yes == true }
	return ok and yes == true
end

-- "in", "ring" or "closed" for a suite that isn't theirs.
local function mayEnter(visitor: Player, ownerId: number): string
	local profile = PlayerStore.get(ownerId)
	if not profile then
		return "closed"
	elseif Staff.isClosed(ownerId) then
		return if Founder.is(visitor) then "in" else "closed" -- (the staff closed it for now)
	end
	if require(script.Parent.OpenHouse).of(ownerId) and not Access.isBanned(profile.data.access, visitor.UserId, os.time()) then
		return "in"
	end
	local friends = profile.data.access.mode == "friends" and areFriends(visitor, ownerId)
	return Access.check(profile.data.access, visitor.UserId, friends, os.time())
end

local function endRing(visitorId: number, key: string?)
	local ring = rings[visitorId]
	if not ring then
		return
	end
	rings[visitorId] = nil
	local owner = Players:GetPlayerByUserId(ring.ownerId)
	if owner then
		remote:FireClient(owner, "bellGone", visitorId)
	end
	local visitor = Players:GetPlayerByUserId(visitorId)
	if visitor and key then
		notice(visitor, key)
	end
end

local function ringBell(visitor: Player, owner: Player)
	local now = os.clock()
	local visitorId = visitor.UserId
	if rings[visitorId] and rings[visitorId].ownerId == owner.UserId then
		notice(visitor, "notice.rang", { name = owner.DisplayName })
		return
	end
	if now - (lastRing[visitorId] or -math.huge) < 5 then
		notice(visitor, "notice.ringSlow")
		return
	end
	endRing(visitorId)
	lastRing[visitorId] = now
	local ring = { ownerId = owner.UserId, at = now }
	rings[visitorId] = ring
	remote:FireClient(owner, "bell", { userId = visitorId, name = visitor.DisplayName })
	notice(visitor, "notice.rang", { name = owner.DisplayName })
	task.delay(RING_TIME, function()
		if rings[visitorId] == ring then
			endRing(visitorId, "notice.noAnswer")
		end
	end)
end

-- Hotel Level points for going to see people (filled in with the levels, below).
local countVisit: (guest: Player, hostId: number) -> () = function() end

-- The only way players get to choose a room. The entrance of a suite is
-- always room 1; its other rooms are reached through the doors inside.
local function requestEnter(player: Player, id: string)
	if id == LOBBY_ID or Hotel.floorOf(id) or Venues.get(id) then
		if not enterRoom(player, id, if Venues.get(id) then Hotel.LIFT else nil) then
			notice(player, "notice.notOpen")
		end
		return
	end
	local ownerId = tonumber(string.match(id, "^home:(%-?%d+)"))
	local owner = ownerId and Players:GetPlayerByUserId(ownerId)
	if not ownerId or not owner or not PlayerStore.get(ownerId) then
		notice(player, "notice.notOpen")
		return
	end
	if ownerId ~= player.UserId and not Staff.on("visits") and not Founder.is(player) then
		notice(player, "notice.switchedOff")
		return
	end
	local answer = if ownerId == player.UserId then "in" else mayEnter(player, ownerId)
	if answer == "ring" and Staff.hasMuted(ownerId, player.UserId) then
		notice(player, "notice.rang", { name = owner.DisplayName }) -- (it rings for nobody)
		return
	end
	if answer == "in" then
		endRing(player.UserId)
		if not enterRoom(player, homeId(ownerId)) then
			notice(player, "notice.notOpen")
		else
			countVisit(player, ownerId)
		end
	elseif answer == "ring" then
		ringBell(player, owner)
	else
		notice(player, "notice.closed")
	end
end

-- Puts someone in the hallway, in front of a suite's door.
local function toHallway(player: Player, home: Hotel.Home?)
	if not home or not enterRoom(player, Hotel.hallId(home.floor), home.spot) then
		enterRoom(player, LOBBY_ID)
	end
end

----------------------------------------------------------------------------
-- Coins
----------------------------------------------------------------------------

local function sendWallet(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if profile then
		local level, into, need = Levels.at(profile.data.xp or 0)
		remote:FireClient(player, "wallet", { coins = profile.data.coins, credits = profile.data.credits, founder = Founder.is(player), level = level, into = into, need = need })
	end
end

-- Hotel Level points. Every level reached pays Monies, and some bring a
-- piece of furniture that can't be bought.
-- Opens a crate for nothing and shows what came out (filled in below, once
-- crates exist).
local freeCrate: (player: Player, crateId: string) -> () = function() end

local function giveXp(player: Player, amount: number)
	local profile = PlayerStore.get(player.UserId)
	if not profile or amount <= 0 then
		return
	end
	local before = Levels.at(profile.data.xp or 0)
	profile.data.xp = (profile.data.xp or 0) + amount
	profile.dirty = true
	require(script.Parent.Season).add(player, amount)
	local now = Levels.at(profile.data.xp)
	local earned = 0
	for level = before + 1, now do
		local monies = Levels.monies(level)
		profile.data.coins += monies
		earned += monies
		local got = Levels.pieces(level)
		for _, typeId in ipairs(got) do
			table.insert(profile.data.stored, typeId)
		end
		remote:FireClient(player, "levelUp", { level = level, monies = monies, pieces = got })
		task.defer(function()
			freeCrate(player, Levels.crate(level))
		end)
	end
	if now > before then
		sendBag(player)
		Robux.bonus(player, earned)
	end
	sendWallet(player)
end

-- The first visit of a day: points, a stamp on the stay card, and Monies that
-- grow over the first seven visits and then stay there.
local function dailyVisit(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return
	end
	local today = os.time() // 86400
	if profile.data.day == today then
		return
	end
	-- Every day counts, and days away cost nothing. (Saves from before the
	-- stay card carry on from the row of days they had.)
	local data = profile.data :: any
	local before = if type(data.stay) == "number" and data.stay >= 0 then data.stay else data.streak or 0
	local stay = math.floor(before) + 1
	data.stay, data.day = stay, today
	local monies = Levels.DAILY_MONIES[math.min(stay, #Levels.DAILY_MONIES)]
	profile.data.coins += monies
	profile.dirty = true
	local week = stay % 7 == 0
	remote:FireClient(player, "daily", { stay = stay, monies = monies })
	Robux.bonus(player, monies)
	Daily.send(player)
	if week then
		task.delay(3.5, function() -- (the stamp comes down first)
			freeCrate(player, Levels.WEEK_CRATE)
		end)
	end
	giveXp(player, Levels.XP.daily)
end

-- Beating a person at the game table: points, but not over and over
-- against the same one.
local lastWin: { [string]: number } = {}
gameWon = function(winner: Player, loser: number)
	local key = winner.UserId .. ">" .. loser
	if loser ~= 0 and os.clock() - (lastWin[key] or -math.huge) > 300 then
		lastWin[key] = os.clock()
		giveXp(winner, Levels.XP.game)
	end
end

----------------------------------------------------------------------------
-- Lobby life: now and then the hotel leaves a present in the lobby. Everyone
-- in the hotel hears about it, and each person can open it once.
----------------------------------------------------------------------------

local GIFT_FIRST, GIFT_EVERY, GIFT_STAYS = 120, 480, 240 -- seconds
local GIFT_MONIES, GIFT_XP = { 40, 80 }, 10
local GIFT_SPOTS = { { 8, 7 }, { 10, 8 }, { 16, 6 }, { 11, 13 }, { 16, 13 }, { 9, 13 }, { 17, 8 }, { 15, 8 } }
local giftItem: RoomRules.Item? = nil
local giftOpened: { [number]: boolean } = {}
local giftAt = os.clock() + GIFT_FIRST -- when the next one comes
local giftPlace = LOBBY_ID -- where it lands: the lobby, then a public floor, and so on

-- Everybody can see when and where the next gift comes, so they can be there.
local function sendGiftClock(player: Player?)
	local data = { wait = math.max(0, giftAt - os.clock()), out = giftItem ~= nil, place = giftPlace }
	if player then
		remote:FireClient(player, "giftClock", data)
	else
		remote:FireAllClients("giftClock", data)
	end
end

local function clearGift()
	local room, item = rooms[giftPlace], giftItem
	giftItem = nil
	if room and item and room.state.items[item.id] == item then
		room.state.items[item.id] = nil
		if room.models[item.id] then
			room.models[item.id]:Destroy()
			room.models[item.id] = nil
		end
		broadcast(room, "itemRemove", item.id)
	end
	if room and (room :: any).keep then
		(room :: any).keep = nil
		maybeUnload(room)
	end
	sendGiftClock()
end

-- Leaves a present (false if the place is too full).
local function dropGift(): boolean
	local room = getRoom(giftPlace)
	if not room or giftItem then
		return false
	end
	local spots = GIFT_SPOTS
	if giftPlace ~= LOBBY_ID then
		-- On a public floor: any free tile level with the elevator, not right at it.
		spots = {}
		local grid = room.state.grid
		local doorX, doorY = grid.door.x, grid.door.y
		RoomGrid.forEachTile(grid, function(x, y)
			if RoomGrid.height(grid, x, y) == RoomGrid.height(grid, doorX, doorY) and math.abs(x - doorX) + math.abs(y - doorY) > 3 and not RoomRules.itemAt(room.state, x, y) then
				table.insert(spots, { x, y })
			end
		end)
		if #spots == 0 then
			return false
		end
	end
	local start = math.random(1, #spots)
	for i = 0, #spots - 1 do
		local spot = spots[(start + i - 1) % #spots + 1]
		local taken = false
		for _, avatar in pairs(room.state.avatars) do
			taken = taken or (avatar.x == spot[1] and avatar.y == spot[2])
		end
		local item = not taken and addItem(room, "giftbox", spot[1], spot[2], 0)
		if item then
			giftItem = item
			giftOpened = {}
			if giftPlace ~= LOBBY_ID then
				(room :: any).keep = true -- (the floor stays open while the gift is on it)
			end
			broadcast(room, "itemAdd", item)
			if giftPlace == LOBBY_ID then
				-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
				conciergeDoes("cheer")
			end
			for _, player in ipairs(Players:GetPlayers()) do
				remote:FireClient(player, "gift", { here = avatarRoom[player.UserId] == room, place = giftPlace })
			end
			sendGiftClock()
			task.delay(GIFT_STAYS, function()
				if giftItem == item then
					clearGift()
				end
			end)
			return true
		end
	end
	return false
end

-- The lobby's wishing fountain: toss a coin (it costs nothing), get a kind
-- fortune. The first wish of the day also gives a few level points.
function uses.wish(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not (x and y) then
		return
	end
	walkThen(room, avatar, x, y, function()
		face(room, avatar, item)
		local profile = PlayerStore.get(player.UserId)
		if not profile then
			return
		end
		local data = profile.data :: any
		local day = os.time() // 86400
		local first = data.wishDay ~= day
		if first then
			data.wishDay = day
			profile.dirty = true
			giveXp(player, Levels.XP.wish)
		end
		Daily.count(player, "wish")
		-- One fortune per player per day, so it feels like theirs.
		local fortune = Random.new(player.UserId + day * 7919):NextInteger(1, WISHES)
		for userId in pairs(room.state.avatars) do
			local other = Players:GetPlayerByUserId(userId)
			if other then
				remote:FireClient(other, "wish", { id = item.id, mine = other == player, n = fortune, xp = if first then Levels.XP.wish else nil })
			end
		end
	end)
end

function uses.gift(player, room, avatar, item)
	local x, y = tileNextTo(room, avatar, item)
	if not x or not y then
		notice(player, "notice.noWay")
		return
	end
	walkThen(room, avatar, x, y, function()
		if giftItem ~= item then
			return -- it has gone
		end
		face(room, avatar, item)
		local profile = PlayerStore.get(player.UserId)
		if not profile then
			return
		end
		if giftOpened[player.UserId] then
			notice(player, "notice.giftDone")
			return
		end
		giftOpened[player.UserId] = true
		local monies = math.random(GIFT_MONIES[1], GIFT_MONIES[2])
		profile.data.coins += monies
		profile.dirty = true
		remote:FireClient(player, "giftOpen", { monies = monies, id = item.id })
		Robux.bonus(player, monies)
		giveXp(player, GIFT_XP)
		Daily.count(player, "gift")
	end)
end

task.spawn(function()
	task.wait(GIFT_FIRST)
	while true do
		if #Players:GetPlayers() > 0 and Staff.on("gifts") then
			dropGift()
		end
		task.wait(GIFT_STAYS + 1) -- (it has gone before the next place is told)
		giftPlace = if giftPlace == LOBBY_ID then Venues.LIST[math.random(1, #Venues.LIST)].id else LOBBY_ID
		giftAt = os.clock() + GIFT_EVERY - GIFT_STAYS - 1
		sendGiftClock()
		task.wait(GIFT_EVERY - GIFT_STAYS - 1)
	end
end)

tourReward = function(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if profile then
		profile.data.coins += TOUR_MONIES
		remote:FireClient(player, "tourDone", { monies = TOUR_MONIES })
		Robux.bonus(player, TOUR_MONIES)
		giveXp(player, TOUR_XP)
		task.defer(function()
			freeCrate(player, TOUR_CRATE)
		end)
	end
end

-- Going to see people, and having them over, counts once per pair per visit
-- to the hotel.
local met: { [string]: boolean } = {}
countVisit = function(guest: Player, hostId: number)
	local key = guest.UserId .. ">" .. hostId
	if guest.UserId == hostId or met[key] then
		return
	end
	met[key] = true
	Hosting.visited(guest, hostId)
	Daily.count(guest, "visit")
	giveXp(guest, Levels.XP.visit)
	local host = Players:GetPlayerByUserId(hostId)
	if host then
		giveXp(host, Levels.XP.host)
	end
end

local function giveCoins(player: Player, amount: number)
	local profile = PlayerStore.get(player.UserId)
	if profile then
		profile.data.coins += amount
		profile.dirty = true
		sendWallet(player)
		Robux.bonus(player, amount)
	end
end

-- A few Coins for hanging out: double with company, nothing when idle.
local PAY_EVERY, PAY = 5 * 60, 40
task.spawn(function()
	local played: { [Player]: number } = {}
	while true do
		task.wait(10)
		for player in pairs(played) do
			if player.Parent ~= Players then
				played[player] = nil
			end
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local room = avatarRoom[player.UserId]
			if room and PlayerStore.get(player.UserId) and os.clock() - (lastActive[player.UserId] or 0) < PAY_EVERY then
				played[player] = (played[player] or 0) + 10
				if played[player] >= PAY_EVERY then
					played[player] = 0
					local amount = if countOf(room.state.avatars) >= 3 then PAY * 2 else PAY
					giveCoins(player, amount)
					giveXp(player, if amount > PAY then Levels.XP.minutes * 2 else Levels.XP.minutes)
					notice(player, "notice.earned", { n = amount })
					Daily.count(player, "time")
				end
			end
		end
	end
end)

----------------------------------------------------------------------------
-- Growing a suite
----------------------------------------------------------------------------

-- Rebuilds a room after its shape or doors changed. dx, dy = how far the
-- tiles moved on the grid; nothing moves in the world.
local function reshape(room: Room, suite: Suites.Suite, dx: number, dy: number)
	local data = room.data :: Suites.RoomData
	local origin = World3D.originOf(room.state.grid) - Vector3.new(dx, 0, dy) * World3D.TILE
	room.layout = Suites.layout(suite, data)
	local grid = RoomGrid.fromLayout(room.layout)
	grid.origin = origin
	room.state.grid = grid
	for _, item in pairs(room.state.items) do
		item.x += dx
		item.y += dy
	end
	for userId, theirs in pairs(avatarRoom) do
		local avatar = theirs == room and (room.state.avatars[userId] or away[userId])
		if avatar then
			avatar.x += dx
			avatar.y += dy
			local walker = walkers[userId]
			if walker then
				walker.path, walker.onArrive = {}, nil
			end
		end
	end
	local old = room.folder:FindFirstChild("Room")
	if old then
		old:Destroy()
	end
	World3D.buildRoom(grid).Parent = room.folder
	for userId, theirs in pairs(avatarRoom) do
		local player = theirs == room and Players:GetPlayerByUserId(userId)
		if player then
			sendSnapshot(player, room)
		end
	end
end

-- Takes the Coins if there are enough. Never yields, so nothing can happen
-- between paying and getting what was paid for.
local function pay(player: Player, profile: PlayerStore.Profile, price: number): boolean
	if profile.data.coins < price then
		notice(player, "notice.needCoins", { n = price - profile.data.coins })
		return false
	end
	profile.data.coins -= price
	profile.dirty = true
	return true
end

-- The player's own room they're standing in (or editing), and their save.
local function mySuite(player: Player): (Room?, PlayerStore.Profile?)
	local room = avatarRoom[player.UserId]
	local profile = PlayerStore.get(player.UserId)
	if room and profile and room.data and room.ownerId == player.UserId then
		return room, profile
	end
	return nil, nil
end

----------------------------------------------------------------------------
-- Requests from players
----------------------------------------------------------------------------

local actions = {}

-- A panel's one-line hint was shown: remember it, so it never shows again.
local HINTS = { tasks = true, level = true, book = true, top = true, places = true, lounge = true, shop = true, edit = true, stuckPlace = true, stuckEdit = true, stuckLounge = true }
function actions.hint(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if profile and type(data) == "table" and type(data.id) == "string" and HINTS[data.id] then
		profile.data.hints = profile.data.hints or {}
		if not profile.data.hints[data.id] then
			profile.data.hints[data.id] = true
			profile.dirty = true
		end
	end
end

-- Floor tiles: add or take away everything between two corners, at a level
-- (sunken, normal or raised). Adding costs Monies; taking away gives the
-- same Monies back, so trying a shape never costs anything.
function actions.tiles(player: Player, data: any)
	local room, profile = mySuite(player)
	if not room or not profile or type(data) ~= "table" or type(data.mode) ~= "string" then
		return
	end
	if not (isInt(data.x0) and isInt(data.y0) and isInt(data.x1) and isInt(data.y1)) then
		return
	end
	local roomData = room.data :: Suites.RoomData
	local function blocked(x: number, y: number): boolean
		return RoomRules.itemAt(room.state, x, y) ~= nil or RoomRules.avatarOn(room.state, x, y)
	end
	local why, edit = Suites.editTiles(roomData, data.mode, data.x0, data.y0, data.x1, data.y1, if isInt(data.level) then data.level else 0, blocked)
	if why or not edit then
		notice(player, why or "notice.cantDo")
		return
	end
	local count = Suites.count(roomData)
	local refund = Pricing.tiles(count - edit.removed, edit.removed)
	if edit.added > 0 and not pay(player, profile, Pricing.tiles(count, edit.added)) then
		return
	end
	profile.data.coins += refund
	profile.dirty = true
	flushRoom(room)
	Suites.applyTiles(roomData, edit)
	reshape(room, profile.data.suite, edit.dx, edit.dy)
	sendWallet(player)
	if edit.removed > 0 then
		notice(player, "notice.tilesRemoved", { n = refund })
	elseif edit.added > 0 then
		notice(player, "notice.tilesAdded")
	end
	task.spawn(PlayerStore.save, profile)
end

-- A door from the bag goes on a wall. Behind it is a room: one that was
-- saved when its door was taken away, or else a new empty one.
function actions.addRoom(player: Player, data: any)
	local room, profile = mySuite(player)
	if not room or not profile or not away[player.UserId] or type(data) ~= "table" or type(data.kind) ~= "string" then
		return
	end
	local suite, roomData = profile.data.suite, room.data :: Suites.RoomData
	local slot = table.find(profile.data.stored, "door")
	if not slot then
		notice(player, "notice.noDoor")
		return
	end
	local function blocked(x: number, y: number): boolean
		return RoomRules.itemAt(room.state, x, y) ~= nil
	end
	-- The owner picks the spot, in any of the four sides.
	local wall, x, y = data.wall, data.x, data.y
	local whyNot = Suites.whyNoDoor(suite, roomData, wall, x, y, blocked)
	if whyNot then
		notice(player, whyNot)
		return
	end
	local waiting = Suites.waiting(suite, roomData, wall)
	if waiting then
		-- It may bring rooms of its own back with it.
		waiting.closed = nil
		local after = Suites.openCount(suite)
		waiting.closed = wall
		if after > Robux.limit(player.UserId, "rooms") then
			notice(player, "notice.maxRooms")
			return
		end
	else
		local why = Suites.whyNoRoom(suite, roomData, data.kind, Robux.limit(player.UserId, "rooms"))
		if why then
			notice(player, why)
			return
		end
	end
	table.remove(profile.data.stored, slot)
	profile.dirty = true
	flushRoom(room)
	if waiting then
		Suites.reopen(roomData, waiting, wall, x, y)
	else
		Suites.addRoom(suite, roomData, data.kind, wall, x, y)
	end
	reshape(room, suite, 0, 0)
	notice(player, if waiting then "notice.roomBack" else "notice.newRoom")
	if not waiting then
		giveXp(player, Levels.XP.room)
	end
	task.spawn(PlayerStore.save, profile)
end

-- Takes a door off the wall and back into the bag. The room behind it is
-- kept as it is, and comes back when a door is put in this room again.
function actions.removeDoor(player: Player, data: any)
	local room, profile = mySuite(player)
	if not room or not profile or not away[player.UserId] or type(data) ~= "table" or not (isInt(data.x) and isInt(data.y)) then
		return
	end
	local suite, roomData = profile.data.suite, room.data :: Suites.RoomData
	flushRoom(room)
	if not Suites.closeDoor(suite, roomData, data.x, data.y) then
		notice(player, "notice.doorStays")
		return
	end
	table.insert(profile.data.stored, "door")
	profile.dirty = true
	-- Anybody in the rooms behind it comes out first.
	for userId, theirs in pairs(table.clone(avatarRoom)) do
		if theirs ~= room and theirs.ownerId == player.UserId and theirs.data and not Suites.isOpen(suite, theirs.data) then
			local guest = Players:GetPlayerByUserId(userId)
			if guest then
				enterRoom(guest, room.id)
			end
		end
	end
	reshape(room, suite, 0, 0)
	notice(player, "notice.doorTaken")
	task.spawn(PlayerStore.save, profile)
end

-- The elevator's panel: the lobby, your own floor, the floors of people who
-- are here now, and any other floor by typing its number.
local function sendLift(player: Player, room: Room)
	local here, home = Hotel.floorOf(room.id), homes[player.UserId]
	local names: { [number]: { string } } = {}
	for userId, theirs in pairs(homes) do
		local other = userId ~= player.UserId and Players:GetPlayerByUserId(userId)
		if other then
			names[theirs.floor] = names[theirs.floor] or {}
			table.insert(names[theirs.floor], other.DisplayName)
		end
	end
	local floors = {}
	for floor, who in pairs(names) do
		if not home or floor ~= home.floor then
			table.insert(floors, { floor = floor, names = who })
		end
	end
	table.sort(floors, function(a, b)
		return a.floor < b.floor
	end)
	remote:FireClient(player, "liftPanel", {
		venues = Floors.list(room.id),
		here = here,
		top = Hotel.topFloor(PlayerStore.suites),
		mine = home and home.floor,
		floors = floors,
	})
end

-- Pick a floor: you are there at once, just outside its elevator. Only works
-- while standing at an elevator.
function actions.lift(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local avatar = room and room.state.avatars[player.UserId]
	if not room or not avatar or type(data) ~= "table" or not (isInt(data.floor) or Venues.get(data.venue)) then
		return
	end
	local near = false
	for _, door in ipairs(room.state.grid.doors) do
		if door.kind == "lift" and math.max(math.abs(door.x - avatar.x), math.abs(door.y - avatar.y)) <= 1 then
			near = true
		end
	end
	if not near then
		return
	end
	if data.venue then
		enterRoom(player, data.venue, Hotel.LIFT)
		return
	end
	if Hotel.floorOf(room.id) == data.floor then
		return
	end
	if data.floor < 0 or data.floor > Hotel.topFloor(PlayerStore.suites) then
		notice(player, "notice.noFloor", { n = Hotel.topFloor(PlayerStore.suites) })
		return
	end
	enterRoom(player, if data.floor == 0 then LOBBY_ID else Hotel.hallId(data.floor), Hotel.LIFT)
end

-- Walk to a door and go through it.
function actions.door(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local avatar = room and room.state.avatars[player.UserId]
	if not room or not avatar or type(data) ~= "table" or not (isInt(data.x) and isInt(data.y)) then
		return
	end
	local door = RoomGrid.doorAt(room.state.grid, data.x, data.y)
	if not door then
		return
	end
	-- Someone standing in the doorway doesn't block it: go next to them.
	local x, y = door.x, door.y
	local others = othersTiles(room, player.UserId)
	if others[Pathfinder.key(x, y)] then
		for _, side in ipairs({ { 1, 0 }, { 0, 1 }, { 0, -1 }, { -1, 0 }, { 1, 1 } }) do
			local nx, ny = door.x + side[1], door.y + side[2]
			if not others[Pathfinder.key(nx, ny)] and RoomRules.isWalkable(room.state, nx, ny) then
				x, y = nx, ny
				break
			end
		end
	end
	walkThen(room, avatar, x, y, function()
		if avatarRoom[player.UserId] ~= room or math.max(math.abs(avatar.x - x), math.abs(avatar.y - y)) > 1 then
			return
		end
		if door.kind == "lift" then
			sendLift(player, room)
		elseif door.kind == "lobby" then
			enterRoom(player, LOBBY_ID, 2)
		elseif door.kind == "street" then
			notice(player, "notice.street")
		elseif door.kind == "suite" then
			local floor = Hotel.floorOf(room.id)
			for userId, home in pairs(homes) do
				if home.floor == floor and home.spot == door.to then
					requestEnter(player, homeId(userId))
					return
				end
			end
			local index = Hotel.indexOf({ floor = floor or 1, spot = door.to })
			notice(player, if index <= PlayerStore.suites then "notice.away" else "notice.empty")
		elseif door.to == Suites.OUT then
			toHallway(player, room.ownerId and homes[room.ownerId])
		elseif room.ownerId and room.data then
			enterRoom(player, homeId(room.ownerId, door.to), room.data.id)
		end
	end)
end

-- Everything the "My suite" window shows.
local nameCache: { [number]: string } = {}
local function nameOf(userId: number): string
	local here = Players:GetPlayerByUserId(userId)
	if here then
		return here.DisplayName
	end
	if not nameCache[userId] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not ok then
			return tostring(userId)
		end
		nameCache[userId] = name
	end
	return nameCache[userId]
end

function actions.suite(player: Player)
	task.spawn(function()
		local room, profile = mySuite(player)
		if not room or not profile then
			return
		end
		local people = {}
		local now = os.time()
		for id in pairs(profile.data.access.passes) do
			table.insert(people, { userId = tonumber(id), kind = "pass" })
		end
		for id in pairs(profile.data.access.bans) do
			if Access.isBanned(profile.data.access, tonumber(id) :: number, now) then
				table.insert(people, { userId = tonumber(id), kind = "ban" })
			else
				profile.data.access.bans[id] = nil
			end
		end
		for _, person in ipairs(people) do
			(person :: any).name = nameOf(person.userId :: number)
		end
		if player.Parent ~= Players then
			return
		end
		local data = room.data :: Suites.RoomData
		local w, d = Suites.size(data)
		local idea, left = require(script.Parent.OpenHouse).of(player.UserId)
		remote:FireClient(player, "suite", {
			open = if idea then { idea = idea, minutes = math.ceil(left / 60) } else nil,
			mayOpen = Staff.on("hosting") and not Staff.isClosed(player.UserId) and avatarRoom[player.UserId] ~= nil and avatarRoom[player.UserId].ownerId == player.UserId,
			width = w,
			depth = d,
			steps = data.steps,
			rooms = Suites.openCount(profile.data.suite),
			floor = data.floor,
			mode = profile.data.access.mode,
			people = people,
		})
	end)
end

function actions.setMode(player: Player, data: any)
	local _, profile = mySuite(player)
	if profile and type(data) == "table" and table.find(Access.MODES, data.mode) then
		profile.data.access.mode = data.mode
		paintDoorOf(player.UserId)
		profile.dirty = true
		actions.suite(player)
	end
end

-- The owner's answer to the bell: "in", "always" or "no".
function actions.answer(player: Player, data: any)
	if type(data) ~= "table" or not isId(data.userId) then
		return
	end
	local ring = rings[data.userId]
	local visitor = Players:GetPlayerByUserId(data.userId)
	local profile = PlayerStore.get(player.UserId)
	if not ring or ring.ownerId ~= player.UserId or not visitor or not profile then
		return -- nobody there (any more): an owner can't pull people in
	end
	if data.reply == "in" or data.reply == "always" then
		endRing(visitor.UserId)
		if data.reply == "always" then
			if Access.givePass(profile.data.access, visitor.UserId) then
				profile.dirty = true
				notice(visitor, "notice.gotPass", { name = player.DisplayName })
			else
				notice(player, "notice.passesFull")
			end
		end
		if enterRoom(visitor, homeId(player.UserId)) then
			countVisit(visitor, player.UserId)
		end
	else
		endRing(visitor.UserId, "notice.saidNo")
	end
end

-- Sends a guest out of your suite; ban = "hour", "day" or "forever"
-- keeps them out.
local BAN_SECONDS = { hour = 3600, day = 24 * 3600 }
function actions.sendOut(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if not profile or type(data) ~= "table" or not isId(data.userId) or data.userId == player.UserId then
		return
	end
	local room = avatarRoom[data.userId]
	local guest = Players:GetPlayerByUserId(data.userId)
	if not guest or not room or room.ownerId ~= player.UserId then
		return
	end
	if data.ban == "forever" or BAN_SECONDS[data.ban] then
		Access.ban(profile.data.access, guest.UserId, BAN_SECONDS[data.ban], os.time())
		profile.dirty = true
	end
	toHallway(guest, homes[player.UserId])
	notice(guest, "notice.sentOut")
end

-- Takes back a pass, or lifts a ban.
function actions.forget(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if profile and type(data) == "table" and isId(data.userId) then
		Access.takePass(profile.data.access, data.userId)
		Access.unban(profile.data.access, data.userId)
		profile.dirty = true
		actions.suite(player)
	end
end

-- The founder's powers (server/Founder says who that is). More can be added
-- here; every one starts from the same check.
local founderPowers: { [string]: (player: Player, profile: PlayerStore.Profile, data: any) -> () } = {}

-- Monies or Habloxs out of thin air.
function founderPowers.money(player, profile, data)
	local amount = data.amount
	if not isInt(amount) or amount < 1 or amount > Founder.MAX_MONEY then
		return
	end
	-- Never past what a number holds exactly.
	local TOP = 9000000000000
	if data.kind == "habloxs" then
		profile.data.credits = math.min(profile.data.credits + amount, TOP)
	else
		profile.data.coins = math.min(profile.data.coins + amount, TOP)
	end
	profile.dirty = true
	sendWallet(player)
end

-- Leaves a present right now.
function founderPowers.gift(player)
	clearGift()
	if not dropGift() then
		notice(player, "notice.cantPlace")
	end
end

-- The backups of a player (by user id; yours if none is given).
function founderPowers.backups(player, _, data)
	local userId = if isInt(data.userId) then data.userId else player.UserId
	remote:FireClient(player, "backups", { userId = userId, list = PlayerStore.backups(userId) })
end

-- Puts one of those backups back. Somebody who is playing here is sent out,
-- and has the old save when they come back in.
function founderPowers.restore(player, _, data)
	local userId = if isInt(data.userId) then data.userId else player.UserId
	local slot = if data.slot == "undo" then "undo" elseif isInt(data.slot) and data.slot >= 0 and data.slot <= 6 then data.slot else nil
	if slot == nil then
		return
	end
	local result = PlayerStore.restore(userId, slot)
	remote:FireClient(player, "restored", { userId = userId, result = result })
	local target = Players:GetPlayerByUserId(userId)
	if result == "online" and target then
		target:Kick("Your lounge was put back to an earlier save. Please join again.")
	end
end

-- Starts the first-visit guide again.
function founderPowers.tour(player, profile)
	profile.data.tour = 1
	local data = profile.data :: any
	data.pass, data.passPrize = nil, nil -- (the Hotel Passport starts again too)
	profile.dirty = true
	sendTour(player)
end

-- Hotel Level points, to try the rewards.
function founderPowers.xp(player, _profile, data)
	if isInt(data.amount) and data.amount >= 1 and data.amount <= 100000 then
		giveXp(player, data.amount)
	end
end

-- Furniture straight into the bag.
function founderPowers.item(player, profile, data)
	local def = type(data.type) == "string" and Furniture.defs[data.type]
	local count = if isInt(data.count) then data.count else 1
	if not def or def.hotel or (def.special and def.id ~= "door") or count < 1 or count > Founder.MAX_ITEMS then
		return
	end
	local finish = if type(data.finish) == "string" and Rarity.FINISH[data.finish] then data.finish else nil
	local code = if def.id == "door" then "door" else Rarity.code(def.id, finish, nil)
	for _ = 1, count do
		table.insert(profile.data.stored, code)
	end
	profile.dirty = true
	local have = 0
	for _, other in ipairs(profile.data.stored) do
		if other == code then
			have += 1
		end
	end
	sendBag(player)
	notice(player, "notice.founderItem", { name = if def.id == "door" then def.name else Rarity.title(def.id, finish, nil), n = have })
end

function actions.founder(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if not profile or type(data) ~= "table" or not Founder.is(player) then
		return
	end
	local power = type(data.power) == "string" and founderPowers[data.power]
	if power then
		power(player, profile, data)
	end
end

function actions.hello(player: Player)
	local room = avatarRoom[player.UserId]
	if room then
		sendSnapshot(player, room)
	end
	sendWallet(player)
	if Staff.on("gifts") then
		sendGiftClock(player)
	end
	sendTour(player)
end

-- "Skip" on the guide: it goes away for good, without the reward.
function actions.tourSkip(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if profile and (profile.data.tour or 1) < TOUR_DONE then
		profile.data.tour = TOUR_DONE
		profile.dirty = true
		sendTour(player)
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
		notice(player, "notice.onlyOwner")
		return nil
	end
	return room
end

-- The same, but only while they are in edit mode.
local function editableRoom(player: Player): Room?
	return if away[player.UserId] then ownRoom(player) else nil
end

-- Moving and turning is also open to the guests the host asked to help
-- (server/Helping). Everything else goes through editableRoom.
local function arrangeRoom(player: Player): Room?
	local room = avatarRoom[player.UserId]
	if room and away[player.UserId] and require(script.Parent.Helping).may(player, room) then
		return room
	end
	return editableRoom(player)
end

function actions.edit(player: Player, data: any)
	if type(data) ~= "table" then
		return
	end
	if data.on == true then
		local here = avatarRoom[player.UserId]
		local room = if here and require(script.Parent.Helping).may(player, here) then here else ownRoom(player)
		if room then
			startEditing(player, room)
		end
	elseif avatarRoom[player.UserId] then
		stopEditing(player, avatarRoom[player.UserId])
	end
end

-- Undo: for every change to the furniture, how to take it back. Kept while
-- the player stays in edit mode in this room (the list itself is declared
-- above stopEditing, which empties it).
-- Taking a step back remembers how to do it again (redo); a fresh change
-- forgets the steps that could have been done again.
local function remember(player: Player, entry: any)
	local userId = player.UserId
	local stacks = if replaying == "undo" then redoStack else undoStack
	local stack = stacks[userId] or {}
	stacks[userId] = stack
	table.insert(stack, entry)
	if #stack > 30 then
		table.remove(stack, 1)
	end
	if not replaying then
		redoStack[userId] = nil
	end
	remote:FireClient(player, "undo", #(undoStack[userId] or {}), #(redoStack[userId] or {}))
end

function actions.place(player: Player, data: any)
	if type(data) ~= "table" or not (isInt(data.x) and isInt(data.y) and isInt(data.rot)) then
		return
	end
	-- Only what is in the bag can be placed, and it leaves the bag.
	local typeId, finish, serial, tint = Rarity.parse(data.code)
	local room = editableRoom(player)
	local profile = PlayerStore.get(player.UserId)
	local slot = profile and table.find(profile.data.stored, data.code)
	if not room or not room.data or not profile or not typeId or not slot then
		return
	end
	if countOf(room.state.items) >= Robux.limit(player.UserId, "furniture") then
		notice(player, "notice.roomFull")
		return
	end
	local item = addItem(room, typeId, data.x, data.y, data.rot, nil, finish, serial, tint)
	if item then
		table.remove(profile.data.stored, slot)
		profile.dirty = true
		sendBag(player)
		paintDoorOf(player.UserId)
		touch(room)
		broadcast(room, "itemAdd", item)
		refreshSeated(room)
		if replaying then
			-- It has a new number now: older steps must find it again.
			for _, stack in ipairs({ undoStack[player.UserId] or {}, redoStack[player.UserId] or {} }) do
				for _, entry in ipairs(stack) do
					if entry.id == data.was then
						entry.id = item.id
					end
				end
			end
		end
		remember(player, { kind = "pickup", id = item.id })
		tourTo(player, 6, 5)
		if not replaying then
			Daily.count(player, "place")
		end
	else
		notice(player, "notice.cantPlace")
	end
end

local function itemFrom(room: Room, data: any): RoomRules.Item?
	if type(data) == "table" and isInt(data.id) then
		return room.state.items[data.id]
	end
	return nil
end

-- A piece changed: rebuild it and tell the room. Whatever stood on a piece
-- that moved away drops down, and people sit or stand as fits the new room.
local function itemChanged(room: Room, item: RoomRules.Item?)
	local changed = RoomRules.settle(room.state)
	if item and not table.find(changed, item) then
		table.insert(changed, item)
	end
	for _, other in ipairs(changed) do
		buildItemModel(room, other)
		broadcast(room, "itemUpdate", other)
	end
	touch(room)
	refreshSeated(room)
end

-- Puts a piece somewhere else in the room (and maybe turns it).
function actions.move(player: Player, data: any)
	local room = arrangeRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item or not (isInt(data.x) and isInt(data.y) and isInt(data.rot)) then
		return
	end
	local def = Furniture.defs[item.type]
	local ok, _, z = RoomRules.canPlace(room.state, def, data.x, data.y, data.rot, item.id)
	if not ok then
		notice(player, "notice.cantPlace")
		broadcast(room, "itemUpdate", item) -- so the piece shows where it still is
		return
	end
	remember(player, { kind = "move", id = item.id, x = item.x, y = item.y, rot = item.rot })
	require(script.Parent.Helping).before(player, room, item)
	item.x, item.y, item.rot, item.z = data.x, data.y, data.rot, z or 0
	item.nx, item.ny = nil, nil -- a moved piece starts in the middle of its new tile
	itemChanged(room, item)
end

function actions.rotate(player: Player, data: any)
	local room = arrangeRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item then
		return
	end
	local def = Furniture.defs[item.type]
	local rot = item.rot
	for _ = 1, #def.rotations do
		rot = Furniture.nextRotation(def, rot)
		if rot == item.rot then
			return
		end
		local ok, _, z = RoomRules.canPlace(room.state, def, item.x, item.y, rot, item.id)
		if ok then
			remember(player, { kind = "move", id = item.id, x = item.x, y = item.y, rot = item.rot })
			require(script.Parent.Helping).before(player, room, item)
			item.rot, item.z = rot, z or 0
			itemChanged(room, item)
			return
		end
	end
end

require(script.Parent.Helping).install(actions, {
	remote = remote,
	roomOf = function(userId: number): Room?
		return avatarRoom[userId]
	end,
	stopEditing = stopEditing,
	-- Puts a piece back where it was, if that place is free.
	putAt = function(room: Room, item: RoomRules.Item, at: any): boolean
		local ok, _, z = RoomRules.canPlace(room.state, Furniture.defs[item.type], at.x, at.y, at.rot, item.id)
		if ok then
			item.x, item.y, item.rot, item.z, item.nx, item.ny = at.x, at.y, at.rot, z or 0, at.nx, at.ny
			itemChanged(room, item)
		end
		return ok
	end,
})

-- Nudges a small piece a quarter of a tile off the middle of its tile. Only
-- how it looks changes: the piece still belongs to the same tile.
function actions.nudge(player: Player, data: any)
	local room = arrangeRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item or not Furniture.nudges(Furniture.defs[item.type]) then
		return
	end
	local dx, dy = data.dx, data.dy
	if (dx ~= 1 and dx ~= -1 and dx ~= 0) or (dy ~= 1 and dy ~= -1 and dy ~= 0) then
		return
	end
	local nx = math.clamp((item.nx or 0) + dx, -1, 1)
	local ny = math.clamp((item.ny or 0) + dy, -1, 1)
	if nx == (item.nx or 0) and ny == (item.ny or 0) then
		return
	end
	require(script.Parent.Helping).before(player, room, item)
	item.nx, item.ny = if nx ~= 0 then nx else nil, if ny ~= 0 then ny else nil
	itemChanged(room, item)
end

function actions.pickup(player: Player, data: any)
	local room = editableRoom(player)
	local item = room and itemFrom(room, data)
	if not room or not item then
		return
	end
	room.state.items[item.id] = nil
	if games[item] then
		endGame(games[item])
		games[item] = nil
	end
	if room.models[item.id] then
		room.models[item.id]:Destroy()
		room.models[item.id] = nil
	end
	broadcast(room, "itemRemove", item.id)
	itemChanged(room, nil)
	-- Back into the bag.
	local profile = PlayerStore.get(player.UserId)
	if profile and room.data and Rarity.ownable(item.type) then
		local code = Rarity.code(item.type, item.finish, item.serial, item.tint)
		table.insert(profile.data.stored, code)
		profile.dirty = true
		sendBag(player)
		paintDoorOf(player.UserId)
		remember(player, { kind = "place", id = item.id, code = code, x = item.x, y = item.y, rot = item.rot })
	end
end

-- Gives the main part of a styled piece another colour. A small price,
-- so a room can be made your own without it being free of thought.
function actions.tint(player: Player, data: any)
	local room = editableRoom(player)
	local item = room and itemFrom(room, data)
	local profile = PlayerStore.get(player.UserId)
	if not room or not item or not profile or not room.data or type(data.tint) ~= "number" then
		return
	end
	local def = Furniture.defs[item.type]
	local tint = if data.tint == 0 then nil else data.tint
	if not def.tint or (tint and not Furniture.TINTS[tint]) or tint == item.tint then
		return
	end
	if tint and not pay(player, profile, Config.TINT_PRICE) then
		return
	end
	item.tint = tint
	itemChanged(room, item)
	if tint then
		sendWallet(player)
	end
end

-- Takes back the last change to the furniture, or does it again.
local replay: (Player, string) -> ()
function replay(player: Player, mode: string)
	local userId = player.UserId
	local stack = if mode == "undo" then undoStack[userId] else redoStack[userId]
	local entry = stack and table.remove(stack)
	if not entry or not arrangeRoom(player) then
		return
	end
	replaying = mode
	local other = if mode == "undo" then redoStack else undoStack
	local before = #(other[userId] or {})
	if entry.kind == "pickup" then
		actions.pickup(player, { id = entry.id })
	elseif entry.kind == "move" then
		actions.move(player, { id = entry.id, x = entry.x, y = entry.y, rot = entry.rot })
	else
		actions.place(player, { code = entry.code, x = entry.x, y = entry.y, rot = entry.rot, was = entry.id })
	end
	replaying = nil
	remote:FireClient(player, "undo", #(undoStack[userId] or {}), #(redoStack[userId] or {}))
	-- A whole "Decorate for me" goes (and comes back) in one press.
	if entry.group then
		local there = other[userId]
		if there and #there > before then
			there[#there].group = entry.group
		end
		local nextUp = stack and stack[#stack]
		if nextUp and nextUp.group == entry.group then
			replay(player, mode)
		end
	end
end

-- Stands up to fourteen pieces from the bag in good places (shared/Decorate).
-- Pressed again straight away, it takes that back and tries another idea.
function actions.decorate(player: Player)
	local userId = player.UserId
	local room = editableRoom(player)
	local profile = PlayerStore.get(userId)
	if not room or not room.data or not profile or os.clock() - ((room :: any).decorated or 0) < 1.5 then
		return
	end
	(room :: any).decorated = os.clock()
	local last = undoStack[userId] and undoStack[userId][#undoStack[userId]]
	if last and last.group then
		replay(player, "undo")
	end
	local Decorate = require(Shared.Decorate)
	local steps = Decorate.plan(room.state, profile.data.stored, math.random(1, 1e6), math.min(Decorate.MOST, Robux.limit(player.UserId, "furniture") - countOf(room.state.items)))
	local group, placed = {}, 0
	for _, step in ipairs(steps) do
		local typeId, finish, serial, tint = Rarity.parse(step.code)
		local slot = table.find(profile.data.stored, step.code)
		local item = slot and typeId and addItem(room, typeId, step.x, step.y, step.rot, nil, finish, serial, tint)
		if item then
			table.remove(profile.data.stored, slot)
			profile.dirty = true
			touch(room) -- (each time: they could leave halfway)
			broadcast(room, "itemAdd", item)
			remember(player, { kind = "pickup", id = item.id, group = group })
			placed += 1
			task.wait(0.09) -- one after another, like somebody unpacking
			if not editableRoom(player) or editableRoom(player) ~= room then
				break
			end
		end
	end
	profile.dirty = true
	sendBag(player)
	if placed == 0 then
		notice(player, "decorate.none")
		return
	end
	paintDoorOf(userId)
	touch(room)
	refreshSeated(room)
	tourTo(player, 6, 5)
	notice(player, "decorate.done", { n = placed })
end

function actions.undo(player: Player)
	replay(player, "undo")
end

function actions.redo(player: Player)
	replay(player, "redo")
end

-- Saved layouts: three for every room (six for a VIP). A layout is only where each piece
-- stands; the pieces themselves stay in the room or the bag, so nothing can
-- be copied or lost by saving and loading.

local function sendLayouts(player: Player, room: Room)
	local saved: any = room.data and (room.data :: any).layouts or {}
	local counts = {}
	for slot = 1, Robux.limit(player.UserId, "layouts") do
		local layout = saved[tostring(slot)]
		counts[slot] = if type(layout) == "table" then #layout else 0
	end
	remote:FireClient(player, "layouts", counts)
end

function actions.layouts(player: Player)
	local room = editableRoom(player)
	if room then
		sendLayouts(player, room)
	end
end

function actions.layoutSave(player: Player, data: any)
	local room = editableRoom(player)
	local profile = PlayerStore.get(player.UserId)
	if not room or not room.data or not profile or type(data) ~= "table" or not isInt(data.slot) or data.slot < 1 or data.slot > Robux.limit(player.UserId, "layouts") then
		return
	end
	local layout = {}
	for _, item in pairs(room.state.items) do
		if item.type ~= "door" and Rarity.ownable(item.type) then
			table.insert(layout, { c = Rarity.code(item.type, item.finish, item.serial, item.tint), x = item.x, y = item.y, r = item.rot, z = item.z or 0 })
		end
	end
	-- What stands on something else goes last, so its table is there first.
	table.sort(layout, function(p, q)
		return p.z < q.z
	end)
	local roomData: any = room.data
	roomData.layouts = if type(roomData.layouts) == "table" then roomData.layouts else {}
	roomData.layouts[tostring(data.slot)] = if #layout > 0 then layout else nil
	profile.dirty = true
	notice(player, if #layout > 0 then "layout.saved" else "layout.cleared", { n = data.slot, pieces = #layout })
	sendLayouts(player, room)
end

function actions.layoutLoad(player: Player, data: any)
	local room = editableRoom(player)
	local profile = PlayerStore.get(player.UserId)
	if not room or not room.data or not profile or type(data) ~= "table" or not isInt(data.slot) then
		return
	end
	local saved: any = (room.data :: any).layouts
	local layout = type(saved) == "table" and saved[tostring(data.slot)]
	if type(layout) ~= "table" or #layout == 0 then
		return
	end
	local stored = profile.data.stored
	-- Everything in the room goes into the bag first...
	for id, item in pairs(table.clone(room.state.items)) do
		if item.type ~= "door" and Rarity.ownable(item.type) then
			room.state.items[id] = nil
			if games[item] then
				endGame(games[item])
				games[item] = nil
			end
			if room.models[id] then
				room.models[id]:Destroy()
				room.models[id] = nil
			end
			broadcast(room, "itemRemove", id)
			table.insert(stored, Rarity.code(item.type, item.finish, item.serial, item.tint))
		end
	end
	-- ...then each piece of the layout that is in the bag takes its place.
	local placed = 0
	for _, entry in ipairs(layout) do
		local at = type(entry) == "table" and table.find(stored, entry.c)
		local typeId, finish, serial, tint = Rarity.parse(type(entry) == "table" and entry.c)
		if at and typeId and isInt(entry.x) and isInt(entry.y) and isInt(entry.r) then
			local item = addItem(room, typeId, entry.x, entry.y, entry.r, nil, finish, serial, tint)
			if item then
				table.remove(stored, at)
				broadcast(room, "itemAdd", item)
				placed += 1
			end
		end
	end
	profile.dirty = true
	undoStack[player.UserId], redoStack[player.UserId] = nil, nil
	remote:FireClient(player, "undo", 0, 0)
	itemChanged(room, nil)
	sendBag(player)
	paintDoorOf(player.UserId)
	notice(player, if placed == #layout then "layout.loaded" else "layout.partly", { n = data.slot, pieces = placed, all = #layout })
end

----------------------------------------------------------------------------
-- The shop: two shelves that change by the clock, and a crate
----------------------------------------------------------------------------

local serialStore = (function()
	local ok, store = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore("HabloxSerials")
	end)
	return if ok then store else nil
end)()

-- The next number of a Legendary piece, or nil when they are all given out
-- (or Roblox can't be reached: the piece then comes without a number).
local function nextSerial(typeId: string): number?
	if not serialStore then
		return nil
	end
	local got: number? = nil
	pcall(function()
		serialStore:UpdateAsync(typeId, function(count)
			count = count or 0
			if count >= Rarity.SERIALS then
				return nil
			end
			got = count + 1
			return got
		end)
	end)
	return got
end

-- Sells one piece from the bag back to the hotel.
function actions.sell(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	local code = type(data) == "table" and data.code
	local amount = Rarity.sells(code)
	if not profile or not amount then
		return
	end
	local at = table.find(profile.data.stored, code)
	if not at then
		return
	end
	table.remove(profile.data.stored, at)
	profile.data.coins += amount
	profile.dirty = true
	sendWallet(player)
	sendBag(player)
	notice(player, "notice.sold", { n = amount })
	task.spawn(PlayerStore.save, profile)
end

function actions.buy(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if profile and type(data) == "table" and data.type == "door" then
		-- Doors are always for sale, at a price that grows with every one owned.
		local price = doorsOf(profile)
		if not price then
			notice(player, "notice.allDoors")
		elseif #profile.data.stored >= Robux.limit(player.UserId, "bag") then
			notice(player, "notice.bagFull")
		elseif pay(player, profile, price) then
			table.insert(profile.data.stored, "door")
			sendWallet(player)
			sendBag(player)
			notice(player, "notice.bought", { name = Furniture.defs.door.name })
		end
		return
	end
	local typeId = type(data) == "table" and Rarity.parse(data.type)
	if not profile or not typeId or typeId ~= data.type or not Rarity.onSale(typeId, os.time()) then
		return
	end
	if #profile.data.stored >= Robux.limit(player.UserId, "bag") then
		notice(player, "notice.bagFull")
		return
	end
	if pay(player, profile, Rarity.of(typeId).price) then
		table.insert(profile.data.stored, typeId)
		sendWallet(player)
		sendBag(player)
		notice(player, "notice.bought", { name = Furniture.defs[typeId].name })
		giveXp(player, Levels.XP.buy)
	end
end

-- Every piece of a style that is missing from the book, in one go.
function actions.buyStyle(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	local set = nil
	for _, s in ipairs(require(Shared.Sets).LIST) do
		if type(data) == "table" and s.id == data.set then
			set = s
		end
	end
	if not profile or not set or Rarity.styleWait(set.id, os.time()) ~= 0 then
		return
	end
	Collection.scan(player)
	local found = (profile.data :: any).found
	local list, price = {}, 0
	for _, typeId in ipairs(set.pieces) do
		if not found[typeId] and Rarity.styleSells(typeId) then
			table.insert(list, typeId)
			price += Rarity.of(typeId).price
		end
	end
	if #list == 0 then
		return
	end
	if #profile.data.stored + #list > Robux.limit(player.UserId, "bag") then
		notice(player, "notice.bagFull")
		return
	end
	if pay(player, profile, price) then
		for _, typeId in ipairs(list) do
			table.insert(profile.data.stored, typeId)
		end
		sendWallet(player)
		sendBag(player)
		notice(player, "notice.boughtStyle", { name = set.name, n = #list })
		giveXp(player, Levels.XP.buy * #list)
		actions.found(player)
	end
end

local crateRandom = Random.new()
local opening: { [number]: boolean } = {}

-- Monies can be had for Habloxs, and Habloxs will cost Robux, so a crate
-- counts as a paid random item: Roblox forbids those in some countries.
local cratesAllowed: { [number]: boolean } = {}
local function mayOpenCrates(player: Player): boolean
	local known = cratesAllowed[player.UserId]
	if known ~= nil then
		return known
	end
	local ok, info = pcall(function()
		return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(player)
	end)
	local allowed = ok and info.ArePaidRandomItemsRestricted == false
	if ok then
		cratesAllowed[player.UserId] = allowed
	end
	return allowed
end

-- Trades Habloxs for a pack of Monies.
function actions.exchange(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	local pack = type(data) == "table" and isInt(data.pack) and Config.MONIES_PACKS[data.pack]
	if not profile or not pack then
		return
	end
	if profile.data.credits < pack.price then
		notice(player, "notice.needHabloxs", { n = pack.price - profile.data.credits })
		return
	end
	profile.data.credits -= pack.price
	profile.data.coins += pack.amount + pack.bonus
	profile.dirty = true
	sendWallet(player)
	notice(player, "notice.exchanged", { n = pack.amount + pack.bonus })
end

-- Rolls a crate into the bag and shows it. reward = it was free.
local function openCrate(player: Player, crate: Rarity.Crate, reward: boolean): boolean
	local profile = PlayerStore.get(player.UserId)
	if not profile then
		return false
	end
	local typeId, finish = Rarity.roll(crateRandom, profile.data.dry or 0, crate.id, profile.data.dryL or 0)
	local rank = Rarity.RANK[Rarity.of(typeId).id]
	profile.data.dry = if rank >= Rarity.RANK.epic then 0 else (profile.data.dry or 0) + 1
	profile.data.dryL = if rank >= Rarity.RANK.legendary then 0 else (profile.data.dryL or 0) + crate.points
	profile.dirty = true
	local serial: number? = nil
	if rank >= Rarity.RANK.legendary then
		serial = nextSerial(typeId) -- asks Roblox, so it can take a moment
		profile = PlayerStore.get(player.UserId)
		if not profile then
			return false
		end
	end
	local code = Rarity.code(typeId, finish, serial)
	table.insert(profile.data.stored, code)
	profile.dirty = true
	sendBag(player)
	remote:FireClient(player, "crate", { code = code, dry = profile.data.dry, crate = crate.id, reward = reward })
	Robux.send(player) -- (the exact chances of the next crate)
	if rank >= Rarity.RANK.epic then
		-- A big find: the whole hotel hears about it.
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				remote:FireClient(other, "bigFind", { name = player.DisplayName, type = typeId })
			end
		end
	end
	return true
end

function actions.crate(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	if not profile or opening[player.UserId] then
		return
	end
	local crate = Rarity.CRATE[if type(data) == "table" and type(data.crate) == "string" then data.crate else "wood"]
	if not crate then
		return
	end
	if not mayOpenCrates(player) then
		notice(player, "notice.noCrates")
		return
	end
	if #profile.data.stored >= Robux.limit(player.UserId, "bag") then
		notice(player, "notice.bagFull")
		return
	end
	if not pay(player, profile, crate.price) then
		return
	end
	sendWallet(player)
	opening[player.UserId] = true
	local ok = openCrate(player, crate, false)
	opening[player.UserId] = nil
	if ok then
		giveXp(player, Levels.XP.crate)
		Daily.count(player, "crate")
		local now = PlayerStore.get(player.UserId)
		if now then
			task.spawn(PlayerStore.save, now)
		end
	end
end

freeCrate = function(player: Player, crateId: string)
	local profile = PlayerStore.get(player.UserId)
	local crate = Rarity.CRATE[crateId]
	if not profile or not crate then
		return
	end
	if #profile.data.stored >= Robux.limit(player.UserId, "bag") then
		-- No room in the bag: the crate's price instead.
		profile.data.coins += crate.price
		profile.dirty = true
		sendWallet(player)
		notice(player, "notice.crateAsMonies", { n = crate.price })
		return
	end
	openCrate(player, crate, true)
end

-- Walls and floor: material and colour (shared/Looks).
function actions.look(player: Player, data: any)
	local room = editableRoom(player)
	if not room or not room.data then
		return
	end
	local look = Looks.cleanLook(data)
	room.data.look = look
	room.layout.look = look
	room.state.grid.look = look
	local model = room.folder:FindFirstChild("Room")
	if model then
		World3D.paintRoom(model, look)
	end
	touch(room)
	broadcast(room, "look", look)
end

-- Music, lighting and party effects (shared/Looks). Everyone in the room
-- sees and hears them; each screen draws them itself (client/Vibe).
local function applyVibe(room: Room, vibe: Looks.Vibe)
	if not room.data then
		return
	end
	local before = room.vibe
	vibe.since = if before and before.song == vibe.song and before.since then before.since else Workspace:GetServerTimeNow()
	room.vibe = vibe
	songClock[room.id] = { song = vibe.song, since = vibe.since :: number }
	room.data.vibe = { song = vibe.song, mood = vibe.mood, fx = vibe.fx }
	touch(room)
	broadcast(room, "vibe", vibe)
	if room.ownerId and room.data.id == 1 then
		paintDoorOf(room.ownerId)
	end
end

function actions.vibe(player: Player, data: any)
	local room = editableRoom(player)
	if room and room.data then
		local vibe = Looks.cleanVibe(data)
		-- Effects and playlists of a pass stay when they are on already (a pass
		-- that ends never breaks a room), but can't be added without it.
		local now = room.vibe
		local missed = false
		if not Robux.has(player.UserId, "fx") then
			for _, name in ipairs(Looks.PASS_EFFECTS) do
				if vibe.fx[name] and not (now and now.fx[name]) then
					vibe.fx[name] = nil
					missed = true
				end
			end
		end
		if string.sub(vibe.song, 1, 3) == "my:" and vibe.song ~= (now and now.song) and not Robux.has(player.UserId, "dj") then
			vibe.song = if now then now.song else ""
			missed = true
		end
		if missed then
			notice(player, "robux.needPass")
		end
		applyVibe(room, vibe)
	end
end

-- What the phone needs to know about the hotel (see server/Phone).
local postcards: { [number]: { [number]: number } } = {} -- guest -> host -> when
local phoneHooks = {
	-- Where somebody is, in words, and the room to ask for to go there.
	whereIs = function(player: Player): (string, string?)
		local room = avatarRoom[player.UserId]
		if not room then
			return "", nil
		end
		if room.ownerId then
			local home = homes[room.ownerId]
			local number = if home then tostring(Hotel.number(home)) else ""
			return "suite:" .. number, homeId(room.ownerId)
		end
		return roomTitle(room.id), room.id
	end,
	areFriends = function(a: Player, b: Player): boolean
		return areFriends(a, b.UserId)
	end,
	muted = Staff.hasMuted,
	-- The owner asks a guest over: for five minutes the guest may walk in.
	invite = function(host: Player, guest: Player): number?
		local home = homes[host.UserId]
		if not home or not PlayerStore.get(host.UserId) or Staff.hasMuted(guest.UserId, host.UserId) then
			return nil
		end
		local list = postcards[guest.UserId] or {}
		postcards[guest.UserId] = list
		if list[host.UserId] and os.clock() - list[host.UserId] < 20 then
			return nil
		end
		list[host.UserId] = os.clock()
		return Hotel.number(home)
	end,
	accept = function(guest: Player, hostId: number)
		local list = postcards[guest.UserId]
		local at = list and list[hostId]
		if not at or os.clock() - at > 300 or not Players:GetPlayerByUserId(hostId) then
			notice(guest, "phone.cardOld")
			return
		end
		list[hostId] = nil
		endRing(guest.UserId)
		if not enterRoom(guest, homeId(hostId)) then
			notice(guest, "notice.notOpen")
		else
			countVisit(guest, hostId)
		end
	end,
	-- The song of the suite room you are standing in, if it is yours.
	songOf = function(player: Player): string?
		local room = mySuite(player)
		return if room then (if room.vibe then room.vibe.song else "") else nil
	end,
	setSong = function(player: Player, song: string): boolean
		local room = mySuite(player)
		if not room then
			return false
		end
		local now = room.vibe
		applyVibe(room, Looks.cleanVibe({ song = song, mood = now and now.mood, fx = now and now.fx }))
		return true
	end,
	forget = function(userId: number)
		postcards[userId] = nil
	end,
}

-- A ready-made phrase from the wheel: a bubble for everyone in the room.
-- (The words are ours, picked by number, so there is nothing to filter.)
local PHRASES = 8
local lastPhrase: { [number]: number } = {}
function actions.phrase(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	if not room or type(data) ~= "table" or not isInt(data.n) or data.n < 1 or data.n > PHRASES then
		return
	end
	if os.clock() - (lastPhrase[player.UserId] or 0) < 1.2 then
		return
	end
	lastPhrase[player.UserId] = os.clock()
	broadcast(room, "phrase", { userId = player.UserId, n = data.n })
	Daily.count(player, "phrase")
end

-- A piece on the game table.
function actions.gameMove(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local item = room and itemFrom(room, data)
	local game = item and games[item]
	if not game or game.over or type(data) ~= "table" or not isInt(data.cell) or data.cell < 1 or data.cell > 9 then
		return
	end
	if game.seats[game.turn] ~= player.UserId or game.board[data.cell] ~= 0 then
		return
	end
	gamePlace(game, data.cell)
end

-- Getting up from the game table.
function actions.gameLeave(player: Player, data: any)
	local room = avatarRoom[player.UserId]
	local item = room and itemFrom(room, data)
	local game = item and games[item]
	if game and not game.over and table.find(game.seats, player.UserId) then
		endGame(game)
	end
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

-- The room browser: the lobby, your own suite, and everyone else's here.
function actions.rooms(player: Player)
	task.spawn(function()
		local here = avatarRoom[player.UserId]
		local entries = {}
		local function add(id: string, ownerId: number?, ownerName: string?, enter: string)
			local count = 0
			for _, room in pairs(rooms) do
				if room.id == id or (ownerId and room.ownerId == ownerId) then
					count += countOf(room.state.avatars)
				end
			end
			table.insert(entries, {
				id = id,
				ownerName = ownerName,
				title = roomTitle(id),
				mine = ownerId == player.UserId,
				count = count,
				enter = enter, -- "in", "ring" or "closed"
				here = here ~= nil and (here.id == id or (ownerId ~= nil and here.ownerId == ownerId)),
			})
		end
		-- Open houses come first (those in the spotlight before the rest),
		-- then the hotel's own places.
		local hosts = Players:GetPlayers()
		table.sort(hosts, function(a, b)
			local x, y = Robux.spotlight(a.UserId), Robux.spotlight(b.UserId)
			return if x ~= y then x else a.UserId < b.UserId
		end)
		for _, other in ipairs(hosts) do
			local idea = require(script.Parent.OpenHouse).of(other.UserId)
			if idea and other ~= player and mayEnter(player, other.UserId) == "in" then
				add(homeId(other.UserId), other.UserId, other.DisplayName, "in")
				entries[#entries].idea = idea
				entries[#entries].spotlight = Robux.spotlight(other.UserId) or nil
			end
		end
		add(LOBBY_ID, nil, nil, "in")
		for _, venue in ipairs(Venues.LIST) do
			add(venue.id, nil, nil, "in")
		end
		local home = homes[player.UserId]
		if home then
			add(Hotel.hallId(home.floor), nil, nil, "in")
		end
		add(homeId(player.UserId), player.UserId, player.DisplayName, "in")
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and PlayerStore.get(other.UserId) and not require(script.Parent.OpenHouse).of(other.UserId) then
				add(homeId(other.UserId), other.UserId, other.DisplayName, mayEnter(player, other.UserId))
			end
		end
		if player.Parent == Players then
			remote:FireClient(player, "roomList", entries)
		end
	end)
end

function actions.enter(player: Player, data: any)
	if type(data) == "table" and type(data.id) == "string" and #data.id <= 40 then
		requestEnter(player, data.id)
	end
end

Phone.install(actions :: any, remote, notice, phoneHooks)

Robux.install(actions :: any, {
	remote = remote,
	notice = notice,
	sendWallet = sendWallet,
	sendBag = sendBag,
	tellRoomOf = function(player: Player, kind: string, data: any)
		local room = avatarRoom[player.UserId]
		if room then
			broadcast(room, kind, data)
		end
	end,
})

require(script.Parent.Critters).install(actions :: any, {
	remote = remote,
	notice = notice,
	sendWallet = sendWallet,
	pay = pay,
	giveXp = giveXp,
	mayOpenCrates = mayOpenCrates,
	tellRoomOf = function(player: Player, kind: string, data: any)
		local room = avatarRoom[player.UserId]
		if room then
			broadcast(room, kind, data)
		end
	end,
})

require(script.Parent.Hunt).install(actions, {
	remote = remote,
	roomOf = function(userId: number): Room?
		return avatarRoom[userId]
	end,
	walkThen = walkThen,
	giveCoins = giveCoins,
	giveXp = giveXp,
	freeCrate = function(player: Player, crateId: string)
		freeCrate(player, crateId)
	end,
})

Daily.install(actions :: any, remote, notice, {
	giveXp = giveXp,
	sendWallet = sendWallet,
	freeCrate = function(player: Player, crateId: string)
		freeCrate(player, crateId)
	end,
	roomOwner = function(player: Player): number?
		local room = avatarRoom[player.UserId]
		return room and room.ownerId
	end,
	-- What stands in the open rooms goes into the save, so it can be counted.
	flush = function(userId: number)
		for _, room in pairs(rooms) do
			if room.ownerId == userId then
				flushRoom(room)
			end
		end
	end,
	liked = function(ownerId: number)
		Hosting.liked(ownerId)
		Gallery.liked(ownerId)
	end,
})

Floors.install(actions :: any, uses :: any, remote, notice, {
	rooms = rooms,
	roomOf = function(player: Player): Room?
		return avatarRoom[player.UserId]
	end,
	broadcast = broadcast,
	giveXp = giveXp,
	giveCoins = giveCoins,
	sendBag = sendBag,
	walkThen = walkThen,
	tileNextTo = tileNextTo,
	face = face,
	walking = function(player: Player): boolean
		local walker = walkers[player.UserId]
		return walker ~= nil and (walker.moving or #walker.path > 0)
	end,
})

Gallery.install(uses :: any, remote)

Arcade.install(actions :: any, uses :: any, remote, notice, {
	defs = Furniture.defs,
	giveCoins = giveCoins,
	broadcast = broadcast,
	walkThen = walkThen,
	roomOf = function(player: Player): Room?
		return avatarRoom[player.UserId]
	end,
	walking = function(player: Player): boolean
		local walker = walkers[player.UserId]
		return walker ~= nil and (walker.moving or #walker.path > 0)
	end,
	-- The free tile in front of a machine, the middle one first.
	frontOf = function(room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item): (number?, number?)
		local dir = World3D.FACING[item.rot]
		local dx, dy = math.round(dir.X), math.round(dir.Z)
		local tiles = Furniture.tiles(Furniture.defs[item.type], item.x, item.y, item.rot)
		local others = othersTiles(room, avatar.userId)
		local mx, my = 0, 0
		for _, t in ipairs(tiles) do
			mx += t[1] / #tiles
			my += t[2] / #tiles
		end
		table.sort(tiles, function(a, b)
			return math.abs(a[1] - mx) + math.abs(a[2] - my) < math.abs(b[1] - mx) + math.abs(b[2] - my)
		end)
		for _, t in ipairs(tiles) do
			local x, y = t[1] + dx, t[2] + dy
			if not others[Pathfinder.key(x, y)] and RoomRules.isWalkable(room.state, x, y) then
				if (x == avatar.x and y == avatar.y) or Pathfinder.find(room.state, avatar.x, avatar.y, x, y, others) then
					return x, y
				end
			end
		end
		return nil, nil
	end,
	faceMachine = function(room: Room, avatar: RoomRules.Avatar, item: RoomRules.Item)
		pose(room, avatar, "look", (avatar :: any).spot, -World3D.FACING[item.rot], 0.2)
		syncBody(avatar)
	end,
})

Collection.install(actions :: any, remote, notice, { giveCoins = giveCoins })

function actions.goals(player: Player)
	local pieces, had = Daily.theme(player) -- (also puts the open rooms in the save)
	local signature = require(script.Parent.Signature).check(player, { remote = remote, giveXp = giveXp, sendBag = sendBag })
	local list, title = require(script.Parent.Goals).of(player, if had then nil else pieces, signature)
	remote:FireClient(player, "goals", list)
	if title then
		remote:FireClient(player, "designer", title)
	end
end

-- One more star for a kind of piece, paid with spare copies from the bag.
function actions.polish(player: Player, data: any)
	local profile = PlayerStore.get(player.UserId)
	local typeId = type(data) == "table" and data.type
	if not profile or type(typeId) ~= "string" or not Furniture.defs[typeId] then
		return
	end
	local save = profile.data :: any
	local stars = Polish.stars(save.polish, typeId)
	local need, price = Polish.cost(typeId, stars)
	if not need or not price then
		return
	end
	if Collection.spares(player, typeId) < need then
		notice(player, "polish.needSpares", { n = need })
		return
	end
	if not pay(player, profile, price) then
		return
	end
	-- (from the end: the first one in the bag is the one that stays)
	local left = need
	for i = #save.stored, 1, -1 do
		if left > 0 and save.stored[i] == typeId then
			table.remove(save.stored, i)
			left -= 1
		end
	end
	if type(save.polish) ~= "table" then
		save.polish = {}
	end
	save.polish[typeId] = stars + 1
	sendWallet(player)
	sendBag(player)
	giveXp(player, Levels.XP.buy * stars)
	remote:FireClient(player, "polished", { type = typeId, stars = stars + 1, spares = Collection.spares(player, typeId) })
	for _, room in pairs(rooms) do
		if room.ownerId == player.UserId then
			for _, item in pairs(room.state.items) do
				if item.type == typeId then
					buildItemModel(room, item)
					broadcast(room, "itemUpdate", item)
				end
			end
		end
	end
end

-- Petting the hotel cat in the lobby: a few points, once a day. Everyone
-- else in the lobby sees it purr.
function actions.pet(player: Player)
	local room = avatarRoom[player.UserId]
	local profile = PlayerStore.get(player.UserId)
	if not room or room.id ~= LOBBY_ID or not profile then
		return
	end
	for userId in pairs(room.state.avatars) do
		local other = Players:GetPlayerByUserId(userId)
		if other and other ~= player then
			remote:FireClient(other, "catPet")
		end
	end
	Daily.count(player, "pet")
	local data = profile.data :: any
	local day = os.time() // 86400
	if data.petDay ~= day then
		data.petDay = day
		profile.dirty = true
		giveXp(player, Levels.XP.pet)
		notice(player, "cat.pet", { n = Levels.XP.pet })
	end
end

Gifting.install(actions :: any, remote, notice, {
	sendWallet = sendWallet,
	sendBag = sendBag,
	sameRoom = function(a: Player, b: Player): boolean
		return avatarRoom[a.UserId] ~= nil and avatarRoom[a.UserId] == avatarRoom[b.UserId]
	end,
})

require(script.Parent.Pets).install(actions :: any, remote, {
	giveXp = giveXp,
	-- Whose pet is in the room this player is in (they live in the main room).
	petHere = function(player: Player): number?
		local room = avatarRoom[player.UserId]
		return if room and room.data and room.data.id == 1 then room.ownerId else nil
	end,
	tellRoom = function(ownerId: number, kind: string, data: any)
		local room = rooms["home:" .. ownerId .. ":1"]
		if room then
			broadcast(room, kind, data)
		end
	end,
})

require(script.Parent.Season).install(actions :: any, {
	remote = remote,
	notice = notice,
	giveCoins = giveCoins,
	sendWallet = sendWallet,
	sendBag = sendBag,
	sendGoals = function(player: Player)
		actions.goals(player)
	end,
	freeCrate = function(player: Player, crateId: string)
		freeCrate(player, crateId)
	end,
})

require(script.Parent.OpenHouse).install(actions :: any, {
	remote = remote,
	notice = notice,
	homeId = homeId,
	paintDoor = paintDoorOf,
	roomOf = function(userId: number): Room?
		return avatarRoom[userId]
	end,
	welcome = function(visitor: Player, ownerId: number): boolean
		return mayEnter(visitor, ownerId) == "in" and not Staff.hasMuted(visitor.UserId, ownerId)
	end,
})

Hosting.install(actions :: any, remote, notice, {
	giveXp = giveXp,
	giveCoins = giveCoins,
	roomOwner = function(player: Player): number?
		local room = avatarRoom[player.UserId]
		return room and room.ownerId
	end,
	-- (somebody who walked away from the keyboard earns nothing)
	active = function(player: Player): boolean
		return os.clock() - (lastActive[player.UserId] or 0) < 5 * 60
	end,
})

Staff.install(actions :: any, remote, notice, {
	where = function(player: Player): string
		local place = phoneHooks.whereIs(player)
		return place
	end,
	roomOwner = function(player: Player): (number?, string?)
		local room = avatarRoom[player.UserId]
		if room then
			return room.ownerId, room.ownerName
		end
		return nil, nil
	end,
	closeRoom = function(ownerId: number)
		for visitorId, ring in pairs(table.clone(rings)) do
			if ring.ownerId == ownerId then
				endRing(visitorId, "notice.closed")
			end
		end
		for userId, room in pairs(table.clone(avatarRoom)) do
			local guest = Players:GetPlayerByUserId(userId)
			if guest and room.ownerId == ownerId and userId ~= ownerId and not Founder.is(guest) then
				toHallway(guest, homes[ownerId])
				notice(guest, "staff.sentOutClosed")
			end
		end
		local owner = Players:GetPlayerByUserId(ownerId)
		if owner then
			notice(owner, "staff.yourClosed")
		end
	end,
	-- The room the founder stands in goes back into its owner's bag.
	emptyRoom = function(founder: Player): string?
		local room = avatarRoom[founder.UserId]
		local ownerId = room and room.ownerId
		local profile = ownerId and PlayerStore.get(ownerId)
		local owner = ownerId and Players:GetPlayerByUserId(ownerId)
		if not room or not profile or not room.data then
			return nil
		end
		for _, item in pairs(table.clone(room.state.items)) do
			room.state.items[item.id] = nil
			if games[item] then
				endGame(games[item])
				games[item] = nil
			end
			if room.models[item.id] then
				room.models[item.id]:Destroy()
				room.models[item.id] = nil
			end
			broadcast(room, "itemRemove", item.id)
			if Rarity.ownable(item.type) then
				table.insert(profile.data.stored, Rarity.code(item.type, item.finish, item.serial, item.tint))
			end
		end
		itemChanged(room, nil)
		profile.dirty = true
		if owner then
			sendBag(owner)
			notice(owner, "staff.yourRoom")
		end
		return if owner then owner.Name else tostring(ownerId)
	end,
})

-- Which switch (server/Staff) closes which action. Every action that starts
-- with "phone" also answers to the "phone" switch.
local GATES: { [string]: string } = {
	buy = "shop",
	crate = "crates",
	phrase = "phrases",
	phoneCome = "invites",
	phoneGo = "invites",
	phoneSong = "music",
	phoneMusic = "music",
	phoneWho = "invites", -- (the contact list only serves the postcards)
	gameMove = "games",
}

remote.OnServerEvent:Connect(function(player: Player, action: any, data: any)
	if type(action) ~= "string" then
		return
	end
	local handler = actions[action]
	if handler and allow(player) then
		lastActive[player.UserId] = os.clock()
		-- A feature the founder has switched off for now.
		local gate = GATES[action] or (if string.sub(action, 1, 5) == "phone" then "phone" else nil)
		if gate and not Staff.on(gate) then
			notice(player, "notice.switchedOff")
			return
		end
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
		enterRoom(player, LOBBY_ID)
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
	task.spawn(Phone.join, player)
	task.spawn(function()
		local profile = PlayerStore.load(player.UserId, function()
			return player.Parent == Players
		end, function(tries)
			-- Their last server still holds the save (it lets go within
			-- minutes): say so, so nobody thinks their things are gone.
			if tries % 2 == 1 then
				task.wait(if tries == 1 then 4 else 0) -- (the screen is still opening)
				remote:FireClient(player, "saveWait")
			end
		end)
		if profile then
			homes[player.UserId] = profile.data.home
			if not profile.data.kit then
				-- A few basics, so nobody starts with an empty room and no furniture.
				profile.data.kit = true
				for _, code in ipairs(Config.STARTER_KIT) do
					table.insert(profile.data.stored, code)
				end
				profile.dirty = true
			end
			sendWallet(player)
			sendBag(player)
			paintDoorOf(player.UserId)
			sendTour(player)
			Staff.greet(player)
			Daily.send(player)
			task.delay(5, require(script.Parent.Season).joined, player)
			task.spawn(Robux.joined, player)
			require(script.Parent.Passport).send(player) -- (they may have been in the lobby before the save came)
			task.delay(6, dailyVisit, player) -- once they can see the hotel
			if not profile.canSave then
				notice(player, "notice.notSaving")
			elseif profile.repairs and string.find(profile.repairs[1], "^save ") then
				notice(player, "notice.fromBackup")
			end
		end
	end)
end

local toldTooBig: { [number]: number } = {}
PlayerStore.onTooBig = function(userId)
	local player = Players:GetPlayerByUserId(userId)
	if player and os.clock() - (toldTooBig[userId] or -math.huge) > 120 then
		toldTooBig[userId] = os.clock()
		notice(player, "notice.tooBig")
	end
end

PlayerStore.onLost = function(userId)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		player:Kick("Your lounge was opened in another server. Please join again.")
	end
end

getRoom(LOBBY_ID)
Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	onPlayerAdded(p)
end

Players.PlayerRemoving:Connect(function(player)
	require(script.Parent.Pets).left(player.UserId)
	local userId = player.UserId
	lastPhrase[userId] = nil
	leaveGames(userId)
	Phone.leave(player)
	local room = avatarRoom[userId]
	require(script.Parent.Helping).left(userId)
	require(script.Parent.OpenHouse).left(userId)
	Robux.left(userId)
	avatarRoom[userId] = nil
	walkers[userId] = nil
	away[userId] = nil
	buckets[player] = nil
	lastActive[userId] = nil
	lastRing[userId] = nil
	endRing(userId)
	for visitorId, ring in pairs(rings) do
		if ring.ownerId == userId then
			endRing(visitorId, "notice.noAnswer")
		end
	end
	if room then
		room.state.avatars[userId] = nil
		broadcast(room, "leave", userId)
		maybeUnload(room)
	end
	-- Their suite closes with them: guests step out into the hallway.
	local home = homes[userId]
	for guestId, theirs in pairs(table.clone(avatarRoom)) do
		local guest = theirs.ownerId == userId and Players:GetPlayerByUserId(guestId)
		if guest then
			toHallway(guest, home)
			notice(guest, "notice.ownerLeft")
		end
	end
	homes[userId] = nil
	if home then
		paintDoor(home)
	end
	Gallery.left(userId)
	PlayerStore.close(userId)
end)
