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
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Furniture = require(Shared.Furniture)
local World3D = require(Shared.World3D)
local Layouts = require(Shared.Layouts)
local Text = require(Shared.Text)

-- The title card goes up first, before anything heavy is loaded.
local Intro = require(script.Parent.Intro)
Intro.show()

local Hud = require(script.Parent.Hud)
local Feel = require(script.Parent.Feel)
local Walk = require(script.Parent.Walk)
local Music = require(script.Parent.Music)
local Vibe = require(script.Parent.Vibe)
local Drawer = require(script.Parent.Drawer)
local Leak = require(script.Parent.Leak)
local City = require(script.Parent.City)
local Floor = require(script.Parent.Floor)
local Ride = require(script.Parent.Ride)
local Arcade = require(script.Parent.Arcade)
local Places = {
	pointer = require(script.Parent.Pointer),
	guests = require(script.Parent.Guests),
	gallery = require(script.Parent.Gallery),
	cinema = require(script.Parent.Cinema),
	skyline = require(script.Parent.Skyline),
	nature = require(script.Parent.Nature),
	atrium = require(script.Parent.Atrium),
	passport = require(script.Parent.Passport),
	goals = require(script.Parent.Goals),
	pets = require(script.Parent.Pets),
	stay = require(script.Parent.StayCard),
	season = require(script.Parent.Season),
	helping = require(script.Parent.Helping),
	hunt = require(script.Parent.Hunt),
	askGoals = function() end, -- asks the server again, set below
	viewing = false, -- looking through the telescope or at the big screen
	show = function(_on: boolean) end, -- our buttons, set below
}
local Cat = require(script.Parent.Cat)
local Suites = require(Shared.Suites)
local Looks = require(Shared.Looks)
local Hotel = require(Shared.Hotel)
local Pricing = require(Shared.Pricing)
local Rarity = require(Shared.Rarity)
local Cosy = require(Shared.Cosy)
local Fit = require(script.Parent.Fit)
local Phone = require(script.Parent.Phone)
local Staff = require(script.Parent.Staff)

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

local zoomLevel = 2 -- 0 in the lobby: a low look out over the city
local opening: number? = 6 -- seconds the game opens on that look, before it glides in
local cityView = 1 -- how far the camera has moved into that look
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
			local small = math.max(Fit.scale(), 0.75) -- (signs shrink on a phone too)
			label.Size = UDim2.fromOffset(0, 20 * small)
			label.BackgroundColor3 = Color3.fromRGB(92, 58, 36)
			label.BorderSizePixel = 0
			label.Font = Enum.Font.Arcade
			label.TextSize = 14 * small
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
	zoomLevel = math.clamp(zoomLevel + step, if City.shown() then 0 else 1, #ZOOM_DISTANCES)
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
	local distance = ZOOM_DISTANCES[math.max(1, zoomLevel)] * math.max(1, (if big then (if zoomLevel > 1 then 13 else 20) else tiles) / 10)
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
	editShift += ((if editing then 0.14 else 0) - editShift) * blend
	camera.CFrame = CFrame.lookAt(camFocus + direction * camDistance, camFocus) * CFrame.new(0, -camDistance * EDIT_SHIFT_SPAN * editShift, 0)
	-- Zoomed all the way out in the lobby: down low behind the room, with the
	-- streets and the houses all round.
	if zoomLevel < 1 and (editing or not City.shown()) then
		zoomLevel = 1
	end
	if opening and City.shown() then
		opening -= dt
		if opening <= 0 or zoomLevel ~= 2 or editing then
			opening = nil
		end
	end
	local wide = zoomLevel < 1 or opening ~= nil
	cityView += ((if wide then 1 else 0) - cityView) * (1 - math.exp(-dt * (if wide then 4 else 2.2)))
	if not City.shown() then
		cityView = 0
	end
	if cityView > 0.002 then
		local flat = Vector3.new(dir.X, 0, dir.Z).Unit
		local eye = roomCenter + flat * 104 + Vector3.new(0, 68, 0)
		local out = CFrame.lookAt(eye, eye - flat - Vector3.new(0, 0.39, 0))
		camera.CFrame = camera.CFrame:Lerp(out, cityView)
		camera.FieldOfView = CAMERA_FOV + (44 - CAMERA_FOV) * cityView
	end
	-- From far away Roblox stops drawing lamp light, and the hotel's dark wood
	-- needs a little more of it: make up for both.
	local lift = if grid.style == "hall" then 0.6 elseif grid.style == "lobby" then 0.3 else 0
	Lighting.ExposureCompensation = math.max(lift, math.clamp((camDistance - 280) / 120, 0, 1) * 0.75 * (1 - cityView))
	-- A door's sign would cover the speech bubble of someone standing there.
	for _, sign in ipairs(signs:GetChildren()) do
		if sign:IsA("BillboardGui") and sign.Adornee and root then
			local gap = (sign.Adornee :: BasePart).Position - (root :: BasePart).Position
			sign.Enabled = Vector2.new(gap.X, gap.Z).Magnitude > 6 and (sign.Adornee :: BasePart).LocalTransparencyModifier < 0.5
		end
	end
	-- The lobby looks out on the city: there the sheet is the far-off haze.
	-- An eye to the rooftop's telescope: the camera looks out over the city.
	local view, fov = Places.skyline.view()
	if not view then
		view, fov = Places.cinema.view(camera.CFrame, CAMERA_FOV)
	end
	if view then
		camera.CFrame, camera.FieldOfView = view, fov
	end
	if (view ~= nil) ~= Places.viewing then
		Places.viewing = view ~= nil
		Places.show(not Places.viewing)
	end
	local haze = Places.skyline.haze()
	local lobby = City.shown() or haze ~= nil
	void.Color = haze or (if lobby then City.haze() else Color3.new(0, 0, 0))
	void.CFrame = camera.CFrame * CFrame.new(0, 0, -(camDistance + (if lobby then 700 else 70 + (grid.width + grid.depth) * 2)))
	-- Turned so a wall is between us and the room? Hide that wall.
	setWallsHidden("x", direction.X < -0.05)
	setWallsHidden("z", direction.Z < -0.05)
	Places.atrium.step(direction)
	if World3D.walledIn(grid.style) then
		setWallsHidden("fx", direction.X > 0.05)
		setWallsHidden("fz", direction.Z > 0.05)
	end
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
	Floor.dance(false)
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
	if name == "dance" and Floor.dances() then
		Floor.dance(true) -- in the dance hall everybody dances in step
		return
	end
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
Fit.attach(gui)
gui.Parent = player:WaitForChild("PlayerGui")

local state = nil
local placing: { typeId: string, code: string, rot: number }? = nil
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

Floor.init(send)
Places.hunt.onTake = function()
	stopEmote()
	send("huntTake")
end
Places.hunt.onGo = function(there: string)
	Feel.play("ui")
	send("enter", { id = there })
end
Places.helping.onStop = function(userId: number)
	send("help", { userId = userId, on = false })
end
Places.helping.onBack = function()
	send("help", { back = true })
end
Places.gallery.init(send)
Places.passport.busy = function()
	return Places.viewing or Arcade.isOpen()
end
Places.show = function(on: boolean)
	gui.Enabled = on
	signs.Parent = if on then player.PlayerGui else nil -- (no door names in a photo)
	Floor.setShown(on) -- (no "Eat" button across the telescope)
	require(script.Parent.Names).setShown(on)
	Places.passport.setShown(on and not editing)
	Places.goals.setShown(on and not editing)
	Places.pets.setShown(on and not editing)
	Places.helping.setShown(on)
	Places.hunt.setShown(on and not editing)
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

local function setPlacing(code: string?)
	cancelDrag()
	local typeId = Rarity.parse(code)
	if code and typeId then
		placing = { typeId = typeId, code = code, rot = Furniture.defs[typeId].rotations[1] }
		selectItem(nil)
	else
		placing = nil
	end
	clearGhost()
	Hud.showPlacing(typeId, code)
	Drawer.setPlacing(if typeId then code else nil)
end

-- Switches between playing (walk, sit, use things) and editing the room.
-- Stops picking a spot for a new door (filled in further down).
local stopDoorPick = function() end

local doors = { price = nil :: number?, have = 0, saved = 0 } -- doors in the bag, and what one more costs
local tileCount = 0 -- floor tiles in our room, for the price of more
local inSuite = false -- in somebody's suite (the hotel's own furniture has no rarity)

