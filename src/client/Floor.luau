-- The hotel's public floors, as this screen shows them: the dance hall's song
-- vote, hype meter, light show and dancing in step, and the juice lounge's
-- menu. Also the arms of people holding a drink or playing the piano.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Looks = require(Shared.Looks)
local Meshes = require(Shared.Meshes)
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local World3D = require(Shared.World3D)
local Fit = require(script.Parent.Fit)
local Feel = require(script.Parent.Feel)
local Vibe = require(script.Parent.Vibe)

local Floor = {}

local DARK, PANEL = Color3.fromRGB(32, 24, 26), Color3.fromRGB(38, 29, 31)
local LIGHT, ACCENT = Color3.fromRGB(240, 232, 214), Color3.fromRGB(255, 196, 61)
local HOT, ICE = Color3.fromRGB(255, 79, 168), Color3.fromRGB(70, 220, 255)

local player = Players.LocalPlayer
local send: (string, any?) -> () = function() end
local venue: Venues.Venue? = nil
local floorData: any = nil
local dancing = false

----------------------------------------------------------------------------
-- Dancing in step: everybody does the same move at the same moment, because
-- everybody counts the beats of the same song.
----------------------------------------------------------------------------

local DANCES = {
	R15 = { 507771019, 507776043, 507777268 },
	R6 = { 182435998, 182436842, 182436935 },
}
local BEATS_A_MOVE = 16
local danceTracks: { [number]: AnimationTrack } = {}
local tracksOf: Model? = nil
local dancingMove = 0
local paint: () -> () = function() end

local function danceTrack(move: number): AnimationTrack?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not character or not humanoid or not animator then
		return nil
	end
	if tracksOf ~= character then
		tracksOf, danceTracks = character, {}
	end
	if not danceTracks[move] then
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://" .. (if humanoid.RigType == Enum.HumanoidRigType.R15 then DANCES.R15 else DANCES.R6)[move]
		local track = animator:LoadAnimation(animation)
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		danceTracks[move] = track
	end
	return danceTracks[move]
end

local function stopTracks()
	for _, track in pairs(danceTracks) do
		track:Stop(0.25)
	end
	dancingMove = 0
end

local function stepDance()
	local beat, bpm = Vibe.beat()
	local move = math.floor(beat / BEATS_A_MOVE) % #DANCES.R15 + 1
	local track = danceTrack(move)
	if not track or track.Length <= 0 then
		return
	end
	-- The move takes a whole number of beats, so feet land on the beat.
	local beats = math.max(4, math.round(track.Length * bpm / 60 / 4) * 4)
	local speed = track.Length / (beats * 60 / bpm)
	local at = (beat % beats) / beats * track.Length
	if move ~= dancingMove then
		for _, other in pairs(danceTracks) do
			if other ~= track then
				other:Stop(0.25)
			end
		end
		dancingMove = move
		track:Play(0.25, 1, speed)
		track.TimePosition = at
	else
		local off = math.abs(track.TimePosition - at)
		if math.min(off, track.Length - off) > 0.12 then
			track.TimePosition = at
		end
		track:AdjustSpeed(speed)
	end
end

-- Is this a floor where the dance button dances in step?
function Floor.dances(): boolean
	return venue ~= nil and venue.votes ~= nil
end

-- Are we on one of the public floors?
function Floor.here(): boolean
	return venue ~= nil
end

function Floor.isDancing(): boolean
	return dancing
end

function Floor.dance(on: boolean)
	if on == dancing or (on and not Floor.dances()) then
		return
	end
	dancing = on
	if not on then
		stopTracks()
	end
	-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
	send("dance", { on = on })
	paint()
end

----------------------------------------------------------------------------
-- The big screen and the lamps over the stage
----------------------------------------------------------------------------

local folder = Instance.new("Folder")
folder.Name = "HabloxFloor"
folder.Parent = Workspace

