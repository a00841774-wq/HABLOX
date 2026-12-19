--!strict
-- Makes firelight dance a little and lamps breathe (only on this screen).

local CollectionService = game:GetService("CollectionService")

local clock = 0
while true do
	clock += task.wait(0.06)
	for i, light in ipairs(CollectionService:GetTagged("HabloxFlicker")) do
		local base = light:GetAttribute("Flicker")
		if light:IsA("PointLight") and type(base) == "number" then
			light.Brightness = base * (0.88 + 0.35 * math.noise(clock * 2.2, i * 7.3))
		end
	end
	for i, light in ipairs(CollectionService:GetTagged("HabloxBreath")) do
		local base = light:GetAttribute("Breath")
		if light:IsA("PointLight") and type(base) == "number" then
			light.Brightness = base * (0.95 + 0.07 * math.sin(clock * 0.9 + i * 1.7))
		end
	end
end