-- The cosy stars of the lounge we stand in. fresh = we just walked in, so
-- nothing is celebrated; after that a new star gets a pop and a line.
local cosyStars = 0
local cosyMine = false
local function showCosy(fresh: boolean)
	if not state or not inSuite then
		Hud.setCosy(nil)
		return
	end
	local result = Cosy.score(state.items)
	local gained = not fresh and result.stars > cosyStars
	cosyStars = result.stars
	Hud.setCosy(result, cosyMine, gained)
	if gained and cosyMine then
		-- Said once it stays put: many pieces can land one after another.
		local stars = result.stars
		task.delay(0.7, function()
			if cosyMine and cosyStars == stars then
				Hud.toast(Text.get(if stars == 5 then "cosy.max" else "cosy.up", { n = stars }))
			end
		end)
	end
end

-- Puts the floor tool down (filled in further down).
local stopFloorTool = function() end

-- Redraws the first-visit guide (filled in further down).
local tour: any = nil -- { step, number, floor, spot } from the server
local paintTour = function() end

local function setEditing(on: boolean, helper: boolean?)
	editing = on
	Places.passport.setShown(not on)
	Places.goals.setShown(not on)
	Places.pets.setShown(not on)
	Places.hunt.setShown(not on)
	Vibe.setEditing(on)
	stopEmote()
	stopDoorPick()
	stopFloorTool()
	setPlacing(nil)
	selectItem(nil)
	Hud.showPlayer(nil)
	Hud.setEditing(on, helper)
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
	if changed and state then
		Hud.clearWindows() -- what was open belonged to the last room
		Phone.roomChanged()
	end
	grid = newGrid
	roomId = data.roomId
	roomCenter = World3D.roomCenter(grid)
	-- The lobby looks out on the city.
	if grid.style == "lobby" then
		City.show(grid)
	else
		City.show(nil)
	end
	City.setMuted(Music.isMuted())
	state = { grid = grid, items = {}, avatars = {} }
	for _, item in ipairs(data.items) do
		state.items[item.id] = item
	end
	Walk.clear()
	for _, avatar in ipairs(data.avatars) do
		state.avatars[avatar.userId] = avatar
		Walk.set(avatar)
	end
	Intro.done() -- (only the first time does anything)
	-- The hotel cat lives in the lobby.
	if grid.style == "lobby" then
		Cat.show(state, function()
			send("pet")
		end)
	else
		Cat.hide()
	end
	Places.guests.show(roomId, state)
	if changed then
		Places.hunt.setRoom(state)
	end
	Places.pets.show(state, data.pet, data.mine and data.number == 1)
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
	stopDoorPick()
	tileCount = data.tiles or 0
	inSuite = data.ownerId ~= nil
	stopFloorTool()
	Feel.hover(nil, nil)
	Feel.init(grid)
	Hud.setRoom(data)
	cosyMine = data.mine == true
	showCosy(true)
	Hud.setLikes(nil)
	Hud.setGuestbook(nil)
	if data.ownerId then
		send("likes")
		send("guestbook")
	end
	Vibe.set(roomId, grid, data.vibe)
	if changed then
		Floor.setRoom(roomId, grid, data.items)
		Arcade.setRoom(grid, data.items)
		Places.gallery.setRoom(roomId, grid, data.items)
		Places.cinema.setRoom(roomId, grid, data.items)
		Places.skyline.setRoom(grid)
		Places.atrium.setRoom(roomId, grid)
		Places.nature.setRoom(roomId, grid, data.items)
		Places.passport.setRoom(roomId)
		require(script.Parent.Followers).setRoom(state)
		Ride.arrived()
	end
	Leak.setRoom(roomId)
	Drawer.setRoom(data.layout.look or {}, data.vibe or {})
	Music.setHere(data.title ~= nil and data.title.key == "room.lobby")
	if changed then
		Hud.showGame(nil)
	end
	paintTour()
end

local placeWhenEditing: string? = nil -- "Place it now" from a crate
-- The host of this lounge asked for help with arranging it.
function handlers.helping(data)
	Hud.setHelping(data.on)
	Hud.toast(if data.on then Text.get("help.asked", { name = data.name }) else Text.get("help.over"))
	Feel.play("ui")
end

-- Somebody opened their doors to everyone.
function handlers.openHouse(data)
	Hud.toast(Text.get("open.news", { name = data.name, what = Text.get("open." .. data.idea) }))
end

-- Who is helping us, and whether there is something to put back.
function handlers.helpers(data)
	Places.helping.set(data)
end

function handlers.editing(on, helper)
	setEditing(on, helper)
	if on and helper then
		Hud.toast(Text.get("help.how"))
		return
	end
	if on and placeWhenEditing then
		setPlacing(placeWhenEditing)
	end
	placeWhenEditing = nil
	paintTour()
	if on and (not tour or (tour.step or 7) >= 7) then -- (the guide says it already)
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

