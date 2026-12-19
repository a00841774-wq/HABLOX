-- Puts the Blender parts of the deco furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 96546123156053
local DATA = {decoSofaVelvet={2.07,2.3,4,2.76,3.6,7.313},decoSofaPlinth={2.1,0.26,4,2.4,0.52,7},decoSofaBrass={2.1,0.38,4,2.56,0.16,7.16},decoSofaCushion={1.75,2.4,4,0.92,0.897,2},decoTubVelvet={2.06,2.179,2,2.979,3.357,3.022},decoTubPlinth={2.1,0.26,2,2.6,0.52,2.6},decoTubBrass={2.1,0.38,2,2.76,0.16,2.76},decoChairFrame={1.985,1.65,2,2.07,2.7,2.04},decoChairVelvet={1.965,3.79,2,2.03,2.82,3.36},decoChairBrass={1.87,1.575,2,2.18,3.15,1.92},decoTableLacquer={2,1.975,4,3,3.95,7.4},decoTableBrass={2,2.34,4,3.14,4.32,7.54},decoCoffeeStone={2,1.625,2,2.9,0.25,2.9},decoCoffeeBase={2,0.75,2,2.2,1.5,2.2},decoCoffeeBrass={2,0.93,2,3.04,1.46,3.04},decoLampBase={2,0.375,2,2,0.75,2},decoLampBrass={2,4.13,2,2.28,6.76,2.28},decoLampShade={2,6.425,2,2.2,1.65,2.2},decoShelfLacquer={1.3,3.8,2,1.8,7.6,3.2},decoShelfWood={1.25,3.95,2,1.7,7.1,3},decoShelfBrass={1.58,5.95,2,1.36,5.7,3.2},decoShelfBooks={1.175,2.85,1.78,1.15,4.7,2.16},decoRugBase={4,0.07,4,7.4,0.14,7.4},decoRugCream={4,0.13,4,6.6,0.16,6.6},decoRugGold={4,0.12,4,5.7,0.14,5.7},decoPalmUrn={2,0.95,2,1.9,1.9,1.9},decoPalmBrass={2,0.89,2,2,1.58,2},decoPalmLeaf={1.993,3.668,2.041,3.354,3.944,3.318},decoCabinetLacquer={1.4,2.9,4,2,5.8,7.4},decoCabinetWood={2.42,2.168,4,0.12,2.663,4.991},decoCabinetBrass={1.64,1.97,4,2.56,3.38,7.48},decoCabinetMirror={0.64,4.71,4,0.08,1.98,4.8},decoVanityLacquer={1.4,1.55,2,2,3.1,2.9},decoVanityStone={1.45,3.21,2,2.2,0.22,3.2},decoVanityMirror={0.47,4.246,2,0.1,2.007,3.715},decoVanityBrass={1.235,2.793,2,2.31,5.027,3.9}}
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
return count .. " deco parts ready"
