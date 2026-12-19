-- Puts the Blender parts of the mcm furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 77105389806061
local DATA = {mcmSofaWood={1.975,1.771,4,3.135,3.217,7.248},mcmSofaMetal={1.975,0.108,4,3.201,0.256,7.308},mcmSofaFabric={1.904,3.158,4,3.192,2.716,6.64},mcmSofaButtons={1.424,3.177,4.188,0.879,1.346,6.006},mcmArmchairWood={1.776,2.543,2,3.305,4.744,3.001},mcmArmchairMetal={2.057,0.112,2,2.781,0.259,3.045},mcmArmchairFabric={1.711,3.29,2,3.502,3.429,2.1},mcmChairShell={1.874,3.815,2,2.753,2.929,2.2},mcmChairLegs={2.1,1.375,2,2.127,2.194,2.127},mcmPodShell={1.669,3.411,2,3.048,2.749,3.36},mcmPodFabric={1.877,3.276,2,2.447,2.151,1.874},mcmPodBase={2,1.115,2,1.925,2.27,1.925},mcmTableTop={2,4.175,2,3.7,0.25,3.7},mcmTableFoot={2,2.025,2,2.4,4.05,2.4},mcmTableDecor={2,4.62,2,1.6,0.64,1.576},mcmCoffeeTop={2,1.865,2.099,2.362,0.23,2.391},mcmCoffeeLegs={2.008,1.159,2,1.501,1.922,2.795},mcmLampStem={2,3.564,2,1.6,7.128,1.576},mcmLampShadeA={2.75,6.874,2,1.311,1.265,1.6},mcmLampShadeB={1.27,5.71,2,1.057,1.057,1.3},mcmLampGlow={2.055,6.42,2,2.39,1.66,0.571},mcmCredenzaWood={1.4,2.346,4,2,4.308,7.3},mcmCredenzaDoorA={2.43,3,4.075,0.14,2.1,2.25},mcmCredenzaDoorB={1.75,3,4.075,1.5,2.1,6.65},mcmCredenzaDark={1.68,3.23,3.575,1.76,2.66,5.95},mcmCredenzaMetal={1.4,2.743,4,1.489,5.515,7.04},mcmRugBase={4,0.08,4,7.4,0.16,7.4},mcmRugShapesA={4,0.125,4,7,0.15,5.46},mcmRugShapesB={4,0.145,4,7,0.19,5.46},mcmPlantWood={2.012,1.068,1.859,1.941,1.716,1.937},mcmPlantPot={2,2.25,2,1.9,1.7,1.881},mcmPlantLeaf={2.003,4.799,1.99,1.194,3.881,1.459},mcmCartWood={2,2.24,2.18,2.219,2.28,2.023},mcmCartMetal={2,1.975,2.077,1.266,3.95,2.856},mcmCartGlass={2,2.99,2.111,1.32,3.42,1.702},mcmCartFruit={2.015,1.62,2.03,0.87,0.4,0.68}}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
local folder = ReplicatedStorage:FindFirstChild("FurnitureModels")
local count = 0
for _, source in import:GetDescendants() do
	local d = source:IsA("MeshPart") and DATA[source.Name]
	if d then
		local old = folder:FindFirstChild(source.Name)
		if old then
			old:Destroy()
		end
		local p = source:Clone()
		p.Size = Vector3.new(d[4], d[5], d[6])
		p.Anchored = true
		p.CanTouch = false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.Material = Enum.Material.SmoothPlastic
		p.DoubleSided = true
		p.Color = Color3.new(1, 1, 1)
		-- The pivot is the piece's tile corner on the floor, facing +X.
		-- (The importer turns meshes half way round.)
		p.PivotOffset = (CFrame.new(d[1], d[2], d[3]) * CFrame.Angles(0, math.pi, 0)):Inverse()
		p:PivotTo(CFrame.new())
		p.Parent = folder
		count += 1
	end
end
import:Destroy()
return count .. " mcm parts ready"
