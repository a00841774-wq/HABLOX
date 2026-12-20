-- A room's vibe, as its owner set it: lighting, music and party effects.
-- The lobby and hallways are calm and warm; behind a suite's door it can be
-- a completely different world. Everything here is drawn on this screen only,
-- from a few saved choices (shared/Looks), so it costs the server nothing.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Looks = require(Shared.Looks)
local World3D = require(Shared.World3D)
local Meshes = require(Shared.Meshes)
local Music = require(script.Parent.Music)
local ART = require(script.Parent.Burst).ART

local Vibe = {}

local PARTY = {
	Color3.fromRGB(255, 70, 160),
	Color3.fromRGB(60, 220, 255),
	Color3.fromRGB(255, 210, 60),
	Color3.fromRGB(150, 100, 255),
	Color3.fromRGB(90, 255, 140),
	Color3.fromRGB(255, 120, 60),
}
-- The hotel's own light (the same by day and by night, a touch warmer at night).
local NIGHT_AMBIENT = Color3.fromRGB(202, 186, 178)
local DAY_AMBIENT = Color3.fromRGB(198, 190, 184)

local mood = Looks.MOODS[1]
local roomId: string? = nil
local gridKey = ""
local grid: any = nil
local wanted: { [string]: boolean } = {}
type Effect = { model: Instance, update: (t: number, beat: number, dt: number) -> () }
local effects: { [string]: Effect } = {}

local folder = Instance.new("Folder")
folder.Name = "HabloxVibe"
folder.Parent = Workspace

local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "HabloxMood"
tint.Parent = Lighting

local function ghostPart(name: string, size: Vector3, at: Vector3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Transparency = 1
	p.Size = size
	p.Position = at
	p.Parent = parent
	return p
end

----------------------------------------------------------------------------
-- The effects. Each builds a model for the room and returns how to move it.
----------------------------------------------------------------------------

local builders: { [string]: (center: Vector3, w: number, d: number) -> Effect } = {}

-- A mirror ball over the middle of the room, with coloured spots that sweep
-- the floor and get brighter on the beat.
function builders.disco(center, w, d)
	local model = Instance.new("Model")
	model.Name = "Disco"
	local at = center + Vector3.new(0, 10, 0)
	-- (a Blender ball of little mirrors on a cord)
	local ball: BasePart = Meshes.place(model, "vmirrorBall", CFrame.new(at)) or ghostPart("Ball", Vector3.one, at, model)
	ball.Name = "Ball"
	ball.Material = Enum.Material.Metal
	ball.Reflectance = 0.45
	ball.Color = Color3.fromRGB(232, 234, 246)
	local core = Meshes.place(model, "vmirrorCore", CFrame.new(at))
	if core then
		core.Color = Color3.fromRGB(70, 66, 84)
	end
	for _, p in ipairs({ ball, core :: BasePart? }) do
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	end
	local sparkle = Instance.new("PointLight")
	sparkle.Range = 14
	sparkle.Brightness = 0.6
	sparkle.Parent = ball
	local spots = {}
	for i = 1, 6 do
		local holder = ghostPart("Spot", Vector3.new(0.2, 0.2, 0.2), at, model)
		local light = Instance.new("SpotLight")
		light.Face = Enum.NormalId.Front
		light.Angle = 30
		light.Range = 60
		light.Shadows = false
		light.Color = PARTY[i]
		light.Parent = holder
		spots[i] = { holder = holder, light = light }
	end
	local reach = math.min(w, d) * 0.42
	return {
		model = model,
		update = function(t, beat)
			ball:PivotTo(CFrame.new(at) * CFrame.Angles(0, t * 0.6, 0))
			for i, spot in ipairs(spots) do
				local angle = t * 0.7 + i * math.pi / 3
				local r = reach * (0.45 + 0.55 * math.abs(math.sin(t * 0.37 + i)))
				local target = Vector3.new(center.X + math.cos(angle) * r, center.Y - 2, center.Z + math.sin(angle) * r)
				spot.holder.CFrame = CFrame.lookAt(at, target)
				spot.light.Brightness = 2.2 + 5 * beat
				spot.light.Color = PARTY[(i + math.floor(t / 4)) % #PARTY + 1]
			end
		end,
	}
end

-- Low haze drifting over the floor. It catches the coloured lights.
function builders.fog(center, w, d)
	local model = Instance.new("Model")
	model.Name = "Fog"
	local sheet = ghostPart("Sheet", Vector3.new(w, 0.4, d), center + Vector3.new(0, -1.4, 0), model)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(236, 226, 255))
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 9) })
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.86), NumberSequenceKeypoint.new(0.75, 0.88), NumberSequenceKeypoint.new(1, 1) })
	smoke.Lifetime = NumberRange.new(5, 8)
	smoke.Rate = math.clamp(w * d / 55, 8, 40)
	smoke.Speed = NumberRange.new(0.2, 0.8)
	smoke.SpreadAngle = Vector2.new(80, 80)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.RotSpeed = NumberRange.new(-8, 8)
	smoke.LightInfluence = 1
	smoke.LightEmission = 0.15
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = sheet
	return { model = model, update = function() end }
