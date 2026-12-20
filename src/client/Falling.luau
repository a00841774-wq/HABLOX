--!strict
-- Rain and snow, drop by drop, where the city can be seen. Only on this
-- screen; what the sky is doing comes from shared/Weather.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Weather = require(ReplicatedStorage:WaitForChild("Shared").Weather)

local Falling = {}

-- From Roblox's free sound library (Pro Sound Effects):
local RAIN_SOUND = "rbxassetid://9112853070" -- rain with traffic far off
local THUNDER_SOUND = "rbxassetid://9120018411" -- rolling thunder, a long way away
local DROPS, FLAKES = 260, 170
local AWAY = CFrame.new(0, -5000, 0)

-- Where it falls: a box of sky (`low` to `high`), and the room in the middle.
-- A roofed room stays dry, and nothing falls between it and the camera.
export type Place = { low: Vector3, high: Vector3, roomLow: Vector3, roomHigh: Vector3, roofed: boolean, loud: number }
type Bit = { part: BasePart, at: Vector3, speed: number, floor: number, phase: number, alive: boolean }

local places: { [string]: Place } = {}
local place: Place? = nil
local drops: { Bit } = {}
local flakes: { Bit } = {}
local splashes: { ParticleEmitter } = {}
local nextSplash = 1
local random = Random.new()
local folder: Folder? = nil
local rain: Sound? = nil
local thunder: Sound? = nil
local muted = false
local flash, nextFlash = 0, 0
local glow: ColorCorrectionEffect? = nil

local function bit(size: Vector3, color: Color3, see: number): Bit
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Transparency, p.Size = Enum.Material.SmoothPlastic, color, see, size
	p.CFrame = AWAY
	p.Parent = folder
	return { part = p, at = AWAY.Position, speed = 0, floor = 0, phase = random:NextNumber(0, 6.28), alive = false }
end

local function sound(id: string): Sound
	local s = Instance.new("Sound")
	s.SoundId, s.Looped, s.Volume = id, true, 0
	s.Parent = SoundService
	return s
end

local function prepare()
	if folder then
		return
	end
	local f = Instance.new("Folder")
	f.Name = "Falling"
	f.Parent = Workspace
	folder = f
	for i = 1, DROPS do
		drops[i] = bit(Vector3.new(0.16, 0.16, random:NextNumber(3, 5.4)), Color3.fromRGB(206, 222, 242), 0.35)
	end
	for i = 1, FLAKES do
		flakes[i] = bit(Vector3.one * random:NextNumber(0.4, 0.8), Color3.fromRGB(250, 252, 255), 0.05)
	end
	for i = 1, 10 do
		local p = Instance.new("Part")
		p.Name = "Splash"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Transparency, p.Size, p.CFrame = 1, Vector3.one * 0.2, AWAY
		p.Parent = f
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(214, 228, 244))
		e.Size = NumberSequence.new(0.45, 0.1)
		e.Transparency = NumberSequence.new(0.35, 1)
		e.Lifetime = NumberRange.new(0.22, 0.34)
		e.Speed = NumberRange.new(5, 8)
		e.SpreadAngle = Vector2.new(50, 50)
		e.Acceleration = Vector3.new(0, -34, 0)
		e.Parent = p
		splashes[i] = e
	end
	rain, thunder = sound(RAIN_SOUND), sound(THUNDER_SOUND)
	local g = Instance.new("ColorCorrectionEffect")
	g.Name = "Lightning"
	g.Enabled = false
	g.Parent = Lighting
	glow = g
end

-- Somewhere to start falling, or nil if the first few tries were no good.
local function start(p: Place, b: Bit, look: Vector3, anyHeight: boolean, slant: Vector3, speed: number): boolean
	local middle = (p.roomLow + p.roomHigh) / 2
	for _ = 1, 5 do
		local x, z = random:NextNumber(p.low.X, p.high.X), random:NextNumber(p.low.Z, p.high.Z)
		local inside = x > p.roomLow.X - 4 and x < p.roomHigh.X + 4 and z > p.roomLow.Z - 4 and z < p.roomHigh.Z + 4
		local floor = if inside then p.roomHigh.Y else p.low.Y
		local top = p.high.Y
		if p.roofed then
			local out = Vector3.new(x - middle.X, 0, z - middle.Z)
			if inside or out.Magnitude < 1 then
				continue
			elseif out.Unit:Dot(look) < 0.3 then
				-- On the camera's side only the last bit of the fall shows,
				-- well away from the walls.
				if x > p.roomLow.X - 24 and x < p.roomHigh.X + 24 and z > p.roomLow.Z - 24 and z < p.roomHigh.Z + 24 then
					continue
				end
				top = floor + 16
			end
		end
		local y = if anyHeight then random:NextNumber(floor, top) else top - random:NextNumber(0, 14)
		b.floor, b.speed, b.alive = floor, speed, true
		-- (starts upwind, so it lands where it was meant to)
		b.at = Vector3.new(x, y, z) - slant * ((y - floor) / speed)
		return true
	end
	return false
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}

