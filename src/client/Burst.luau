--!strict
-- Things that fly through the air: the big emotes everybody in the room sees,
-- and the golden trail of the Speed Boots.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Burst = {}

-- Drawn by tools/art/pass_art.py.
Burst.ART = {
	bit = "rbxassetid://134608898276795",
	bubble = "rbxassetid://111787291164114",
	coin = "rbxassetid://77088712851477",
	flake = "rbxassetid://137669698060346",
	heart = "rbxassetid://97771199917056",
	star = "rbxassetid://109213931762297",
}
local PARTY = {
	Color3.fromRGB(255, 84, 120), Color3.fromRGB(255, 196, 60), Color3.fromRGB(96, 214, 140), Color3.fromRGB(90, 190, 255), Color3.fromRGB(190, 120, 255),
}

local function keys(list: { { number } }): NumberSequence
	local made = {}
	for _, k in ipairs(list) do
		table.insert(made, NumberSequenceKeypoint.new(k[1], k[2]))
	end
	return NumberSequence.new(made)
end

type Look = {
	art: string, color: Color3?, size: number, life: number, speed: number, spread: number, pull: number, spin: number?, drag: number?, glow: number?, face: Enum.NormalId?,
}
local function emitter(look: Look, parent: Instance): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = Burst.ART[look.art]
	e.Color = ColorSequence.new(look.color or Color3.new(1, 1, 1))
	e.Size = keys({ { 0, look.size * 0.3 }, { 0.12, look.size }, { 0.8, look.size }, { 1, look.size * 0.5 } })
	e.Transparency = keys({ { 0, 0 }, { 0.75, 0 }, { 1, 1 } })
	e.Lifetime = NumberRange.new(look.life * 0.75, look.life)
	e.Speed = NumberRange.new(look.speed * 0.6, look.speed)
	e.SpreadAngle = Vector2.new(look.spread, look.spread)
	e.Acceleration = Vector3.new(0, look.pull, 0)
	e.Drag = look.drag or 1
	local spin = look.spin or 0
	e.Rotation = NumberRange.new(-spin / 4, spin / 4)
	e.RotSpeed = NumberRange.new(-spin, spin)
	e.LightEmission = look.glow or 0
	e.LightInfluence = 0
	e.Brightness = 1
	e.EmissionDirection = look.face or Enum.NormalId.Top
	e.Rate = 0
	e.Enabled = false
	e.Parent = parent
	return e
end

local function spot(at: Vector3, size: Vector3, seconds: number): Part
	local p = Instance.new("Part")
	p.Name = "HabloxBurst"
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Transparency = 1
	p.Size = size
	p.Position = at
	p.Parent = Workspace
	Debris:AddItem(p, seconds)
	return p
end

local shows: { [string]: (root: BasePart) -> () } = {}

-- Two cannons go off beside you, and it all rains down.
function shows.confetti(root)
	for _, side in ipairs({ -1, 1 }) do
		local p = spot(root.Position + Vector3.new(side * 1.6, -1.5, 0), Vector3.new(0.4, 0.4, 0.4), 6)
		for i, color in ipairs(PARTY) do
			local e = emitter({ art = "bit", color = color, size = 0.9, life = 3.6, speed = 48, spread = 24, pull = -13, spin = 300, drag = 2.3 }, p)
			e:Emit(16)
			task.delay(0.35 + i * 0.02, function()
				e:Emit(12)
			end)
		end
	end
end

