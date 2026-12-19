--!strict
-- Makes firelight dance a little (only on this screen).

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
end
