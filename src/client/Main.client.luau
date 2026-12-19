-- HABLOX client (3D version): fixed isometric camera, click-to-walk,
-- furniture placing. Chat is Roblox's own bubble chat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Furniture = require(Shared.Furniture)
local World3D = require(Shared.World3D)
local Layouts = require(Shared.Layouts)
local Text = require(Shared.Text)

local Hud = require(script.Parent.Hud)
local Feel = require(script.Parent.Feel)
local Walk = require(script.Parent.Walk)
local Music = require(script.Parent.Music)
local Vibe = require(script.Parent.Vibe)
local Drawer = require(script.Parent.Drawer)

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("HabloxRemote") :: RemoteEvent

----------------------------------------------------------------------------
-- Turn off the backpack, and make chat bubbles visible from our far-away
-- camera. (Keyboard/thumbstick walking is turned off by the server with
-- the "Scriptable" movement modes: players move only by clicking tiles.)
----------------------------------------------------------------------------

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) -- it covers the wallet
end)

----------------------------------------------------------------------------
-- Fixed isometric-style camera
----------------------------------------------------------------------------

local CAMERA_FOV = 20 -- narrow, so it looks almost flat like isometric art
local ZOOM_DISTANCES = { 200, 150, 110 } -- far, normal, close
local CAMERA_PITCH = 1.15 -- how steeply the camera looks down

-- The room we're in (replaced when we move to another room).
local grid = RoomGrid.fromLayout(Layouts.lobby)
local roomCenter = World3D.roomCenter(grid)
local roomId = "lobby"
Feel.init(grid) -- pixel chat bubbles, tile highlight, dust, sounds

-- The folder with our room's parts (Room, Items, City).
local function currentRoom(): Instance?
	local world = Workspace:FindFirstChild("Hablox")
	local roomsFolder = world and world:FindFirstChild("Rooms")
	return roomsFolder and roomsFolder:FindFirstChild(roomId)
end

-- The black void: a big unlit sheet right behind the room, as the camera sees it.
local void = Instance.new("Part")
void.Name = "Void"
void.Anchored = true
void.CanCollide = false
void.CanQuery = false
void.CanTouch = false
void.CastShadow = false
void.Material = Enum.Material.Neon
void.Color = Color3.new(0, 0, 0)
void.Size = Vector3.new(1600, 900, 1)
void.Parent = Workspace

local zoomLevel = 2
local turn = 0 -- quarter turns around the room (0-3)
local editShift = 0
local EDIT_SHIFT_SPAN = 2 * math.tan(math.rad(CAMERA_FOV / 2)) -- screen height, per stud of distance
local editing = false -- edit mode: move furniture, our avatar is out of the room
local camAngle = 0 -- current (smoothed) angle in radians
local camDistance = ZOOM_DISTANCES[zoomLevel]
local camFocus = roomCenter
local hiddenSides: { [string]: boolean } = {}
local signs = Instance.new("Folder") -- little labels above the doors
signs.Name = "HabloxSigns"
signs.Parent = player:WaitForChild("PlayerGui")

-- Walls between the camera and the room are hidden (only on this screen).
local function setWallsHidden(side: string, hidden: boolean)
	if hiddenSides[side] == hidden then
		return
	end
	hiddenSides[side] = hidden
	local roomFolder = currentRoom()
	local room = roomFolder and roomFolder:FindFirstChild("Room")
	local folder = room and room:FindFirstChild("Walls" .. string.upper(side))
	if not folder then
		hiddenSides[side] = nil -- try again once the room has loaded
		return
	end
	for _, p in ipairs(folder:GetDescendants()) do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = if hidden then 1 else 0
		elseif p:IsA("Light") then
			p.Enabled = not hidden
		end
	end
	for _, sign in ipairs(signs:GetChildren()) do
		local at = sign:IsA("BillboardGui") and sign.Adornee
		if at and at:IsDescendantOf(folder) then
			sign.Enabled = not hidden
		end
	end
	local corner = room:FindFirstChild("Corner")
	if corner and corner:IsA("BasePart") then
		corner.LocalTransparencyModifier = if hiddenSides.x or hiddenSides.z then 1 else 0
	end
end

