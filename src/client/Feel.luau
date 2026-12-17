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

local function styleChat()
	local bubbles = TextChatService:WaitForChild("BubbleChatConfiguration", 10)
	if bubbles then
		set(bubbles, "MaxDistance", 500)
		set(bubbles, "MinimizeDistance", 500)
		set(bubbles, "FontFace", PIXEL_FONT)
		set(bubbles, "TextSize", 13)
		set(bubbles, "TextColor3", INK)
		set(bubbles, "BackgroundColor3", PAPER)
		set(bubbles, "BackgroundTransparency", 0)
		set(bubbles, "TailVisible", true)
		set(bubbles, "BubbleDuration", 14)
		set(bubbles, "MaxBubbles", 4)
		set(bubbles, "BubblesSpacing", 4)
		set(bubbles, "VerticalStudsOffset", 1)
		-- Square corners (the default bubble already has a rounded UICorner).
		local corner = bubbles:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 0)
		corner.Parent = bubbles
		if not bubbles:FindFirstChildOfClass("UIStroke") then
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Color = INK
			stroke.Parent = bubbles
		end
		if not bubbles:FindFirstChildOfClass("UIPadding") then
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 8)
			pad.PaddingRight = UDim.new(0, 8)
			pad.PaddingTop = UDim.new(0, 6)
			pad.PaddingBottom = UDim.new(0, 6)
			pad.Parent = bubbles
		end
	end

	pcall(function()
		TextChatService.OnBubbleAdded = function(message: TextChatMessage)
			local source = message.TextSource
			if not source then
				return nil
			end
			-- Each bubble's own settings win over the shared ones, so the
			-- font has to be set here too.
			local props = Instance.new("BubbleChatMessageProperties")
			props.BackgroundColor3 = BUBBLE_COLORS[(source.UserId % #BUBBLE_COLORS) + 1]
			props.BackgroundTransparency = 0
			props.FontFace = PIXEL_FONT
			props.TextColor3 = INK
			props.TextSize = 13
			return props
		end
	end)

	local window = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if window then
		set(window, "FontFace", PIXEL_FONT)
		set(window, "TextSize", 12)
		set(window, "BackgroundColor3", Color3.fromRGB(46, 37, 61))
		set(window, "BackgroundTransparency", 0.25)
		set(window, "TextColor3", PAPER)
		set(window, "TextStrokeTransparency", 1)
	end
	local input = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	if input then
		set(input, "FontFace", PIXEL_FONT)
		set(input, "TextSize", 12)
		set(input, "BackgroundColor3", Color3.fromRGB(46, 37, 61))
		set(input, "BackgroundTransparency", 0.1)
		set(input, "TextColor3", PAPER)
		set(input, "PlaceholderColor3", ACCENT)
		set(input, "TextStrokeTransparency", 1)
	end
end

----------------------------------------------------------------------------
-- Sounds
----------------------------------------------------------------------------

local soundFolder = Instance.new("Folder")
soundFolder.Name = "HabloxSounds"
soundFolder.Parent = SoundService

function Feel.play(name: string, at: Vector3?)
	local info = SOUNDS[name]
	if not info then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = info.id
	sound.Volume = info.volume
	sound.PlaybackSpeed = 0.95 + math.random() * 0.1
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
		if character and humanoid and root and not humanoid.Sit and humanoid.FloorMaterial ~= Enum.Material.Air then
			local v = (root :: BasePart).AssemblyLinearVelocity
			if Vector3.new(v.X, 0, v.Z).Magnitude > 3 then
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
