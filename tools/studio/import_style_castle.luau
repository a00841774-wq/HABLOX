-- Puts the Blender parts of the castle furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 77316035382248
local DATA = {castlethroneStone={2.05,3.75,2,3.7,7.5,3.6},castlethroneCloth={2.41,3.2,2,3.02,5.4,2.1},castlethroneGold={1.96,5.025,2,3.08,4.75,3.2},castlethroneGem={2.27,5.01,2,2.6,3.68,2.86},castletableWood={4,1.675,4,7.1,3.35,7.1},castletableRed={4,3.39,4,6.5,0,6.5},castletableGold={4,3.54,4,7.2,1.12,7.2},castlewallStone={2,3.85,4,1.2,7.7,8},castlewallLight={2,3.425,4,1.5,6.85,8},castlewallBanner={2.75,3.45,4,0.1,5.1,2.6},castlewallGold={2.75,3.627,4,0.351,5.206,3.334},castletorchIron={2.076,3.002,1.997,1.904,6.121,1.81},castletorchFlameA={2.025,6.4,1.975,1.25,1.9,1.216},castletorchFlameB={2.3,6.125,2.011,0.72,1.25,0.949},castlechestWood={1.343,2.08,2,4.113,4.16,3.2},castlechestIron={2.1,0.77,2,2.72,1.54,3.32},castlechestGold={2.475,1.139,2,3.05,2.279,2.9},castlechestGem={2.07,2.14,1.933,1.18,0.38,1.716},castlechestRuby={2.76,1.19,2.085,2.42,2.38,1.316},castletowerStone={2,3.05,2,3,6.1,3},castletowerLight={2,3.675,2,3.16,5.95,3.16},castletowerRoof={2,7.9,2,2.5,3.4,2.5},castletowerGlow={2.647,3.65,2.001,1.246,2.3,2.589},castletowerFlag={2.64,6.471,2,1.461,8.258,2.832},castledragonBody={2.142,2.925,2.336,3.616,4.35,3.073},castledragonBelly={1.843,3.299,2,2.434,4.297,1.338},castledragonWing={1.176,3.378,2,1.001,2.356,4.024},castledragonEye={3.455,4.495,2,1.07,0.71,1.64},castledragonShine={3.24,4.72,2,0.15,0.15,1.55},castledragonGold={2.01,0.512,1.995,3.962,1.176,3.61},castlebenchWood={1.95,2.4,4,2.7,4.8,7.4},castlebenchFur={2.225,1.752,3.15,2.55,1.697,4.1},castlebenchPillow={1.151,3.72,4,1.211,3.041,7.245},castleshieldGold={2.037,3.589,2,0.806,4.723,3.908},castleshieldRed={2.215,4.185,2,0.13,3.29,2.4},castleshieldSteel={1.8,4.314,2,0.14,4.854,4.324},castleshieldWood={2,2.5,2,1.6,5,2.4},castlerugRed={4,0.05,4,8,0.1,6},castlerugGold={4,0.1,4,7.4,0.1,5.5},castleswordRock={1.984,0.95,2.112,3.457,1.9,3.246},castleswordMoss={2.051,0.755,2,3.317,1.51,3.368},castleswordSteel={2,3.4,2,0.24,3.6,0.56},castleswordGold={2,5.867,2,0.551,1.626,2.024},castleswordGlow={2.05,3.649,2.05,2.1,3.602,2.1}}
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
return count .. " castle parts ready"
