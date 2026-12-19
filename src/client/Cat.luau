--!strict
-- Biscuit, the hotel cat. Lives in the lobby, wanders between free tiles,
-- sits down now and then, and purrs when somebody pets it. Everybody works
-- out the same walk from the hotel's clock, so the cat is in roughly the
-- same place on every screen without the server moving it.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Pathfinder = require(Shared.Pathfinder)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Text = require(Shared.Text)
local World3D = require(Shared.World3D)

local Cat = {}

local TRIP = 26 -- seconds between picking somewhere new to go (most of it spent sitting)
local SPEED = 2.6 -- tiles a second
local SCALE = 1.55 -- big enough to spot from the far camera
-- A tuxedo cat: dark fur reads against the lobby's warm floor and carpets.
local FUR = Color3.fromRGB(52, 50, 62)
local CREAM = Color3.fromRGB(250, 246, 240)
local DARK = Color3.fromRGB(34, 32, 42)

type Bit = { part: BasePart, at: CFrame }

local model: Model? = nil
local bits: { [string]: Bit } = {}
local state: RoomRules.State? = nil
local spots: { { number } } = {}
local trip = -1
local path: { { number } } = {}
local leg = 0 -- how far along the path, in tiles
local here = { 0, 0 }
local pos = Vector3.zero
local facing = 0
local sit = 0 -- 0 standing .. 1 sitting
local purrUntil = 0
local onPet: () -> () = function() end

local function bit(name: string, size: Vector3, at: CFrame, color: Color3): Bit
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = color
	p.Size = size * SCALE
	p.Parent = model
	local b = { part = p, at = at }
	bits[name] = b
	return b
end

local function build()
	local m = Instance.new("Model")
	m.Name = "Biscuit"
	model = m
	bits = {}
	bit("Body", Vector3.new(0.8, 0.75, 1.7), CFrame.new(0, 0.95, 0), FUR)
	bit("Chest", Vector3.new(0.6, 0.5, 0.3), CFrame.new(0, -0.1, -0.75), CREAM)
	-- A red collar with a little gold tag, like a hotel mascot.
	bit("Stripe1", Vector3.new(0.86, 0.8, 0.14), CFrame.new(0, 0, -0.62), Color3.fromRGB(214, 60, 60))
	bit("Stripe2", Vector3.new(0.16, 0.18, 0.06), CFrame.new(0, -0.42, -0.9), Color3.fromRGB(255, 204, 80))
	bit("Head", Vector3.new(0.85, 0.75, 0.75), CFrame.new(0, 0.35, -1.05), FUR)
	bit("Muzzle", Vector3.new(0.45, 0.3, 0.12), CFrame.new(0, -0.15, -0.4), CREAM)
	bit("EyeL", Vector3.new(0.13, 0.16, 0.06), CFrame.new(-0.2, 0.1, -0.38), Color3.fromRGB(190, 230, 90))
	bit("EyeR", Vector3.new(0.13, 0.16, 0.06), CFrame.new(0.2, 0.1, -0.38), Color3.fromRGB(190, 230, 90))
	bit("Nose", Vector3.new(0.12, 0.08, 0.06), CFrame.new(0, -0.05, -0.47), Color3.fromRGB(236, 130, 140))
	bit("EarL", Vector3.new(0.25, 0.3, 0.2), CFrame.new(-0.27, 0.5, 0.1), DARK)
	bit("EarR", Vector3.new(0.25, 0.3, 0.2), CFrame.new(0.27, 0.5, 0.1), DARK)
	bit("Tail", Vector3.new(0.2, 1.0, 0.2), CFrame.new(0, 0.5, 0), FUR)
	bit("TailTip", Vector3.new(0.22, 0.3, 0.22), CFrame.new(0, 0.6, 0), CREAM)
	for _, name in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR" }) do
		bit(name, Vector3.new(0.24, 0.6, 0.24), CFrame.new(), FUR)
		bit(name .. "Paw", Vector3.new(0.26, 0.14, 0.3), CFrame.new(0, -0.3, -0.03), CREAM)
	end
	-- What the mouse presses: a soft box round the whole cat.
	local hit = Instance.new("Part")
	hit.Name = "Hit"
	hit.Anchored = true
	hit.CanCollide = false
	hit.CanTouch = false
	hit.CanQuery = false -- (Cat.press does its own test, so tiles behind stay clickable)
	hit.Transparency = 1
	hit.Size = Vector3.new(2, 2.2, 3) * SCALE
	hit.Parent = m
	bits.Hit = { part = hit, at = CFrame.new(0, 1.1, -0.2) }
	-- Hearts, and a word over its head, for when it is petted.
	local hearts = Instance.new("ParticleEmitter")
	hearts.Name = "Hearts"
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
	local sign = Instance.new("BillboardGui")
	sign.Name = "Sign"
	sign.Size = UDim2.fromOffset(220, 26)
	sign.StudsOffset = Vector3.new(0, 2.6, 0)
	sign.AlwaysOnTop = true
	sign.Enabled = false
	sign.Parent = hit
	local word = Instance.new("TextLabel")
	word.BackgroundTransparency = 1
	word.Size = UDim2.fromScale(1, 1)
	word.Font = Enum.Font.Arcade
	word.TextSize = 16
	word.TextColor3 = Color3.fromRGB(255, 226, 200)
	word.TextStrokeTransparency = 0.3
	word.Text = Text.get("cat.purr")
	word.Parent = sign
	m.Parent = Workspace
