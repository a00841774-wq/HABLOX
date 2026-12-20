--!strict
-- One critter (shared/Critters): its body, how it moves and its own effect.
-- client/Followers walks them behind their people, client/CritterShop shows
-- them in windows.

local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Rules = require(Shared.Critters)
local Burst = require(script.Parent.Burst)

local Critter = {}
Critter.__index = Critter
Critter.TRICK = 1.25 -- seconds

local sin, cos, abs, pi = math.sin, math.cos, math.abs, math.pi
local ART = Burst.ART
local FIRE, SMOKE = "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/smoke_main.dds"
local GROUPS = { "WingL", "WingR", "FootA", "FootB", "Body", "Head", "Tail", "Extra" }
local MATERIAL = { P = Enum.Material.SmoothPlastic, N = Enum.Material.Neon, G = Enum.Material.SmoothPlastic }

local function hex(n: number): Color3
	return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256)
end

-- The colour of a part in a special coat. Eyes stay as they are.
local function coated(color: Color3, coat: string?, name: string): Color3
	if not coat or string.find(name, "Eye") or string.find(name, "Shine") then
		return color
	end
	local h, s, v = color:ToHSV()
	if coat == "gold" then
		return Color3.fromRGB(150, 84, 10):Lerp(Color3.fromRGB(255, 226, 120), math.clamp(v * 0.75 + (1 - s) * 0.3, 0, 1))
	elseif coat == "shiny" then
		return if s > 0.12 then Color3.fromHSV((h + 0.42) % 1, math.min(1, s * 1.05), math.min(1, v * 1.15)) else Color3.fromHSV(0.52, 0.22, v)
	end
	return color
end

type Piece = { part: BasePart, group: string, name: string, size: Vector3, pivot: CFrame, hue: number? }