local COLS, ROWS = 24, 10
local cells: { { BasePart } } = {}
local cellColor: { { number } } = {}
local lamps: { { to: Attachment, beam: Beam, from: Vector3, i: number } } = {}
local stageMiddle = Vector3.zero
local LAMP_COLORS = { HOT, ICE, Color3.fromRGB(255, 210, 60), Color3.fromRGB(150, 100, 255), Color3.fromRGB(90, 255, 140) }
local PALETTE = { [0] = Color3.fromRGB(26, 22, 40), HOT, ICE, Color3.fromRGB(255, 210, 60), Color3.fromRGB(150, 100, 255), Color3.fromRGB(90, 255, 140), Color3.fromRGB(255, 120, 60), Color3.new(1, 1, 1) }

local PICTURES = {
	heart = { "..11...11..", ".1111.1111.", "11111111111", "11111111111", ".111111111.", "..1111111..", "...11111...", "....111....", ".....1....." },
	note = { "....22222..", "....22222..", "....2...2..", "....2...2..", "....2...2..", "..222.222..", ".2222.222..", "..22...2..." },
	star = { ".....3.....", "....333....", "....333....", "33333333333", ".333333333.", "..3333333..", "..3333333..", ".333...333.", ".3.......3." },
}
local SHOW = { "bars", "heart", "waves", "bars", "note", "rings", "bars", "star" }

local function buildStage(grid: any, item: any)
	local T = World3D.TILE
	local at = World3D.tileCenter(grid, item.x, item.y) + Vector3.new(-T / 2, 0, -T / 2)
	local frame = CFrame.new(at + Vector3.new(8 * T, 0, 0)) * CFrame.Angles(0, -math.pi / 2, 0)
	stageMiddle = (frame * CFrame.new(0, 0, 16)).Position
	local w, h = 25.2 / COLS, 10.4 / ROWS
	for c = 1, COLS do
		cells[c], cellColor[c] = {}, {}
		for r = 1, ROWS do
			local p = Meshes.place(folder, "dancefloorA", CFrame.new())
			if p then
				p.Name = "Pixel"
				p.Size = Vector3.new(w * 0.86, 0.16, h * 0.86)
				p.PivotOffset = CFrame.new()
				p.CFrame = frame * CFrame.new(0.76, 0.9 + (r - 0.5) * h, 3.4 + (c - 0.5) * w) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0, math.pi / 2, 0)
				p.Material = Enum.Material.Neon
				p.Color = PALETTE[0]
				p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
				cells[c][r], cellColor[c][r] = p, 0
			end
		end
	end
	local anchor = Instance.new("Part")
	anchor.Name = "Lamps"
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = true, false, false, false, 1
	anchor.Size = Vector3.one * 0.2
	anchor.Position = stageMiddle
	anchor.Parent = folder
	for i, z in ipairs({ 5.2, 10.6, 16, 21.4, 26.8 }) do
		local source = (frame * CFrame.new(2.2, 11.1, z)).Position
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Parent, to.Parent = anchor, anchor
		from.WorldPosition = source
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = from, to
		beam.FaceCamera = true
		beam.LightEmission, beam.LightInfluence = 1, 0
		beam.Width0, beam.Width1 = 0.7, 5
		beam.Segments = 1
		beam.Color = ColorSequence.new(LAMP_COLORS[i])
		beam.Parent = anchor
		lamps[i] = { to = to, beam = beam, from = source, i = i }
	end
end