-- A suite's door opened in this hallway.
function handlers.doorBurst(spot)
	Leak.burst(spot)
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
		showCosy(false)
		Feel.play("place", itemSpot(item))
		ghostKey = nil -- what fits here has changed
		-- The piece drops in with a little bounce and a puff of dust.
		do
			task.spawn(function()
				local model: Model? = nil
				for _ = 1, 20 do
					model = itemModel(item.id)
					if model then
						break
					end
					task.wait(0.05)
				end
				if not model then
					return
				end
				local home = model:GetPivot()
				-- A Legendary, Exotic or Mythic piece arrives with a burst of
				-- its own colour: a ring that races outwards and a shower of sparks.
				local auraColor, auraRank = model:GetAttribute("AuraColor"), model:GetAttribute("AuraRank")
				if typeof(auraColor) == "Color3" and type(auraRank) == "number" then
					local spot = itemSpot(item)
					-- A rising chime: two notes for Legendary, up to four for Mythic.
					for note = 1, auraRank do
						task.delay(0.1 * note, function()
							Feel.play("rare", nil, 0.7 + 0.18 * note)
						end)
					end
					local wave = Instance.new("Part")
					wave.Anchored, wave.CanCollide, wave.CanQuery, wave.CanTouch = true, false, false, false
					wave.Shape = Enum.PartType.Cylinder
					wave.Material = Enum.Material.Neon
					wave.Color = auraColor
					wave.Transparency = 0.25
					wave.Size = Vector3.new(0.12, 1, 1)
					wave.CFrame = CFrame.new(spot + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.pi / 2)
					wave.Parent = Workspace
					local reach = 8 + auraRank * 4
					TweenService:Create(wave, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.12, reach, reach), Transparency = 1 }):Play()
					local burst = Instance.new("ParticleEmitter")
					burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
					burst.Color = ColorSequence.new(Color3.new(1, 1, 1), auraColor)
					burst.LightEmission = 1
					burst.Rate = 0
					burst.Lifetime = NumberRange.new(0.8, 1.5)
					burst.Speed = NumberRange.new(8, 16)
					burst.Drag = 3
					burst.SpreadAngle = Vector2.new(180, 180)
					burst.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
					burst.Parent = wave
					burst:Emit(14 * auraRank)
					Debris:AddItem(wave, 2)
				end
				local drop = Instance.new("NumberValue")
				drop.Value = 1.8
				drop.Changed:Connect(function(v)
					if model.Parent then
						model:PivotTo(home + Vector3.new(0, v, 0))
					end
				end)
				model:PivotTo(home + Vector3.new(0, 1.8, 0))
				TweenService:Create(drop, TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Value = 0 }):Play()
				Debris:AddItem(drop, 0.7)
				local size = model:GetExtentsSize()
				local puff = Instance.new("Part")
				puff.Anchored, puff.CanCollide, puff.CanQuery, puff.Transparency = true, false, false, 1
				puff.Size = Vector3.new(math.max(1, size.X * 0.8), 0.2, math.max(1, size.Z * 0.8))
				puff.Position = itemSpot(item)
				puff.Parent = Workspace
				local dust = Instance.new("ParticleEmitter")
				dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
				dust.Color = ColorSequence.new(Color3.fromRGB(236, 222, 200))
				dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
				dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.2) })
				dust.Lifetime = NumberRange.new(0.4, 0.7)
				dust.Speed = NumberRange.new(2, 5)
				dust.SpreadAngle = Vector2.new(80, 80)
				dust.EmissionDirection = Enum.NormalId.Top
				dust.Rate = 0
				dust.Parent = puff
				task.delay(0.16, function()
					dust:Emit(10)
				end)
				Debris:AddItem(puff, 1.5)
			end)
		end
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
	showCosy(false)
	ghostKey = nil
	if selectedId == id then
		selectItem(nil)
	end
end

function handlers.notice(data)
	Hud.toast(Text.get(data.key, data.args))
end

-- The public floors: the dance hall's vote and meter, the lounge's menu.
function handlers.floor(data)
	Floor.update(data)
end

-- Our things are still in the server we just left.
function handlers.saveWait()
	Hud.toast(Text.get("save.wait"))
end

-- The lost keys: a hunt began, ended, or we found one.
function handlers.hunt(data)
	Places.hunt.set(data)
end

function handlers.passport(data)
	Places.passport.update(data)
end

function handlers.floorSong(data)
	local song = Looks.song(data.song)
	if song then
		Hud.toast(Text.get(if data.voted then "floor.voted" else "floor.song", { name = song.name }))
	end
end

function handlers.floorParty()
	Feel.play("rare")
	Hud.celebrate(Text.get("floor.party"))
end

function handlers.drinks(counter)
	Feel.play("ui")
	Floor.showMenu(counter)
end

-- The gallery, the cinema and the rooftop's telescope.
function handlers.gallery(data)
	Places.gallery.set(data)
end

function handlers.cinema(data)
	Places.cinema.set(data)
end

function handlers.picture(itemId)
	Places.gallery.look(itemId)
end

function handlers.watch()
	Feel.play("ui")
	Places.cinema.watch()
end

function handlers.stargaze()
	Feel.play("ui")
	Places.skyline.look()
end

-- The arcade.
function handlers.arcade(data)
	Feel.play("toggle")
	Arcade.open(data)
end

function handlers.arcadeResult(data)
	Arcade.result(data)
end

function handlers.arcadeScores(data)
	Arcade.setScores(data)
end

function handlers.arcadeBest(data)
	Feel.bubble(data.userId, Text.get("game.bestBy", { name = data.name, score = data.score, game = Text.get("game." .. data.game) }))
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

function handlers.tasks(data)
	Hud.setTasks(data)
end

function handlers.taskDone(data)
	Feel.play("place")
	Hud.toast(Text.get("task.toast", { text = Text.get("task." .. data.id, { n = "" }), m = data.monies }))
end

function handlers.likes(data)
	Hud.setLikes(data)
end

function handlers.news(data)
	Feel.play("ui")
	Hud.showNews(data)
end

-- Somebody tossed a coin into the wishing fountain: a splash for everyone,
-- and the fortune for the one who wished.
function handlers.wish(data)
	local item = state and state.items[data.id]
	if item then
		local def = Furniture.defs[item.type]
		local w, d = Furniture.footprint(def, item.rot or 0)
		local spot = World3D.tileCenter(state.grid, item.x + (w - 1) / 2, item.y + (d - 1) / 2)
		Feel.play("place", spot)
		-- a ring of drops thrown up from the water
		local part = Instance.new("Part")
		part.Anchored, part.CanCollide, part.CanQuery, part.Transparency = true, false, false, 1
		part.Size = Vector3.new(1.5, 0.2, 1.5)
		part.Position = spot + Vector3.new(0, 2.4, 0)
		local drops = Instance.new("ParticleEmitter")
		drops.Enabled = false
		drops.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		drops.Color = ColorSequence.new(Color3.fromRGB(190, 240, 255))
		drops.LightEmission = 0.6
		drops.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.05) })
		drops.Lifetime = NumberRange.new(0.5, 0.9)
		drops.Speed = NumberRange.new(9, 14)
		drops.SpreadAngle = Vector2.new(35, 35)
		drops.Acceleration = Vector3.new(0, -40, 0)
		drops.EmissionDirection = Enum.NormalId.Top
		drops.Parent = part
		part.Parent = workspace
		drops:Emit(26)
		game:GetService("Debris"):AddItem(part, 1.5)
	end
	if data.mine then
		Hud.toast(Text.get("wish." .. data.n))
		if data.xp then
			Hud.toast(Text.get("wish.xp", { n = data.xp }))
		end
	end
end

Places.pets.start(send)
function handlers.pet(data)
	Places.pets.changed(data)
end

function handlers.petDo(data)
	Places.pets.did(data)
end

function handlers.petMine(data)
	Places.pets.setMine(data)
end

function handlers.petLevel(level)
	Places.pets.levelUp(level)
end

function handlers.catPet()
	Cat.purr()
end

function handlers.collection(data)
	Hud.showCollection(data)
end

-- The goals card asks again a moment after anything that could move it.
do
	local asked = false
	Places.askGoals = function()
		if asked then
			return
		end
		asked = true
		task.delay(1.5, function()
			asked = false
			send("goals")
		end)
	end
	Places.goals.start(function(goal)
		Feel.play("ui")
		if goal.kind == "level" or goal.kind == "designer" or goal.kind == "bronze" or goal.kind == "silver" or goal.kind == "gold" or goal.kind == "cosyroom" then
			Hud.openLevel("level")
		elseif goal.kind == "season" then
			Places.season.show()
		elseif goal.kind == "theme" then
			send("top")
		else
			Hud.openBookAt(goal.kind, goal.id)
			send("collection")
		end
	end)
end
-- Our lounge fits this week's theme: a crate is on its way.
function handlers.themed(data)
	Feel.play("rare")
	Hud.celebrate(Text.get("theme.done"), Text.get("theme.doneSub", { name = data.name }))
end

-- Our signature rooms (shared/Signature), and any that were just signed.
function handlers.signature(data)
	Hud.setSignature(data)
	if #data.fresh > 0 then
		Feel.play("rare")
		local best = data.fresh[1]
		for _, one in ipairs(data.fresh) do
			best = if one.medal > best.medal then one else best
		end
		local sub = Text.get("signature.doneSub", { style = best.name })
		if #data.pieces > 0 then
			sub = Text.get("signature.piece", { style = best.name, name = Furniture.defs[data.pieces[1]].name })
		end
		Hud.celebrate(Text.get("signature.done." .. best.medal), sub)
	end