end

local function tileKey(t: { number }): number
	return t[1] * 1000 + t[2]
end

-- Where the cat goes on trip `k`: the same answer on every screen.
local function spotFor(k: number): { number }
	return spots[Random.new(k * 7919 + 13):NextInteger(1, #spots)]
end

local function worldOf(x: number, y: number): Vector3
	local s = state :: RoomRules.State
	return World3D.tileCenter(s.grid, math.floor(x + 0.5), math.floor(y + 0.5))
end

local function startTrip(k: number)
	trip = k
	local to = spotFor(k)
	local found = if state then Pathfinder.find(state, here[1], here[2], to[1], to[2]) else nil
	path = { { here[1], here[2] } }
	for _, step in ipairs(found or {}) do
		table.insert(path, { step[1], step[2] })
	end
	leg = 0
end

-- Hearts and a purr; also called when somebody else in the lobby pets it.
function Cat.purr()
	if not model then
		return
	end
	purrUntil = os.clock() + 3.5
	local hit = bits.Hit.part
	local hearts = hit:FindFirstChild("Hearts") :: ParticleEmitter
	hearts:Emit(10)
	local sign = hit:FindFirstChild("Sign") :: BillboardGui
	sign.Enabled = true
	task.delay(3.5, function()
		if os.clock() >= purrUntil - 0.1 and sign.Parent then
			sign.Enabled = false
		end
	end)
end

-- Was the cat pressed at this point of the screen? Pets it if so.
function Cat.press(point: Vector2): boolean
	local camera = Workspace.CurrentCamera
	if not model or not camera then
		return false
	end
	local hit = bits.Hit.part
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	-- The ray against the cat's box, in the box's own space.
	local o = hit.CFrame:PointToObjectSpace(ray.Origin)
	local d = hit.CFrame:VectorToObjectSpace(ray.Direction)
	local half = hit.Size / 2
	local near, far = -math.huge, math.huge
	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local oa, da, ha = (o :: any)[axis], (d :: any)[axis], (half :: any)[axis]
		if math.abs(da) < 1e-6 then
			if math.abs(oa) > ha then
				return false
			end
		else
			local t1, t2 = (-ha - oa) / da, (ha - oa) / da
			near, far = math.max(near, math.min(t1, t2)), math.min(far, math.max(t1, t2))
		end
	end
	if near > far or far < 0 then
		return false
	end
	Cat.purr()
	onPet()
	return true
end

function Cat.hide()
	state = nil
	if model then
		model:Destroy()
		model = nil
	end
end

-- Puts the cat in this room (the lobby). `pet` runs when it is clicked.
function Cat.show(roomState: RoomRules.State, pet: () -> ())
	Cat.hide()
	onPet = pet
	state = roomState
	spots = {}
	-- Free tiles well inside the room, so it never sits in a doorway.
	RoomGrid.forEachTile(roomState.grid, function(x, y)
		if RoomRules.isWalkable(roomState, x, y) and not RoomGrid.doorAt(roomState.grid, x, y) and RoomRules.itemAt(roomState, x, y) == nil then
			if RoomGrid.exists(roomState.grid, x - 1, y) and RoomGrid.exists(roomState.grid, x, y - 1) then
				table.insert(spots, { x, y })
			end
		end
	end)
	if #spots < 4 then
		state = nil
		return
	end
	table.sort(spots, function(a, b)
		return tileKey(a) < tileKey(b)
	end)
	build()
	local k = math.floor(Workspace:GetServerTimeNow() / TRIP)
	local from = spotFor(k - 1)
	here = { from[1], from[2] }
	pos = worldOf(here[1], here[2])
	startTrip(k)
end

RunService.Heartbeat:Connect(function(dt)
	local s = state
	if not s or not model then
		return
	end
	local k = math.floor(Workspace:GetServerTimeNow() / TRIP)
	if k ~= trip and leg >= #path - 1 then
		startTrip(k)
	end
	local purring = os.clock() < purrUntil
	local walking = leg < #path - 1 and not purring
	if walking then
		leg = math.min(leg + dt * SPEED, #path - 1)
		local i = math.min(math.floor(leg) + 1, #path - 1)
		local a, b = path[i], path[i + 1]
		local f = leg - (i - 1)
		local wa, wb = worldOf(a[1], a[2]), worldOf(b[1], b[2])
		pos = wa:Lerp(wb, f)
		here = if f > 0.5 then { b[1], b[2] } else { a[1], a[2] }
		local want = math.atan2(-(wb.X - wa.X), -(wb.Z - wa.Z))
		local turn = (want - facing + math.pi) % (2 * math.pi) - math.pi
		facing += turn * math.min(1, dt * 10)
	end
	-- It sits when it has arrived (or is being petted).
	local goal = if walking then 0 else 1
	sit += (goal - sit) * math.min(1, dt * 6)
	local t = os.clock()
	local step = if walking then t * 11 else 0
	local bob = if walking then math.abs(math.sin(step)) * 0.06 else 0
	-- Everything below is worked out at the cat's own size round (0, 0, 0),
	-- then scaled and moved to where it stands.
	local root = CFrame.new(0, bob, 0) * CFrame.Angles(0, facing, 0)
	-- Sitting: the back end goes down and the chest comes up.
	local body = root * CFrame.new(0, 0.95 - 0.1 * sit, 0.1 * sit) * CFrame.Angles(0.55 * sit, 0, 0)
	local function put(name: string, cf: CFrame)
		bits[name].part.CFrame = CFrame.new(pos + cf.Position * SCALE) * cf.Rotation
	end
	put("Body", body)
	put("Chest", body * bits.Chest.at)
	put("Stripe1", body * bits.Stripe1.at)
	put("Stripe2", body * bits.Stripe2.at)
	local look = if purring then math.sin(t * 2) * 0.15 else math.sin(t * 0.7) * 0.25 * sit
	local head = body * CFrame.new(0, 0.35, -1.05) * CFrame.Angles(-0.55 * sit, look, 0)
	put("Head", head)
	put("Muzzle", head * bits.Muzzle.at)
	local blink = (t % 4.2) < 0.14 or purring
	for _, name in ipairs({ "EyeL", "EyeR" }) do
		local eye = bits[name]
		eye.part.Size = Vector3.new(0.13, if blink then 0.04 else 0.16, 0.06) * SCALE
		put(name, head * eye.at)
	end
	put("Nose", head * bits.Nose.at)
	put("EarL", head * bits.EarL.at)
	put("EarR", head * bits.EarR.at)
	local sway = math.sin(t * (if purring then 5 else 2.2)) * (if walking then 0.25 else 0.45)
	local tail = body * CFrame.new(0, 0.3, 0.85) * CFrame.Angles(-0.5 + 0.9 * sit, 0, sway) * CFrame.new(0, 0.5, 0)
	put("Tail", tail)
	put("TailTip", tail * bits.TailTip.at)
	local legs = { LegFL = { -0.26, -0.6, 0 }, LegFR = { 0.26, -0.6, math.pi }, LegBL = { -0.26, 0.6, math.pi }, LegBR = { 0.26, 0.6, 0 } }
	for name, info in pairs(legs) do
		local swing = if walking then math.sin(step + info[3]) * 0.6 else 0
		local front = info[2] < 0
		-- Front legs stay straight down from the raised chest; back legs fold forward.
		local hip = if front then body * CFrame.new(info[1], -0.3, info[2]) * CFrame.Angles(-0.55 * sit, 0, 0) else root * CFrame.new(info[1], 0.6 - 0.32 * sit, info[2] + 0.1) * CFrame.Angles(1.35 * sit, 0, 0)
		local cf = hip * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -0.3, 0)
		put(name, cf)
		put(name .. "Paw", cf * bits[name .. "Paw"].at)
	end
	put("Hit", root * bits.Hit.at)
end)

return Cat