-- A beating heart over your head, and little ones floating off it.
function shows.hearts(root)
	local p = spot(root.Position + Vector3.new(0, 1, 0), Vector3.new(7, 1, 7), 6)
	local e = emitter({ art = "heart", size = 1.7, life = 2.6, speed = 7, spread = 25, pull = 1.5, spin = 25 }, p)
	for i = 0, 7 do
		task.delay(i * 0.22, function()
			e:Emit(4)
		end)
	end
	local big = Instance.new("BillboardGui")
	big.Size = UDim2.fromScale(6, 6)
	big.StudsOffsetWorldSpace = Vector3.new(0, 9, 0)
	big.LightInfluence = 0
	big.Adornee = p
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Image = Burst.ART.heart
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Size = UDim2.fromScale(0.1, 0.1)
	image.Parent = big
	big.Parent = p
	TweenService:Create(image, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromScale(0.8, 0.8) }):Play()
	task.delay(0.35, function()
		TweenService:Create(image, TweenInfo.new(0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 4, true), { Size = UDim2.fromScale(1, 1) }):Play()
	end)
	task.delay(2.9, function()
		TweenService:Create(image, TweenInfo.new(0.3), { ImageTransparency = 1 }):Play()
	end)
end

-- Coins fall from above and bounce off the floor around you.
function shows.coins(root)
	local p = spot(root.Position + Vector3.new(0, 14, 0), Vector3.new(15, 0.4, 15), 6)
	local e = emitter({ art = "coin", size = 1.15, life = 1.45, speed = 4, spread = 10, pull = -14, spin = 90, drag = 0, face = Enum.NormalId.Bottom }, p)
	for i = 0, 13 do
		task.delay(i * 0.14, function()
			e:Emit(6)
		end)
	end
	local floor = spot(root.Position - Vector3.new(0, 2.6, 0), Vector3.new(15, 0.2, 15), 6)
	local hop = emitter({ art = "coin", size = 0.85, life = 0.8, speed = 14, spread = 25, pull = -30, spin = 90, drag = 0 }, floor)
	for i = 0, 11 do
		task.delay(1.1 + i * 0.14, function()
			hop:Emit(4)
		end)
	end
end

-- Stars circle round you, closing in, and then fly off.
function shows.stars(root)
	local center = root.Position
	local p = spot(center, Vector3.new(0.5, 0.5, 0.5), 7)
	local trails: { BasePart } = {}
	for i = 1, 6 do
		local star = spot(center, Vector3.new(0.2, 0.2, 0.2), 7)
		local board = Instance.new("BillboardGui")
		board.Size = UDim2.fromScale(2.2, 2.2)
		board.LightInfluence = 0
		board.Adornee = star
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Image = Burst.ART.star
		image.ResampleMode = Enum.ResamplerMode.Pixelated
		image.Size = UDim2.fromScale(1, 1)
		image.Parent = board
		board.Parent = star
		local dust = emitter({ art = "star", size = 0.8, life = 0.7, speed = 1, spread = 180, pull = -2, spin = 120, glow = 0.4 }, star)
		dust.Rate = 14
		dust.Enabled = true
		trails[i] = star
	end
	local started = os.clock()
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - started
		local r = if t < 2.2 then 5.5 else 5.5 + (t - 2.2) * 18
		for i, star in ipairs(trails) do
			local a = t * 4.2 + i * math.pi / 3
			star.Position = center + Vector3.new(math.cos(a) * r, -1.5 + t * 3 + math.sin(t * 3 + i) * 0.4, math.sin(a) * r)
		end
		if t > 2.9 then
			link:Disconnect()
			for _, star in ipairs(trails) do
				star:Destroy()
			end
		end
	end)
	task.delay(2.2, function()
		emitter({ art = "star", size = 1.5, life = 1.2, speed = 26, spread = 180, pull = -8, spin = 200, glow = 0.3 }, p):Emit(24)
	end)
end

-- A small snowstorm, just for you.
function shows.snow(root)
	local p = spot(root.Position + Vector3.new(0, 12, 0), Vector3.new(13, 0.4, 13), 8)
	local e = emitter({ art = "flake", size = 1.3, life = 3, speed = 5.5, spread = 30, pull = -1.2, spin = 80, drag = 0.4, face = Enum.NormalId.Bottom }, p)
	e.Rate = 60
	e.Enabled = true
	task.delay(3.2, function()
		e.Enabled = false
	end)
end

