--!strict
-- The pet in a lounge on this screen (shared/Pets): the animal itself, the
-- round button its owner opens it with, and its window, where you bring one
-- home, care for it, see its tricks and change how it looks.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Pets)
local RoomRules = require(Shared.RoomRules)
local Text = require(Shared.Text)
local Animal = require(script.Parent.Animal)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Hud = require(script.Parent.Hud)

local Pets = {}

local kit = (Hud :: any).kit
local GREEN = Color3.fromRGB(120, 220, 130)
local W, H = 372, 408
local SCALE = 0.95

local send: (string, any?) -> () = function() end
local state: RoomRules.State? = nil
local seen: any = nil -- the pet in this lounge, as everybody sees it
local animal: any = nil
local home = false -- this is the lounge our own pet lives in
local mine: any = nil -- what only we know about our pet
local told = false -- the server has told us
local quiet, shown = true, true

----------------------------------------------------------------------------
-- Small pieces
----------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxPets"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -1 -- under the store, like the goals card
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function words(parent: Instance, text: string, size: number, color: Color3, x: number, y: number, w: number, h: number, side: Enum.TextXAlignment?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, size, color, text
	t.TextXAlignment = side or Enum.TextXAlignment.Center
	t.TextWrapped = true
	t.Parent = parent
	return t
end

local function button(parent: Instance, name: string, text: string, x: number, y: number, w: number, h: number, color: Color3, press: (() -> ())?): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = press ~= nil
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Position, b.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	b.Font, b.TextSize, b.Text = Enum.Font.Arcade, 14, text
	b.TextWrapped = true
	b.TextColor3 = if press then kit.DARK else Color3.fromRGB(170, 158, 150)
	kit.round(b, 8)
	b.Parent = parent
	if press then
		b.Activated:Connect(function()
			Feel.play("ui")
			press()
		end)
	end
	return b
end

-- A little stage with the animal on it.
local function stage(parent: Instance, x: number, y: number, w: number, h: number): (ViewportFrame, (Rules.Look?) -> ())
	local view = Instance.new("ViewportFrame")
	view.BackgroundColor3 = Color3.fromRGB(255, 220, 170)
	view.BorderSizePixel = 0
	view.Position, view.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	view.Ambient, view.LightColor = Color3.fromRGB(176, 168, 172), Color3.fromRGB(255, 246, 232)
	view.LightDirection = Vector3.new(-0.5, -1, -0.35)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 26
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = parent
	local pose: any = nil
	local model: Model? = nil
	local beat: RBXScriptConnection
	beat = RunService.Heartbeat:Connect(function()
		if not view.Parent then
			beat:Disconnect()
			return
		end
		if pose then
			local t = os.clock()
			pose(CFrame.Angles(0, math.sin(t * 0.6) * 0.35, 0), { sit = 1, lie = 0, yaw = math.sin(t * 0.9) * 0.2, nod = math.sin(t * 1.3) * 0.05, wag = math.sin(t * 5) * 0.4, shut = t % 3.6 < 0.14 })
		end
	end)
	return view, function(look: Rules.Look?)
		if model then
			model:Destroy()
		end
		model, pose = nil, nil
		if look then
			local m = Instance.new("Model")
			pose = Animal.body(m, look, 1)
			m.Parent = view
			model = m
			local tall = look.kind == "bun"
			camera.CFrame = CFrame.lookAt(Vector3.new(if tall then 11.5 else 9.8, 3.6, 4.6), Vector3.new(0.25, if tall then 2.35 else 1.85, 0))
		end
	end
end

----------------------------------------------------------------------------
-- The window
----------------------------------------------------------------------------

local window: Frame? = nil
local editing: Rules.Look? = nil -- how it would look, while choosing
local paint: () -> ()

function Pets.close()
	editing = nil
	if window then
		window:Destroy()
		window = nil
	end
end

-- Choosing a pet, or a new look for ours.
local function paintEditor(w: Frame, look: Rules.Look)
	local level = if mine then Rules.level(mine.hearts) else 1
	local _, show = stage(w, 12, 44, W - 24, 148)
	show(look)
	local function again()
		Pets.paintSoon()
	end
	for i, kind in ipairs(Rules.KINDS) do
		button(w, "Kind_" .. kind, Text.get("pet." .. kind), 12 + (i - 1) * 118, 200, 112, 32, if look.kind == kind then kit.ACCENT else kit.LIGHT, function()
			look.kind = kind
			again()
		end)
	end
	words(w, Text.get("pet.coat"), 13, kit.LIGHT, 14, 242, 70, 32, Enum.TextXAlignment.Left)
	for i, coat in ipairs(Rules.COATS[look.kind]) do
		local b = button(w, "Coat_" .. i, "", 86 + (i - 1) * 44, 242, 34, 32, coat.fur, function()
			look.coat = i
			again()
		end)
		kit.outline(b, if look.coat == i then kit.ACCENT else kit.DARK, if look.coat == i then 3 else 1, 0)
	end
	words(w, Text.get("pet.collar"), 13, kit.LIGHT, 14, 282, 70, 32, Enum.TextXAlignment.Left)
	for i, collar in ipairs(Rules.COLLARS) do
		local open = collar.level <= level
		local b = button(w, "Collar_" .. i, if open then "" else Text.get("pet.lv", { n = collar.level }), 86 + (i - 1) * 44, 282, 34, 32, if open then collar.color else collar.color:Lerp(kit.DARK, 0.7), if open
			then function()
				look.collar = i
				again()
			end
			else nil)
		b.TextSize = 11
		kit.outline(b, if look.collar == i then kit.ACCENT else kit.DARK, if look.collar == i then 3 else 1, 0)
	end
	words(w, Text.get("pet.name"), 13, kit.LIGHT, 14, 322, 70, 32, Enum.TextXAlignment.Left)
	local function turn(by: number)
		look.name = (look.name - 1 + by) % #Rules.NAMES + 1
		again()
	end
	button(w, "NameBack", "<", 86, 322, 34, 32, kit.LIGHT, function()
		turn(-1)
	end)
	words(w, Rules.NAMES[look.name], 17, kit.ACCENT, 124, 322, 178, 32)
	button(w, "NameNext", ">", 306, 322, 34, 32, kit.LIGHT, function()
		turn(1)
	end)
	button(w, "Save", Text.get(if mine then "pet.save" else "pet.adopt", { name = Rules.NAMES[look.name] }), 12, 364, W - 24, 34, GREEN, function()
		-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
		send("petLook", look)
		editing = nil
		Pets.close()
	end)
end

-- Looking after ours.
local function paintCare(w: Frame)
	local hearts = mine.hearts
	local level = Rules.level(hearts)
	local _, show = stage(w, 12, 44, 150, 150)
	show(mine.look)
	words(w, Text.get("pet.friend", { n = level }), 16, kit.ACCENT, 172, 50, 188, 22, Enum.TextXAlignment.Left)
	local from, to = Rules.LEVELS[level], Rules.LEVELS[level + 1]
	local track = Instance.new("Frame")
	track.BackgroundColor3 = kit.DARK
	track.BorderSizePixel = 0
	track.Position, track.Size = UDim2.fromOffset(172, 78), UDim2.fromOffset(184, 10)
	kit.round(track, 5)
	track.Parent = w
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(255, 122, 160)
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(if to then math.clamp((hearts - from) / (to - from), 0.03, 1) else 1, 1)
	kit.round(fill, 5)
	fill.Parent = track
	words(w, if to then Text.get("pet.hearts", { n = hearts, all = to }) else Text.get("pet.best"), 12, kit.LIGHT, 172, 94, 188, 18, Enum.TextXAlignment.Left)
	words(w, Text.get(if seen and seen.sleepy then "pet.sleepy" else "pet.day"), 12, Color3.fromRGB(206, 194, 182), 172, 116, 188, 74, Enum.TextXAlignment.Left).TextYAlignment = Enum.TextYAlignment.Top
	for i, what in ipairs(Rules.CARE) do
		local done = mine.done[what]
		local b = button(w, "Care_" .. what, Text.get("pet." .. what) .. "\n" .. Text.get(if done then "pet.done" else "pet.heart"), 12 + (i - 1) * 118, 204, 112, 48, if done then kit.LIGHT else GREEN, function()
			-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
			send("petCare", what)
		end)
		b.TextSize = 13
	end
	words(w, Text.get("pet.tricks"), 13, kit.LIGHT, 14, 262, 200, 18, Enum.TextXAlignment.Left)
	for i, trick in ipairs(Rules.TRICKS) do
		local open = trick.level <= level
		button(w, "Trick_" .. trick.id, if open then Text.get("pet." .. trick.id) else Text.get("pet.locked", { name = Text.get("pet." .. trick.id), n = trick.level }), 12 + (i - 1) * 88, 284, 84, 48, if open then kit.ACCENT else kit.TILE, if open
			then function()
				-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
				send("petTrick", trick.id)
			end
			else nil).TextSize = 13
	end
	button(w, "Change", Text.get("pet.change"), 12, 354, W - 24, 34, kit.LIGHT, function()
		editing = table.clone(mine.look)
		Pets.paintSoon()
	end)
end

paint = function()
	if not window then
		return
	end
	local w = window
	for _, child in ipairs(w:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if not mine and not editing then
		editing = { kind = "cat", coat = 1, collar = 1, name = math.random(1, #Rules.NAMES) }
	end
	words(w, if mine and not editing then Rules.NAMES[mine.look.name] else Text.get(if mine then "pet.change" else "pet.choose"), 18, kit.ACCENT, 14, 10, W - 70, 26, Enum.TextXAlignment.Left)
	button(w, "Close", "X", W - 42, 8, 30, 28, kit.LIGHT, Pets.close)
	if editing then
		paintEditor(w, editing)
	else
		paintCare(w)
	end
end

function Pets.paintSoon()
	task.defer(paint)
end

function Pets.open()
	if not home or not told then
		return
	end
	if window then
		Pets.close()
		return
	end
	Hud.clearWindows()
	local w = Instance.new("Frame")
	w.Name = "Window"
	w.Active = true -- clicks on it don't walk you around
	w.AnchorPoint = Vector2.new(1, 1)
	w.Position = UDim2.new(1, -58, 1, -86)
	w.Size = UDim2.fromOffset(W, H)
	w.BackgroundColor3 = kit.PANEL
	w.BackgroundTransparency = 0.06
	w.BorderSizePixel = 0
	kit.round(w, 12)
	kit.outline(w, Color3.fromRGB(255, 226, 180), 1, 0.8)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = w
	w.Parent = gui
	window = w
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	paint()
end

----------------------------------------------------------------------------
-- The round button, on the right under the gift clock
----------------------------------------------------------------------------

local face = Instance.new("TextButton")
face.Name = "Button"
face.Text = ""
face.AutoButtonColor = false
face.AnchorPoint = Vector2.new(1, 0)
face.Position, face.Size = UDim2.new(1, -8, 0, 160), UDim2.fromOffset(108, 92)
face.BackgroundColor3 = kit.PANEL
face.BackgroundTransparency = 0.15
face.BorderSizePixel = 0
face.Visible = false
kit.round(face, 12)
kit.outline(face, Color3.fromRGB(255, 226, 180), 1, 0.8)
face.Parent = gui
local faceView, showFace = stage(face, 24, 6, 60, 60)
faceView.Active = false
kit.round(faceView, 30)
local faceName = words(face, "", 12, kit.LIGHT, 4, 68, 100, 20)
local dot = Instance.new("Frame")
dot.Position, dot.Size = UDim2.fromOffset(74, 6), UDim2.fromOffset(14, 14)
dot.BackgroundColor3 = GREEN
dot.BorderSizePixel = 0
kit.round(dot, 7)
dot.Parent = face
kit.springy(face, 1.06)
face.Activated:Connect(function()
	Pets.open()
end)

local faceLook = ""
local function paintFace()
	face.Visible = home and told and shown and not quiet
	if not face.Visible then
		Pets.close()
		return
	end
	local look = if mine then mine.look else { kind = "cat", coat = 1, collar = 1, name = 1 }
	local key = look.kind .. look.coat .. look.collar
	if key ~= faceLook then
		faceLook = key
		showFace(look)
	end
	faceName.Text = if mine then Rules.NAMES[look.name] else Text.get("pet.button")
	faceName.TextColor3 = if mine then kit.LIGHT else kit.ACCENT
	dot.Visible = not mine or not (mine.done.feed and mine.done.play and mine.done.pat)
end

----------------------------------------------------------------------------
-- What the server tells us
----------------------------------------------------------------------------

function Pets.hide()
	if animal then
		animal:destroy()
		animal = nil
	end
end

local function build()
	Pets.hide()
	if not seen or not state then
		return
	end
	animal = Animal.new("Pet", seen, state, { seed = math.abs(seen.owner) % 9973 + 29, scale = SCALE, trip = 17, inside = false })
	if animal then
		animal.sleepy = seen.sleepy
	end
end

-- We came into a room. `isHome`: it is the main room of our own lounge.
function Pets.show(roomState: RoomRules.State, pet: any, isHome: boolean)
	state, seen, home, told = roomState, pet, isHome, false
	Pets.close()
	build()
	if isHome then
		-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
		send("petMine")
		-- It comes to the door to say hello.
		local me = roomState.avatars[Players.LocalPlayer.UserId]
		if animal and me and not seen.sleepy then
			animal:come(me.x, me.y)
			animal:say(Text.get("pet.hello", { name = Rules.NAMES[seen.name] }), 5)
		end
	end
	paintFace()
end

function Pets.changed(data: any)
	seen = data.pet
	build()
	if animal and data.new then
		local me = state and state.avatars[seen.owner]
		animal:act("hop", 20)
		animal:say(Text.get("pet.new", { name = Rules.NAMES[seen.name] }), 6)
		Feel.play("rare")
		if me then
			animal:come(me.x, me.y)
		end
	end
end

function Pets.did(data: any)
	if not animal or not seen then
		return
	end
	if data.what == "feed" or data.what == "play" or data.what == "pat" then
		seen.sleepy = false
	end
	animal:act(data.what, if data.heart then 16 elseif data.what == "pat" then 6 else 0)
	if data.what == "pat" or data.heart then
		animal:say(Text.get("pet.did." .. data.what, { name = Rules.NAMES[seen.name] }), 3.5)
	end
end

function Pets.setMine(data: any)
	mine, told = data, true
	paintFace()
	if window and not editing then
		paint()
	end
end

function Pets.levelUp(level: number)
	Feel.play("rare")
	local gift = ""
	for _, trick in ipairs(Rules.TRICKS) do
		if trick.level == level then
			gift = Text.get("pet.learned", { name = Text.get("pet." .. trick.id) })
		end
	end
	Hud.toast(Text.get("pet.level", { name = if seen then Rules.NAMES[seen.name] else "", n = level }) .. " " .. gift)
end

-- A press on the pet is a pat; its owner also gets the window.
function Pets.press(point: Vector2): boolean
	if not animal or not animal:press(point) then
		return false
	end
	-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
	send("petCare", "pat")
	if home and not window and not quiet then
		Pets.open()
	end
	return true
end

function Pets.setQuiet(on: boolean)
	quiet = on
	paintFace()
end

function Pets.setShown(on: boolean)
	shown = on
	paintFace()
end

function Pets.start(sender: (string, any?) -> ())
	send = sender
end

return Pets