-- What the screen shows in column c, row r (1 = bottom): a palette number.
local function pixel(show: string, c: number, r: number, beat: number, loud: number): number
	if show == "bars" then
		local wave = math.noise(c * 0.45, beat * 0.9) * 0.5 + 0.5
		local kick = 1 - beat % 1
		local tall = math.clamp((wave * 0.65 + kick * 0.35) * (0.35 + loud * 0.9), 0.08, 1) * ROWS
		return if r <= tall then (if r > 8 then 1 elseif r > 5 then 3 else 2) else 0
	elseif show == "waves" then
		return if (c + r - math.floor(beat * 2)) % 6 < 2 then 4 elseif (c - r + math.floor(beat * 2)) % 8 < 1 then 2 else 0
	elseif show == "rings" then
		local d = math.sqrt((c - 12.5) ^ 2 + ((r - 5.5) * 1.1) ^ 2)
		return if (d - beat * 2) % 5 < 1.6 then math.floor(beat / 2) % 4 + 1 else 0
	end
	local picture = PICTURES[show]
	if not picture then
		return 0
	end
	-- Three of them side by side; they hop on the beat.
	local up = if beat % 1 < 0.35 then 1 else 0
	local row = picture[ROWS - r + 1 + up]
	local x = (c - 1) % 12 + 1
	local ch = row and string.sub(row, x, x)
	return tonumber(ch or "") or 0
end

local paintClock = 0
local function stepStage(dt: number)
	if #cells == 0 then
		return
	end
	local beat = Vibe.beat()
	local loud = Vibe.loud()
	local t = os.clock()
	local party = floorData and floorData.party
	for _, lamp in ipairs(lamps) do
		-- They swing together, and throw their light on the crowd.
		local swing = math.sin(beat * math.pi / 8 + lamp.i * 0.9)
		local far = 22 + 12 * math.sin(beat * math.pi / 16 + lamp.i * 1.7)
		lamp.to.WorldPosition = Vector3.new(lamp.from.X + swing * 12, stageMiddle.Y - 1.2, stageMiddle.Z + far)
		local flash = math.max(0, 1 - (beat % 1) * 2.5)
		local show = if party then 0.55 else 0.8
		lamp.beam.Transparency = NumberSequence.new(show - 0.16 * flash, 1)
		if party then
			lamp.beam.Color = ColorSequence.new(LAMP_COLORS[(lamp.i + math.floor(beat)) % #LAMP_COLORS + 1])
		else
			lamp.beam.Color = ColorSequence.new(LAMP_COLORS[(lamp.i + math.floor(beat / 8)) % #LAMP_COLORS + 1])
		end
	end
	paintClock -= dt
	if paintClock > 0 then
		return
	end
	paintClock = 0.07
	local show = if party then (if math.floor(t) % 4 < 2 then "star" else "rings") else SHOW[math.floor(beat / 16) % #SHOW + 1]
	for c, column in ipairs(cells) do
		for r, p in ipairs(column) do
			local n = pixel(show, c, r, beat, loud)
			if cellColor[c][r] ~= n then
				cellColor[c][r] = n
				p.Color = PALETTE[n]
			end
		end
	end
end

----------------------------------------------------------------------------
-- The panels
----------------------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxFloorGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Fit.attach(gui)
gui.Parent = player:WaitForChild("PlayerGui")

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function label(parent: Instance, text: string, size: number, color: Color3, height: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, height)
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Text = text
	t.Parent = parent
	return t
end

local function button(parent: Instance, text: string, height: number): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, height)
	b.BackgroundColor3 = LIGHT
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Arcade
	b.TextSize = 16
	b.TextColor3 = DARK
	b.Text = text
	round(b, 8)
	b.Parent = parent
	return b
end

local function panel(name: string, width: number): Frame
	local p = Instance.new("Frame")
	p.Name = name
	p.Active = true
	p.BackgroundColor3 = PANEL
	p.BackgroundTransparency = 0.1
	p.BorderSizePixel = 0
	p.Size = UDim2.fromOffset(width, 0)
	p.AutomaticSize = Enum.AutomaticSize.Y
	p.Visible = false
	round(p, 14)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Transparency = Color3.fromRGB(255, 226, 180), 0.8
	edge.Parent = p
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 14), UDim.new(0, 14), UDim.new(0, 12), UDim.new(0, 12)
	pad.Parent = p
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 7)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = p
	p.Parent = gui
	return p
end

local vote = panel("Vote", 250)
vote.AnchorPoint = Vector2.new(1, 0.5)
vote.Position = UDim2.new(1, -66, 0.46, 0)
local nowPlaying = label(vote, "", 15, ICE, 18)
nowPlaying.LayoutOrder = 1
local nextTitle = label(vote, "", 15, ACCENT, 18)
nextTitle.LayoutOrder = 2
local choiceRows: { { row: TextButton, fill: Frame, name: TextLabel, n: TextLabel } } = {}
for i = 1, 4 do
	local row = button(vote, "", 30)
	row.Name = "Choice" .. i
	row.LayoutOrder = 2 + i
	row.BackgroundColor3 = DARK
	row.AutoButtonColor = false
	row.ClipsDescendants = true
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = HOT
	fill.BackgroundTransparency = 0.45
	fill.Size = UDim2.fromScale(0, 1)
	round(fill, 8)
	fill.Parent = row
	local name = label(row, "", 14, LIGHT, 30)
	name.Position, name.Size = UDim2.fromOffset(10, 0), UDim2.new(1, -44, 1, 0)
	name.ZIndex = 2
	local n = label(row, "", 15, ACCENT, 30)
	n.Position, n.Size = UDim2.new(1, -34, 0, 0), UDim2.new(0, 26, 1, 0)
	n.TextXAlignment = Enum.TextXAlignment.Right
	n.ZIndex = 2
	row.Activated:Connect(function()
		Feel.play("ui")
		-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
		send("vote", { n = i })
	end)
	choiceRows[i] = { row = row, fill = fill, name = name, n = n }
end
local hypeTitle = label(vote, "", 15, ACCENT, 18)
hypeTitle.LayoutOrder = 8
local hypeBar = Instance.new("Frame")
hypeBar.LayoutOrder = 9
hypeBar.BorderSizePixel = 0
hypeBar.BackgroundColor3 = DARK
hypeBar.Size = UDim2.new(1, 0, 0, 14)
round(hypeBar, 7)
hypeBar.Parent = vote
local hypeFill = Instance.new("Frame")
hypeFill.BorderSizePixel = 0
hypeFill.BackgroundColor3 = Color3.new(1, 1, 1)
hypeFill.Size = UDim2.fromScale(0, 1)
round(hypeFill, 7)
local rainbow = Instance.new("UIGradient")
rainbow.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, ICE), ColorSequenceKeypoint.new(0.6, HOT), ColorSequenceKeypoint.new(1, ACCENT) })
rainbow.Parent = hypeFill
hypeFill.Parent = hypeBar
local danceButton = button(vote, "", 36)
danceButton.Name = "Dance"
danceButton.LayoutOrder = 10
danceButton.TextSize = 18
danceButton.Activated:Connect(function()
	Feel.play("ui")
	Floor.dance(not dancing)
end)