-- The room's walls were built (or rebuilt): label the doors, and hide the
-- walls in front of the camera again.
local function dressRoom()
	signs:ClearAllChildren()
	hiddenSides = {}
	local roomFolder = currentRoom()
	local room = roomFolder and roomFolder:FindFirstChild("Room")
	if not room then
		return
	end
	local streets = 0
	for _, d in ipairs(room:GetDescendants()) do
		local street = d.Name == "DoorSign" and d:GetAttribute("Kind") == "street"
		if street then
			streets += 1 -- a double door: one sign says it for both
		end
		if d.Name == "DoorSign" and d:IsA("BasePart") and not (street and streets > 1) then
			local sign = Instance.new("BillboardGui")
			sign.Adornee = d
			sign.Size = UDim2.fromOffset(220, 22)
			sign.StudsOffset = Vector3.new(0, 0, 7) -- in front of the wall
			sign.MaxDistance = 1000
			local label = Instance.new("TextLabel")
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.AutomaticSize = Enum.AutomaticSize.X
			label.Size = UDim2.fromOffset(0, 20)
			label.BackgroundColor3 = Color3.fromRGB(92, 58, 36)
			label.BorderSizePixel = 0
			label.Font = Enum.Font.Arcade
			label.TextSize = 14
			label.TextColor3 = Color3.fromRGB(255, 232, 190)
			local function write()
				local words = d:GetAttribute("Label") or Text.get("door." .. tostring(d:GetAttribute("Kind")), { n = d:GetAttribute("To") })
				label.Text = " " .. words .. " "
			end
			write()
			if d:GetAttribute("Kind") == "suite" then -- people move in and out
				sign:SetAttribute("Suite", true)
				d:GetAttributeChangedSignal("Label"):Connect(write)
			end
			label.Parent = sign
			sign.Parent = signs
		end
	end
end

-- Rooms arrive from the server in bits: dress again whenever one is (re)built.
local watching: RBXScriptConnection? = nil
local dressToken = 0
local function dressSoon()
	dressToken += 1
	local mine = dressToken
	for _, delay in ipairs({ 0, 0.3, 1.2 }) do
		task.delay(delay, function()
			if dressToken == mine then
				dressRoom()
			end
		end)
	end
end
local function watchRoom()
	if watching then
		watching:Disconnect()
		watching = nil
	end
	local wanted = roomId
	task.spawn(function()
		local world = Workspace:WaitForChild("Hablox")
		local folder = world:WaitForChild("Rooms"):WaitForChild(wanted, 20)
		if folder and roomId == wanted then
			watching = folder.ChildAdded:Connect(function(child)
				if child.Name == "Room" then
					dressSoon()
				end
			end)
			dressSoon()
		end
	end)
end

