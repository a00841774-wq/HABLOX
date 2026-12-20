-- Puts the Blender parts of the movie furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 89128766228915
local DATA = {vsignStageText={0.75,0.086,-0.049,0.22,1.659,15.198},movsofaRed={1.975,3.45,4,3.25,4.7,6.1},movsofaDark={1.975,1.7,4,3.25,3,7.48},movsofaGold={2,3.17,4,2.6,0.22,7.16},movsofaCup={2.2,3.579,4,1.82,1.358,0.62},movchairWood={2.075,2.8,2,2.75,5.6,3.34},movchairCloth={2.015,3.9,2,2.47,3.2,3.2},movchairStar={1.08,4.832,2,0.2,0.995,1.046},movtubRed={2,0.947,2,2.746,2.006,2.746},movtubCream={2,0.997,2,2.92,2.106,2.92},movtubCorn={2,2.13,2,2.76,0.86,2.705},movreelSteel={2,1.18,2,3.7,2.36,3.7},movreelFilm={2.005,1.41,2.099,2.934,2.02,2.838},movscreenGold={0.89,4.35,4,1.22,8.7,7.7},movscreenBoard={0.49,4.8,4,0.14,6.2,6.8},movscreenPicture={0.57,4.35,4,0.14,4.5,5},movscreenCurtain={0.93,4.197,4,0.64,7.506,6.98},movscreenTrim={0.984,5.585,4,0.632,3.643,7.127},movboothRed={1.9,3.3,4,2.8,6,7},movboothGold={2.07,4.55,4,3.34,9.1,7.3},movboothCream={2.1,6.825,4,3.4,2.45,7.3},movboothStripe={2.1,6.15,4,3.4,1.1,5.214},movboothText={3.52,7.297,4.007,0.16,0.927,4.829},movboothBulb={3.52,7.25,4,0.2,1.5,5.4},movcamDark={2.4,2.728,1.994,2.8,5.345,2.742},movcamReel={1.975,6.15,2.01,3.45,1.9,0.58},movcamFilm={1.993,6.132,2.01,3.144,1.594,0.68},movcamGold={1.426,4.466,2.392,2.547,1.487,0.96},movcamLens={3.62,4.6,2,0.14,0.88,0.867},movlightDark={2.333,3.387,1.994,2.251,6.736,2.57},movlightFlap={3.175,5.986,2,0.789,1.972,2.727},movlightGlow={2.532,5.74,2,0.466,1.641,1.663},movclapDark={1.6,2.938,2,1.8,5.877,3.4},movclapWhite={1.835,3.782,1.99,0.11,4.064,3.08},movclapGold={1.85,2.587,2.559,0.4,4.065,2.163},movropeGold={2,1.9,4,1.5,3.8,7.9},movropeRed={2,2.357,4,0.44,1.633,6.034},movstarGold={2.2,3.625,2,2,5.75,2.853},movstarDark={2,1.025,2,2.6,2.05,2.6},movcandyRed={2,1.35,2,2.8,2.3,3.2},movcandyCream={2.01,1.35,2,3.02,2.7,3.4},movcandyGlass={2,3.45,2,2.84,1.5,3.523},movcandyGold={2,4.48,2,2.48,0.6,3.18},movcandyPink={1.4,3.35,1.05,1.3,1.2,1.259},movcandyBlue={1.4,3.35,2.95,1.3,1.2,1.259},movcandyYellow={2.6,3.35,2,1.3,1.2,1.259},movrugRed={4,0.06,4,7.8,0.12,7.8},movrugGold={4,0.14,4,7.1,0.12,7.1},movrugPink={4.143,0.2,4,2.713,0.08,2.853}}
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
return count .. " movie parts ready"