end

-- Thin beams from the tops of the two back walls, fanning across the room.
function builders.lasers(center, w, d)
	local model = Instance.new("Model")
	model.Name = "Lasers"
	local anchor = ghostPart("Anchor", Vector3.new(0.2, 0.2, 0.2), center, model)
	local corner = center - Vector3.new(w / 2, 0, d / 2)
	local top = 11
	local sources = {
		corner + Vector3.new(0.6, top, d * 0.3),
		corner + Vector3.new(0.6, top, d * 0.7),
		corner + Vector3.new(w * 0.3, top, 0.6),
		corner + Vector3.new(w * 0.7, top, 0.6),
	}
	local beams = {}
	for i, source in ipairs(sources) do
		local from = Instance.new("Attachment")
		from.Parent = anchor
		from.WorldPosition = source
		for j = 1, 2 do
			local to = Instance.new("Attachment")
			to.Parent = anchor
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = from, to
			beam.FaceCamera = true
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Width0, beam.Width1 = 0.06, 0.14
			beam.Segments = 1
			beam.Color = ColorSequence.new(PARTY[(i + j) % #PARTY + 1])
			beam.Transparency = NumberSequence.new(0.4)
			beam.Parent = anchor
			table.insert(beams, { beam = beam, to = to, i = i, j = j })
		end
	end
	return {
		model = model,
		update = function(t, beat)
			for _, b in ipairs(beams) do
				local sweep = math.sin(t * 0.9 + b.i * 1.7) * 0.5 + (b.j - 1.5) * 0.3
				local along = 0.5 + sweep * 0.8
				local far = 0.55 + 0.35 * math.sin(t * 0.5 + b.i)
				local target = if b.i <= 2
					then corner + Vector3.new(w * far, -2, d * along)
					else corner + Vector3.new(w * along, -2, d * far)
				b.to.WorldPosition = target
				local width = 0.05 + 0.12 * beat
				b.beam.Width0, b.beam.Width1 = width, width * 2
			end
		end,
	}
end

-- Glittering confetti drifting down over the whole room.
function builders.confetti(center, w, d)
	local model = Instance.new("Model")
	model.Name = "Confetti"
	local sheet = ghostPart("Sheet", Vector3.new(w, 0.4, d), center + Vector3.new(0, 13, 0), model)
	for i = 1, 4 do
		local bits = Instance.new("ParticleEmitter")
		bits.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		bits.Color = ColorSequence.new(PARTY[i])
		bits.Size = NumberSequence.new(0.45)
		bits.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) })
		bits.Lifetime = NumberRange.new(4.5, 6)
		bits.Rate = math.clamp(w * d / 180, 3, 10)
		bits.Speed = NumberRange.new(2, 3.5)
		bits.SpreadAngle = Vector2.new(25, 25)
		bits.Rotation = NumberRange.new(0, 360)
		bits.RotSpeed = NumberRange.new(-220, 220)
		bits.Acceleration = Vector3.new(0, -1.2, 0)
		bits.Drag = 0.6
		bits.LightEmission = 0.6
		bits.LightInfluence = 0
		bits.EmissionDirection = Enum.NormalId.Bottom
		bits.Parent = sheet
	end
	return { model = model, update = function() end }