local function zoom(step: number)
	zoomLevel = math.clamp(zoomLevel + step, 1, #ZOOM_DISTANCES)
end

local function turnCamera(step: number)
	turn += step
	Hud.refreshSuite()
end

-- Which way a side of the room ("+x", "-y"...) points on the screen now.
local SIDES = { ["+x"] = Vector3.new(1, 0, 0), ["-x"] = Vector3.new(-1, 0, 0), ["+y"] = Vector3.new(0, 0, 1), ["-y"] = Vector3.new(0, 0, -1) }
local function sideLabel(side: string): string
	local toCamera = CFrame.Angles(0, turn * math.pi / 2, 0) * Vector3.new(1, 0, 1)
	local right = (-toCamera):Cross(Vector3.yAxis)
	local v = SIDES[side]
	return "side." .. (if v:Dot(toCamera) > 0 then "front" else "back") .. (if v:Dot(right) > 0 then "Right" else "Left")
end

-- Glowing tiles where a new row would go (nil hides them).
local growPreview: Model? = nil
local function previewGrow(side: string?)
	if growPreview then
		growPreview:Destroy()
		growPreview = nil
	end
	if not side then
		return
	end
	local model = Instance.new("Model")
	model.Name = "GrowPreview"
	local along = if side == "+x" or side == "-x" then grid.depth else grid.width
	for i = 0, along - 1 do
		local x = if side == "+x" then grid.width - 1 elseif side == "-x" then 0 else i
		local y = if side == "+y" then grid.depth - 1 elseif side == "-y" then 0 else i
		if RoomGrid.exists(grid, x, y) then
			local p = Instance.new("Part")
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(120, 230, 170)
			p.Transparency = 0.35
			p.Size = Vector3.new(World3D.TILE - 0.3, 0.2, World3D.TILE - 0.3)
			p.Position = World3D.tileCenter(grid, x, y) + SIDES[side] * World3D.TILE
			p.Parent = model
		end
	end
	model.Parent = Workspace
	growPreview = model
end

RunService:BindToRenderStep("HabloxCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local blend = 1 - math.exp(-dt * 8)
	camAngle += (turn * math.pi / 2 - camAngle) * blend
	-- Bigger rooms are seen from a little further away.
	-- In a really big one (the lobby) only the far view shows everything.
	local tiles = math.max(grid.width, grid.depth)
	local big = tiles > 16
	local distance = ZOOM_DISTANCES[zoomLevel] * math.max(1, (if big then (if zoomLevel > 1 then 13 else 20) else tiles) / 10)
	camDistance += (distance - camDistance) * blend
	-- Zoomed in, the camera drifts towards your avatar (but stays on the room).
	local target = roomCenter
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") and zoomLevel > 1 and not editing then
		local pull = if big then 0.75 elseif zoomLevel == 2 then 0.35 else 0.7
		local p = root.Position
		target = roomCenter:Lerp(Vector3.new(p.X, roomCenter.Y, p.Z), pull)
	end
	camFocus = camFocus:Lerp(target, blend)
	local dir = (CFrame.Angles(0, camAngle, 0) * Vector3.new(1, 0, 1)).Unit
	local direction = Vector3.new(dir.X, CAMERA_PITCH / math.sqrt(2), dir.Z).Unit
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CAMERA_FOV
	-- While editing, the drawer sits over the bottom of the screen: slide the
	-- view down a little so the whole room stays above it.
	editShift += ((if editing then 0.16 else 0) - editShift) * blend
	camera.CFrame = CFrame.lookAt(camFocus + direction * camDistance, camFocus) * CFrame.new(0, -camDistance * EDIT_SHIFT_SPAN * editShift, 0)
	-- From far away Roblox stops drawing lamp light, and the hotel's dark wood
	-- needs a little more of it: make up for both.
	local lift = if grid.style == "hall" then 0.6 elseif grid.style == "lobby" then 0.3 else 0
	Lighting.ExposureCompensation = math.max(lift, math.clamp((camDistance - 280) / 120, 0, 1) * 0.75)
	-- A door's sign would cover the speech bubble of someone standing there.
	for _, sign in ipairs(signs:GetChildren()) do
		if sign:IsA("BillboardGui") and sign.Adornee and root then
			local gap = (sign.Adornee :: BasePart).Position - (root :: BasePart).Position
			sign.Enabled = Vector2.new(gap.X, gap.Z).Magnitude > 6
		end
	end
	void.CFrame = camera.CFrame * CFrame.new(0, 0, -(camDistance + 70 + (grid.width + grid.depth) * 2))
	-- Turned so a wall is between us and the room? Hide that wall.
	setWallsHidden("x", direction.X < -0.05)
	setWallsHidden("z", direction.Z < -0.05)
end)

----------------------------------------------------------------------------
-- Emotes (Roblox's own animations; they show for everyone)
----------------------------------------------------------------------------

local EMOTES = {
	R15 = { wave = 507770239, dance = 507771019, laugh = 507770818, cheer = 507770677 },
	R6 = { wave = 128777973, dance = 182435998, laugh = 129423131, cheer = 129423030 },
}
local emoteTrack: AnimationTrack? = nil

local function stopEmote()
	if emoteTrack then
		emoteTrack:Stop(0.2)
		emoteTrack = nil
	end
end

local function playEmote(name: string)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not humanoid or not animator then
		return
	end
	local set = if humanoid.RigType == Enum.HumanoidRigType.R15 then EMOTES.R15 else EMOTES.R6
	local id = set[name]
	if not id then
		return
	end
	stopEmote()
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. id
	local track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = name == "dance"
	track:Play(0.2)
	emoteTrack = track
end

-- Walking stops a dance.
Walk.onStart = stopEmote

----------------------------------------------------------------------------
-- State (a copy of what the server has, used for placing previews)
----------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "Hablox"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local state = nil
local placing: { typeId: string, rot: number }? = nil
local selectedId: number? = nil
local ghost: Model? = nil
local ghostKey: string? = nil
local highlight = Instance.new("Highlight")
highlight.FillTransparency = 1
highlight.OutlineColor = Color3.fromRGB(255, 196, 61)
highlight.DepthMode = Enum.HighlightDepthMode.Occluded

local function send(action: string, data: any?)
	remote:FireServer(action, data)
end

local function itemModel(id: number): Model?
	local folder = currentRoom()
	local items = folder and folder:FindFirstChild("Items")
	if not items then
		return nil
	end
	for _, m in ipairs(items:GetChildren()) do
		if m:GetAttribute("ItemId") == id then
			return m :: Model
		end
	end
	return nil
end

local function selectItem(id: number?)
	selectedId = id
	Hud.showSelection(if id and state then state.items[id] else nil)
	highlight.Adornee = if id then itemModel(id) else nil
	highlight.Parent = if id then Workspace else nil
end

local function clearGhost()
	if ghost then
		ghost:Destroy()
		ghost = nil
		ghostKey = nil
	end
end

-- A see-through copy of a piece where it would go: its own colours when it
-- fits there, red when it doesn't. Returns whether it fits.
-- movingId = the piece being moved (it doesn't get in its own way).
local function showGhost(typeId: string, rot: number, tx: number?, ty: number?, movingId: number?): boolean
	if not state or tx == nil or ty == nil then
		clearGhost()
		return false
	end
	local def = Furniture.defs[typeId]
	local ok, _, z = RoomRules.canPlace(state, def, tx, ty, rot, movingId)
	if not ok and RoomGrid.exists(grid, tx, ty) then
		z = RoomRules.liftAt(state, tx, ty) -- on top of whatever is in the way
	end
	local key = string.format("%s:%d:%d:%d:%s:%s", typeId, rot, tx, ty, tostring(ok), tostring(z))
	if key == ghostKey then
		return ok
	end
	clearGhost()
	local model = World3D.buildItem(grid, typeId, tx, ty, rot, 0, z)
	World3D.ghostify(model, not ok)
	model.Parent = Workspace
	ghost, ghostKey = model, key
	return ok
end

-- Hides a piece on this screen only (while its ghost is being dragged).
local hiddenId: number? = nil
local function setHidden(id: number?)
	if hiddenId and hiddenId ~= id then
		local model = itemModel(hiddenId)
		if model then
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 0
				end
			end
		end
	end
	hiddenId = id
	local model = id and itemModel(id)
	if model then
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = 1
			end
		end
	end
end

-- Dragging a piece to another tile: where the pointer grabbed it, where its
-- ghost is now, and whether it fits there.
local drag: { id: number, rot: number, dx: number, dy: number, sx: number, sy: number, moved: boolean, x: number, y: number, ok: boolean }? = nil

local function cancelDrag()
	if drag then
		drag = nil
		clearGhost()
		setHidden(nil)
	end
end

local function setPlacing(typeId: string?)
	cancelDrag()
	if typeId then
		placing = { typeId = typeId, rot = Furniture.defs[typeId].rotations[1] }
		selectItem(nil)
	else
		placing = nil
	end
	clearGhost()
	Hud.showPlacing(typeId)
	Drawer.setPlacing(typeId)
end

-- Switches between playing (walk, sit, use things) and editing the room.
local function setEditing(on: boolean)
	editing = on
	Vibe.setEditing(on)
	stopEmote()
	setPlacing(nil)
	selectItem(nil)
	Hud.showPlayer(nil)
	Hud.setEditing(on)
	Feel.hover(nil, nil)
end

----------------------------------------------------------------------------
-- Messages from the server
----------------------------------------------------------------------------

local handlers = {}

-- Sent when we arrive in a room (at the start, and after changing rooms).
function handlers.snapshot(data)
	local newGrid = RoomGrid.fromLayout(data.layout)
	newGrid.origin = data.origin
	local changed = data.roomId ~= roomId or state == nil
	Hud.showLift(nil)
	grid = newGrid
	roomId = data.roomId
	roomCenter = World3D.roomCenter(grid)
	state = { grid = grid, items = {}, avatars = {} }
	for _, item in ipairs(data.items) do
		state.items[item.id] = item
	end
	Walk.clear()
	for _, avatar in ipairs(data.avatars) do
		state.avatars[avatar.userId] = avatar
		Walk.set(avatar)
	end
	if changed then
		camFocus = roomCenter -- jump straight to the new room
		hiddenSides = {}
		signs:ClearAllChildren()
		setEditing(false)
		Hud.showSuite(nil)
		watchRoom()
	end
	previewGrow(nil)
	clearGhost()
	Feel.hover(nil, nil)
	Feel.init(grid)
	Hud.setRoom(data)
	Vibe.set(roomId, grid, data.vibe)
	Drawer.setRoom(data.layout.look or {}, data.vibe or {})
	Music.setHere(data.title ~= nil and data.title.key == "room.lobby")
end

function handlers.editing(on)
	setEditing(on)
	if on then
		Hud.toast(Text.get("notice.editHint"))
	end
end

-- The owner repainted the walls or the floor.
function handlers.look(look)
	grid.look = look
	Drawer.setRoom(look, nil)
end

-- The owner changed the music, the lighting or the party effects.
function handlers.vibe(vibe)
	Vibe.set(roomId, grid, vibe)
	Drawer.setRoom(nil, vibe)
end

function handlers.roomList(entries)
	Hud.showRooms(entries)
end

function handlers.join(avatar)
	Walk.set(avatar)
	if state then
		state.avatars[avatar.userId] = avatar
	end
end

function handlers.leave(userId)
	Walk.remove(userId)
	if state then
		state.avatars[userId] = nil
	end
end

function handlers.move(data)
	Walk.push(data)
	local avatar = state and state.avatars[data.userId]
	if avatar then
		avatar.x, avatar.y, avatar.dir, avatar.sit = data.x, data.y, data.dir, data.sit
	end
end

function handlers.avatar(avatar)
	if state then
		state.avatars[avatar.userId] = avatar
	end
end

local function itemSpot(item): Vector3
	return World3D.tileCenter(grid, item.x, item.y)
end

function handlers.itemAdd(item)
	if state then
		state.items[item.id] = item
		Feel.play("place", itemSpot(item))
		ghostKey = nil -- what fits here has changed
	end
end

function handlers.itemUpdate(item)
	if not state then
		return
	end
	local before = state.items[item.id]
	if before and before.state ~= item.state then
		Feel.play("toggle", itemSpot(item))
	elseif before and (before.x ~= item.x or before.y ~= item.y or before.rot ~= item.rot) then
		Feel.play("place", itemSpot(item))
	end
	state.items[item.id] = item
	ghostKey = nil
	if hiddenId == item.id then
		setHidden(nil) -- the moved piece is back (or never left)
	end
	if selectedId == item.id then
		Hud.showSelection(item)
		-- The new model arrives from the server shortly; re-attach the outline.
		task.delay(0.2, function()
			if selectedId == item.id then
				highlight.Adornee = itemModel(item.id)
			end
		end)
	end
end

function handlers.itemRemove(id)
	if not state then
		return
	end
	local before = state.items[id]
	if before then
		Feel.play("pickup", itemSpot(before))
	end
	state.items[id] = nil
	ghostKey = nil
	if selectedId == id then
		selectItem(nil)
	end
end

function handlers.notice(data)
	Hud.toast(Text.get(data.key, data.args))
end

-- The elevator's buttons.
function handlers.liftPanel(data)
	Feel.play("ui")
	Hud.showLift(data)
end

function handlers.talk(data)
	local item = state and state.items[data.id]
	if item then
		Feel.play("ui", itemSpot(item)) -- the bell on the desk
	end
end

function handlers.wallet(data)
	Hud.setWallet(data)
end

function handlers.suite(data)
	Hud.showSuite(data)
end

function handlers.bell(visitor)
	Feel.play("ui")
	Hud.addBell(visitor)
end

function handlers.bellGone(userId)
	Hud.removeBell(userId)
end

function handlers.roll(data)
	Hud.toast(string.format("%s rolled a %d!", tostring(data.name), data.number))
	local item = state and state.items[data.id]
	if item then
		Feel.play("click", itemSpot(item))
	end
end

function handlers.vend(data)
	local item = state and state.items[data.id]
	if item then
		Feel.play("place", itemSpot(item))
	end
end

function handlers.teleport(data)
	local item = state and state.items[data.from]
	if item then
		Feel.play("pickup", itemSpot(item))
	end
end

remote.OnClientEvent:Connect(function(kind, data)
	local handler = handlers[kind]
	if handler then
		handler(data)
	end
end)

----------------------------------------------------------------------------
-- What's under the pointer?
----------------------------------------------------------------------------

local function screenPoint(input: InputObject?): Vector2
	if input and input.UserInputType == Enum.UserInputType.Touch then
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + inset
	end
	return UserInputService:GetMouseLocation()
end

-- Returns the tile under the pointer, the furniture item (if any) hit first,
-- and whether a door was hit.
local function pick(point: Vector2): (number?, number?, number?, boolean?)
	local camera = Workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	local params = RaycastParams.new()
	local exclude = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(exclude, p.Character)
		end
	end
	if ghost then
		table.insert(exclude, ghost)
	end
	local dragged = drag and itemModel(drag.id)
	if dragged then
		table.insert(exclude, dragged)
	end
	local roomFolder = currentRoom()
	local room = roomFolder and roomFolder:FindFirstChild("Room")
	for side, hidden in pairs(hiddenSides) do
		local folder = room and room:FindFirstChild("Walls" .. string.upper(side))
		if hidden and folder then
			table.insert(exclude, folder)
		end
	end
	params.FilterDescendantsInstances = exclude
	params.FilterType = Enum.RaycastFilterType.Exclude
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	if not result then
		return nil, nil, nil
	end
	local door = result.Instance:FindFirstAncestor("Door")
	if door and door:GetAttribute("DoorX") then
		return door:GetAttribute("DoorX"), door:GetAttribute("DoorY"), nil, true
	end
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	local itemId = model and model:GetAttribute("ItemId")
	local tx = result.Instance:GetAttribute("TileX")
	local ty = result.Instance:GetAttribute("TileY")
	if tx == nil then
		tx, ty = World3D.tileAt(grid, result.Position - result.Normal * 0.05)
	end
	if not RoomGrid.exists(grid, tx, ty) then
		tx, ty = nil, nil
	end
	return tx, ty, itemId
end

-- The ghost of the piece being placed, under the pointer.
local function placingGhost(point: Vector2?)
	if placing then
		local tx, ty = pick(point or screenPoint(nil))
		showGhost(placing.typeId, placing.rot, tx, ty)
	end
end

-- R: turns the piece being placed, the one being dragged, or the chosen one.
local function rotateNow()
	if placing then
		placing.rot = Furniture.nextRotation(Furniture.defs[placing.typeId], placing.rot)
		ghostKey = nil
		placingGhost()
	elseif drag and drag.moved and state then
		local item = state.items[drag.id]
		if item then
			drag.rot = Furniture.nextRotation(Furniture.defs[item.type], drag.rot)
			drag.ok = showGhost(item.type, drag.rot, drag.x, drag.y, drag.id)
		end
	elseif selectedId then
		send("rotate", { id = selectedId })
	end
end

----------------------------------------------------------------------------
-- Controls
----------------------------------------------------------------------------

Hud.build(gui, {
	-- Goes through Roblox's own chat (and its filter); shows as a bubble.
	onSay = function(text: string)
		local channels = TextChatService:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		local ok = general and pcall(function()
			general:SendAsync(text)
		end)
		if not ok then
			Hud.toast(Text.get("notice.cantSay"))
		end
	end,
	onGoHome = function()
		Feel.play("ui")
		send("enter", { id = "home:" .. player.UserId .. ":1" })
	end,
	onRotatePlacing = function()
		rotateNow()
	end,
	onCancelPlacing = function()
		setPlacing(nil)
	end,
	onToggleEdit = function()
		Feel.play("ui")
		send("edit", { on = not editing })
	end,
	onRotate = function()
		rotateNow()
	end,
	onPickUp = function()
		if selectedId then
			send("pickup", { id = selectedId })
		end
	end,
	onDeselect = function()
		selectItem(nil)
	end,
	onEmote = function(name: string)
		Feel.play("ui")
		playEmote(name)
	end,
	onPlayerAction = function(action: string, other: Player)
		Feel.play("ui")
		if action == "wave" then
			playEmote("wave")
		elseif action == "walk" then
			local avatar = state and state.avatars[other.UserId]
			if avatar then
				stopEmote()
				send("walk", { x = avatar.x, y = avatar.y })
			end
		elseif action == "out" or action == "hour" or action == "day" or action == "forever" then
			send("sendOut", { userId = other.UserId, ban = if action == "out" then nil else action })
			Hud.showPlayer(nil)
		elseif action == "friend" then
			pcall(function()
				StarterGui:SetCore("PromptSendFriendRequest", other)
			end)
		end
	end,
	onOpenRooms = function()
		Feel.play("ui")
		send("rooms")
	end,
	onEnterRoom = function(id: string)
		Feel.play("ui")
		Hud.showRooms(nil)
		send("enter", { id = id })
	end,
	onLift = function(floor: number)
		Feel.play("ui")
		Hud.showLift(nil)
		send("lift", { floor = floor })
	end,
	sideLabel = sideLabel,
	onOpenSuite = function()
		Feel.play("ui")
		send("suite")
	end,
	onPreviewGrow = previewGrow,
	onGrow = function(side: string)
		send("grow", { side = side })
	end,
	onAddRoom = function(kind: string)
		send("addRoom", { kind = kind })
	end,
	onSetMode = function(mode: string)
		Feel.play("ui")
		send("setMode", { mode = mode })
	end,
	onForget = function(userId: number)
		Feel.play("ui")
		send("forget", { userId = userId })
	end,
	onAnswer = function(userId: number, reply: string)
		Feel.play("ui")
		send("answer", { userId = userId, reply = reply })
	end,
	onTestCoins = function()
		send("testCoins")
	end,
	onZoom = function(step: number)
		Feel.play("ui")
		zoom(step)
	end,
	onTurn = function(step: number)
		Feel.play("ui")
		turnCamera(step)
	end,
	onMute = function(on: boolean)
		Feel.play("ui")
		Music.setMuted(on)
	end,
})

Hud.addEditOnly(Drawer.build(gui, Hud.kit, {
	onPickFurniture = function(typeId: string)
		Feel.play("ui")
		if placing and placing.typeId == typeId then
			setPlacing(nil)
		else
			setPlacing(typeId)
		end
	end,
	onLeaveFurniture = function()
		setPlacing(nil)
	end,
	onLook = function(look)
		Feel.play("ui")
		send("look", look)
	end,
	onVibe = function(vibe)
		Feel.play("ui")
		send("vibe", vibe)
	end,
}))

-- Another player under the pointer?
local function pickPlayer(point: Vector2): Player?
	local camera = Workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	local characters = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(characters, p.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = characters
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
	local model = result and result.Instance:FindFirstAncestorOfClass("Model")
	while model and model.Parent ~= Workspace do
		model = model:FindFirstAncestorOfClass("Model")
	end
	return if model then Players:GetPlayerFromCharacter(model) else nil
end

local function onClick(point: Vector2)
	if not state then
		return
	end
	if not editing then
		local other = pickPlayer(point)
		if other and other ~= player then
			selectItem(nil)
			Hud.showPlayer(other)
			Feel.play("ui")
			return
		end
	end
	Hud.showPlayer(nil)
	Hud.showLift(nil)
	local tx, ty, itemId, onDoor = pick(point)
	if placing then
		if tx and ty then
			local def = Furniture.defs[placing.typeId]
			local ok, why = RoomRules.canPlace(state, def, tx, ty, placing.rot)
			if ok then
				-- Stays in hand: click more tiles to place more of them.
				send("place", { type = placing.typeId, x = tx, y = ty, rot = placing.rot })
			else
				Hud.toast(Text.get("notice.cantPlaceWhy", { why = Text.get("why." .. tostring(why)) }))
			end
		end
		return
	end
	local item = itemId and state.items[itemId]
	if editing then
		-- Click a piece to choose it; keep holding and move to drag it.
		selectItem(if item then item.id else nil)
		if item and tx and ty then
			Feel.play("ui")
			drag = { id = item.id, rot = item.rot, dx = tx - item.x, dy = ty - item.y, sx = tx, sy = ty, moved = false, x = item.x, y = item.y, ok = true }
		end
		return
	end
	-- A door, or the tile in front of one whose wall is hidden right now.
	local door = tx and ty and not itemId and RoomGrid.doorAt(grid, tx, ty)
	if door and (onDoor or hiddenSides[door.wall]) then
		stopEmote()
		send("door", { x = door.x, y = door.y })
		Feel.flash(door.x, door.y)
		Feel.play("click")
		return
	end
	-- Playing: furniture does its thing straight away, floor means walk there.
	local def = item and Furniture.defs[item.type]
	if item and def and def.use then
		stopEmote()
		Feel.play("ui")
		if def.use == "sit" and tx and ty and RoomRules.itemCovers(item, tx, ty) then
			send("walk", { x = tx, y = ty }) -- the cushion we clicked
		else
			send("use", { id = item.id })
		end
	elseif tx and ty and RoomRules.isWalkable(state, tx, ty) then
		stopEmote()
		send("walk", { x = tx, y = ty })
		Feel.flash(tx, ty)
		Feel.play("click")
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		onClick(screenPoint(input))
	elseif t == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.R and editing then
			rotateNow()
		elseif (input.KeyCode == Enum.KeyCode.Delete or input.KeyCode == Enum.KeyCode.Backspace) and editing and selectedId then
			cancelDrag()
			send("pickup", { id = selectedId })
		elseif input.KeyCode == Enum.KeyCode.Slash then
			Hud.focusChat()
		elseif input.KeyCode == Enum.KeyCode.Q then
			turnCamera(-1)
		elseif input.KeyCode == Enum.KeyCode.E then
			turnCamera(1)
		elseif input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
			zoom(1)
		elseif input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
			zoom(-1)
		elseif input.KeyCode == Enum.KeyCode.Escape then
			cancelDrag()
			setPlacing(nil)
			selectItem(nil)
			Hud.showPlayer(nil)
		end
	end
end)

-- The pointer moved while a piece is held: its ghost follows.
local function dragTo(point: Vector2)
	local item = drag and state and state.items[drag.id]
	if not drag or not item then
		cancelDrag()
		return
	end
	local tx, ty = pick(point)
	if not tx or not ty or (not drag.moved and tx == drag.sx and ty == drag.sy) then
		return
	end
	if not drag.moved then
		drag.moved = true
		setHidden(drag.id)
		highlight.Parent = nil
	end
	drag.x, drag.y = tx - drag.dx, ty - drag.dy
	drag.ok = showGhost(item.type, drag.rot, drag.x, drag.y, drag.id)
end

-- Let go: the piece moves there if it fits, or stays where it was.
local function drop()
	local held = drag
	drag = nil
	if not held or not held.moved then
		return
	end
	clearGhost()
	local item = state and state.items[held.id]
	if item and held.ok and (held.x ~= item.x or held.y ~= item.y or held.rot ~= item.rot) then
		send("move", { id = held.id, x = held.x, y = held.y, rot = held.rot })
		-- The server answers with the piece in its new place; if nothing comes,
		-- show it again where it was.
		task.delay(1.5, function()
			if hiddenId == held.id and not drag then
				setHidden(nil)
			end
		end)
	else
		setHidden(nil)
		if item and not held.ok then
			Feel.play("toggle")
		end
	end
	if selectedId == held.id then
		highlight.Parent = Workspace
	end
end

UserInputService.InputChanged:Connect(function(input, processed)
	if input.UserInputType == Enum.UserInputType.MouseWheel and not processed then
		zoom(if input.Position.Z > 0 then 1 else -1)
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch and drag then
		dragTo(screenPoint(input))
	elseif input.UserInputType == Enum.UserInputType.MouseMovement then
		if drag then
			dragTo(screenPoint(nil))
			return
		end
		if placing then
			Feel.hover(nil, nil)
			placingGhost()
			return
		end
		local tx, ty = pick(screenPoint(nil))
		if not editing and state and tx and ty and RoomRules.isWalkable(state, tx, ty) then
			Feel.hover(tx, ty)
		else
			Feel.hover(nil, nil)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		drop()
	end
end)

send("hello")
