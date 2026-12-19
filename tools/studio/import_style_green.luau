-- Puts the Blender parts of the green furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 93208242402459
local DATA = {cactusPot={2,0.9,2,2.14,1.8,2.14},cactusBody={2,4.05,2,1.233,5.1,2.98},cactusFlower={2.021,6.25,2.486,0.778,1.18,1.772},cactusFace={2.233,5.651,2,0.733,2.478,0.671},monsteraBasket={2,1.15,2,2.1,2.3,2.1},monsteraWeave={2,1.375,2,2.24,2.05,2.24},monsteraStem={1.995,4.833,1.952,2.287,5.552,2.029},monsteraLeaf={2.032,5.835,1.976,4.819,3.995,4.719},fernstandWood={2,2.121,2,2.16,4.258,2.16},fernstandPot={2,4.9,2,1.6,1.3,1.576},fernstandLeaf={2.012,5.989,1.974,3.576,2.303,3.538},terrariumFrame={1.999,2.31,2,3.058,4.619,3.08},terrariumGlass={2,3.525,2,2.84,2.15,2.84},terrariumSoil={2,2.791,2,2.5,0.882,2.5},terrariumPlant={1.993,3.495,2.002,2.053,1.19,1.99},wickerBody={1.941,3.202,2,3.017,6.404,3.136},wickerTrim={1.955,3.469,2,3.11,6.139,3.137},wickerCushion={2.067,3.071,2,2.567,1.842,2.475},planterbenchWood={2,1.25,3.95,3,2.5,7.7},planterbenchSlats={2,2,4.95,2.94,0.4,5.8},planterbenchSoil={2,2.46,1.1,2.5,0.32,1.5},planterbenchLeaf={2,3.575,1.048,2.5,2.15,1.585},planterbenchFlower={2.063,4.2,1,2.193,1.144,1.274},birdbathStone={2,1.925,2,3,3.85,3},birdbathWater={2,3.67,2,2.6,0.14,2.6},birdbathBird={2.722,4.295,1.25,1.036,0.89,0.6},birdbathBeak={3.085,4.21,1.25,0.63,0.72,0.26},flowersVase={2,0.65,2,1,1.3,0.985},flowersStem={2.006,1.921,2.006,0.925,1.662,0.914},flowersPink={2.3,2.106,1.948,0.7,0.553,0.911},flowersYellow={1.9,2.365,2.083,1,1.05,0.94},flowersRed={1.941,2.427,1.858,0.782,0.811,0.891}}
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
return count .. " green parts ready"