end

-- A slow stream of pictures over the whole room.
local function drift(name: string, art: string, center: Vector3, w: number, d: number, up: boolean, look: { [string]: any }): Effect
	local model = Instance.new("Model")
	model.Name = name
	local sheet = ghostPart("Sheet", Vector3.new(w - 1, 0.4, d - 1), center + Vector3.new(0, if up then -1 else 13, 0), model)
	local e = Instance.new("ParticleEmitter")
	e.Texture = ART[art]
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) })
	e.LightInfluence = 0.2
	e.Rate = math.clamp(w * d / look.each, 4, 40)
	e.Size = NumberSequence.new(look.size, look.size)
	e.Lifetime = NumberRange.new(look.life * 0.8, look.life)
	e.Speed = NumberRange.new(look.speed * 0.7, look.speed)
	e.SpreadAngle = Vector2.new(look.spread, look.spread)
	e.RotSpeed = NumberRange.new(-look.spin, look.spin)
	e.Rotation = NumberRange.new(-look.spin / 3, look.spin / 3)
	e.EmissionDirection = if up then Enum.NormalId.Top else Enum.NormalId.Bottom
	e.Parent = sheet
	return { model = model, update = function() end }
end
function builders.snowfall(center, w, d)
	return drift("Snowfall", "flake", center, w, d, false, { each = 45, size = 0.7, life = 6, speed = 2.8, spread = 14, spin = 50 })
end
function builders.bubbles(center, w, d)
	return drift("Bubbles", "bubble", center, w, d, true, { each = 90, size = 1.2, life = 6, speed = 2.4, spread = 16, spin = 10 })
end
function builders.hearts(center, w, d)
	return drift("Hearts", "heart", center, w, d, true, { each = 110, size = 0.8, life = 5, speed = 2.6, spread = 14, spin = 24 })
end

-- Indoor fireworks: a spark climbs, opens into a ball of colour and fades.
-- Never faster than one every second or so, and no bright flashes.
function builders.fireworks(center, w, d)
	local model = Instance.new("Model")
	model.Name = "Fireworks"
	local random = Random.new()
	local next = 0
	return {
		model = model,
		update = function(t)
			if t < next or not model.Parent then
				return
			end
			next = t + random:NextNumber(1, 1.8)
			local color = PARTY[random:NextInteger(1, #PARTY)]
			local at = center + Vector3.new(random:NextNumber(-0.4, 0.4) * w, -1, random:NextNumber(-0.4, 0.4) * d)
			local shell = ghostPart("Shell", Vector3.new(0.3, 0.3, 0.3), at, model)
			local function sparks(size: number, life: number, speed: number, pull: number): ParticleEmitter
				local e = Instance.new("ParticleEmitter")
				e.Texture = require(script.Parent.Burst).ART.star
				e.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.45), color)
				e.RotSpeed = NumberRange.new(-160, 160)
				e.Size = NumberSequence.new(size, size * 0.4)
				e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.1), NumberSequenceKeypoint.new(1, 1) })
				e.Lifetime = NumberRange.new(life * 0.7, life)
				e.Speed = NumberRange.new(speed * 0.85, speed)
				e.SpreadAngle = Vector2.new(180, 180)
				e.Acceleration = Vector3.new(0, pull, 0)
				e.Drag = 2.5
				e.LightEmission, e.LightInfluence = 0.15, 0
				e.Brightness = 2
				e.Rate = 0
				e.Parent = shell
				return e
			end
			local tail = sparks(0.8, 0.5, 1, -3)
			tail.Rate = 40
			local top = at + Vector3.new(0, random:NextNumber(8, 12), 0)
			local climb = game:GetService("TweenService"):Create(shell, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = top })
			climb:Play()
			task.delay(0.7, function()
				if shell.Parent then
					tail.Enabled = false
					sparks(1.5, 1.7, 19, -5):Emit(54)
					sparks(1, 1.3, 9, -4):Emit(20)
				end
			end)
			game:GetService("Debris"):AddItem(shell, 3)
		end,
	}