end

-- A new designer title (shared/Designer).
function handlers.designer(rank)
	Feel.play("rare")
	Hud.celebrate(Text.get("designer." .. rank), Text.get("designer.up"))
end

-- The season (shared/Season): how far we are, and a reward handed over.
function handlers.season(data)
	Places.season.set(data)
end
function handlers.seasonGot(reward)
	if reward.crate then
		Places.season.close() -- (the crate opens on the whole screen)
		return
	end
	Feel.play("rare")
	if reward.piece then
		Places.season.close()
		Hud.showReveal(reward.piece, true)
		Hud.celebrate(Places.season.nameOf(reward), Text.get("season.piece"))
	elseif reward.habloxs or reward.look then
		Hud.toast(Text.get("season.gotThing", { name = Places.season.nameOf(reward) }))
	else
		Hud.toast(Text.get("season.gotMonies", { n = reward.monies }))
	end
end
Places.season.onTake = function(gold)
	send("seasonTake", { gold = gold })
end

function handlers.goals(list)
	Places.goals.set(list)
end

function handlers.polished(data)
	Feel.play("rare")
	Hud.setPolished(data)
end

function handlers.found(ids)
	require(script.Parent.Styles).setFound(ids)
end

function handlers.giftList(data)
	Hud.showGive(data)
end

-- Somebody gave us Monies (the wallet shows the coins) or a piece.
function handlers.given(data)
	Feel.play("place")
	if data.monies then
		Hud.toast(Text.get("give.gotMonies", { name = data.name, n = data.monies }))
	else
		local typeId = Rarity.parse(data.code)
		local def = typeId and Furniture.defs[typeId]
		Hud.toast(Text.get("give.gotPiece", { name = data.name, piece = if def then def.name else "gift" }))
	end
end

function handlers.guestbook(data)
	Hud.setGuestbook(data)
end

function handlers.away(data)
	Hud.showAway(data)
end

function handlers.top(data)
	Hud.showTop(data)
end

function handlers.wallet(data)
	Hud.setWallet(data)
	if data.level then
		Places.goals.setFew(data.level < 3)
	end
	Places.askGoals()
end

-- What we own that isn't in a room. The piece in hand is put down when the
-- last one of it has been placed.
function handlers.bag(codes, doorInfo)
	if doorInfo then
		doors = doorInfo
		Hud.setDoors(doorInfo)
	end
	Drawer.setBag(codes)
	Hud.setOwned(codes)
	Places.askGoals()
	if placing and not table.find(codes, placing.code) then
		setPlacing(nil)
	end
end

----------------------------------------------------------------------------
-- The first visit: a line of help at the top, and an arrow over the thing
-- to click next (the concierge, an elevator, your own door)
----------------------------------------------------------------------------

local tourTarget: Vector3? = nil

paintTour = function()
	local step = tour and tour.step or 7
	tourTarget = nil
	if step >= 7 or not grid or not state then
		Hud.showGuide(nil)
	else
		local floorHere = Hotel.floorOf(roomId)
		local where: { x: number, y: number }? = nil
		if step <= 3 and roomId == Hotel.LOBBY and step == 1 then
			for _, item in pairs(state.items) do
				if item.type == "concierge" then
					where = item
				end
			end
		elseif step <= 3 and (roomId == Hotel.LOBBY or floorHere) then
			for _, door in ipairs(grid.doors) do
				if floorHere and floorHere == tour.floor then
					if door.kind == "suite" and door.to == tour.spot then
						where = door
					end
				elseif door.kind == "lift" and not where then
					where = door
				end
			end
		end
		if where then
			tourTarget = World3D.tileCenter(grid, where.x, where.y) + Vector3.new(0, 9.5, 0)
		end
		local shown = if step <= 3 and floorHere and floorHere == tour.floor then 3 elseif step == 3 then 2 else step
		Hud.showGuide({
			text = Text.get("tour." .. shown, { n = tour.number or "?", floor = tour.floor or "?" }),
			step = math.min(step, 6),
			total = 6,
			button = if (step == 4 and not editing) or (step == 6 and editing) then "edit" else nil,
		})
	end
	Places.pointer.at(tourTarget, if tourTarget then tourTarget - Vector3.new(0, 9.5, 0) else nil, roomId == Hotel.LOBBY and step == 1)
end

function handlers.tour(data)
	Hud.setHints(data.hints)
	tour = data
	Hud.setNewcomer((data.step or 7) < 7)
	Places.passport.setQuiet((data.step or 7) < 7)
	Places.goals.setQuiet((data.step or 7) < 7)
	Places.hunt.setQuiet((data.step or 7) < 7)
	Places.pets.setQuiet((data.step or 7) < 7)
	paintTour()
end

-- A hint only when somebody seems stuck: holding a piece without putting it
-- down, or sitting in edit mode (or in their empty lounge) without doing
-- anything. Each one is shown once, ever.
local lastAct = os.clock()
local heldSince: number? = nil
local lastPieces = 0
UserInputService.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or t == Enum.UserInputType.Keyboard then
		lastAct = os.clock()
	end
end)
task.spawn(function()
	while true do
		task.wait(2)
		local now = os.clock()
		heldSince = if placing then heldSince or now else nil
		local pieces = 0
		if state then
			for _ in pairs(state.items) do
				pieces += 1
			end
		end
		if pieces ~= lastPieces then
			lastPieces = pieces
			heldSince = if placing then now else nil -- they are placing fine
		end
		if editing and heldSince and now - heldSince > 20 then
			Hud.firstHint("stuckPlace")
		elseif editing and not placing and now - lastAct > 30 and pieces < 3 then
			Hud.firstHint("stuckEdit")
		elseif not editing and roomId and string.match(tostring(roomId), "^home:" .. Players.LocalPlayer.UserId .. ":") and pieces < 2 and now - lastAct > 40 then
			Hud.firstHint("stuckLounge")
		end
	end
end)

function handlers.tourDone(data)
	Feel.play("place")
	Hud.toast(Text.get("tour.done", { m = data.monies }))
	task.delay(9, function()
		Hud.toast(Text.get("pass.after"))
	end)
end

function Places.nameOf(id: string): string
	return Text.get("room." .. (string.match(id, "^venue:(%w+)$") or "lobby"))
end

-- The hotel left a present in the lobby or on a public floor.
function handlers.gift(data)
	Feel.play("place")
	Hud.toast(Text.get(if data.here then "gift.here" else "gift.away", { name = Places.nameOf(data.place) }))
end

function handlers.giftOpen(data)
	local item = state and state.items[data.id]
	Feel.play("place", item and itemSpot(item) or nil)
	Hud.toast(Text.get("gift.open", { m = data.monies }))
end

-- Somebody picked a ready-made phrase on the wheel.
local muted: { [number]: boolean } = {}
function handlers.phrase(data)
	if not muted[data.userId] then
		Feel.bubble(data.userId, Text.get("phrase." .. data.n))
	end
end

-- The people we have muted (the server keeps the list in our save).
function handlers.muted(list)
	muted = {}
	for _, userId in ipairs(list) do
		muted[userId] = true
	end
	Hud.setMuted(muted)
end

-- Features the founder has switched off for now.
local switches: { [string]: boolean } = {}
function handlers.switches(list)
	switches = list
end

function handlers.staff(data)
	Staff.event(data)
end

function handlers.backups(data)
	Staff.backups(data)
end

function handlers.restored(data)
	Staff.restored(data)
