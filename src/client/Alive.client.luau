--!strict
-- Small movements that make a room feel lived in (only on this screen):
-- leaves sway, flames dance, balloons bob, screens change and the pine's
-- bulbs twinkle.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- The auras of rare pieces can be calmed down: by the player (the Effects
-- button) and by itself in a room with very many of them, so nothing
-- flashes all over the screen.
local AURA_CAP = 8
local auraShown: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local function showAura(model: Instance, on: boolean)
	if auraShown[model] == on then
		return
	end
	auraShown[model] = on
	for _, thing in ipairs(model:GetDescendants()) do
		if thing:IsA("ParticleEmitter") or thing:IsA("Beam") or thing:IsA("Trail") then
			if string.sub(thing.Name, 1, 6) == "Rarity" or thing:IsA("Trail") then
				thing.Enabled = on
			end
		elseif thing:IsA("BasePart") and thing.Name == "RarityAura" then
			thing.LocalTransparencyModifier = if on then 0 else 1
		end
	end
end

-- Where each moving part sits, measured from a part of its piece that
-- stays still (so nothing drifts, and the piece can still be moved).
type Rest = { still: BasePart, at: CFrame }
local rest: { [BasePart]: Rest } = setmetatable({}, { __mode = "k" }) :: any
local lit: { [BasePart]: Color3 } = setmetatable({}, { __mode = "k" }) :: any

local function restOf(part: BasePart): Rest?
	local r = rest[part]
	if r and r.still.Parent then
		return r
	end
	local model = part.Parent
	if not model then
		return nil
	end
	for _, other in ipairs(model:GetChildren()) do
		if other:IsA("BasePart") and not other:HasTag("HabloxSway") and not other:HasTag("HabloxBob") then
			r = { still = other, at = other.CFrame:ToObjectSpace(part.CFrame) }
			rest[part] = r
			return r
		end
	end
	return nil
end

local SCREEN = {
	Color3.fromRGB(110, 198, 255),
	Color3.fromRGB(255, 170, 120),
	Color3.fromRGB(150, 235, 170),
	Color3.fromRGB(255, 240, 200),
	Color3.fromRGB(190, 150, 255),
	Color3.fromRGB(90, 130, 220),
}