end

----------------------------------------------------------------------------
-- Keeping the effects in step with what the owner chose
----------------------------------------------------------------------------

local function clearEffects()
	for name, effect in pairs(effects) do
		effect.model:Destroy()
		effects[name] = nil
	end
end

local function refreshEffects()
	for name, effect in pairs(effects) do
		if not wanted[name] then
			effect.model:Destroy()
			effects[name] = nil
		end
	end
	if not grid then
		return
	end
	local T = World3D.TILE
	local center = World3D.roomCenter(grid)
	for name in pairs(wanted) do
		if not effects[name] and builders[name] then
			local effect = builders[name](center, grid.width * T, grid.depth * T)
			effect.model.Parent = folder
			effects[name] = effect
		end
	end
end

-- Call when we arrive in a room, and when its owner changes the vibe.
-- vibe = nil for the hotel's own rooms.
local workLight = false
local WORK_LIGHT = Color3.fromRGB(176, 170, 190)

-- A soft work light while the owner edits a dark room.
function Vibe.setEditing(on: boolean)
	workLight = on
end

local songId: string, songSince: number? = "", nil

function Vibe.set(id: string, roomGrid: any, vibe: any?)
	local clean = Looks.cleanVibe(vibe)
	local origin = roomGrid.origin or Vector3.zero
	local key = string.format("%s:%d:%d:%d:%d", id, roomGrid.width, roomGrid.depth, origin.X, origin.Z)
	if key ~= gridKey then
		clearEffects()
		gridKey = key
	end
	roomId, grid = id, roomGrid
	mood = Looks.mood(clean.mood)
	wanted = {}
	for name, on in pairs(clean.fx) do
		wanted[name] = on
	end
	refreshEffects()
	songId, songSince = clean.song, (vibe and vibe.since) :: number?
	Music.setRoom(Looks.track(songId, songSince, workspace:GetServerTimeNow()))
end

-- A playlist moves on to its next song by itself.
task.spawn(function()
	while true do
		task.wait(2)
		local song = Looks.song(songId)
		if song and song.mix then
			Music.setRoom(Looks.track(songId, songSince, workspace:GetServerTimeNow()))
		end
	end
end)

-- The glow the room was built with: brighter by candlelight, off in a club.
local lampCheck = 0
local function dimRoomLamp()
	local world = Workspace:FindFirstChild("Hablox")
	local rooms = world and world:FindFirstChild("Rooms")
	local room = rooms and roomId and rooms:FindFirstChild(roomId)
	local model = room and room:FindFirstChild("Room")
	local glow = model and model:FindFirstChild("RoomLight")
	if not glow then
		return
	end
	for _, light in ipairs(glow:GetDescendants()) do
		if light:IsA("PointLight") then
			local base = light:GetAttribute("Base")
			if type(base) ~= "number" then
				base = light.Brightness
				light:SetAttribute("Base", base)
			end
			light.Brightness = base * mood.lamp
		end
	end
end

local beat = 0
local danceClock = 0

-- Which beat of the song we are on (with fractions), and its beats a minute.
-- A song whose beat we don't know counts along at an even pace.
function Vibe.beat(): (number, number, boolean)
	local now = workspace:GetServerTimeNow()
	local song = Looks.track(songId, songSince, now)
	local known = song and Looks.BEATS[song.id]
	local at = Music.position()
	if known and at then
		return math.max(0, (at - known[2]) * known[1] / 60), known[1], true
	end
	return (now - (songSince or 0)) % 100000 * 2, 120, false
