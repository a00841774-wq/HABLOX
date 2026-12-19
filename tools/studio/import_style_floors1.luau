-- Puts the Blender parts of the floors1 furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 129437008902762
local DATA = {vwDanceBack={-0.175,6.45,2,1.25,15.3,4},vwDancePads={0.135,2.7,2,0.57,4.4,3.94},vwDanceStuds={0.275,9.4,2,0.55,8,4},vwDanceNeon={0.11,5.13,2,0.22,0.22,4},vwDanceNeonTop={0.15,13.35,2,0.3,0.2,4},vstageFrame={1.6,6.868,16,2,13.737,32},vstageScreen={0.4,6.1,16,0.6,11,26},vstageBorder={0.525,6.1,16,0.65,11.34,26.44},vstageBar={0.81,5.83,4.375,0.22,9.66,1.25},vstageLamps={1.859,11.677,16,1.593,2.047,23},vstageLenses={2.106,11.079,16,0.745,0.564,22.458},vboothBody={1.975,1.75,8,2.55,3.5,15.8},vboothFacets={3.155,1.875,8,0.55,2.65,15},vboothNeon={3.04,1.89,8,0.48,3.06,15.6},vboothTop={1.9,3.725,8,2.8,0.55,16},vboothMetal={1.85,4.37,9.953,1.5,1.141,9.095},vboothRecords={1.85,4.05,8,1.64,0.1,7.623},vboothLabels={1.903,4.45,9.539,0.666,0.791,9.623},vspeakerBox={1.8,5.1,2,2.6,10.2,3.3},vspeakerCones={2.93,5.325,2,0.5,8.75,2.659},vspeakerRings={3.07,4.075,2,0.239,6.55,3},vmirrorBall={0,0,0,3.382,3.399,3.365},vmirrorCore={0,5.18,0,3.28,13.64,3.23},vropePosts={2,1.895,4,1.24,3.79,7.809},vropeRope={2,2.487,4,0.32,1.395,6.473},vseatBase={1.7,2.05,6,3.2,4.1,11.9},vseatCushion={2.1,1.985,5.99,2.8,1.27,10.404},vseatBack={0.6,3.873,6,1.1,5.347,10.56},vseatTrim={1.84,2.105,6,3.08,4.209,11.7},vseatGlow={3.33,0.27,6,0.14,0.14,10.4},vtableBase={2,1.755,2,3.18,3.511,3.18},vtableTop={2,3.425,2,3.04,0.25,3.04},vtableLamp={2,4.175,2,0.72,0.85,0.702},vtableStand={2,3.65,2,0.68,0.2,0.663},vwJuiceBack={-0.4,6.4,2,0.8,15.2,4},vwJuiceWood={0.15,7.05,2,0.7,14.1,4},vwJuiceBrass={0.15,8.835,2,0.3,8.43,4},vsconceBrass={0.555,7.4,2,1.07,0.8,0.78},vsconceGlobe={0.75,8.05,2,1.1,1.1,1.072},vbarBody={1.9,1.95,10,2,3.9,19.6},vbarFlutes={1.975,1.8,10,2.35,3.6,19.8},vbarTop={2.125,4.075,10,3.25,0.35,20},vbarBrass={2.37,3.3,10,2.44,4.956,19.8},vbarKnobs={1.7,6.1,10,0.32,0.64,1.92},vbarGlass={2,5.19,9.989,1.48,1.86,14.68},vbarCake={2,5.18,16.6,1.24,0.44,1.24},vbarStraws={2.1,5.249,3.004,0.924,1.813,0.92},vbarFruit={2.1,4.95,6.025,1.26,1.06,1.51},vbarBowl={2.1,4.525,6,1.96,0.55,1.93},vshelfFrame={0.99,5.75,10,1.98,11.5,20},vshelfTop={1.075,6.13,10,2.15,5.5,20.1},vshelfLight={0.35,8.6,10,0.2,4.92,19},vshelfJarsA={0.75,8.255,9.275,0.84,3.55,17.49},vshelfJarsB={0.75,8.255,9.81,0.84,3.55,18.52},vshelfJarsC={0.75,8.255,10.325,0.84,3.55,17.45},vshelfLids={0.75,9,9.8,0.68,2.44,18.38},vshelfCups={0.8,6.89,9.975,0.68,0.82,5.397},vshelfMachine={1.185,4.925,9.95,1.97,2.61,16.5},vgrandBody={4.35,2.125,4,7.1,3.75,7.4},vgrandLid={4.045,6.231,4.784,6.565,4.463,5.657},vgrandBrass={4.328,3.509,4.024,6.144,7.019,6.16},vgrandStrings={4.202,4.1,4,4.01,0.05,6.049},vgrandKeys={7.375,2.975,4,0.85,0.25,6.3},vgrandSharps={7.2,3.15,4.02,0.5,0.1,6.04},vgrandSheet={6.325,4.8,4,0.47,1.38,2.6},vsignDanceText={0.75,0.094,-0.076,0.22,1.813,15.183},vsignDanceFrame={0.39,0,0,0.78,3.739,17.8},vsignJuiceText={0.75,-0.117,-0.814,0.22,1.727,12.806},vsignJuiceGlass={0.7,0.387,8.588,0.2,3.46,1.675},vsignJuiceFruit={0.75,1,9.349,0.18,1.396,1.418},dShakeGlass={0,-0.175,0,0.84,1.35,0.819},dShakeFill={0,0.02,0,0.74,0.88,0.721},dShakeCream={0,0.725,0,0.72,0.63,0.72},dShakeCherry={0.02,1.08,0,0.24,0.24,0.228},dShakeStraw={-0.108,0.523,0.249,0.203,1.459,0.398},dFizzGlass={0,-0.05,0,0.72,1.6,0.702},dFizzLow={0,-0.455,0,0.5,0.61,0.487},dFizzHigh={0,0.2,0,0.6,0.7,0.585},dFizzSlice={0,0.78,0.36,0.1,0.54,0.54},dMugCup={0,-0.05,-0.161,0.8,0.8,1.122},dMugFoam={0,0.25,0,0.66,0.22,0.647},npcPhonesBand={0,0.528,0,0.18,0.883,1.618},npcPhonesCups={0,0,0,0.68,0.663,1.76},npcShades={0.359,0.15,0,0.642,0.3,1.397},npcApron={0.062,-0.149,0,1.155,2.302,1.24},npcBow={0.59,0.7,0,0.18,0.28,0.709},npcDinerHat={0,0.74,0,0.84,0.48,1.194},npcDinerBand={0,0.59,0,0.94,0.22,1.294}}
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
return count .. " floors1 parts ready"