paint = function()
	vote.Visible = Floor.dances() and floorData ~= nil
	if not vote.Visible then
		return
	end
	local song = Looks.song(floorData.song)
	nowPlaying.Text = Text.get("floor.now", { name = if song then song.name else "" })
	local total = 0
	for _, n in ipairs(floorData.tally) do
		total += n
	end
	for i, row in ipairs(choiceRows) do
		local choice = Looks.song(floorData.choices[i])
		row.row.Visible = choice ~= nil
		if choice then
			local n = floorData.tally[i] or 0
			row.name.Text = choice.name
			row.n.Text = if n > 0 then tostring(n) else ""
			row.row.BackgroundColor3 = if floorData.mine == i then Color3.fromRGB(96, 44, 78) else DARK
			TweenService:Create(row.fill, TweenInfo.new(0.3), { Size = UDim2.fromScale(if total > 0 then n / total else 0, 1) }):Play()
		end
	end
	hypeTitle.Text = if floorData.party then Text.get("floor.party") elseif floorData.dancing == 0 then Text.get("floor.hype0") else Text.get("floor.hype", { n = floorData.dancing })
	TweenService:Create(hypeFill, TweenInfo.new(1.6, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(if floorData.party then 1 else math.clamp(floorData.hype, 0, 1), 1) }):Play()
	danceButton.Text = Text.get(if dancing then "floor.stop" else "floor.dance")
	danceButton.BackgroundColor3 = if dancing then LIGHT else ACCENT
