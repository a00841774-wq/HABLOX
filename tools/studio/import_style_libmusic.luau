-- Puts the Blender parts of the libmusic furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 88438391015559
local DATA = {readingchairLegs={2,0.425,2,2.5,0.85,2.6},readingchairBody={1.844,3.843,2,3.191,6.086,3.272},readingchairCushion={2.31,2.255,2,2.22,0.61,2.04},readingchairStuds={2.06,4.16,2,1.8,2.44,3.404},globeStand={2,1.4,2,1.76,2.8,1.76},globeBrass={2,4.483,2.517,0.8,3.466,2.314},globeSea={2,4.55,2,3,3,3},globeLand={2.035,4.645,1.869,2.889,2.341,2.777},bankerlampBrass={2,1.16,2,1.4,2.32,2.308},bankerlampShade={2,2.225,2,1.1,0.75,2.1},bankerlampGlow={2,1.83,2,0.76,0.14,1.7},writingdeskDark={2,1.41,4,3.04,2.82,7.36},writingdeskTop={2,2.7,4,3.2,0.8,7.52},writingdeskBlotter={2.1,3.12,4,2.2,0.08,5.2},writingdeskBrass={2.339,3.005,4,2.701,1.19,5.234},writingdeskPaper={1.842,3.9,4.821,2.34,1.48,3.806},writingdeskInk={1.924,3.33,4.761,1.548,0.34,2.954},bookstackRed={2,0.3,2,2.08,0.6,2.4},bookstackNavy={2.04,0.86,2.04,1.84,0.52,2},bookstackGreen={1.84,1.4,2.28,1.92,0.56,2.16},bookstackYellow={2,1.9,2.16,1.44,0.44,1.6},bookstackPages={1.98,1.06,2.08,2,1.96,2.44},bookstackCup={2,2.375,2.171,0.92,0.51,0.961},bookstackTea={2.425,1.44,1.794,1.35,2.28,1.188},ladderFrame={1.524,3.989,2,2.221,8.021,3},ladderShelves={1.425,3.7,2,2.05,6.6,2.9},ladderBooksRed={1.25,4.14,1.61,1.3,7,1.62},ladderBooksNavy={1.25,3.14,1.4,1.3,5,1.2},ladderBooksGreen={1.25,3.32,1.4,1.3,5.36,1.2},ladderPot={1.08,5,2.772,1.04,4.72,0.904},ladderLeaf={0.922,7.389,2.899,1.056,0.277,1.082},pianoBody={1.8,3.15,4,2.8,6.3,7.68},pianoWhite={2.62,3.08,4,1.08,0.16,6.856},pianoBlack={2.415,3.23,4,0.67,0.14,6.487},pianoSheet={2.12,4.6,4,0.207,1.194,2.6},pianoBrass={2.265,2.91,4,0.57,5.62,5.68},pianostoolFrame={2,1.06,2,2.2,2.12,2.5},pianostoolCushion={2,2.305,2,2.16,0.51,2.46},drumkitRug={4,0.05,4,6.6,0.1,6.6},drumkitShells={3.475,2.125,4.048,3.85,3.95,6.571},drumkitHeads={3.527,2.22,4.042,3.807,3.84,6.44},drumkitMetal={3.559,2.745,3.932,5.318,5.35,7.247},drumkitCymbals={3.625,4.32,4.025,5.75,2.24,7.95},drumkitStool={1.3,2.075,4,1.48,0.45,1.48},guitarstandFrame={2.038,1.651,2,1.796,3.413,1.729},guitarstandBody={1.84,2.25,2,0.44,3.2,2.089},guitarstandNeck={1.96,4.3,2,0.36,6.1,0.8},guitarstandStrings={1.974,4.305,2,0.252,5.91,0.699},recordplayerLegs={2,1.025,2,2.655,2.079,2.679},recordplayerCase={2,2.5,2,2.72,1,2.72},recordplayerCloth={3.37,2.5,2,0.1,0.6,2.1},recordplayerDisc={1.85,3.056,1.85,1.96,0.112,1.94},recordplayerLabel={1.85,3.112,1.85,0.68,0.025,0.663},recordplayerArm={2.485,3.19,1.926,1.35,0.38,2.152},recordplayerLight={3,3.03,1.7,0.16,0.16,0.139},recordplayerSleevesA={1.89,1.5,2,1.382,1.001,1.8},recordplayerSleevesB={1.89,1.5,2,0.782,1.001,1.8},musicstandFrame={1.73,2.975,2,1.731,6.014,2.5},musicstandSheets={2.125,5.1,2,0.32,1.376,2.04}}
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
return count .. " libmusic parts ready"