-- code: "fox" or "fox~gold"; scale: 1 = full grown. World = with its effect.
function Critter.new(code: string, scale: number, parent: Instance, world: boolean): any
	local kind, coat = Rules.parse(code)
	if not kind then
		return nil
	end
	local self: any = setmetatable({}, Critter)
	self.kind, self.coat, self.scale, self.code = kind, coat, scale, code
	self.pieces = {} :: { Piece }
	self.squash, self.trickAt, self.walk, self.phase = 0, -9, 0, math.random() * 6
	local model = Instance.new("Model")
	model.Name = kind.name
	self.model = model
	for i, info in ipairs(kind.parts) do
		local name = info[1]
		local p = Meshes.place(model, "cr" .. kind.mesh .. name, CFrame.new(), Vector3.one * scale)
		if p then
			local base = hex(info[2])
			-- (The rooms are brightly lit: a little darker keeps every shape clear.)
			p.Color = if world and info[3] ~= "N" then coated(base, coat, name):Lerp(Color3.fromRGB(40, 24, 50), 0.14) else coated(base, coat, name)
			p.Material = MATERIAL[info[3] or "P"]
			p.Transparency = if info[3] == "G" then 0.15 else 0
			p.Reflectance = if coat == "gold" and info[3] ~= "N" then 0.12 elseif info[3] == "G" then 0.08 else 0
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.CastShadow = world and not string.find(name, "Eye") and not string.find(name, "Shine")
			local group = "Body"
			for _, g in ipairs(GROUPS) do
				if string.sub(name, 1, #g) == g then
					group = g
					break
				end
			end
			local _, s = base:ToHSV()
			local colorful = coat == "rainbow" and not string.find(name, "Eye") and not string.find(name, "Shine")
			table.insert(self.pieces, { part = p, group = group, name = name, size = p.Size, pivot = p.PivotOffset, hue = if colorful then i * 0.06 + (if s < 0.12 then 0.5 else 0) else nil })
		end
	end
	model.Parent = parent
	if world then
		self:effects()
	end
	return self
end

function Critter.destroy(self: any)
	self.model:Destroy()
end

function Critter.find(self: any, name: string): BasePart?
	for _, piece in ipairs(self.pieces) do
		if piece.name == name then
			return piece.part
		end
	end
	return nil
end

-- Its trick, with a burst of its effect.
function Critter.trick(self: any)
	self.trickAt = os.clock()
	for _, e in ipairs(self.sparks or {}) do
		e:Emit(e:GetAttribute("Burst") or 12)
	end
end

----------------------------------------------------------------------------
-- Moving
----------------------------------------------------------------------------

-- Puts every part in place. root: on the floor, facing +X. speed: 0 standing,
-- 1 walking. The parts and places are added to the two lists, so that a whole
-- room of critters moves in one go.
function Critter.pose(self: any, root: CFrame, t: number, speed: number, dt: number, parts: { BasePart }, places: { CFrame })
	local kind, scale = self.kind, self.scale
	self.walk += (speed - self.walk) * math.min(1, dt * 8)
	local walk = self.walk
	t += self.phase
	local up, lean, roll, yaw, squash = 0, 0, 0, 0, 0
	local headYaw, headNod, wag, flap = sin(t * 0.8) * 0.22 * (1 - walk), sin(t * 1.9) * 0.05, sin(t * (3 + 6 * walk)) * 0.3, 0
	local footA, footB = Vector3.zero, Vector3.zero
	if kind.move == "hop" then
		local s = sin(t * 8.5)
		up = abs(s) * 0.75 * walk
		squash = (0.2 - abs(s) * 0.34) * walk + sin(t * 3) * 0.035 * (1 - walk)
		lean = -cos(t * 8.5) * (if s > 0 then 1 else -1) * 0.12 * walk
	elseif kind.move == "fly" then
		up = 0.9 + sin(t * 2.2) * 0.22
		lean = -0.16 * walk
		flap = sin(t * (7 + 6 * walk)) * 0.55
		footA = Vector3.new(-0.15, -0.06, 0)
		footB = footA
	else
		local s, c = sin(t * 11), cos(t * 11)
		up = abs(c) * 0.1 * walk
		roll = s * 0.07 * walk
		squash = sin(t * 2.6) * 0.02 * (1 - walk)
		footA = Vector3.new(s * 0.34, math.max(0, c) * 0.32, 0) * walk
		footB = Vector3.new(-s * 0.34, math.max(0, -c) * 0.32, 0) * walk
		flap = sin(t * 11) * 0.5 * walk
	end
	-- The trick.
	local at = (os.clock() - self.trickAt) / Critter.TRICK
	local tip = 0
	if at >= 0 and at < 1 then
		local ease = at * at * (3 - 2 * at)
		if kind.trick == "flip" then
			tip = ease * 2 * pi
			up += sin(at * pi) * 2.6
		elseif kind.trick == "spin" then
			yaw = ease * 6 * pi
			up += sin(at * pi) * 0.9
		else
			local s = abs(sin(at * 3 * pi))
			up += s * 1.5 * (1 - at * 0.5)
			squash += 0.28 - s * 0.45
		end
		wag *= 2
		flap = sin(t * 22) * 0.7
	end
	local wide, tall = 1 + squash * 0.5, 1 - squash
	local stretch = Vector3.new(wide, tall, wide)
	local body = root * CFrame.new(0, up * scale, 0) * CFrame.Angles(0, yaw, 0)
	if tip ~= 0 then
		body = body * CFrame.new(0, 1.7 * scale, 0) * CFrame.Angles(0, 0, tip) * CFrame.new(0, -1.7 * scale, 0)
	end
	body = body * CFrame.Angles(roll, 0, lean)
	local joints = kind.joints
	local function turn(group: string, r: CFrame): CFrame
		local j = (joints[group] or Vector3.zero) * stretch * scale
		return body * CFrame.new(j) * r * CFrame.new(-j)
	end
	local cf: { [string]: CFrame } = {
		Body = body,
		Head = turn("Head", CFrame.Angles(0, headYaw, headNod)),
		Tail = turn("Tail", CFrame.Angles(0, wag, 0)),
		FootA = body * CFrame.new(footA * scale),
		FootB = body * CFrame.new(footB * scale),
	}
	if kind.id == "bell" then
		-- (gloves that wave on their own)
		cf.WingL = turn("WingL", CFrame.new(0, sin(t * 3) * 0.12 * scale, 0) * CFrame.Angles(0, 0, flap))
		cf.WingR = turn("WingR", CFrame.new(0, -sin(t * 3) * 0.12 * scale, 0) * CFrame.Angles(0, 0, -flap))
	elseif kind.move == "fly" then
		cf.WingL = turn("WingL", CFrame.Angles(flap, 0, 0))
		cf.WingR = turn("WingR", CFrame.Angles(-flap, 0, 0))
	else
		cf.WingL = turn("WingL", CFrame.Angles(0, 0, flap))
		cf.WingR = turn("WingR", CFrame.Angles(0, 0, -flap))
	end
	if joints.Extra then
		cf.Extra = turn("Extra", CFrame.Angles(0, t * 1.4, 0)) * CFrame.new(0, sin(t * 2) * 0.1 * scale, 0)
	end
	local resize = abs(squash - self.squash) > 0.012
	if resize then
		self.squash = squash
	end
	local blink = (t % 3.7) < 0.12
	if blink ~= self.blink then
		self.blink = blink
		for _, piece in ipairs(self.pieces) do
			if string.find(piece.name, "Eye") or string.find(piece.name, "Shine") then
				piece.part.Transparency = if blink then 1 else 0
			end
		end
	end
	local kept = Vector3.new(1 + self.squash * 0.5, 1 - self.squash, 1 + self.squash * 0.5)
	for _, piece in ipairs(self.pieces) do
		local p = piece.part
		if resize then
			p.Size = piece.size * kept
		end
		table.insert(parts, p)
		table.insert(places, (cf[piece.group] or body) * (CFrame.new(piece.pivot.Position * kept) * piece.pivot.Rotation):Inverse())
	end
	if self.coat == "rainbow" and t - (self.hueAt or 0) > 0.08 then
		self.hueAt = t
		for _, piece in ipairs(self.pieces) do
			if piece.hue then
				piece.part.Color = Color3.fromHSV((t * 0.18 + piece.hue) % 1, 0.6, 1)
			end
		end
	end
	if self.tick then
		self.tick(t, body)
	end
end

----------------------------------------------------------------------------
-- Effects: each fits its own creature
----------------------------------------------------------------------------

local function keys(list: { { number } }): NumberSequence
	local made = {}
	for _, k in ipairs(list) do
		table.insert(made, NumberSequenceKeypoint.new(k[1], k[2]))
	end
	return NumberSequence.new(made)
end

function Critter.effects(self: any)
	local kind, scale = self.kind, self.scale
	self.sparks = {}
	local bits: Folder = Instance.new("Folder")
	bits.Name = "Effect"
	bits.Parent = self.model
	local calm = game:GetService("Players").LocalPlayer:GetAttribute("CalmEffects") == true
	-- Everything that isn't said stays small and slow.
	local function emit(on: BasePart?, o: any): ParticleEmitter?
		if not on then
			return nil
		end
		local at = Instance.new("Attachment")
		at.Position = (on :: BasePart).CFrame:PointToObjectSpace((on :: BasePart):GetPivot() * ((o.at or Vector3.zero) * scale))
		at.Parent = on
		local e = Instance.new("ParticleEmitter")
		e.Texture = o.art
		e.Color = if typeof(o.color) == "ColorSequence" then o.color else ColorSequence.new(o.color or Color3.new(1, 1, 1))
		e.Size = keys({ { 0, (o.from or 0.2) * scale }, { 0.25, (o.size or 0.5) * scale }, { 1, (o.to or 0.1) * scale } })
		e.Transparency = keys({ { 0, o.clear or 0 }, { 0.7, o.clear or 0 }, { 1, 1 } })
		e.Lifetime = NumberRange.new((o.life or 1) * 0.7, o.life or 1)
		e.Speed = NumberRange.new((o.speed or 1) * 0.5, o.speed or 1)
		e.SpreadAngle = Vector2.new(o.spread or 180, o.spread or 180)
		e.Acceleration = Vector3.new(0, o.pull or 0, 0)
		e.Drag = o.drag or 0.5
		e.Rotation = NumberRange.new(0, o.turn or 360)
		e.RotSpeed = NumberRange.new(-(o.spin or 0), o.spin or 0)
		e.LightEmission, e.LightInfluence = (o.glow or 0) * 0.55, 0
		e.ZOffset = o.front or 0
		e.Rate = (o.rate or 3) * (if calm then 0.35 else 1)
		e.EmissionDirection = Enum.NormalId.Top
		e:SetAttribute("Burst", o.burst or 12)
		e.Parent = at
		table.insert(self.sparks, e)
		return e
	end
	local function glow(on: BasePart?, color: Color3, range: number, bright: number)
		if on then
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = color, range * scale, bright * 0.3 -- (a hint: the room has its own lamps)
			light.Parent = on
		end
	end
	local main = self.pieces[1].part :: BasePart
	local light = hex(kind.light)
	local top = Vector3.new(0, 2.4, 0)
	local what = kind.effect
	if what == "feathers" then
		emit(main, { art = ART.bit, at = top, color = Color3.new(1, 1, 1), size = 0.36, to = 0.3, life = 2.6, speed = 2.2, pull = -0.9, drag = 1.4, spin = 120, rate = 2.2, burst = 22 })
	elseif what == "steam" then
		emit(main, { art = SMOKE, at = Vector3.new(0, 2.7, 0), color = light, from = 0.3, size = 0.7, to = 1.5, clear = 0.62, life = 1.6, speed = 1.6, spread = 18, rate = 5, spin = 30, glow = 0.3, burst = 14 })
	elseif what == "bubbles" then
		emit(main, { art = ART.bubble, at = Vector3.new(0, 0.9, 0), color = if kind.id == "jelly" then light else Color3.new(1, 1, 1), size = 0.6, to = 0.75, life = 2.4, speed = 2.4, spread = 70, pull = 1, drag = 1, rate = 3, turn = 0, burst = 20 })
	elseif what == "petals" then
		emit(main, { art = ART.bit, at = top, color = ColorSequence.new(hex(0xff8ac0), hex(0xffd0e4)), size = 0.34, to = 0.26, life = 2.4, speed = 2, pull = -1.2, drag = 1, spin = 140, rate = 3, burst = 24 })
	elseif what == "rings" then
		emit(main, { art = ART.bubble, at = Vector3.new(0, 1.6, 0), color = light, from = 1.6, size = 2.9, to = 4.4, clear = 0.35, life = 0.9, speed = 0, rate = 0.8, turn = 0, glow = 0.4, front = -1.5, burst = 2 })
		emit(main, { art = ART.star, at = Vector3.new(0, 2.6, 0), color = light, size = 0.4, life = 1, speed = 3, pull = -3, rate = 1.5, spin = 120, burst = 14 })
	elseif what == "fire" then
		local tail = self:find("TailFire")
		emit(tail, { art = FIRE, at = Vector3.new(-1.45, 2.2, 0), color = ColorSequence.new(hex(0xffd050), hex(0xff4a10)), from = 1, size = 1.25, life = 0.75, speed = 3.4, spread = 14, pull = 2, rate = 26, glow = 0.75, spin = 60, burst = 24 })
		emit(tail, { art = ART.bit, at = Vector3.new(-1.45, 2.4, 0), color = hex(0xffb030), from = 0.2, size = 0.2, life = 1.3, speed = 4, spread = 40, pull = 1, rate = 7, glow = 0.8, spin = 200, burst = 26 })
		glow(tail, light, 12, 1.1)
	elseif what == "snow" then
		emit(main, { art = ART.flake, at = Vector3.new(0, 1.6, 0), color = Color3.new(1, 1, 1), size = 0.5, to = 0.4, life = 2, speed = 2.6, pull = -1.4, drag = 1, spin = 60, rate = 6, burst = 30 })
		emit(main, { art = SMOKE, at = Vector3.new(0, 0.5, 0), color = light, from = 0.5, size = 1.1, to = 1.6, clear = 0.88, life = 1.5, speed = 0.9, pull = -0.8, rate = 3, burst = 8 })
	elseif what == "beat" then
		emit(main, { art = ART.bubble, at = Vector3.new(1, 1.4, 0), color = light, from = 1, size = 2.6, to = 4.2, clear = 0.2, life = 0.6, speed = 0, rate = 1.7, turn = 0, glow = 0.8, front = 0.5, burst = 3 })
		emit(main, { art = ART.bit, at = Vector3.new(0.9, 1.6, 0), color = hex(0xff5aa0), size = 0.34, life = 1.1, speed = 5, spread = 50, pull = -2, rate = 4, spin = 200, burst = 22 })
		local ring = self:find("BodyGlow")
		self.tick = function(t: number)
			if ring then
				local beat = (t * 1.7) % 1
				ring.Color = light:Lerp(hex(0xff4ab0), (1 - beat) * 0.8)
			end
		end
	elseif what == "space" then
		emit(main, { art = ART.star, at = Vector3.new(-0.8, 1.7, 0), color = ColorSequence.new(hex(0xfff4b0), hex(0xc080ff)), size = 0.42, life = 1.7, speed = 1.2, drag = 1, spin = 90, rate = 9, glow = 0.4, burst = 34 })
		glow(main, light, 10, 0.8)
	elseif what == "storm" then
		emit(main, { art = SMOKE, at = Vector3.new(-0.3, 1.9, 0), color = hex(0x8a98c8), from = 0.8, size = 1.5, to = 2.1, clear = 0.72, life = 1.6, speed = 0.8, rate = 6, spin = 20, burst = 8 })
		emit(main, { art = ART.bit, at = Vector3.new(-0.3, 1.5, 0), color = light, size = 0.22, life = 0.6, speed = 6, rate = 5, spin = 300, glow = 0.8, burst = 30 })
		-- Small bolts jump from the wool to the floor.
		local strokes: { BasePart } = {}
		for i = 1, 5 do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material, p.Color, p.Transparency = Enum.Material.Neon, light, 1
			p.Parent = bits
			strokes[i] = p
		end
		local next, off = 0, 0
		self.tick = function(t: number, body: CFrame)
			if t > next then
				next, off = t + 0.5 + math.random() * 1.1, t + 0.14
				local a = math.random() * 2 * pi
				local from = body * (Vector3.new(-0.3 + cos(a) * 1.1, 1.6, sin(a) * 1) * scale)
				local to = body * (Vector3.new(-0.3 + cos(a) * 2.3, 0.05, sin(a) * 2.2) * scale)
				local last = from
				for i, p in ipairs(strokes) do
					local f = i / #strokes
					local here = from:Lerp(to, f) + (if i < #strokes then Vector3.new(math.random() - 0.5, (math.random() - 0.5) * 0.4, math.random() - 0.5) * 0.9 * scale else Vector3.zero)
					p.Size = Vector3.new(0.11 * scale, 0.11 * scale, (here - last).Magnitude + 0.05)
					p.CFrame = CFrame.lookAt((here + last) / 2, here + Vector3.new(0, 0, 1e-3))
					p.Transparency = 0
					last = here
				end
			elseif off > 0 and t > off then
				off = 0
				for _, p in ipairs(strokes) do
					p.Transparency = 1
				end
			end
		end
	elseif what == "blaze" then
		for _, name in ipairs({ "WingLHot", "WingRHot" }) do
			local side = if name == "WingLHot" then 1 else -1
			emit(self:find(name), { art = FIRE, at = Vector3.new(-0.4, 2.6, side * 1.9), color = ColorSequence.new(hex(0xffe070), hex(0xff3a10)), from = 0.9, size = 1.2, life = 0.7, speed = 2.6, spread = 25, pull = 2, rate = 11, glow = 0.8, spin = 60, burst = 18 })
		end
		emit(self:find("TailHot"), { art = FIRE, at = Vector3.new(-2, 1.1, 0), color = ColorSequence.new(hex(0xffe070), hex(0xff3a10)), from = 1, size = 1.4, life = 0.9, speed = 2, spread = 30, pull = 1, rate = 20, glow = 0.8, spin = 60, burst = 20 })
		emit(main, { art = ART.bit, at = Vector3.new(0, 1.8, 0), color = hex(0xffc040), from = 0.2, size = 0.26, life = 1.8, speed = 5, pull = 1.2, rate = 14, glow = 0.8, spin = 200, burst = 50 })
		glow(main, light, 18, 1.6)
	elseif what == "disco" then
		local ball = self:find("ExtraBall")
		emit(main, { art = ART.star, at = Vector3.new(0.2, 4.3, 0), color = Color3.new(1, 1, 1), size = 0.5, life = 1, speed = 4, pull = -3, rate = 3, spin = 160, glow = 0.3, burst = 36 })
		local lamp = Instance.new("Part")
		lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow, lamp.Transparency = true, false, false, false, false, 1
		lamp.Size = Vector3.one * 0.2
		lamp.Parent = bits
		local from = Instance.new("Attachment")
		from.Parent = lamp
		local rays: { { to: Attachment, beam: Beam, dot: BasePart } } = {}
		for i = 1, 6 do
			local to = Instance.new("Attachment")
			to.Parent = lamp
			local beam = Instance.new("Beam")
			beam.Attachment0, beam.Attachment1 = from, to
			beam.Width0, beam.Width1 = 0.12 * scale, 1.1 * scale
			beam.FaceCamera = true
			beam.LightEmission, beam.LightInfluence = 0.7, 0
			beam.Transparency = keys({ { 0, 0.6 }, { 1, 0.9 } })
			beam.Parent = lamp
			local dot = Instance.new("Part")
			dot.Shape = Enum.PartType.Cylinder
			dot.Anchored, dot.CanCollide, dot.CanQuery, dot.CanTouch, dot.CastShadow = true, false, false, false, false
			dot.Material, dot.Transparency = Enum.Material.Neon, 0.35
			dot.Size = Vector3.new(0.06, 0.95 * scale, 0.95 * scale)
			dot.Parent = bits
			rays[i] = { to = to, beam = beam, dot = dot }
		end
		self.tick = function(t: number, body: CFrame)
			if not ball then
				return
			end
			local center = (body * CFrame.new(0.2 * scale, 4.35 * scale, 0)).Position
			lamp.CFrame = CFrame.new(center)
			local floor = self.floor or (center.Y - 4.35 * scale)
			for i, ray in ipairs(rays) do
				local a = t * 0.9 + i * pi / 3
				local r = (2.6 + 0.9 * sin(t * 1.3 + i * 2)) * scale
				local spot = Vector3.new(center.X + cos(a) * r, floor + 0.06, center.Z + sin(a) * r)
				ray.to.Position = spot - center
				ray.dot.CFrame = CFrame.new(spot) * CFrame.Angles(0, 0, pi / 2)
				local color = Color3.fromHSV((t * 0.1 + i / 6) % 1, 0.75, 1)
				ray.beam.Color = ColorSequence.new(color)
				ray.dot.Color = color
			end
		end
	elseif what == "rainbow" then
		local COLORS = { 0xff5a6a, 0xffa040, 0xffe058, 0x62d878, 0x58b0ff, 0xb070f0 }
		for i, c in ipairs(COLORS) do
			local a, b = Instance.new("Attachment"), Instance.new("Attachment")
			local y = 2.25 - i * 0.24
			local function inner(h: number): Vector3
				return main.CFrame:PointToObjectSpace(main:GetPivot() * (Vector3.new(-1.2, h, 0) * scale))
			end
			a.Position, b.Position = inner(y), inner(y - 0.25)
			a.Parent, b.Parent = main, main
			local trail = Instance.new("Trail")
			trail.Attachment0, trail.Attachment1 = a, b
			trail.Color = ColorSequence.new(hex(c))
			trail.Lifetime = 1.5
			trail.LightEmission, trail.LightInfluence = 0.15, 0
			trail.Transparency = keys({ { 0, 0.05 }, { 0.6, 0.3 }, { 1, 1 } })
			trail.MinLength = 0.05
			trail.Parent = main
		end
		emit(main, { art = ART.star, at = Vector3.new(-0.6, 1.8, 0), color = ColorSequence.new(hex(0xffe070), hex(0xff9ad8)), size = 0.42, life = 1.4, speed = 2, rate = 5, spin = 100, glow = 0.2, burst = 24 })
		emit(main, { art = ART.heart, at = Vector3.new(0, 2.8, 0), color = Color3.new(1, 1, 1), size = 0.55, life = 1.3, speed = 4, pull = 1, rate = 0.6, turn = 0, burst = 14 })
	elseif what == "royal" then
		emit(main, { art = ART.star, at = Vector3.new(0, 1.7, 0), color = ColorSequence.new(hex(0xfff0b0), hex(0xffb020)), size = 0.46, life = 1.6, speed = 2.2, pull = -0.8, rate = 8, spin = 100, glow = 0.35, burst = 34 })
		emit(self:find("HeadA"), { art = FIRE, at = Vector3.new(1.75, 2.55, 0), color = ColorSequence.new(hex(0xfff0a0), hex(0xffa010)), from = 0.5, size = 1.5, life = 0.8, speed = 7, spread = 22, pull = 2, rate = 0, glow = 0.8, spin = 60, burst = 46 })
		glow(main, light, 14, 1)
	end
	-- What the coat adds.
	if self.coat == "shiny" then
		emit(main, { art = ART.star, at = Vector3.new(0, 1.7, 0), color = hex(0xd8fbff), from = 0.1, size = 0.55, to = 0, life = 0.9, speed = 4, drag = 3, rate = 6, spin = 60, glow = 0.5, front = 1, burst = 16 })
	elseif self.coat == "gold" then
		emit(main, { art = ART.star, at = Vector3.new(0, 1.7, 0), color = hex(0xffe080), from = 0.1, size = 0.5, to = 0, life = 1.1, speed = 4, drag = 3, rate = 7, spin = 60, glow = 0.5, front = 1, burst = 16 })
		glow(main, hex(0xffc850), 9, 0.7)
	elseif self.coat == "rainbow" then
		for i, c in ipairs({ 0xff6a7a, 0xffe058, 0x62e888, 0x68b8ff, 0xd080ff }) do
			emit(main, { art = ART.star, at = Vector3.new(0, 1.7, 0), color = hex(c), from = 0.1, size = 0.5, to = 0, life = 1.2, speed = 4.5, drag = 2.5, rate = 2.2, spin = 80, glow = 0.35, front = 1, burst = 8 })
		end
	end
end

----------------------------------------------------------------------------
-- In a window
----------------------------------------------------------------------------

-- A picture of it that moves. Call `step(t, dt)` on every frame.
-- dark = only its shape, for one you haven't met yet.
function Critter.picture(code: string, size: UDim2, scale: number?, dark: boolean?): (ViewportFrame, (t: number, dt: number) -> (), any)
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = size
	view.Ambient = if dark then Color3.new() else Color3.fromRGB(190, 186, 196)
	view.LightColor = if dark then Color3.new() else Color3.fromRGB(255, 246, 232)
	view.LightDirection = Vector3.new(-0.6, -1, -0.4)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 24
	local pet = Critter.new(code, scale or 1, view, false)
	local high = pet.kind.move == "fly"
	local middle = Vector3.new(0, if high then 2.7 elseif pet.kind.id == "disco" then 2.3 else 1.85, 0)
	local far = if high then 15.5 elseif pet.kind.id == "disco" then 14.5 else 12.5
	camera.CFrame = CFrame.lookAt(middle + Vector3.new(1, 0.26, 0.42).Unit * far, middle)
	camera.Parent = view
	view.CurrentCamera = camera
	if dark then
		view.ImageColor3 = Color3.new()
		view.ImageTransparency = 0.45
	end
	local function step(t: number, dt: number)
		local parts, places = {}, {}
		pet:pose(CFrame.new(), t, 0, dt, parts, places)
		for i, p in ipairs(parts) do
			p.CFrame = places[i]
		end
	end
	step(1, 1)
	return view, step, pet
end

return Critter
