--!strict
-- An animal that lives in a room: the hotel cat in the lobby, or the pet in a
-- lounge. It walks between free tiles, sits, naps, and does what it is asked.
-- The parts are made in Blender (tools/blender/pets.py), each one drawn round
-- the joint it turns on and looking along +X. Everybody works out the same
-- walk from the hotel's clock, so it is in about the same place on every
-- screen without the server moving it.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Pathfinder = require(Shared.Pathfinder)
local Pets = require(Shared.Pets)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local World3D = require(Shared.World3D)
local Feel = require(script.Parent.Feel)

local Animal = {}
Animal.__index = Animal

local SPEED = 2.6 -- tiles a second
local INK, PINK, GOLD = Color3.fromHex("2a2024"), Color3.fromHex("f29bb0"), Color3.fromHex("ffcc50")
local LEGS = { { 0.7, 0.42, 0 }, { 0.7, -0.42, math.pi }, { -0.75, 0.42, math.pi }, { -0.75, -0.42, 0 } }
local ACTS = { feed = 4.5, play = 4.5, pat = 3, spin = 1.5, hop = 1.8, roll = 1.7, dance = 4 }
local speakers = 0 -- each animal has its own number for speech bubbles
local sin, abs, clamp = math.sin, math.abs, math.clamp

----------------------------------------------------------------------------
-- The body
----------------------------------------------------------------------------

local BODY = { "BodyFur", "BodyCream" }
local HEAD = { "HeadFur", "HeadCream", "HeadPink", "HeadEar", "HeadNose", "HeadTongue" }
local TAIL = { "TailFur", "TailTip" }

-- Builds the parts; `pose` puts them somewhere.
function Animal.body(parent: Instance, look: Pets.Look, scale: number)
	local coat = Pets.COATS[look.kind][look.coat]
	local colors = { Fur = coat.fur, Cream = coat.cream, Tip = coat.cream, Pink = PINK, Ear = coat.ear, Nose = INK, Tongue = Color3.fromHex("f07888") }
	local size = Vector3.one * scale
	local groups: { [string]: { BasePart } } = { body = {}, head = {}, tail = {}, open = {}, shut = {} }
	local legs: { { BasePart } } = {}
	local function add(group: { BasePart }, name: string, color: Color3)
		local p = Meshes.place(parent, name, CFrame.new(), size)
		if p then
			p.Color = color
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			p.Anchored = true
			table.insert(group, p)
		end
	end
	for where, names in pairs({ body = BODY, head = HEAD, tail = TAIL }) do
		for _, name in ipairs(names) do
			if Meshes.has(look.kind .. name) then
				add(groups[where], look.kind .. name, colors[string.match(name, "%u%l+$") :: string])
			end
		end
	end
	add(groups.body, "petCollar", Pets.COLLARS[look.collar].color)
	add(groups.body, "petTag", GOLD)
	add(groups.open, "petEyes", INK)
	add(groups.open, "petShine", Color3.new(1, 1, 1))
	add(groups.shut, "petSleep", INK)
	for i = 1, 4 do
		legs[i] = {}
		add(legs[i], "petLegFur", coat.fur)
		add(legs[i], "petLegPaw", coat.paw)
	end
	local eyes: boolean? = nil

	-- sit and lie go from 0 to 1; the rest are angles, in radians.
	return function(root: CFrame, p: { sit: number, lie: number, step: number?, yaw: number, nod: number, wag: number, shut: boolean })
		local function at(cf: CFrame): CFrame
			return root * (cf.Rotation + cf.Position * scale)
		end
		local function put(group: { BasePart }, cf: CFrame)
			for _, part in ipairs(group) do
				part:PivotTo(cf)
			end
		end
		local sit, lie = p.sit * (1 - p.lie), p.lie
		local body = CFrame.new(0, 1.36 - 0.12 * sit - 0.66 * lie, 0) * CFrame.Angles(0, 0, 0.5 * sit)
		put(groups.body, at(body))
		local head = body * CFrame.new(0.82 + 0.12 * lie, 0.5 - 0.42 * lie, 0) * CFrame.Angles(0, p.yaw, 0) * CFrame.Angles(0, 0, -0.5 * sit + p.nod)
		put(groups.head, at(head))
		put(groups.open, at(head))
		put(groups.shut, at(head))
		put(groups.tail, at(body * CFrame.new(-1.12, 0.3, 0) * CFrame.Angles(p.wag, 0, 0.5 * lie)))
		for i, info in ipairs(LEGS) do
			local x, z = info[1], info[2]
			local swing = if p.step then sin(p.step + (if look.kind == "bun" then (if x > 0 then 0 else 2) else info[3])) * 0.6 else 0
			local cf = CFrame.new(x, 0.92, z) * CFrame.Angles(0, 0, swing)
			local seated = if x > 0 then body * CFrame.new(x, -0.45, z) * CFrame.Angles(0, 0, -0.5 * sit) else CFrame.new(x + 0.1, 0.42, z * 1.2) * CFrame.Angles(0, 0, 1.2)
			cf = cf:Lerp(seated, sit)
			cf = cf:Lerp(CFrame.new(x + (if x > 0 then 0.15 else 0.1), 0.34, z * 1.2) * CFrame.Angles(0, 0, 1.4), lie)
			put(legs[i], at(cf))
		end
		if eyes ~= not p.shut then
			eyes = not p.shut
			for _, part in ipairs(groups.open) do
				part.Transparency = if p.shut then 1 else 0
			end
			for _, part in ipairs(groups.shut) do
				part.Transparency = if p.shut then 0 else 1
			end
		end
	end