local wait = 0
RunService.Heartbeat:Connect(function(dt)
	wait += dt
	if wait < 1 / 30 then
		return
	end
	wait = 0
	local t = os.clock()
	for _, leaf in ipairs(CollectionService:GetTagged("HabloxSway")) do
		if leaf:IsA("BasePart") and leaf:IsDescendantOf(workspace) then
			local home = restOf(leaf)
			if home then
				local phase = (leaf:GetAttribute("Phase") or 0) :: number
				local a = math.sin(t * 1.3 + phase) * 0.035
				local b = math.sin(t * 0.9 + phase * 1.7) * 0.03
				local half = leaf.Size.Y / 2
				leaf.CFrame = home.still.CFrame * home.at * CFrame.new(0, -half, 0) * CFrame.Angles(a, 0, b) * CFrame.new(0, half, 0)
			end
		end
	end
	-- Fire: six frames made in Blender, shown one after another. Each fire
	-- keeps its own time, so two fireplaces never dance in step.
	for _, flame in ipairs(CollectionService:GetTagged("HabloxFlame")) do
		if flame:IsA("BasePart") then
			local frame = (flame:GetAttribute("Frame") or 1) :: number
			local model = flame.Parent
			local phase = if model and model:IsA("Model") then (model:GetPivot().Position.X * 0.37 + model:GetPivot().Position.Z * 0.61) else 0
			local now = math.floor(t * 9 + phase) % 6 + 1
			flame.Transparency = if frame == now then 0 else 1
		end
	end
	-- The auras of Legendary, Exotic and Mythic pieces (shared/World3D.dress):
	-- rune rings turn on the floor, crystals and stars circle and bob.
	local calm = Players.LocalPlayer:GetAttribute("CalmEffects") == true
	local seen: { [Instance]: boolean } = {}
	local count = 0
	for _, ring in ipairs(CollectionService:GetTagged("HabloxSpin")) do
		local core = ring.Parent and ring.Parent:FindFirstChild("RarityCore")
		if ring.Parent and not seen[ring.Parent] and ring:IsDescendantOf(workspace) then
			seen[ring.Parent] = true
			count += 1
			showAura(ring.Parent, not calm and count <= AURA_CAP)
		end
		if ring:IsA("BasePart") and core and core:IsA("BasePart") then
			local speed = (ring:GetAttribute("Speed") or 0.4) :: number
			local high = (ring:GetAttribute("Height") or 0.1) :: number
			ring.CFrame = core.CFrame * CFrame.new(0, high, 0) * CFrame.Angles(0, t * speed, 0)
			ring.Transparency = 0.2 + 0.15 * math.sin(t * 1.6)
		end
	end
	for _, piece in ipairs(CollectionService:GetTagged("HabloxOrbit")) do
		local core = piece.Parent and piece.Parent:FindFirstChild("RarityCore")
		if piece:IsA("BasePart") and core and core:IsA("BasePart") then
			local radius = (piece:GetAttribute("Radius") or 0) :: number
			local high = (piece:GetAttribute("Height") or 2) :: number
			local speed = (piece:GetAttribute("Speed") or 1) :: number
			local phase = (piece:GetAttribute("Phase") or 0) :: number
			local tilt = (piece:GetAttribute("Tilt") or 0) :: number
			local bob = (piece:GetAttribute("Bob") or 0) :: number
			local a = t * speed + phase
			piece.CFrame = core.CFrame
				* CFrame.new(0, high + math.sin(t * 1.7 + phase) * bob, 0)
				* CFrame.Angles(tilt, 0, 0)
				* CFrame.Angles(0, a, 0)
				* CFrame.new(radius, 0, 0)
				* CFrame.Angles(0, t * 1.5, 0.2)
		end
	end
	-- Balloons tug at their strings.
	for _, ball in ipairs(CollectionService:GetTagged("HabloxBob")) do
		if ball:IsA("BasePart") and ball:IsDescendantOf(workspace) then
			local home = restOf(ball)
			if home then
				local phase = (ball:GetAttribute("Phase") or 0) :: number
				local reach = (ball:GetAttribute("Reach") or 1) :: number -- how far it drifts
				ball.CFrame = home.still.CFrame * home.at * CFrame.new(math.sin(t * 0.8 + phase) * 0.07 * reach, math.sin(t * 1.4 + phase) * 0.09 * reach, math.cos(t * 0.7 + phase) * 0.07 * reach)
			end
		end
	end
	-- A TV or arcade that is on: the picture keeps changing.
	for _, screen in ipairs(CollectionService:GetTagged("HabloxScreen")) do
		if screen:IsA("BasePart") then
			local phase = (screen:GetAttribute("Phase") or 0) :: number
			local at = t * 0.45 + phase
			local i = math.floor(at) % #SCREEN + 1
			local f = at % 1
			-- Holds a scene, then cuts quickly to the next.
			local cut = math.clamp((f - 0.85) / 0.15, 0, 1)
			local color = SCREEN[i]:Lerp(SCREEN[i % #SCREEN + 1], cut)
			screen.Color = color:Lerp(Color3.new(1, 1, 1), 0.08 * math.noise(t * 6, phase))
			local light = screen:FindFirstChildOfClass("PointLight")
			if light then
				light.Color = color
			end
		end
	end
	for _, bulb in ipairs(CollectionService:GetTagged("HabloxTwinkle")) do
		if bulb:IsA("BasePart") then
			local color = lit[bulb]
			if not color then
				color = bulb.Color
				lit[bulb] = color
			end
			local phase = (bulb:GetAttribute("Phase") or 0) :: number
			local k = 0.5 + 0.5 * math.sin(t * 3 + phase * 2.1)
			bulb.Color = color:Lerp(Color3.new(1, 1, 1), k * ((bulb:GetAttribute("Soft") or 0.55) :: number))
			local light = bulb:FindFirstChildOfClass("PointLight")
			if light then
				light.Brightness = 0.15 + 0.35 * k
			end
		end
	end
end)
