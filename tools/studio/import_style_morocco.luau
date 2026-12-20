-- Puts the Blender parts of the morocco furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 81032683925452
local DATA = {marosofaBase={2,0.45,4,3.4,0.9,7.4},marosofaGold={2.005,0.575,4,3.51,0.75,7.5},marosofaSeat={2.05,1.6,4,3.4,1.4,7.4},marosofaBack={0.775,3.25,4.01,1.167,2.528,7.22},marosofaPillowA={2.095,3,3.984,1.97,1.517,6.767},marosofaPillowB={2.123,2.95,4.72,1.965,1.417,4.039},maropoufLeather={2,1.025,2,3.3,2.05,3.3},maropoufStitch={2,1.221,1.996,3.446,1.759,3.441},maroteaWood={2,0.875,2,2.29,1.898,2.29},maroteaBrass={2,2.62,2,3.56,1.8,3.56},maroteaStar={2,1.825,2,2.5,0.05,2.5},maroteaGlass={2.025,2.085,2.725,1.87,0.47,0.87},marolampBrass={2,4.149,2.069,2.2,8.297,3.855},marolampGlowA={2,5.58,0.75,1.026,0.865,1.026},marolampGlowB={2,4.881,3.25,1.242,1.046,1.242},marolampGlowC={2,3.429,2,0.918,0.773,0.918},maroarchWall={2,4.7,4,1,9.4,7.3},maroarchTrim={2.04,5.15,4,1.28,10.3,7.5},maroarchTileA={2.53,4.62,4,0.1,8.46,7.1},maroarchTileB={2.605,4.582,4,0.07,7.979,6.543},maroscreenWood={2.275,3.725,3.98,0.63,7.45,7.46},maroscreenPanel={2.275,1.125,3.99,0.51,1.35,7.08},maroscreenGold={2.275,4.165,3.98,0.662,7.09,6.4},marofountWall={4,1.95,4,7.2,3.9,7.2},marofountRim={4,1.44,4,7.32,0.24,7.32},marofountTileA={4,0.84,4,6.709,0.72,6.709},marofountWater={4,2.797,4,6,3.406,6},marofountPetal={3.884,1.15,4.62,4.077,0.1,4.019},marochairWood={2,3.675,2,3,7.35,3.04},marochairCushion={1.98,3.8,2,2.84,3.6,2.7},marochairGold={1.987,4.3,2,3.066,5.1,3.015},marorollBasket={2,1.193,2,3.24,2.386,3.24},marorollA={1.228,2.718,1.328,1.378,4.676,1.378},marorollB={2.736,2.417,1.225,1.266,4.078,1.343},marorollC={2.101,2.981,2.904,1.001,5.17,1.501},marorollStripe={1.954,3.963,2.107,2.812,2.559,3.076},marocamelBody={2.445,3.022,2,3.809,6.045,1.6},marocamelSaddle={2.21,3.85,2,2.26,3,1.9},marocamelGold={1.563,3.365,2,2.173,3.43,2.208},marocamelFace={4.025,5.535,2,0.69,0.37,0.76},marorugBase={4,0.05,4,7.3,0.1,7.4},marorugStar={4,0.1,4,6.8,0.1,6.8},marorugGold={3.98,0.09,4,6.96,0.18,7.84},marotreePot={2,1.075,2,3.1,2.15,3.1},marotreeTile={2.022,1.12,2,2.817,0.805,2.853},marotreeTrunk={1.95,3.754,1.955,1.766,3.985,1.562},marotreeLeaf={1.92,6.399,1.93,3.975,2.543,3.709},marotreeFruit={2.545,6.327,1.874,2.078,2.174,2.999}}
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
return count .. " morocco parts ready"