local function fall(list: { Bit }, amount: number, dt: number, t: number, look: Vector3, wind: number, snow: boolean)
	local p = place :: Place
	local want = math.floor(#list * amount + 0.5)
	local slant = Vector3.new(0.8, 0, 0.6) * (if snow then 2 + 5 * wind else 4 + 30 * wind)
	for i, b in ipairs(list) do
		if not b.alive then
			if i <= want then
				start(p, b, look, b.speed == 0, slant, if snow then random:NextNumber(6, 10) else random:NextNumber(78, 100))
			end
			continue
		end
		local move = slant - Vector3.new(0, b.speed, 0)
		b.at += move * dt
		if b.at.Y <= b.floor then
			b.alive = false
			if not snow then
				local e = splashes[nextSplash]
				nextSplash = nextSplash % #splashes + 1
				local holder = e.Parent :: BasePart
				holder.CFrame = CFrame.new(b.at.X, b.floor + 0.1, b.at.Z)
				e:Emit(2)
			end
			table.insert(parts, b.part)
			table.insert(frames, AWAY)
			if i > want then
				b.speed = 0
			end
			continue
		end
		table.insert(parts, b.part)
		if snow then
			local sway = Vector3.new(math.sin(t * 1.3 + b.phase), 0, math.cos(t * 1.1 + b.phase * 2)) * 0.9
			table.insert(frames, CFrame.new(b.at + sway) * CFrame.Angles(t + b.phase, b.phase, 0))
		else
			table.insert(frames, CFrame.lookAt(b.at, b.at + move))
		end
	end
end

local function clear()
	for _, list in ipairs({ drops, flakes }) do
		for _, b in ipairs(list) do
			b.alive, b.speed = false, 0
			b.part.CFrame = AWAY
		end
	end
end

local function play(s: Sound?, want: number, dt: number)
	if not s then
		return
	end
	s.Volume += (want - s.Volume) * math.min(1, dt * 1.5)
	if want > 0.005 and not s.IsPlaying then
		s:Play()
	elseif want <= 0.005 and s.Volume < 0.005 and s.IsPlaying then
		s:Stop()
	end
end

RunService.RenderStepped:Connect(function(dt)
	if not folder then
		return
	end
	dt = math.min(dt, 0.1)
	local p = place
	local now = Weather.now()
	local loud = if p and not muted then p.loud else 0
	play(rain, now.rain * 0.5 * loud, dt)
	play(thunder, now.storm * 0.55 * loud, dt)
	local g = glow :: ColorCorrectionEffect
	if not p then
		g.Enabled = false
		return
	end
	local camera = Workspace.CurrentCamera
	local look = (camera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
	table.clear(parts)
	table.clear(frames)
	local t = os.clock()
	fall(drops, now.rain, dt, t, look, now.wind, false)
	fall(flakes, now.snow, dt, t, look, now.wind, true)
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- Lightning: one soft glow, now and then. Never a flicker, which could
	-- hurt somebody's eyes.
	if now.storm > 0.6 and t > nextFlash then
		if nextFlash > 0 then
			flash = 1
		end
		nextFlash = t + random:NextNumber(14, 32)
	end
	flash = math.max(0, flash - dt * 1.4)
	g.Enabled = flash > 0
	g.Brightness = 0.13 * math.sin(math.pi * flash)
	g.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(214, 226, 255), flash)
end)

-- Let the weather into a place (by name), or keep it out with nil.
function Falling.set(name: string, where: Place?)
	places[name] = where
	local _, any = next(places)
	if any ~= place then
		place = any
		if any then
			prepare()
		end
		if folder then
			clear()
		end
	end
end

function Falling.setMuted(on: boolean)
	muted = on
end

-- How deep the snow lies and how wet the street is (0 to 1): they build up
-- while it falls, and go slowly afterwards.
local cover, wet = -1, -1
function Falling.ground(dt: number): (number, number)
	local now = Weather.now()
	if cover < 0 then
		cover, wet = now.snow, now.rain
	end
	local deep = if now.rain > 0.2 then 0 else now.snow
	cover += math.clamp(deep - cover, -dt / 50, dt / 35)
	wet += math.clamp(math.max(math.min(1, now.rain * 1.6), cover * 0.4) - wet, -dt / 60, dt / 12)
	return cover, wet
end

return Falling
