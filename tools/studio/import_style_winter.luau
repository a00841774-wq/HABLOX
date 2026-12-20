-- Puts the Blender parts of the winter furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 110095729587520
local DATA = {winowlStump={2.038,0.642,1.874,3.076,1.417,3.177},winowlBody={2.075,3.625,2,2.25,4.65,2.5},winowlWing={1.77,2.475,2,2.64,2.85,2.86},winowlGold={2.99,3.075,2,0.86,3.59,1.52},winowlEye={3.25,4.6,2,0.32,0.32,1.272},winfishIce={4,0.21,4,7.2,0.42,7.2},winfishSnow={4,0.434,3.96,7.906,1.052,7.82},winfishWater={4,0.875,4,0.2,1.35,0.199},winfishWood={2.477,2.675,3.8,3.153,4.619,2.4},winfishRed={2.2,1.455,6.2,1.6,2.111,1.695},winfishFish={3.48,1.275,4.685,2.979,2.15,4.47},winfishLine={4.41,3.337,4.69,0.88,3.135,0.25},winsleighRed={2.025,3.225,4,3.85,4.45,7.3},winsleighGold={1.99,2.778,4,3.973,5.543,7.28},winsleighCushion={1.8,3.175,4,2.6,3.45,6.3},winsleighFur={0.75,4.95,4,0.76,0.76,7.023},winsleighBell={2,1.8,4,1.794,0.5,7.954},winauroraBase={2,0.225,4,3.3,0.45,7.4},winauroraRock={1.914,1.85,4.029,2.971,2.9,7.096},winauroraSnow={2.339,1.907,3.784,2.462,3.115,6.569},winauroraTree={3.025,1.423,3.65,1.07,1.746,4.375},winauroraGreen={1.499,4.299,4,0.939,3.498,6.8},winauroraTeal={0.95,4.847,4,0.779,5.188,6.2},winauroraViolet={0.5,5.228,4,0.579,6.755,5.4},wintrophyStone={2,0.55,2,2.8,1.1,2.8},wintrophyGold={2.145,1.81,2,2.65,3.22,3.54},wintrophySnow={2,3.35,2,2,0.8,2},wintrophyFlake={2,5.45,2,0.68,3.5,3.065}}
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
return count .. " winter parts ready"