end

----------------------------------------------------------------------------
-- Living in a room
----------------------------------------------------------------------------

local function tileOf(self: any, x: number, y: number): Vector3
	return World3D.tileCenter(self.state.grid, math.floor(x + 0.5), math.floor(y + 0.5))
end

-- Free tiles, never in a doorway.
local function findSpots(self: any)
	local state = self.state
	self.spots = {}
	RoomGrid.forEachTile(state.grid, function(x, y)
		if RoomRules.isWalkable(state, x, y) and not RoomGrid.doorAt(state.grid, x, y) and RoomRules.itemAt(state, x, y) == nil then
			if not self.inside or (RoomGrid.exists(state.grid, x - 1, y) and RoomGrid.exists(state.grid, x, y - 1)) then
				table.insert(self.spots, { x, y })
			end
		end
	end)
	table.sort(self.spots, function(a, b)
		return a[1] * 1000 + a[2] < b[1] * 1000 + b[2]
	end)
end

-- Where it goes on trip `k`: the same answer on every screen.
local function spotFor(self: any, k: number): { number }
	return self.spots[Random.new(k * 7919 + self.seed):NextInteger(1, #self.spots)]
end

local function walkTo(self: any, to: { number })
	if not RoomRules.isWalkable(self.state, self.here[1], self.here[2]) then
		-- Something was put down right on top of it: it hops over to a free tile.
		local best, bestAt = nil, math.huge
		for _, spot in ipairs(self.spots) do
			local d = (spot[1] - self.here[1]) ^ 2 + (spot[2] - self.here[2]) ^ 2
			if d < bestAt then
				best, bestAt = spot, d
			end
		end
		if best then
			self.here = { best[1], best[2] }
			self.pos = tileOf(self, best[1], best[2])
		end
	end
	local found = Pathfinder.find(self.state, self.here[1], self.here[2], to[1], to[2])
	self.path = { { self.here[1], self.here[2] } }
	for _, step in ipairs(found or {}) do
		table.insert(self.path, { step[1], step[2] })
	end
	self.leg = 0
end

-- opts: seed, scale, trip (seconds between walks), inside (stay off the edges).
-- Returns nil when there is no free tile to stand on.
function Animal.new(name: string, look: Pets.Look, state: RoomRules.State, opts: any): any
	local self: any = setmetatable({}, Animal)
	self.state, self.kind = state, look.kind
	self.seed, self.scale, self.every, self.inside = opts.seed, opts.scale, opts.trip, opts.inside
	self.sleepy = false
	findSpots(self)
	if #self.spots < 2 then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = name
	self.model = model
	self.pose = Animal.body(model, look, self.scale)
	-- What the mouse presses: a soft box round the whole animal. (press() does
	-- its own test, so the tiles behind it stay clickable.)
	local hit = Instance.new("Part")
	hit.Name = "Hit"
	hit.Anchored = true
	hit.CanCollide, hit.CanTouch, hit.CanQuery, hit.CastShadow = false, false, false, false
	hit.Transparency = 1
	hit.Size = Vector3.new(3.2, 3.2, 2.2) * self.scale
	hit.Parent = model
	self.hit = hit
	local hearts = Instance.new("ParticleEmitter")
	hearts.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	hearts.Color = ColorSequence.new(Color3.fromRGB(255, 130, 170))
	hearts.LightEmission = 0.4
	hearts.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.1) })
	hearts.Lifetime = NumberRange.new(0.8, 1.3)
	hearts.Speed = NumberRange.new(2, 3.5)
	hearts.SpreadAngle = Vector2.new(35, 35)
	hearts.EmissionDirection = Enum.NormalId.Top
	hearts.Rate = 0
	hearts.Parent = hit
	self.hearts = hearts
	speakers += 1
	self.id, self.signUntil = -9000 - speakers, 0
	Feel.setSpeaker(self.id, hit)
	self.trip = math.floor(Workspace:GetServerTimeNow() / self.every)
	local from = spotFor(self, self.trip - 1)
	self.here = { from[1], from[2] }
	self.pos = tileOf(self, from[1], from[2])
	self.facing, self.sit, self.lie, self.yaw = 0, 0, 0, 0
	walkTo(self, spotFor(self, self.trip))
	model.Parent = Workspace
	self.beat = RunService.Heartbeat:Connect(function(dt)
		self:step(dt)
	end)
	return self
