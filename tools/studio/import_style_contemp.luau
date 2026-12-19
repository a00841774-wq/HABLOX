-- Puts the Blender parts of the contemp furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 87291416009741
local DATA = {contempSofaFabric={1.853,1.85,4,3.406,2.9,7.687},contempSofaPlinth={2.069,0.25,4,2.438,0.5,6.2},contempSofaPillow={1.718,2.25,3.979,1.164,1.3,3.942},contempTubFabric={2.1,1.14,2,3,1.88,3},contempTubRibs={1.685,2.575,2,2.27,2.55,2.982},contempTubMetal={2.1,0.11,2,2.6,0.22,2.6},contempChairFabric={1.892,3.497,2,2.416,2.793,2.417},contempChairMetal={2.05,1.14,2,1.86,2.241,1.86},contempTableStone={2,3.81,4,3.2,0.38,7.5},contempTableWood={2,1.81,4,1.9,3.62,5.081},contempTableAccent={2,4.625,4.685,1.24,1.25,2.47},contempCoffeeStone={2.1,0.925,2.1,3.3,1.85,3.3},contempCoffeeMetal={2.95,0.775,2.95,1.1,1.55,1.072},contempSideStone={2,1.225,2,2.4,2.45,2.4},contempSideMetal={2,1.1,2,1.76,1.76,1.76},contempSideAccent={1.944,2.85,2.097,1.471,0.8,1.534},contempLampStone={2,0.275,2,1.8,0.55,1.8},contempLampMetal={2.175,2.875,2,1.65,4.65,1.4},contempLampGlow={2,6,2,1.8,1.8,1.8},contempShelfFrame={1.3,3.95,2,1.8,7.9,3.2},contempShelfWood={1.335,3.5,2,1.87,6.6,2.8},contempShelfStone={1.25,4.455,2.01,1.24,3.07,2.22},contempShelfAccent={1.2,5.495,1.369,1.2,1.35,1.038},contempRugBase={4.135,0.07,3.783,6.994,0.14,6.098},contempRugTone={4.622,0.12,3.549,4.345,0.14,3.411},contempRugAccent={2.341,0.12,5.513,1.65,0.14,1.379},contempPlantPot={2,0.89,2,2.16,1.78,2.16},contempPlantLeaf={2.035,3.38,2.076,2.256,3.62,2.112},contempBoardWood={1.433,1.95,4,1.965,2.9,7.3},contempBoardMetal={1.4,0.26,4,1.3,0.52,6.6},contempBoardStone={1.4,4.175,4,2.1,1.55,7.5},contempBoardAccent={1.4,4.36,2.925,1.1,1.48,3.35}}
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
return count .. " contemp parts ready"