end

-- The game table: our board, while we are one of the two playing.
local gameToken = 0
local gameLeft = false -- we pressed Leave: no need to tell us it ended
function handlers.game(data)
	gameToken += 1
	local my = gameToken
	if gameLeft and data.result == -1 then
		gameLeft = false
		Hud.showGame(nil)
		return
	end
	gameLeft = false
	Hud.showGame(data, Players.LocalPlayer.UserId)
	Feel.play(if data.result then "place" else "click")
	if data.result then
		task.delay(3.5, function()
			if gameToken == my then
				Hud.showGame(nil)
			end
		end)
	end
end

function handlers.gameOver(data)
	if data.name then
		Hud.toast(Text.get("game.room.won", { name = data.name }))
	end
end

function handlers.levelUp(data)
	Feel.play("place")
	local piece = data.pieces and data.pieces[1]
	if piece then
		Hud.toast(Text.get("level.upPiece", { n = data.level, m = data.monies, name = Furniture.defs[piece].name }))
		Hud.showReveal(piece, true)
	else
		Hud.toast(Text.get("level.up", { n = data.level, m = data.monies }))
	end
	Hud.celebrate(Text.get("level.banner", { n = data.level }), Text.get("level.bannerSub", { m = data.monies }))
end

function handlers.daily(data)
	-- (somebody still following the guide only gets a line)
	if tour and (tour.step or 7) < 7 then
		Hud.toast(Text.get("daily.one", { m = data.monies }))
	else
		Places.stay.show(data.stay, data.monies)
	end
end

-- Once an hour, a kind word about taking a break. Nothing is given or lost.
task.spawn(function()
	local hours = 0
	while true do
		task.wait(3600)
		hours += 1
		Hud.toast(Text.get(if hours == 1 then "rest.1" else "rest.2"))
	end
end)

function handlers.giftClock(data)
	Hud.setGiftClock(data.wait, data.out, data.place, Places.nameOf(data.place))
end

-- Somebody else unboxed something Epic or better.
function handlers.bigFind(data)
	local def = Furniture.defs[data.type]
	if def then
		local tier = Rarity.of(data.type)
		Feel.play("ui")
		Hud.toast(Text.get("big.find", { name = data.name, rarity = tier.name, piece = def.name }), tier.color)
	end
end

function handlers.crate(data)
	Places.stay.close()
	Feel.play("place")
	if data.reward then
		Hud.toast(Text.get("crate.free", { name = Rarity.CRATE[data.crate].name }))
	end
	Hud.showReveal(data.code, data.reward, data.crate)
end

function handlers.layouts(counts)
	Drawer.setLayouts(counts)
end

local undoCount, redoCount = 0, 0
function handlers.undo(count, again)
	undoCount, redoCount = count, again or 0
	Drawer.setUndo(count, again)
end

function handlers.suite(data)
	Hud.showSuite(data)
end

function handlers.bell(visitor)
	Feel.play("ui")
	Phone.addBell(visitor)
end

function handlers.bellGone(userId)
	Phone.removeBell(userId)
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

require(script.Parent.Vip).install(handlers, send, Hud) -- (what was bought with Robux)
require(script.Parent.CritterShop).install(handlers, send, (Hud :: any).kit.monies)