end

function Animal.destroy(self: any)
	self.beat:Disconnect()
	self.model:Destroy()
	Feel.say(self.id, nil)
	Feel.setSpeaker(self.id, nil)
	if self.toy then
		self.toy:Destroy()
		self.toy = nil
	end
end

function Animal.say(self: any, text: string, seconds: number)
	Feel.say(self.id, text)
	self.talking = true
	self.signUntil = os.clock() + seconds
end

-- Comes over (to a free tile next to this one).
function Animal.come(self: any, x: number, y: number)
	findSpots(self)
	local best, bestAt = nil, math.huge
	for _, spot in ipairs(self.spots) do
		-- (about two tiles away, so nobody stands in front of it)
		local d = math.abs((spot[1] - x) ^ 2 + (spot[2] - y) ^ 2 - 4)
		if d < bestAt then
			best, bestAt = spot, d
		end
	end
	if best then
		walkTo(self, best)
		self.hurry = true
	end
end

-- feed, play, pat, or a trick.
function Animal.act(self: any, what: string, hearts: number?)
	if not ACTS[what] then
		return
	end
	if self.toy then
		self.toy:Destroy()
		self.toy = nil
	end
	self.doing, self.since = what, os.clock()
	self.sleepy = false
	if hearts and hearts > 0 then
		self.hearts:Emit(hearts)
	end
	if what == "feed" or what == "play" then
		local toy = Instance.new("Model")
		toy.Name = "PetToy"
		local size = Vector3.one * self.scale
		for name, color in pairs(if what == "feed" then { petBowl = Color3.fromHex("4a8fe0"), petBowlFood = Color3.fromHex("a8643c") } else { petBall = Color3.fromHex("ff5a5a"), petBallStripe = Color3.new(1, 1, 1) }) do
			local p = Meshes.place(toy, name, CFrame.new(), size)
			if p then
				p.Color = color
				p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored = false, false, false, true
			end
		end
		toy.Parent = Workspace
		self.toy = toy
	end
end

-- Was it pressed at this point of the screen?
function Animal.press(self: any, point: Vector2): boolean
	local camera = Workspace.CurrentCamera
	if not camera then
		return false
	end
	local hit = self.hit
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	-- The ray against the box, in the box's own space.
	local o = hit.CFrame:PointToObjectSpace(ray.Origin)
	local d = hit.CFrame:VectorToObjectSpace(ray.Direction)
	local half = hit.Size / 2
	local near, far = -math.huge, math.huge
	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local oa, da, ha = (o :: any)[axis], (d :: any)[axis], (half :: any)[axis]
		if abs(da) < 1e-6 then
			if abs(oa) > ha then
				return false
			end
		else
			local t1, t2 = (-ha - oa) / da, (ha - oa) / da
			near, far = math.max(near, math.min(t1, t2)), math.min(far, math.max(t1, t2))
		end
	end
	return near <= far and far >= 0
end

