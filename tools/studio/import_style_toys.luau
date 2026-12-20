-- Puts the Blender parts of the toys furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 116636078667965
local DATA = {toysofaFur={1.975,3.76,4,3.55,7.12,7.8},toysofaLight={2.6,4.075,4,2.5,5.95,7.3},toysofaDark={2.19,5.625,4,0.82,1.05,1.63},toysofaBow={1.94,4.25,4,0.68,0.8,2.3},toyblockFace={2,1.26,2,2.76,2.28,2.76},toyblockEdge={2,1.27,2,3,2.54,3},toyblockLetter={2.366,1.55,2,2.269,1.9,1.807},toytrainWood={4,1.425,4,7.4,2.85,7.4},toytrainGrass={4,2.85,4,6.8,1.3,6.8},toytrainTree={4.15,3.575,4.15,3.1,2.05,2.851},toytrainTrack={4,2.627,4,6.3,0.226,6.276},toytrainRed={4,3.375,4,4.497,0.95,5.434},toytrainBlue={4,3.445,4,5.773,1.05,4.932},toytrainYellow={4,3.435,4,6.117,1.03,5.148},toytrainWheel={4,2.9,4,6.245,0.323,5.466},toyhorseRocker={2,0.386,2,3.899,0.873,2.04},toyhorseBody={2.258,2.92,1.994,3.484,5.06,2.16},toyhorseMane={1.528,3.4,2,3.163,4.12,0.713},toyhorseSaddle={2.135,3.435,2,2.07,1.77,1.935},toyhorseEye={3.722,4.365,2,0.636,0.77,1.078},toyjackBox={2,1.3,2,2.8,2.6,2.8},toyjackTrim={1.769,2.638,2.23,3.502,5.277,3.5},toyjackSpring={2,3.316,2,1.18,1.787,1.18},toyjackFace={2,4.9,2,1.9,1.9,1.9},toyjackHat={2,5.267,2,2.646,2.734,3.569},toyjackBell={2.65,3.429,2,1.82,4.962,3.52},toyjackSmile={2.864,4.874,2,0.252,0.612,0.916},toyrobotBody={2,3.2,2,1.8,4,2.3},toyrobotRed={2.15,3.095,2,2.3,6.19,3.52},toyrobotGrey={2.24,3.175,2,1.48,5.35,3.336},toyrobotGlow={2.86,3.875,2,0.2,2.13,1.48},toyrobotKey={0.775,2.4,1.998,0.75,0.875,1.717},toyhouseWall={1.75,4.15,4,2.9,7.7,7.2},toyhouseWhite={1.85,2.55,4,3.5,5.1,7.8},toyhouseRoof={1.8,6.785,4,3.4,3.57,8},toyhouseGlow={0.625,4.1,4.1,0.13,5.6,4.8},toyhouseRed={1.65,1.85,4.05,1.5,3,6.3},toyhouseBlue={1.675,2.425,4.519,1.95,4.15,4.039},toychestWood={1.781,2.545,4,3.439,4.691,7.2},toychestTrim={2.05,1.3,4,3.1,2.6,7.2},toychestStar={2.443,2.127,4,2.355,2.345,4.646},toychestRed={2.1,3.15,3.868,2.1,2.5,6.336},toychestBlue={2.05,3.55,3.5,2.012,1.549,2.4},toynutRed={2,3.325,2,1.9,1.95,2.859},toynutBlue={2,3.85,2,1.7,6.5,1.7},toynutBlack={2,2.985,2,2.5,5.97,2.5},toynutFace={2.088,3.975,2,1.616,3.77,2.855},toynutWhite={2.31,4.37,2,1.42,2.861,1.72},toynutGold={2.075,4.965,2,1.95,5.23,2.8},toyringA={2,0.95,2,3.24,0.84,3.216},toyringB={2,1.77,2,2.9,0.84,2.879},toyringC={2,2.59,2,2.56,0.84,2.541},toyringD={2,3.41,2,2.22,0.84,2.204},toyringE={2,4.23,2,1.88,0.84,1.866},toyringBase={2,2.8,2,3,5.6,2.978},toyduckBody={1.775,2.35,2,3.65,4.7,3.4},toyduckBeak={3.6,3.26,2,0.8,0.52,1.1},toyduckEye={3.32,3.95,2,0.394,0.4,1.434},toyduckShine={3.49,4.03,2,0.14,0.14,1.14},toyrugBase={4,0.045,4,7.6,0.09,7.6},toyrugRoad={3.862,0.09,3.862,6.463,0.08,6.464},toyrugLine={3.862,0.115,3.862,6.703,0.11,6.704},toyrugPond={4.025,0.085,3.975,7.15,0.13,7.05}}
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
return count .. " toys parts ready"