end

-- How loud the song is at this moment, 0 to 1 (falls back slowly).
function Vibe.loud(): number
	return beat
end

-- The colour of one square of a dance floor: patterns that run over the
-- whole floor, however many pieces it is made of, and change every 16 beats.
local function danceColor(at: Vector3, count: number): number
	local x, y = math.floor(at.X / World3D.TILE), math.floor(at.Z / World3D.TILE)
	local show, step = math.floor(count / 16) % 4, math.floor(count)
	if show == 0 then
		return (x + y) % 2 * 2 + step
	elseif show == 1 then
		return x + y - step
	elseif show == 2 then
		local center = if grid then World3D.roomCenter(grid) else at
		return math.floor(math.max(math.abs(at.X - center.X), math.abs(at.Z - center.Z)) / World3D.TILE) - step
	end
	return (if step % 2 == 0 then x else y) % 3 * 2 + step // 2
end
RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local k = 1 - math.exp(-dt * 5)

	-- Lighting glides to the room's mood.
	local clock = Lighting.ClockTime
	local day = math.clamp((math.cos((clock - 12) / 24 * 2 * math.pi) + 0.25) / 1.1, 0, 1)
	local ambient = mood.ambient or NIGHT_AMBIENT:Lerp(DAY_AMBIENT, day)
	if workLight and mood.ambient then
		-- Editing a dark room: a soft work light so you can see what you move.
		ambient = ambient:Lerp(WORK_LIGHT, 0.55)
	end
	Lighting.Ambient = Lighting.Ambient:Lerp(ambient, k)
	Lighting.OutdoorAmbient = Lighting.OutdoorAmbient:Lerp(ambient, k)
	Lighting.Brightness += (mood.sun - Lighting.Brightness) * k
	tint.TintColor = tint.TintColor:Lerp(mood.tint, k)
	tint.Saturation += (mood.saturation - tint.Saturation) * k
	tint.Contrast += (mood.contrast - tint.Contrast) * k
	tint.Brightness += ((if workLight and mood.ambient then 0.1 else 0) - tint.Brightness) * k

	lampCheck -= dt
	if lampCheck <= 0 then
		lampCheck = 0.5
		dimRoomLamp()
	end

	-- The beat: jumps up with the music, falls back slowly.
	beat = math.max(Music.loudness(), beat - dt * 2.2)
	for _, effect in pairs(effects) do
		effect.update(t, beat, dt)
	end

	-- Dance floors: the squares swap colours on a steady count, and flash
	-- brighter with the music.
	danceClock -= dt
	if danceClock <= 0 then
		danceClock = 0.06
		local step = math.floor(t * 2)
		local count, _, known = Vibe.beat()
		local flash = if known then math.max(0, 0.45 - (count % 1) * 0.9) else 0.35 * beat
		for _, square in ipairs(CollectionService:GetTagged("HabloxDance")) do
			if square:IsA("BasePart") then
				local phase = square:GetAttribute("Phase") or 0
				local color = PARTY[(if known then danceColor(square.Position, count) else phase + step) % #PARTY + 1]
				-- Deep colours that light up on the beat. Never towards white:
				-- that hid the people on the floor, and flashed at their eyes.
				local h, sat = color:ToHSV()
				square.Color = Color3.fromHSV(h, math.min(0.86, sat * 1.05), 0.46 + flash * 0.75)
			end
		end
		-- Holographic furniture: a slow rainbow sweeping up through the piece.
		for _, part in ipairs(CollectionService:GetTagged("HabloxHolo")) do
			if part:IsA("BasePart") then
				local at = part.Position
				part.Color = Color3.fromHSV((t * 0.22 + at.Y * 0.09 + (at.X + at.Z) * 0.03) % 1, 0.5, 1)
			end
		end
	end
end)

return Vibe