function Animal.step(self: any, dt: number)
	local t = os.clock()
	local doing = self.doing
	local at = if doing then t - self.since else 0
	if doing and at > ACTS[doing] then
		doing, self.doing = nil, nil
		if self.toy then
			self.toy:Destroy()
			self.toy = nil
		end
	end
	if self.talking and t > self.signUntil then
		self.talking = false
		Feel.say(self.id, nil)
	end
	local k = math.floor(Workspace:GetServerTimeNow() / self.every)
	if k ~= self.trip and self.leg >= #self.path - 1 and not doing then
		self.trip = k
		findSpots(self)
		-- (a sleepy one only gets up every few times)
		if #self.spots > 0 and not (self.sleepy and k % 4 ~= 0) then
			walkTo(self, spotFor(self, k))
		end
	end
	local walking = self.leg < #self.path - 1 and not doing
	if walking then
		self.leg = math.min(self.leg + dt * SPEED * (if self.hurry then 1.7 elseif self.sleepy then 0.6 else 1), #self.path - 1)
		local i = math.min(math.floor(self.leg) + 1, #self.path - 1)
		local a, b = self.path[i], self.path[i + 1]
		local f = self.leg - (i - 1)
		local wa, wb = tileOf(self, a[1], a[2]), tileOf(self, b[1], b[2])
		self.pos = wa:Lerp(wb, f)
		self.here = if f > 0.5 then { b[1], b[2] } else { a[1], a[2] }
		local want = math.atan2(-(wb.Z - wa.Z), wb.X - wa.X)
		local turn = (want - self.facing + math.pi) % (2 * math.pi) - math.pi
		self.facing += turn * math.min(1, dt * 10)
	else
		self.hurry = false
		-- Sitting still it looks our way, a little to the side.
		local camera = Workspace.CurrentCamera
		if camera then
			local to = camera.CFrame.Position - self.pos
			local turn = (math.atan2(-to.Z, to.X) + 0.45 - self.facing + math.pi) % (2 * math.pi) - math.pi
			self.facing += turn * math.min(1, dt * 5)
		end
	end

	local napping = self.sleepy and not walking and not doing
	if napping and not self.talking then
		Feel.say(self.id, string.rep("z ", math.floor(t * 1.2) % 3) .. "z")
	elseif self.napping and not napping and not self.talking then
		Feel.say(self.id, nil)
	end
	self.napping = napping
	local busy = doing ~= nil and doing ~= "pat"
	self.sit += ((if walking or busy or napping then 0 else 1) - self.sit) * math.min(1, dt * 6)
	self.lie += ((if napping then 1 else 0) - self.lie) * math.min(1, dt * 4)

	local up, spin, tip, nod, wag = 0, 0, 0, 0, sin(t * 2.2) * 0.35
	local yaw = if napping then 0.25 elseif walking then 0 else sin(t * 0.7) * 0.28
	local step: number? = nil
	local shut = (t % 4.2) < 0.14 or napping
	local scale = self.scale
	if walking then
		step = t * (if self.hurry then 17 else 11)
		up = abs(sin((step :: number) / (if self.kind == "bun" then 1.6 else 1))) * (if self.kind == "bun" then 0.55 else 0.07)
	end
	local ahead = CFrame.new(self.pos) * CFrame.Angles(0, self.facing, 0)
	if doing == "pat" then
		shut, wag, nod = true, sin(t * 9) * 0.45, sin(t * 3) * 0.08
	elseif doing == "feed" then
		nod = -0.75 + abs(sin(t * 7)) * 0.28
		yaw, wag = 0, sin(t * 10) * 0.45
		self.toy:PivotTo(CFrame.new())
		for _, p in ipairs(self.toy:GetChildren()) do
			local full = if p.Name == "petBowlFood" then clamp(1 - at / 5.5, 0.1, 1) else 1
			p:PivotTo(ahead * CFrame.new(2.35 * scale, (full - 1) * 0.35 * scale, 0))
		end
	elseif doing == "play" then
		local beat = at * 3.4
		local bounce = abs(sin(beat))
		up = math.max(0, sin(beat * 2 - 0.6)) * 0.5
		yaw, wag, nod = 0, sin(t * 12) * 0.5, bounce * 0.35 - 0.1
		local ball = ahead * CFrame.new((2.5 + 0.4 * abs(sin(beat / 2))) * scale, (0.42 + bounce * 2.1) * scale, 0) * CFrame.Angles(beat, beat * 0.7, 0)
		for _, p in ipairs(self.toy:GetChildren()) do
			p:PivotTo(ball)
		end
	elseif doing == "spin" then
		local f = at / ACTS.spin
		spin = (f * f * (3 - 2 * f)) * 4 * math.pi
		up = sin(f * math.pi) * 0.4
	elseif doing == "hop" then
		up = abs(sin(at / ACTS.hop * 3 * math.pi)) * 1.3
	elseif doing == "roll" then
		local f = at / ACTS.roll
		tip = (f * f * (3 - 2 * f)) * 2 * math.pi
		up = sin(f * math.pi) * 0.5
	elseif doing == "dance" then
		spin, up = sin(at * 7) * 0.5, abs(sin(at * 7)) * 0.3
		yaw, wag, nod = -sin(at * 7) * 0.4, sin(t * 14) * 0.6, sin(at * 14) * 0.12
	end
	self.yaw += (yaw - self.yaw) * math.min(1, dt * 8)
	-- (rolling turns round the middle of the body, not round the feet)
	local root = ahead * CFrame.new(0, up * scale, 0) * CFrame.Angles(0, spin, 0)
	if tip ~= 0 then
		root = root * CFrame.new(0, 1.3 * scale, 0) * CFrame.Angles(tip, 0, 0) * CFrame.new(0, -1.3 * scale, 0)
	end
	self.pose(root, { sit = self.sit, lie = self.lie, step = step, yaw = self.yaw, nod = nod, wag = wag, shut = shut })
	self.hit.CFrame = ahead * CFrame.new(0.2 * scale, 1.5 * scale, 0)
end

return Animal
