-- Puts the Blender parts of the scandi furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 133496369601341
local DATA = {scandiSofaWood={1.86,2.373,4,3.38,4.775,7.2},scandiSofaFabric={2.001,3.22,4,3.197,3.44,6.56},scandiSofaThrow={1.9,3.338,4.375,2,1.476,6.75},scandiChairWood={1.86,2.702,2,2.7,5.436,2.321},scandiChairPad={2.1,2.63,2,2,0.26,2},scandiTableTop={2,4.15,2,3.64,0.3,3.64},scandiTableLegs={2,2.011,2,2.5,4.048,2.5},scandiTableDecor={2.075,4.8,1.955,1.25,1,1.09},scandiTableLeaf={1.814,6.169,2.081,0.852,1.843,0.882},scandiLampLegs={2.138,3.592,1.816,2.289,7.216,2.246},scandiLampShade={2,7.95,2,2.4,2.1,2.4},scandiShelfWood={2.049,4.6,2,3.394,9.238,2.7},scandiShelfDecor={1.948,4.93,1.975,2.696,6.94,2.05},scandiShelfLeaf={1.073,8.35,1.879,2.18,0.526,2.301},scandiRugBase={4,0.075,4,7.3,0.15,7.3},scandiRugRing={4,0.12,4,6.5,0.14,6.5},scandiStoolWood={2.002,1.291,1.931,2.104,2.619,2.238},scandiStoolFleece={2.1,2.425,2,2.2,1.05,2.068},scandiBenchWood={2,1.193,4,2.619,2.414,7.2},scandiBenchPad={2,2.85,3.975,2.4,1,6.85},scandiBenchBasket={2,0.75,2.4,2.18,1.5,2.18},scandiPlantBasket={2,1.075,2,2.28,2.15,2.257},scandiPlantLeaf={2.214,3.652,1.421,4.709,3.576,4.281},scandiDresserBody={1.4,2.85,4,2,3.1,7.2},scandiDresserWood={1.47,2.671,4,2.24,5.378,7.3}}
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
return count .. " scandi parts ready"