remote.OnClientEvent:Connect(function(kind, data, more)
	local handler = handlers[kind]
	if handler then
		handler(data, more)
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
-- A new door: the owner picks its spot, on any edge of the room
----------------------------------------------------------------------------

local doorPick: { kind: string, price: number, wall: string?, x: number?, y: number? }? = nil
local doorTake: { x: number, y: number }? = nil -- the door the owner may take back
local doorGhost: Model? = nil
local doorGhostKey = ""

local function clearDoorGhost()
	if doorGhost then
		doorGhost:Destroy()
		doorGhost = nil
	end
	doorGhostKey = ""
end

-- Where the pointer is on the floor's own level, as tile numbers with
-- fractions (also outside the room).
local function floorPoint(point: Vector2): (number?, number?)
	local camera = Workspace.CurrentCamera :: Camera
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	if math.abs(ray.Direction.Y) < 0.001 then
		return nil, nil
	end
	local origin = World3D.originOf(grid)
	local hit = ray.Origin + ray.Direction * ((origin.Y - ray.Origin.Y) / ray.Direction.Y)
	return (hit.X - origin.X) / World3D.TILE, (hit.Z - origin.Z) / World3D.TILE
end

-- The room's shape, the way shared/Suites reads it.
local function shapeNow(): any
	local rows = {}
	for y = 0, grid.depth - 1 do
		local row = {}
		for x = 0, grid.width - 1 do
			local h = RoomGrid.height(grid, x, y)
			table.insert(row, if h == nil then "x" elseif h < 0 then "a" else tostring(h))
		end
		table.insert(rows, table.concat(row))
	end
	return { heights = rows }
end

-- The door spot under the pointer: an edge tile and the side of it the
-- pointer is closest to, and what is wrong with it (if anything).
local SIDE_OF = { x = Vector2.new(-1, 0), fx = Vector2.new(1, 0), z = Vector2.new(0, -1), fz = Vector2.new(0, 1) }
local function doorSpotAt(point: Vector2): (string?, number?, number?, string?)
	local fx, fy = floorPoint(point)
	if not fx or not fy or fx < -1 or fy < -1 or fx > grid.width + 1 or fy > grid.depth + 1 then
		return nil, nil, nil, nil
	end
	local tx, ty = math.clamp(math.floor(fx), 0, grid.width - 1), math.clamp(math.floor(fy), 0, grid.depth - 1)
	local sides = Suites.openSides(shapeNow(), tx, ty)
	local wall: string? = nil
	local best = -math.huge
	local off = Vector2.new(fx - (tx + 0.5), fy - (ty + 0.5))
	for _, side in ipairs(sides) do
		local score = off:Dot(SIDE_OF[side])
		if score > best then
			wall, best = side, score
		end
	end
	if not wall then
		return nil, nil, nil, nil
	end
	local why: string? = nil
	if state and RoomRules.itemAt(state, tx, ty) then
		why = "notice.doorBlocked"
	end
	for _, door in ipairs(grid.doors) do
		if math.max(math.abs(door.x - tx), math.abs(door.y - ty)) < 2 then
			why = "notice.doorClose"
		end
	end
	return wall, tx, ty, why
end

-- A see-through door where the new one would stand.
local function showDoorGhost(wall: string?, x: number?, y: number?, bad: boolean)
	if not wall or not x or not y then
		clearDoorGhost()
		return
	end
	local key = wall .. ":" .. x .. ":" .. y .. ":" .. tostring(bad)
	if key == doorGhostKey then
		return
	end
	clearDoorGhost()
	local T = World3D.TILE
	local mid = World3D.tileCenter(grid, x, y)
	local color = if bad then Color3.fromRGB(255, 96, 84) else Color3.fromRGB(120, 230, 170)
	local model = Instance.new("Model")
	model.Name = "DoorGhost"
	local function block(size: Vector3, center: Vector3)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Transparency = 0.15
		p.Size = size
		p.Position = center
		p.Parent = model
	end
	block(Vector3.new(T - 0.3, 0.2, T - 0.3), mid + Vector3.new(0, 0.1, 0))
	local out = T / 2 - 0.25
	if wall == "x" or wall == "fx" then
		block(Vector3.new(0.5, 7.5, T - 0.6), mid + Vector3.new(if wall == "x" then -out else out, 3.75, 0))
	else
		block(Vector3.new(T - 0.6, 7.5, 0.5), mid + Vector3.new(0, 3.75, if wall == "z" then -out else out))
	end
	model.Parent = Workspace
	doorGhost, doorGhostKey = model, key
end

local function setDoorPick(kind: string?, price: number?)
	clearDoorGhost()
	doorTake = nil
	if kind and price then
		doorPick = { kind = kind, price = price }
		Hud.showSuite(nil)
		Hud.showDoorPick({ price = price, chosen = false, saved = doors.saved > 0 })
		Drawer.setPlacing("door")
	else
		if doorPick then
			Drawer.setPlacing(nil)
		end
		doorPick = nil
		Hud.showDoorPick(nil)
	end
end

stopDoorPick = function()
	setDoorPick(nil)
end

-- The pointer moved (shows where it would go) or clicked (chooses the spot).
local function doorPickAt(point: Vector2, choose: boolean)
	local picking = doorPick
	if not picking then
		return
	end
	local wall, x, y, why = doorSpotAt(point)
	if choose then
		if wall and not why then
			picking.wall, picking.x, picking.y = wall, x, y
			Feel.play("click")
		elseif wall then
			Feel.play("toggle")
		end
		Hud.showDoorPick({ price = picking.price, chosen = picking.wall ~= nil, why = if wall then why else nil, saved = doors.saved > 0 })
	end
	if wall and (choose or not picking.wall) then
		showDoorGhost(wall, x, y, why ~= nil)
	elseif picking.wall then
		showDoorGhost(picking.wall, picking.x, picking.y, false)
	else
		clearDoorGhost()
	end
end

----------------------------------------------------------------------------
-- The floor tools: click two squares, and everything between them becomes
-- floor (or stops being floor). The price shows before anything is bought.
----------------------------------------------------------------------------

type Corner = { x: number, y: number }
local floorTool: { mode: string, level: number, first: Corner?, second: Corner? }? = nil
local floorSquares: Model? = nil -- where floor could go
local floorPreview: Model? = nil -- what the two corners would change
local floorPreviewKey = ""
local MAX_SIDE = Suites.MAX_SIZE

local function flat(parent: Instance, x: number, y: number, color: Color3, transparency: number, lift: number)
	local T = World3D.TILE
	local origin = World3D.originOf(grid)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = transparency
	p.Size = Vector3.new(T - 0.5, 0.15, T - 0.5)
	p.Position = Vector3.new(origin.X + (x + 0.5) * T, origin.Y + lift, origin.Z + (y + 0.5) * T)
	p.Parent = parent
end

local function clearFloorPreview()
	if floorPreview then
		floorPreview:Destroy()
		floorPreview = nil
	end
	floorPreviewKey = ""
end

-- Faint squares in the dark around the room: every place floor could go.
local function showFloorSquares(on: boolean)
	if floorSquares then
		floorSquares:Destroy()
		floorSquares = nil
	end
	if not on then
		return
	end
	local model = Instance.new("Model")
	model.Name = "FloorSquares"
	for y = grid.depth - MAX_SIDE, MAX_SIDE - 1 do
		for x = grid.width - MAX_SIDE, MAX_SIDE - 1 do
			if not RoomGrid.exists(grid, x, y) then
				-- Only near the room: a wall of squares would be too much.
				local near = false
				for dy = -2, 2 do
					for dx = -2, 2 do
						near = near or RoomGrid.exists(grid, x + dx, y + dy)
					end
				end
				if near then
					flat(model, x, y, Color3.fromRGB(150, 160, 190), 0.82, 0)
				end
			end
		end
	end
	model.Parent = Workspace
	floorSquares = model
end

-- What the rectangle between two corners would do, and what it costs.
local function floorOffer(tool: any, a: Corner, b: Corner): (number, number, number)
	local added, changed, removed = 0, 0, 0
	for y = math.min(a.y, b.y), math.max(a.y, b.y) do
		for x = math.min(a.x, b.x), math.max(a.x, b.x) do
			local h = RoomGrid.height(grid, x, y)
			if tool.mode == "add" and h == nil then
				added += 1
			elseif tool.mode == "add" and h ~= tool.level then
				changed += 1
			elseif tool.mode == "remove" and h ~= nil then
				removed += 1
			end
		end
	end
	return added, changed, removed
end

local function showFloorOffer()
	local tool = floorTool
	if not tool then
		Hud.showOffer(nil)
		return
	end
	local title = Text.get(if tool.mode == "add" then "floor.titleAdd" else "floor.titleRemove")
	if not tool.first or not tool.second then
		Hud.showOffer({ title = title, help = Text.get(if tool.first then "floor.second" else "floor.first"), button = "", ready = false })
		return
	end
	local added, changed, removed = floorOffer(tool, tool.first, tool.second)
	local button = if added > 0
		then Text.get("floor.buy", { tiles = added, n = Pricing.tiles(tileCount, added) })
		elseif changed > 0 then Text.get("floor.level")
		elseif removed > 0 then Text.get("floor.refund", { tiles = removed, n = Pricing.tiles(tileCount - removed, removed) })
		else ""
	Hud.showOffer({ title = title, help = Text.get(if button == "" then "floor.none" else "floor.ready"), button = button, ready = button ~= "" })
end

local function showFloorPreview(tool: any, a: Corner, b: Corner)
	local key = string.format("%s:%d:%d:%d:%d:%d", tool.mode, tool.level, a.x, a.y, b.x, b.y)
	if key == floorPreviewKey then
		return
	end
	clearFloorPreview()
	local model = Instance.new("Model")
	model.Name = "FloorPreview"
	local x0, x1, y0, y1 = math.min(a.x, b.x), math.max(a.x, b.x), math.min(a.y, b.y), math.max(a.y, b.y)
	if x1 - x0 < MAX_SIDE and y1 - y0 < MAX_SIDE then
		for y = y0, y1 do
			for x = x0, x1 do
				local h = RoomGrid.height(grid, x, y)
				if tool.mode == "add" and h ~= tool.level then
					flat(model, x, y, Color3.fromRGB(120, 230, 170), 0.25, tool.level * World3D.STEP + 0.12)
				elseif tool.mode == "remove" and h ~= nil then
					flat(model, x, y, Color3.fromRGB(255, 96, 84), 0.25, h * World3D.STEP + 0.12)
				end
			end
		end
	end
	model.Parent = Workspace
	floorPreview, floorPreviewKey = model, key
end

local function setFloorTool(mode: string?, level: number?)
	clearFloorPreview()
	if mode then
		floorTool = { mode = mode, level = level or 0 }
		showFloorSquares(mode == "add")
		showFloorOffer()
	else
		if floorTool then
			Hud.showOffer(nil)
			Drawer.clearFloorTool()
		end
		floorTool = nil
		showFloorSquares(false)
	end
end
stopFloorTool = function()
	setFloorTool(nil)
end

-- The pointer moved (shows the rectangle so far) or clicked (sets a corner).
local function floorToolAt(point: Vector2, choose: boolean)
	local tool = floorTool
	local fx, fy = floorPoint(point)
	if not tool or not fx or not fy then
		return
	end
	local at: Corner = { x = math.floor(fx), y = math.floor(fy) }
	if at.x < grid.width - MAX_SIDE or at.y < grid.depth - MAX_SIDE or at.x >= MAX_SIDE or at.y >= MAX_SIDE then
		return
	end
	if choose then
		Feel.play("click")
		if tool.first and not tool.second then
			tool.second = at
		else
			tool.first, tool.second = at, nil
		end
		showFloorOffer()
	end
	if tool.first then
		showFloorPreview(tool, tool.first, tool.second or at)
	else
		showFloorPreview(tool, at, at)
	end
end

local function buyFloor()
	local tool = floorTool
	if tool and tool.first and tool.second then
		send("tiles", { mode = tool.mode, level = tool.level, x0 = tool.first.x, y0 = tool.first.y, x1 = tool.second.x, y1 = tool.second.y })
		tool.first, tool.second = nil, nil
		clearFloorPreview()
		showFloorOffer()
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
	onHint = function(id: string)
		send("hint", { id = id })
	end,
	onCollection = function()
		Feel.play("ui")
		send("collection")
	end,
	onGiveList = function()
		send("giftList")
	end,
	onGive = function(data)
		Feel.play("ui")
		send("giftTo", data)
	end,
	onStamp = function(i: number)
		send("stamp", { s = i })
	end,
	onLike = function()
		Feel.play("ui")
		send("like")
	end,
	onTop = function()
		Feel.play("ui")
		send("top")
	end,
	onSell = function(code: string)
		Feel.play("ui")
		send("sell", { code = code })
		setPlacing(nil)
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
	-- The arrows mean left, right, away and nearer as the screen shows them,
	-- whichever way the camera is turned.
	onNudge = function(sx: number, sy: number)
		local camera = workspace.CurrentCamera
		if selectedId and camera then
			local look = camera.CFrame.LookVector
			local away = Vector3.new(look.X, 0, look.Z)
			if away.Magnitude < 0.01 then
				return
			end
			local want = camera.CFrame.RightVector * sx - away.Unit * sy
			local function sign(v: number): number
				return if v > 0.38 then 1 elseif v < -0.38 then -1 else 0
			end
			Feel.play("ui")
			send("nudge", { id = selectedId, dx = sign(want.X), dy = sign(want.Z) })
		end
	end,
	onTint = function(n: number)
		if selectedId then
			send("tint", { id = selectedId, tint = n })
		end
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
	onPhrase = function(n: number)
		Feel.play("ui")
		send("phrase", { n = n })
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
		elseif action == "help" then
			send("help", { userId = other.UserId, on = true })
			Hud.toast(Text.get("help.sent", { name = other.DisplayName }))
			Hud.showPlayer(nil)
		elseif action == "mute" then
			local on = not muted[other.UserId]
			send("mute", { userId = other.UserId, on = on })
			Hud.toast(Text.get(if on then "mute.on" else "mute.off", { name = other.DisplayName }))
		elseif action == "friend" then
			pcall(function()
				StarterGui:SetCore("PromptSendFriendRequest", other)
			end)
		end
	end,
	onGameMove = function(id: number, cell: number)
		send("gameMove", { id = id, cell = cell })
	end,
	onGameLeave = function(id: number)
		Feel.play("ui")
		gameLeft = true
		Hud.showGame(nil)
		send("gameLeave", { id = id })
	end,
	onTourSkip = function()
		Feel.play("ui")
		send("tourSkip")
	end,
	onPhone = function()
		Feel.play("ui")
		if not Phone.isOpen() then
			Hud.clearWindows()
		end
		Phone.toggle()
	end,
	onWindow = function()
		Phone.show(false)
		Places.pets.close()
		Places.stay.close()
		Places.season.close()
	end,
	onSeason = function()
		Feel.play("ui")
		if Places.season.isOpen() then
			Places.season.close()
		else
			Places.season.show()
		end
	end,
	onStayCard = function(days: number)
		Places.stay.show(days)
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
		if Floor.here() then
			Ride.to(Ride.name(floor), nil, nil, function()
				send("lift", { floor = floor })
			end)
			return
		end
		send("lift", { floor = floor })
	end,
	stamped = Places.passport.has,
	stamps = Places.passport.count,
	where = function(): string
		return roomId
	end,
	onPassport = Places.passport.open,
	onVenue = function(place: any)
		Feel.play("ui")
		Hud.showLift(nil)
		Ride.to(Ride.name(place.key), place.song, place.since, function()
			send("lift", { venue = place.id })
		end)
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
	onAddRoom = function(kind: string, price: number)
		Feel.play("ui")
		setPlacing(nil)
		selectItem(nil)
		setDoorPick(kind, price)
	end,
	onDoorBuy = function()
		local picking = doorPick
		if picking and picking.wall then
			send("addRoom", { kind = picking.kind, wall = picking.wall, x = picking.x, y = picking.y })
			setDoorPick(nil)
		elseif doorTake then
			Feel.play("ui")
			send("removeDoor", { x = doorTake.x, y = doorTake.y })
			setDoorPick(nil)
		elseif floorTool then
			buyFloor()
		end
	end,
	onDoorCancel = function()
		Feel.play("ui")
		setDoorPick(nil)
		setFloorTool(nil)
	end,
	onBuy = function(typeId: string)
		Feel.play("ui")
		send("buy", { type = typeId })
	end,
	onBuyStyle = function(id: string)
		Feel.play("ui")
		send("buyStyle", { set = id })
	end,
	onPolish = function(typeId: string)
		send("polish", { type = typeId })
	end,
	onFound = function()
		send("found")
	end,
	onExchange = function(pack: number)
		Feel.play("ui")
		send("exchange", { pack = pack })
	end,
	onPlaceNow = function(code: string)
		Feel.play("ui")
		if editing then
			setPlacing(code)
		else
			placeWhenEditing = code
			send("edit", { on = true })
		end
	end,
	onCrate = function(crate: string)
		Feel.play("ui")
		send("crate", { crate = crate })
	end,
	onFounder = function(data)
		Feel.play("ui")
		send("founder", data)
	end,
	onStaff = function()
		Feel.play("ui")
		Staff.open()
	end,
	onReport = function(other: Player?, reason: number) -- nil = the lounge we are in
		Feel.play("ui")
		send("report", { userId = if other then other.UserId else nil, room = other == nil, reason = reason })
	end,
	onBug = function(words: string)
		Feel.play("ui")
		send("bug", { text = words, device = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "touch" else "computer" })
	end,
	onOpenHouse = function(idea: string?)
		Feel.play("ui")
		send("openHouse", { idea = idea })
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
		send("founder", { power = "money", kind = "monies", amount = 1000 })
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
		City.setMuted(on)
	end,
})

