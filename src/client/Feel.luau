-- The "feel" of the 3D version: pixel-style chat, a highlight on the tile
-- under the mouse, little dust puffs when people walk, and sounds.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local World3D = require(Shared.World3D)
local RoomGrid = require(Shared.RoomGrid)

local Feel = {}

local PIXEL_FONT = Font.new("rbxasset://fonts/families/PressStart2P.json")
local INK = Color3.fromRGB(29, 20, 36)
local PAPER = Color3.fromRGB(252, 248, 238)
local ACCENT = Color3.fromRGB(255, 196, 61)

-- Bubble colours: each person always gets the same one.
local BUBBLE_COLORS = {
	Color3.fromRGB(252, 248, 238), -- white
	Color3.fromRGB(255, 226, 150), -- yellow
	Color3.fromRGB(176, 228, 255), -- blue
	Color3.fromRGB(255, 196, 222), -- pink
	Color3.fromRGB(196, 240, 186), -- green
	Color3.fromRGB(222, 206, 255), -- lilac
}

-- Sounds that ship with Roblox (no uploads needed). Swap for your own later.
local SOUNDS = {
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.35 },
	place = { id = "rbxasset://sounds/snap.wav", volume = 0.6 },
	pickup = { id = "rbxasset://sounds/swoosh.wav", volume = 0.5 },
	toggle = { id = "rbxasset://sounds/switch.wav", volume = 0.5 },
	ui = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.25 },
	rare = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.4 },
}

local function set(obj: Instance, prop: string, value: any)
	-- Chat settings change between Roblox versions; skip any that don't exist.
	pcall(function()
		(obj :: any)[prop] = value
	end)
end

----------------------------------------------------------------------------
-- Chat: pixel font, square bubbles with a dark outline, one colour per person
----------------------------------------------------------------------------

-- Our own bubbles. Roblox's bubbles show for every channel, and the phone's
-- chats must not float over people's heads, so only what is said out loud
-- in the room (the RBXGeneral channel) gets a bubble, drawn here.
local BUBBLE_SECONDS = 14
local MAX_BUBBLES = 4
local bubbleOf: { [string]: TextLabel } = {}
local bubbleLayer: ScreenGui? = nil

-- Whose head a bubble hangs over: a player's, or a made-up hotel guest's
-- (they have negative numbers).
local speakers: { [number]: BasePart } = {}
local lifts: { [number]: number } = {} -- bubbles start this much higher, over the name (client/Names)
function Feel.lift(userId: number, px: number)
	lifts[userId] = if px > 0 then px else nil
end
local function headOf(userId: number): BasePart?
	local player = Players:GetPlayerByUserId(userId)
	local found = player and player.Character and player.Character:FindFirstChild("Head")
	return if found and found:IsA("BasePart") then found else speakers[userId]
end

