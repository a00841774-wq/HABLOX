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
local auraShown: { [Instance]: boolean } = {}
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
		elseif thing:IsA("BillboardGui") and thing.Name == "RarityNote" then
			thing.Enabled = on
		elseif thing:IsA("BasePart") and thing.Name == "RarityAura" then
			thing.LocalTransparencyModifier = if on then 0 else 1
		end
	end
end

-- Where each moving part sits, measured from a part of its piece that
-- stays still (so nothing drifts, and the piece can still be moved).
type Rest = { still: BasePart, at: CFrame }
-- (Plain tables, emptied by hand. A weak table forgets its entries while the
-- part is still there, so it would be measured again halfway through a move:
-- leaves crept away and bulbs slowly turned white.)
local rest: { [BasePart]: Rest } = {}
local lit: { [BasePart]: Color3 } = {}
for _, tag in ipairs({ "HabloxSway", "HabloxBob", "HabloxSwing", "HabloxSpin", "HabloxTurn" }) do
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(part)
		rest[part :: any] = nil
	end)
end
CollectionService:GetInstanceRemovedSignal("HabloxTwinkle"):Connect(function(bulb)
	local color = lit[bulb :: any]
	if color then
		lit[bulb :: any] = nil;
		(bulb :: BasePart).Color = color
	end
end)
CollectionService:GetInstanceRemovedSignal("HabloxAura"):Connect(function(core)
	if core.Parent then
		auraShown[core.Parent] = nil
	else
		-- its piece is gone: forget every piece that has left the room
		for model in pairs(auraShown) do
			if not model:IsDescendantOf(workspace) then
				auraShown[model] = nil
			end
		end
	end
end)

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
		-- (never an effect part: the stars that circle a rare piece move)
		if other:IsA("BasePart") and not other:HasTag("HabloxSway") and not other:HasTag("HabloxBob") and not other:HasTag("HabloxSwing") and not other:HasTag("HabloxSpin") and not other:HasTag("HabloxTurn") and string.sub(other.Name, 1, 6) ~= "Rarity" then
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
	-- A toy train goes round and round: one lap in nine seconds.
	for _, wheel in ipairs(CollectionService:GetTagged("HabloxSpin")) do
		if wheel:IsA("BasePart") and wheel:IsDescendantOf(workspace) then
			local home = restOf(wheel)
			if home then
				wheel.CFrame = home.still.CFrame * home.at * CFrame.Angles(0, -t * math.pi * 2 / 9, 0)
			end
		end
	end
	-- A ferris wheel: one slow lap in twenty seconds, the cabins stay upright.
	for _, part in ipairs(CollectionService:GetTagged("HabloxTurn")) do
		if part:IsA("BasePart") and part:IsDescendantOf(workspace) then
			local home = restOf(part)
			local hub = part:GetAttribute("Hub") :: Vector3?
			if home and hub then
				local turn = CFrame.Angles(t * math.pi / 10, 0, 0)
				local at = home.still.CFrame * home.at * CFrame.new(hub) * turn
				part.CFrame = if hub.Magnitude > 0.01 then at * CFrame.new(-hub) * turn:Inverse() else at
			end
		end
	end
	-- A pendulum swings from its top, a steady second each way.
	for _, bob in ipairs(CollectionService:GetTagged("HabloxSwing")) do
		if bob:IsA("BasePart") and bob:IsDescendantOf(workspace) then
			local home = restOf(bob)
			if home then
				local half = bob.Size.Y / 2
				bob.CFrame = home.still.CFrame * home.at * CFrame.new(0, half, 0) * CFrame.Angles(math.sin(t * math.pi) * 0.16, 0, 0) * CFrame.new(0, -half, 0)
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
	-- The effects of Legendary, Exotic and Mythic pieces (shared/World3D.dress).
	local calm = Players.LocalPlayer:GetAttribute("CalmEffects") == true
	local count = 0
	for _, core in ipairs(CollectionService:GetTagged("HabloxAura")) do
		if core.Parent and core:IsDescendantOf(workspace) then
			count += 1
			showAura(core.Parent, not calm and count <= AURA_CAP)
		end
	end
	-- Music notes drift up and fade.
	for _, note in ipairs(CollectionService:GetTagged("HabloxRise")) do
		if note:IsA("BillboardGui") then
			local phase = (note:GetAttribute("Phase") or 0) :: number
			local k = (t * 0.28 + phase) % 1
			local side = (note:GetAttribute("Side") or 0) :: number
			note.StudsOffset = Vector3.new(side + math.sin(k * 6 + phase * 9) * 0.35, (note:GetAttribute("From") or 2) :: number + k * ((note:GetAttribute("Rise") or 3) :: number), 0)
			local label = note:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextTransparency = if k < 0.15 then 1 - k / 0.15 elseif k > 0.6 then (k - 0.6) / 0.4 else 0
			end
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