Staff.build(gui, function(what: string, data: { [string]: any }?)
	local message = data or {}
	message.what = what
	send("staff", message)
end, function(data)
	send("founder", data)
end)

-- The phone: the chats and the social apps. Its button is in the dock.
Phone.build(gui, {
	onQuick = function(data)
		send("phoneQuick", data)
	end,
	onBadge = function(n: number)
		Hud.setPhoneBadge(n)
	end,
	onBuzz = function()
		Hud.buzzPhone()
		Feel.play("ui")
	end,
	onCamera = function(on: boolean)
		Places.show(not on)
	end,
})

Hud.addEditOnly(Drawer.build(gui, Hud.kit, {
	onUndo = function()
		Feel.play("ui")
		cancelDrag()
		selectItem(nil)
		send("undo")
	end,
	onLayout = function(action: string, slot: number?)
		Feel.play("ui")
		cancelDrag()
		selectItem(nil)
		send(action, { slot = slot })
	end,
	onRedo = function()
		Feel.play("ui")
		cancelDrag()
		selectItem(nil)
		send("redo")
	end,
	onPickFurniture = function(typeId: string)
		Feel.play("ui")
		if typeId == "door" then
			-- Not placed like the rest: it opens a new room, and costs Monies.
			setPlacing(nil)
			selectItem(nil)
			setFloorTool(nil)
			if doorPick then
				setDoorPick(nil)
			elseif doors.have > 0 then
				setDoorPick("room", 0)
			else
				Hud.toast(Text.get("notice.noDoor"))
			end
			return
		end
		setDoorPick(nil)
		setFloorTool(nil)
		if placing and placing.code == typeId then
			setPlacing(nil)
		else
			setPlacing(typeId)
		end
	end,
	onLeaveFurniture = function()
		setPlacing(nil)
		setDoorPick(nil)
	end,
	onFloorTool = function(mode: string?, level: number)
		Feel.play("ui")
		setPlacing(nil)
		selectItem(nil)
		setDoorPick(nil)
		if mode then
			setFloorTool(mode, level)
		else
			setFloorTool(nil)
		end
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
	if doorPick then
		doorPickAt(point, true)
		return
	end
	if floorTool then
		floorToolAt(point, true)
		return
	end
	local tx, ty, itemId, onDoor = pick(point)
	if placing then
		if tx and ty then
			local def = Furniture.defs[placing.typeId]
			local ok, why = RoomRules.canPlace(state, def, tx, ty, placing.rot)
			if ok then
				-- Stays in hand: click more tiles to place more of them.
				send("place", { code = placing.code, x = tx, y = ty, rot = placing.rot })
			else
				Hud.toast(Text.get("notice.cantPlaceWhy", { why = Text.get("why." .. tostring(why)) }))
			end
		end
		return
	end
	local item = itemId and state.items[itemId]
	if editing then
		-- A door we put up ourselves (not the way in): it can go back in the bag.
		local ours = onDoor and tx and ty and RoomGrid.doorAt(grid, tx, ty)
		if ours and not (ours.x == grid.door.x and ours.y == grid.door.y) then
			selectItem(nil)
			setDoorPick(nil)
			setFloorTool(nil)
			doorTake = { x = ours.x, y = ours.y }
			Feel.play("ui")
			Hud.showOffer({ title = Text.get("door.take.title"), help = Text.get("door.take.help"), button = Text.get("door.take.button"), ready = true })
			return
		elseif doorTake then
			setDoorPick(nil)
		end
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
	if item and def and def.use == "eggs" then
		require(script.Parent.CritterShop).show("eggs")
	elseif item and def and def.use then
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

-- Photo mode (the Z key).
local photo = false
local function photoHint(on: boolean)
	local old = player.PlayerGui:FindFirstChild("HabloxPhoto")
	if old then
		old:Destroy()
	end
	if not on then
		return
	end
	local hintGui = Instance.new("ScreenGui")
	hintGui.Name = "HabloxPhoto"
	hintGui.ResetOnSpawn = false
	local hint = Instance.new("TextLabel")
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.Position = UDim2.new(0.5, 0, 1, -24)
	hint.AutomaticSize = Enum.AutomaticSize.XY
	hint.BackgroundColor3 = Color3.fromRGB(38, 29, 31)
	hint.BackgroundTransparency = 0.2
	hint.BorderSizePixel = 0
	hint.Font = Enum.Font.Arcade
	hint.TextSize = 16
	hint.TextColor3 = Color3.fromRGB(250, 240, 222)
	hint.Text = "  " .. Text.get("photo.hint") .. "  "
	hint.Parent = hintGui
	hintGui.Parent = player.PlayerGui
	-- The hint goes too, so the picture is clean.
	task.delay(2.2, function()
		if hint.Parent then
			TweenService:Create(hint, TweenInfo.new(0.5), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		end
	end)
end

Arcade.init(send, {
	-- Others see who is at the beat machine dancing.
	onPlaying = function(gameId: string?)
		if gameId == "beat" then
			playEmote("dance")
		else
			stopEmote()
		end
	end,
})

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or Arcade.isOpen() then
		return
	end
	if Places.viewing then
		Places.skyline.stop()
		Places.cinema.stop()
		return
	end
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		local point = screenPoint(input)
		if photo then
			-- Any click ends photo mode, so nobody is left without their buttons.
			photo = false
			Places.show(true)
			photoHint(false)
			return
		end
		-- The hotel cat comes first: a press on it is a pat, not a walk.
		if editing or not (Places.hunt.press(point) or Cat.press(point) or require(script.Parent.Followers).press(point) or Places.pets.press(point) or Places.guests.press(point)) then
			onClick(point)
		end
	elseif t == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.R and editing then
			rotateNow()
		elseif (input.KeyCode == Enum.KeyCode.Delete or input.KeyCode == Enum.KeyCode.Backspace) and editing and selectedId then
			cancelDrag()
			send("pickup", { id = selectedId })
		elseif input.KeyCode == Enum.KeyCode.Slash then
			Hud.focusChat()
		elseif input.KeyCode == Enum.KeyCode.G and not editing then
			if Floor.dances() then
				Floor.dance(not Floor.isDancing())
			else
				Floor.sip()
			end
		elseif input.KeyCode == Enum.KeyCode.Q then
			turnCamera(-1)
		elseif input.KeyCode == Enum.KeyCode.E then
			turnCamera(1)
		elseif input.KeyCode == Enum.KeyCode.Equals or input.KeyCode == Enum.KeyCode.KeypadPlus then
			zoom(1)
		elseif input.KeyCode == Enum.KeyCode.Minus or input.KeyCode == Enum.KeyCode.KeypadMinus then
			zoom(-1)
		elseif input.KeyCode == Enum.KeyCode.Z and editing then
			if undoCount > 0 then
				Feel.play("ui")
				cancelDrag()
				selectItem(nil)
				send("undo")
			end
		elseif input.KeyCode == Enum.KeyCode.Y and editing then
			if redoCount > 0 then
				Feel.play("ui")
				cancelDrag()
				selectItem(nil)
				send("redo")
			end
		elseif input.KeyCode == Enum.KeyCode.Z and not editing then
			-- Photo mode: everything on the screen steps aside for a clean picture.
			photo = not photo
			Places.show(not photo)
			photoHint(photo)
		elseif input.KeyCode == Enum.KeyCode.Escape then
			if photo then
				photo = false
				Places.show(true)
				photoHint(false)
			end
			cancelDrag()
			setPlacing(nil)
			setDoorPick(nil)
			setFloorTool(nil)
			selectItem(nil)
			Hud.showPlayer(nil)
		else
			Hud.key(input.KeyCode)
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
		if doorPick then
			Feel.hover(nil, nil)
			doorPickAt(screenPoint(nil), false)
			return
		end
		if floorTool then
			Feel.hover(nil, nil)
			floorToolAt(screenPoint(nil), false)
			return
		end
		if placing then
			Feel.hover(nil, nil)
			placingGhost()
			return
		end
		local point = screenPoint(nil)
		local tx, ty, overId = pick(point)
		-- Pointing at a piece shows how rare it is: that's what it is for.
		local over = overId and state and state.items[overId]
		Hud.showItemTip(if over and Rarity.ownable(over.type) and inSuite then over else nil, point)
		if not editing and state and tx and ty and RoomRules.isWalkable(state, tx, ty) then
			Feel.hover(tx, ty)
		else
			Feel.hover(nil, nil)
		end
	end
end)

-- Two fingers zoom, one step each time they move clearly apart or together.
Places.pinch = 1
UserInputService.TouchPinch:Connect(function(_, scale: number, _, phase: Enum.UserInputState, processed: boolean)
	if phase == Enum.UserInputState.Begin then
		Places.pinch = 1
	end
	if processed or drag or phase ~= Enum.UserInputState.Change then
		return
	end
	local moved = scale / Places.pinch
	if moved > 1.25 or moved < 0.8 then
		Places.pinch = scale
		zoom(if moved > 1 then 1 else -1)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		drop()
	end
end)

send("hello")
