-- Puts the Blender parts of the floors2 furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 72059139706439
local DATA = {vwArcBack={-0.175,6.45,2,1.25,15.3,4},vwArcPanel={0.175,1.95,2,0.35,3.9,4},vwArcStepA={0.11,5.25,2,0.22,1.5,4},vwArcStepB={0.09,5.725,2,0.18,1.25,4},vwArcLine={0.15,13.35,2,0.3,0.2,4},vwArcCat={0.08,9.64,2,0.16,2.52,2.52},vwArcStar={0.08,9.64,2,0.16,2.52,2.52},vfArcA={0.016,0.015,0.019,2.965,0.03,2.441},vfArcB={0.549,0.015,0.65,0.862,0.03,1.872},vfArcC={0.19,0.015,0.042,2.86,0.03,2.946},vcabBody={1.85,4.025,2,2.9,7.75,2.9},vcabSides={1.95,4,2,3.2,8,3.4},vcabScreen={2.18,5.33,2,0.56,2.06,2.3},vcabGlow={2.932,3.975,2,0.463,7.75,3.18},vcabStick={3,4.118,2.85,0.38,0.845,0.37},vcabButtons={2.95,2.775,1.684,0.34,2.35,1.612},vcabTower={2.9,7.449,1.972,0.14,0.597,2.867},vcabTowerArt={2.249,5.37,2.06,0.473,1.74,1.18},vbeatBody={1.45,4.8,4,2.3,9.6,7.7},vbeatScreen={1.99,6.3,4,0.38,3.4,4.4},vbeatCones={2.25,3.56,4,0.3,4.88,7.445},vbeatNeon={2.513,3.155,4,0.433,5.91,7.68},vbeatSign={2.46,9.1,3.967,0.18,0.909,2.906},vbeatPad={5.4,1.565,4,4.8,3.129,5.4},vbeatArrowsA={5.2,0.38,4,3.7,0.1,1.2},vbeatArrowsB={5.2,0.38,4,1.2,0.1,4},vbagsBody={1.8,3.5,4,3,7,7.2},vbagsTrim={1.825,3.65,4,3.25,7.3,7.58},vbagsHoles={2.05,3.067,4,2.02,0.434,5.697},vbagsCasesA={2.05,3.367,3.2,1.5,0.934,4},vbagsCasesB={2.05,3.367,4,1.5,0.934,5.6},vbagsStraps={2.05,3.462,4,1.54,1.123,5.34},vbagsSign={1,5.643,4,0.18,0.85,5.491},vprizeBody={1.95,1.6,8,2.5,3.2,15.8},vprizeGlass={2.99,1.7,8,0.08,2.4,15},vprizeNeon={3.16,1.53,8,0.16,2.66,15.6},vplushShelf={0.65,8,8,1.3,5.2,15.6},vplushA={0.645,8.37,7.05,0.89,4.26,12.54},vplushB={0.645,8.37,8.025,0.89,4.26,14.49},vplushC={0.645,8.37,9,0.89,4.26,12.54},vplushFaces={1.045,8.595,8.025,0.13,2.83,14.07},vcatBody={0.025,0.02,0,0.89,1.66,0.84},vcatFace={0.425,0.245,0,0.13,0.23,0.42},vbagCase={0,-0.05,0,0.7,1.1,1.5},vbagTrim={0,0.119,0,0.76,1.479,1.02},vgumBase={2,3.15,2,1.9,6.3,1.871},vgumGlass={2,4.75,2,2.4,2.4,2.4},vgumBallsA={1.984,4.338,2.071,1.611,1.176,1.267},vgumBallsB={2.106,4.259,2.095,1.58,1,1.122},vgumBallsC={1.98,4.323,2.173,1.522,1.082,1.458},vgumMetal={2.9,2.95,2,0.4,0.7,0.7},vscoreFrame={0.25,7.8,6,0.5,8.4,11.6},vscoreBulbs={0.52,7.8,6,0.3,8.14,11.3},vscoreGlass={0.54,7.8,6,0.12,7.2,10.3},vsignArcadeText={0.35,0.082,0.052,0.24,1.582,8.56},vsignArcadeFrame={0.2,0.1,0,0.2,3.1,10},npcCap={0.245,0.63,0,1.81,0.7,1.305}}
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
return count .. " floors2 parts ready"