-- A rainbow grows from one side of you to the other.
function shows.rainbow(root)
	local camera = Workspace.CurrentCamera
	local right = if camera then camera.CFrame.RightVector else Vector3.xAxis
	local p = spot(root.Position - Vector3.new(0, 2.4, 0), Vector3.new(0.2, 0.2, 0.2), 6)
	local COLORS = { 0xff5a5a, 0xffa040, 0xffe058, 0x62d878, 0x58b0ff, 0xb070f0 }
	local beams = {}
	for i, c in ipairs(COLORS) do
		local r = 9.6 - i * 0.72
		-- Two quarter arcs, so it can grow from the left to the right.
		for half = 0, 1 do
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Parent, a1.Parent = p, p
			local top, side = Vector3.new(0, r * 1.15, 0), right * (if half == 0 then -r else r)
			local from, to = if half == 0 then side else top, if half == 0 then top else side
			local along0, along1 = if half == 0 then Vector3.yAxis else right, if half == 0 then right else -Vector3.yAxis
			a0.WorldPosition, a1.WorldPosition = p.Position + from, p.Position + to
			a0.WorldAxis, a1.WorldAxis = along0, along1
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = a0, a1
			beam.CurveSize0, beam.CurveSize1 = r * 0.58, r * 0.58
			beam.Segments = 16
			beam.FaceCamera = true
			beam.Width0, beam.Width1 = 0.8, 0.8
			beam.Color = ColorSequence.new(Color3.fromHex(string.format("%06x", c)))
			beam.LightEmission, beam.LightInfluence, beam.Brightness = 0.15, 0, 1
			beam.Transparency = NumberSequence.new(1)
			beam.Parent = p
			table.insert(beams, { beam = beam, half = half })
		end
	end
	local started = os.clock()
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function()
		local t = os.clock() - started
		for _, b in ipairs(beams) do
			local shown = math.clamp(t / 0.35 - b.half, 0.001, 0.998)
			local gone = math.clamp((t - 3) / 0.8, 0, 1)
			b.beam.Transparency = if shown >= 0.99
				then NumberSequence.new(gone)
				else keys({ { 0, 0 }, { shown, 0 }, { math.min(shown + 0.001, 0.999), 1 }, { 1, 1 } })
		end
		if t > 3.9 or not p.Parent then
			link:Disconnect()
			p:Destroy()
		end
	end)
	for _, side in ipairs({ -1, 1 }) do
		local foot = spot(p.Position + right * side * 7.2, Vector3.new(2.6, 0.4, 2.6), 6)
		task.delay(if side < 0 then 0 else 0.7, function()
			emitter({ art = "star", size = 1.1, life = 1.1, speed = 13, spread = 50, pull = -11, spin = 160, glow = 0.3 }, foot):Emit(12)
		end)
	end
end

function Burst.play(id: string, userId: number)
	local player = Players:GetPlayerByUserId(userId)
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local show = shows[id]
	if show and root and root:IsA("BasePart") then
		show(root)
	end
end

----------------------------------------------------------------------------
-- The golden trail of the Speed Boots
----------------------------------------------------------------------------

local gold: { [Model]: ParticleEmitter } = {}
local clock = 0
RunService.Heartbeat:Connect(function(dt)
	clock += dt
	if clock < 0.07 then
		return
	end
	clock = 0
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character and player:GetAttribute("Boots") and character:GetAttribute("Walking") then
			local e = gold[character]
			local root = character:FindFirstChild("HumanoidRootPart")
			if (not e or not e.Parent) and root and root:IsA("BasePart") then
				local feet = Instance.new("Attachment")
				feet.Name = "HabloxGoldFeet"
				feet.Position = Vector3.new(0, -root.Size.Y * 1.35, 0)
				feet.Parent = root
				e = emitter({ art = "star", size = 0.8, life = 0.9, speed = 2, spread = 60, pull = 1.5, spin = 120, glow = 0.35 }, feet)
				gold[character] = e
			end
			if e then
				e:Emit(1)
			end
		end
	end
	for character in pairs(gold) do
		if not character.Parent then
			gold[character] = nil
		end
	end
end)

return Burst
