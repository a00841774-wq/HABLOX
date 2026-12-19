-- Puts the Blender parts of the trad furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 89671642952737
local DATA = {tradSofaFabric={2,2.25,4,3.2,3.9,7.535},tradSofaPillow={1.45,2.55,4,0.743,1.293,5.482},tradSofaWood={2.075,1.413,4,3.05,2.875,7.16},tradWingFabric={1.925,3.05,2,2.95,4.3,3.379},tradWingCushion={2.252,2.521,2,2.496,1.741,1.887},tradWingWood={2.032,0.551,2,2.985,1.148,3.01},tradChairWood={2.002,2.834,2,2.485,5.673,2.19},tradChairFabric={2.035,2.515,2,1.97,0.53,1.8},tradTableWood={2,2,4,3.2,4,7.4},tradTableBrass={2,4.53,4,0.64,0.98,2.44},tradTableLinen={2,4.89,4,1.3,1.82,6},tradCoffeeWood={2,0.91,2,2.9,1.82,2.9},tradCoffeeBooks={1.807,1.35,2.099,1.386,1.3,1.797},tradCoffeeChina={2.6,2.01,1.5,1,0.38,0.975},tradLampWood={2,0.21,2,1.8,0.42,1.773},tradLampBrass={2,3.695,2,0.52,6.59,0.494},tradLampShade={2,5.975,2,2.5,1.55,2.5},tradCaseWood={1.31,4.01,2,2.02,8.08,3.4},tradCasePanel={1.405,4.025,2,1.81,6.95,2.8},tradCaseBooks={1.175,5.3,1.86,1.15,3.9,2.22},tradCaseBrass={1.52,4.05,2.01,1.84,4.9,2.62},tradRugBase={4,0.07,4,7.4,0.14,7.4},tradRugNavy={4,0.133,4,6.8,0.165,6.8},tradRugCream={4,0.128,4,6.44,0.155,6.44},tradRugGold={4,0.145,4,5.5,0.19,5.5},tradFernStand={2,1.1,2,1.56,2.2,1.56},tradFernUrn={2,2.825,2,1.8,1.25,1.773},tradFernBlue={2,2.79,2,1.84,1.1,1.812},tradFernLeaf={2.012,3.639,1.975,3.477,2.403,3.44},tradBoardWood={1.45,1.75,4,1.902,3.5,7.2},tradBoardPanel={2.445,2.27,4,0.13,2.18,6.8},tradBoardBrass={1.89,3.395,4.161,1.52,3.15,5.117},tradBoardStone={1.45,4.625,4,2.1,2.25,7.4},tradClockWood={1.7,4.175,2,1.6,8.35,1.8},tradClockPanel={2.34,2.95,2,0.22,4.7,1},tradClockFace={2.47,6.75,2,0.08,1.24,1.24},tradClockBrass={2.085,5.46,2,1.05,5.28,1.78}}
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
return count .. " trad parts ready"