local function showBubble(userId: number, messageId: string, text: string)
	local known = bubbleOf[messageId]
	if known then
		known.Text = text -- the filtered words have arrived
		return
	end
	if not headOf(userId) or text == "" then
		return
	end
	-- The bubbles are drawn on the screen and follow the head each frame.
	local layer = bubbleLayer
	if not layer then
		layer = Instance.new("ScreenGui")
		layer.Name = "HabloxBubbles"
		layer.ResetOnSpawn = false
		layer.IgnoreGuiInset = true
		layer.DisplayOrder = -1 -- under the HUD
		layer.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		bubbleLayer = layer
		RunService.RenderStepped:Connect(function()
			local camera = Workspace.CurrentCamera
			for _, stack in ipairs(layer:GetChildren()) do
				local part = headOf(tonumber(stack.Name) or 0)
				if stack:IsA("Frame") and part and camera then
					local at, onScreen = camera:WorldToViewportPoint(part.Position + Vector3.new(0, 2.4, 0))
					stack.Visible = onScreen
					stack.Position = UDim2.fromOffset(at.X, at.Y - (lifts[tonumber(stack.Name) or 0] or 0))
				elseif stack:IsA("Frame") then
					stack.Visible = false
				end
			end
		end)
	end
	local board = layer:FindFirstChild(tostring(userId)) :: Frame?
	if not board then
		board = Instance.new("Frame")
		board.Name = tostring(userId)
		board.BackgroundTransparency = 1
		board.AnchorPoint = Vector2.new(0.5, 1)
		board.Size = UDim2.fromOffset(330, 220)
		local list = Instance.new("UIListLayout")
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.Padding = UDim.new(0, 5)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = board
		board.Parent = layer
	end
	local shown = {}
	for _, child in ipairs((board :: Frame):GetChildren()) do
		if child:IsA("TextLabel") then
			table.insert(shown, child)
		end
	end
	table.sort(shown, function(x, y)
		return x.LayoutOrder < y.LayoutOrder
	end)
	while #shown >= MAX_BUBBLES do
		table.remove(shown, 1):Destroy()
	end
	local label = Instance.new("TextLabel")
	label.LayoutOrder = (if #shown > 0 then shown[#shown].LayoutOrder else 0) + 1
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.BackgroundColor3 = BUBBLE_COLORS[(userId % #BUBBLE_COLORS) + 1]
	label.BorderSizePixel = 0
	label.FontFace = PIXEL_FONT
	label.TextSize = 13
	label.LineHeight = 1.25
	label.TextColor3 = INK
	label.TextWrapped = true
	label.Text = text
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(310, math.huge)
	limit.Parent = label
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = INK
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
	pad.Parent = label
	label.Parent = board
	bubbleOf[messageId] = label
	task.delay(BUBBLE_SECONDS, function()
		bubbleOf[messageId] = nil
		label:Destroy()
	end)
end

local function styleChat()
	local bubbles = TextChatService:WaitForChild("BubbleChatConfiguration", 10)
	if bubbles then
		set(bubbles, "Enabled", false)
	end
	local function spoken(message: TextChatMessage)
		local source, channel = message.TextSource, message.TextChannel
		if source and channel and channel.Name == "RBXGeneral" then
			showBubble(source.UserId, message.MessageId, message.Text)
		end
	end
	-- Our own words show at once; everyone's show when Roblox delivers them.
	TextChatService.SendingMessage:Connect(spoken)
	TextChatService.MessageReceived:Connect(function(message: TextChatMessage)
		if message.Status == Enum.TextChatMessageStatus.Success then
			spoken(message)
		end
	end)

	-- No chat window and no chat bar: talking shows as a bubble, and messages
	-- will live in the phone.
	for _, class in ipairs({ "ChatWindowConfiguration", "ChatInputBarConfiguration" }) do
		local config = TextChatService:FindFirstChildOfClass(class)
		if config then
			set(config, "Enabled", false)
		end
	end
end

----------------------------------------------------------------------------
-- Sounds
----------------------------------------------------------------------------

local soundFolder = Instance.new("Folder")
soundFolder.Name = "HabloxSounds"
soundFolder.Parent = SoundService

-- A bubble over somebody's head that isn't chat (a ready-made phrase).
local bubbleCount = 0
function Feel.bubble(userId: number, text: string)
	bubbleCount += 1
	showBubble(userId, "phrase" .. bubbleCount, text)
end

-- One bubble that changes its words, for the animals (nil takes it away).
function Feel.say(id: number, text: string?)
	local key = "say" .. id
	if text then
		showBubble(id, key, text)
	elseif bubbleOf[key] then
		bubbleOf[key]:Destroy()
		bubbleOf[key] = nil
	end
end

-- Gives a hotel guest a place for bubbles (nil when they have gone).
function Feel.setSpeaker(id: number, head: BasePart?)
	speakers[id] = head :: any
end

function Feel.play(name: string, at: Vector3?, pitch: number?)
	local info = SOUNDS[name]
	if not info then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = info.id
	sound.Volume = info.volume
	sound.PlaybackSpeed = pitch or (0.95 + math.random() * 0.1)
	if at then
		-- Played from a spot in the room (so it's quieter for far-away people).
		local holder = Instance.new("Attachment")
		holder.WorldPosition = at
		holder.Parent = Workspace.Terrain
		sound.RollOffMaxDistance = 400
		sound.Parent = holder
		sound.Ended:Once(function()
			holder:Destroy()
		end)
	else
		sound.Parent = soundFolder
		sound.Ended:Once(function()
			sound:Destroy()
		end)
	end
	sound:Play()
	task.delay(5, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

----------------------------------------------------------------------------
-- Tile highlight under the mouse, and a flash where you clicked
----------------------------------------------------------------------------

local highlight: Model? = nil
local highlightKey: string? = nil
local grid: RoomGrid.Grid? = nil

local function makeHighlight(): Model
	local model = Instance.new("Model")
	model.Name = "TileHighlight"
	local T = World3D.TILE
	local function piece(size: Vector3, offset: Vector3, transparency: number)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = PAPER
		p.Transparency = transparency
		p.Size = size
		p:SetAttribute("Offset", offset)
		p.Parent = model
	end
	local w = 0.18
	piece(Vector3.new(T, 0.05, w), Vector3.new(0, 0, -T / 2 + w / 2), 0.15)
	piece(Vector3.new(T, 0.05, w), Vector3.new(0, 0, T / 2 - w / 2), 0.15)
	piece(Vector3.new(w, 0.05, T - 2 * w), Vector3.new(-T / 2 + w / 2, 0, 0), 0.15)
	piece(Vector3.new(w, 0.05, T - 2 * w), Vector3.new(T / 2 - w / 2, 0, 0), 0.15)
	piece(Vector3.new(T - 2 * w, 0.03, T - 2 * w), Vector3.new(0, -0.01, 0), 0.8)
	return model
end

local function placeModel(model: Model, x: number, y: number)
	if not grid then
		return
	end
	local center = World3D.tileCenter(grid, x, y) + Vector3.new(0, 0.1, 0)
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			p.Position = center + (p:GetAttribute("Offset") :: Vector3)
		end
	end
end

-- Show the outline on tile (x, y), or hide it with nil.
function Feel.hover(x: number?, y: number?)
	if x == nil or y == nil or not grid then
		if highlight then
			highlight.Parent = nil
		end
		highlightKey = nil
		return
	end
	local key = x .. ":" .. y
	if key == highlightKey then
		return
	end
	highlightKey = key
	if not highlight then
		highlight = makeHighlight()
	end
	placeModel(highlight :: Model, x, y)
	;(highlight :: Model).Parent = Workspace
end

-- A yellow square that fades where you clicked to walk.
function Feel.flash(x: number, y: number)
	if not grid then
		return
	end
	local model = makeHighlight()
	placeModel(model, x, y)
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			p.Color = ACCENT
		end
	end
	model.Parent = Workspace
	task.spawn(function()
		for i = 1, 10 do
			task.wait(0.04)
			for _, p in ipairs(model:GetChildren()) do
				if p:IsA("BasePart") then
					p.Transparency = math.min(1, p.Transparency + 0.09)
				end
			end
			if i == 10 then
				model:Destroy()
			end
		end
	end)
end

----------------------------------------------------------------------------
-- Dust puffs under people's feet while they walk
----------------------------------------------------------------------------

local dustEmitters: { [Model]: ParticleEmitter } = {}

local function dustFor(character: Model): ParticleEmitter?
	local existing = dustEmitters[character]
	if existing and existing.Parent then
		return existing
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return nil
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "HabloxDust"
	attachment.Position = Vector3.new(0, -humanoid.HipHeight - (root :: BasePart).Size.Y / 2 + 0.2, 0)
	attachment.Parent = root
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(Color3.fromRGB(238, 222, 196))
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1.1) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	dust.Lifetime = NumberRange.new(0.45, 0.7)
	dust.Speed = NumberRange.new(0.6, 1.6)
	dust.SpreadAngle = Vector2.new(70, 70)
	dust.Acceleration = Vector3.new(0, 1.2, 0)
	dust.Drag = 3
	dust.Rate = 0
	dust.LightInfluence = 1
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Parent = attachment
	dustEmitters[character] = dust
	return dust
end

local dustClock = 0
RunService.Heartbeat:Connect(function(dt)
	dustClock += dt
	if dustClock < 0.14 then
		return
	end
	dustClock = 0
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if character and humanoid and root then
			if character:GetAttribute("Walking") then
				local dust = dustFor(character)
				if dust then
					dust:Emit(1)
				end
			end
		end
	end
	for character in pairs(dustEmitters) do
		if not character.Parent then
			dustEmitters[character] = nil
		end
	end
end)

function Feel.init(roomGrid: RoomGrid.Grid)
	grid = roomGrid
	task.spawn(styleChat)
end

return Feel
