--!strict
-- Small movements that make a room feel lived in (only on this screen):
-- leaves sway a little and the pine's bulbs twinkle.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- Where each leaf sits in its piece, so the piece can still be moved.
local rest: { [BasePart]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
local lit: { [BasePart]: Color3 } = setmetatable({}, { __mode = "k" }) :: any

local wait = 0
RunService.Heartbeat:Connect(function(dt)
	wait += dt
	if wait < 1 / 30 then
		return
	end
	wait = 0
	local t = os.clock()
	for _, leaf in ipairs(CollectionService:GetTagged("HabloxSway")) do
		local model = leaf.Parent
		if leaf:IsA("BasePart") and model and model:IsA("Model") and leaf:IsDescendantOf(workspace) then
			local pivot = model:GetPivot()
			local home = rest[leaf]
			if not home then
				home = pivot:ToObjectSpace(leaf.CFrame)
				rest[leaf] = home
			end
			local phase = (leaf:GetAttribute("Phase") or 0) :: number
			local a = math.sin(t * 1.3 + phase) * 0.035
			local b = math.sin(t * 0.9 + phase * 1.7) * 0.03
			local half = leaf.Size.Y / 2
			leaf.CFrame = pivot * home * CFrame.new(0, -half, 0) * CFrame.Angles(a, 0, b) * CFrame.new(0, half, 0)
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
			bulb.Color = color:Lerp(Color3.new(1, 1, 1), k * 0.55)
			local light = bulb:FindFirstChildOfClass("PointLight")
			if light then
				light.Brightness = 0.15 + 0.35 * k
			end
		end
	end
end)