end

-- The juice lounge's menu: a picture of every drink.
local menu: Frame? = nil
local function closeMenu()
	if menu then
		menu:Destroy()
		menu = nil
	end
end

local function drinkPicture(drink: any, parent: Instance)
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.new(1, 0, 1, -24)
	view.Ambient, view.LightColor = Color3.fromRGB(150, 144, 140), Color3.fromRGB(150, 144, 134)
	view.LightDirection = Vector3.new(-0.5, -1, -0.9)
	for _, k in ipairs(drink.kit) do
		local p = Meshes.place(view, k[1], CFrame.new())
		if p then
			p.Color = Color3.fromRGB((k[2] // 65536) % 256, (k[2] // 256) % 256, k[2] % 256)
			p.Material = Enum.Material.SmoothPlastic
			p.Transparency = if k[4] then 0.6 else 0
		end
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	camera.CFrame = CFrame.lookAt(Vector3.new(5.6, 2.6, 4.4), Vector3.new(0, 0.1, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = parent
end

function Floor.showMenu(counter: string?)
	closeMenu()
	local serve = Venues.SERVE[counter or "vcounter"] or Venues.SERVE.vcounter
	local p = panel("Drinks", 500)
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Position = UDim2.fromScale(0.5, 0.45)
	menu = p
	label(p, Text.get(if counter == "csnack" then "drink.titleFood" else "drink.title"), 18, ACCENT, 22).LayoutOrder = 1
	local holder = Instance.new("Frame")
	holder.LayoutOrder = 2
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 0, 268)
	holder.Parent = p
	local cellsLayout = Instance.new("UIGridLayout")
	cellsLayout.CellSize = UDim2.fromOffset(112, 130)
	cellsLayout.CellPadding = UDim2.fromOffset(8, 8)
	cellsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	cellsLayout.Parent = holder
	for i, id in ipairs(serve.menu) do
		local drink = Venues.drink(id)
		local b = button(holder, "", 130)
		b.Name = "Drink_" .. drink.id
		b.LayoutOrder = i
		b.BackgroundColor3 = Color3.fromRGB(72, 56, 56)
		drinkPicture(drink, b)
		local name = label(b, Text.get("drink." .. drink.id), 13, LIGHT, 22)
		name.Position = UDim2.new(0, 0, 1, -26)
		name.TextXAlignment = Enum.TextXAlignment.Center
		b.Activated:Connect(function()
			Feel.play("ui")
			closeMenu()
			-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
			send("drink", { id = drink.id })
		end)
	end
	local no = button(holder, Text.get("drink.no"), 130)
	no.LayoutOrder = 99
	no.BackgroundColor3, no.TextColor3 = DARK, LIGHT
	no.Activated:Connect(closeMenu)
	p.Visible = true
end

-- The sip button, while we hold a drink.
local sip = button(gui, "", 40)
sip.Name = "Sip"
sip.AnchorPoint = Vector2.new(0.5, 1)
sip.Position = UDim2.new(0.5, 0, 1, -100)
sip.Size = UDim2.fromOffset(170, 40)
sip.BackgroundColor3 = ACCENT
sip.Visible = false
function Floor.sip()
	if sip.Visible then
		Feel.play("ui")
		-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
		send("sip")
	end
end
sip.Activated:Connect(Floor.sip)

----------------------------------------------------------------------------
-- Arms: holding a glass up, sipping from it, playing the piano
----------------------------------------------------------------------------

local SIP_TIME = 1.5
-- From the arm held out in front to the glass at the mouth.
local SIP_SHOULDER = CFrame.Angles(math.rad(-100), math.rad(45), math.rad(50))
local holdTrack: AnimationTrack? = nil
local heldBy: Model? = nil

-- The joint that moves a limb, on either kind of body.
local function bend(character: Instance, limb: string, jointName: string, by: CFrame)
	local part = character:FindFirstChild(limb)
	local joint: any = part and part:FindFirstChild(jointName)
	if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
		joint.Transform = joint.Transform * by
	end
end

RunService.Stepped:Connect(function()
	local now = Workspace:GetServerTimeNow()
	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local at = character and character:GetAttribute("Sip")
		if character and type(at) == "number" and now - at < SIP_TIME and now >= at then
			local p = (now - at) / SIP_TIME
			local lift = math.clamp(math.min(p, 1 - p) * 4, 0, 1)
			lift = lift * lift * (3 - 2 * lift)
			-- selene: allow(incorrect_standard_library_use) -- CFrame.identity is a CFrame; Selene's Roblox list lacks it
			bend(character, "RightUpperArm", "RightShoulder", CFrame.identity:Lerp(SIP_SHOULDER, lift))
			bend(character, "RightLowerArm", "RightElbow", CFrame.Angles(math.rad(90) * lift, 0, 0))
		end
	end
	for _, rig in ipairs(CollectionService:GetTagged("HabloxPlays")) do
		local t = os.clock()
		for side, name in ipairs({ "Left", "Right" }) do
			local tap = math.max(0, math.sin(t * 5.2 + side * 1.9)) * 7
			local along = math.sin(t * 0.7 + side * 1.3) * 9
			bend(rig, name .. "UpperArm", name .. "Shoulder", CFrame.Angles(math.rad(38), 0, math.rad(along)))
			bend(rig, name .. "LowerArm", name .. "Elbow", CFrame.Angles(math.rad(48 + tap), 0, 0))
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if venue and venue.votes then
		stepStage(dt)
		if dancing then
			stepDance()
		end
		if floorData then
			local left = math.max(0, math.ceil(floorData.ends - Workspace:GetServerTimeNow()))
			nextTitle.Text = Text.get("floor.next", { n = left })
		end
	end
	-- A drink in our hand: hold the arm out.
	local character = player.Character
	local glass = character and character:FindFirstChild("HabloxDrink")
	if glass and heldBy ~= character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if humanoid and animator then
			local animation = Instance.new("Animation")
			animation.AnimationId = if humanoid.RigType == Enum.HumanoidRigType.R15 then "rbxassetid://507768375" else "rbxassetid://182393478"
			holdTrack = animator:LoadAnimation(animation)
			holdTrack.Looped = true
			holdTrack.Priority = Enum.AnimationPriority.Action2
			holdTrack:Play(0.2)
			heldBy = character
		end
	elseif not glass and heldBy then
		if holdTrack then
			holdTrack:Stop(0.25)
		end
		heldBy = nil
	end
	sip.Visible = glass ~= nil
	if glass then
		sip.Text = Text.get(if Floor.dances() then "drink.sipShort" elseif glass:GetAttribute("Food") then "drink.bite" else "drink.sip", { n = glass:GetAttribute("Sips") or 0 })
	end
end)

----------------------------------------------------------------------------

function Floor.init(sendFn: (string, any?) -> ())
	send = sendFn
end

-- We are in another room (nil for anything that is not a public floor).
function Floor.setRoom(id: string, grid: any, items: { any })
	closeMenu()
	if dancing then
		dancing = false
		stopTracks()
	end
	folder:ClearAllChildren()
	cells, cellColor, lamps = {}, {}, {}
	venue = Venues.get(id)
	if not venue or not venue.votes then
		floorData = nil
	else
		for _, item in ipairs(items) do
			if item.type == "vstage" then
				buildStage(grid, item)
			end
		end
	end
	paint()
end

function Floor.update(data: any)
	floorData = data
	paint()
end

function Floor.setShown(on: boolean)
	gui.Enabled = on
end

return Floor
