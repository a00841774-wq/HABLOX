-- Puts the Blender parts of the mini furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 99935090979857
local DATA = {miniSofaBody={2,1.7,4,3,2.8,7.3},miniSofaFabric={2.325,2.125,4,2.45,1.75,6.06},miniSofaShadow={2,0.16,4,2.6,0.32,6.9},miniCubeBody={2,1.8,2,3,3,3},miniCubeFabric={2.335,1.6,2,2.37,0.6,1.66},miniCubeShadow={2,0.16,2,2.6,0.32,2.6},miniChairBody={1.95,2.45,1.95,1.9,4.9,1.9},miniTableBody={2,1.975,4,3,3.95,7.4},miniTableStone={2,4.1,4,1.7,0.3,1.7},miniCoffeeBody={2,0.775,2,2.8,1.05,2.8},miniCoffeeShadow={2,0.385,2,2.5,0.77,2.5},miniLampBody={2,3.05,2,1.1,6.1,1.1},miniLampGlow={2,3.2,2,0.9,5.4,0.9},miniBenchBody={2,0.95,4,2,1.9,7.3},miniBenchShadow={2,1.05,4,1.76,0.3,7},miniConsoleBody={1.3,1.7,2,1.6,3.4,3.2},miniConsoleInner={1.26,1.55,2,1.48,3.1,2.6},miniConsoleStone={1.3,2.91,2.05,1,2.58,2.1},miniRugBase={4,0.06,4,7.2,0.12,7.2},miniPlantPot={2,0.85,2,1.6,1.7,1.6},miniPlantShadow={2.004,3.757,2.079,1.475,4.32,1.357},miniPlantLeaf={1.959,4.997,2.235,2.413,2.485,1.97},miniBoardBody={1.425,1.6,4,1.95,2.6,7.4},miniBoardShadow={1.532,1.375,4,1.765,2.75,7},miniBoardAccent={1.36,3.8,4.14,0.92,1.8,5.92}}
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
return count .. " mini parts ready"
