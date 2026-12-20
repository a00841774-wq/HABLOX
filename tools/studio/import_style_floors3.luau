-- Puts the Blender parts of the floors3 furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 107225496618317
local DATA = {vwGarBack={-0.175,6.45,2,1.25,15.3,4},vwGarBase={0.2,1.46,2,0.4,2.92,4},vwGarFrame={0.35,8.225,2,0.7,10.35,4},vwGarGlass={0.04,8.4,2,0.08,10,3.8},vwGarIvy={0.435,10.876,1.992,1.018,5.845,4.219},vfGrass={-0.162,0.17,-0.089,3.352,0.34,2.792},vfDaisy={0.112,0.185,-0.1,2.815,0.05,2.603},vfPaving={0,0.035,0,3.8,0.07,3.8},gTreeTrunk={4.002,3.149,3.999,3.917,6.386,3.123},gTreeLeaves={4.05,8.28,4.075,7.3,5.28,5.95},gTreeBloom={4.159,8.725,4.066,7.542,4.742,6.116},gTreeBed={4,0.35,4,6.4,0.7,6.4},gTreeSoil={4,0.53,4,5.24,0.26,5.24},gHedgeBox={2,0.6,4,2.9,1.2,7.7},gHedgeLeaves={2,2.1,4.02,2.4,2.4,7.317},gBedSoil={2,1.2,4,2.2,0.2,7},gBedLeaves={2.049,1.626,3.917,2.857,1.06,7.715},gBedBloomA={1.827,2.461,4.26,2.258,1.053,6.714},gBedBloomB={2,2.377,3.501,2.365,0.958,6.329},gBedStems={1.921,2.109,3.976,2.042,2.018,6.83},gSwingFrame={2,4.25,6,3.6,8.5,12},gSwingSeat={2.2,3.3,6,2.4,2.3,9.04},gSwingRopes={2.2,5.25,6,2.304,5.908,8.92},gSwingCushion={2.3,2.65,6.075,2.3,0.6,8.75},gSwingLeaves={1.979,7.59,6.13,4.305,2.787,11.982},gCartWood={2,4.45,6,2.2,7.1,11.04},gCartTop={2.05,2.175,6,2.7,2.15,11.6},gCartAwningA={2.185,8.356,5.25,3.77,2.087,10.5},gCartAwningB={2.185,8.356,6.75,3.77,2.087,10.5},gCartWheels={3.23,1.1,6,0.3,2.2,9.4},gCartJars={1.9,4,6,1.1,1.5,9.872},gCartFruit={2.225,3.75,6.15,1.41,0.96,1.033},gPondStones={4.011,0.349,4,7.917,0.898,7.929},gPondWater={4,0.11,4,6.4,0.22,6.4},gPondLily={4.176,0.26,4.273,3.735,0.08,3.546},gPondBloom={4.1,0.591,3.9,3.126,0.483,2.326},vsignGardenText={0.45,0.064,-0.015,0.24,1.235,11.288},vsignGardenBoard={0.25,0,0,0.3,2.3,12.8},npcStraw={0,0.76,0,2.3,0.68,2.265},npcStrawBand={0,0.68,0,1.36,0.2,1.339},gFlyWing={0.04,0,0.33,0.76,0.03,0.58},vwGalBack={-0.175,6.45,2,1.25,15.3,4},vwGalPanel={0.2,1.65,2,0.4,3.3,4},vwGalRail={0.175,12.65,2,0.35,0.9,4},gFrameGold={0.37,7.405,4,0.74,6.89,7.847},gFrameBack={0.08,7.25,4,0.16,5.5,6.8},gFrameLamp={0.767,11.335,4,1.167,0.65,2.2},gFramePlaque={0.1,3.675,4,0.2,0.45,2},gRoundBase={4,0.515,4,6.6,1.17,6.6},gRoundSeat={4,1.7,4,6.542,1.5,6.503},gRoundBack={4,2.85,4,2.9,3.7,2.9},gRoundVase={4,5.225,4,1.24,1.15,1.209},gRoundPlant={3.987,6.622,3.94,2.609,1.993,2.509},gPedestal={2,1.975,2,2.5,3.95,2.5},gStatueKnot={2.106,5.145,2,2.356,2.39,2.462},gStatueCat={1.94,5.775,2.252,2.36,3.75,1.777},vsignGalleryText={0.2,0.07,-0.083,0.28,1.35,7.734},vwCinBack={-0.175,6.45,2,1.25,15.3,4},vwCinDrape={0.17,6.4,2,0.4,11.6,4},vwCinGold={0.31,6.5,2,0.62,13,4},cLampGlow={0.5,8.3,2,1.24,1.4,1.24},cLampGold={0.5,8.15,2,0.8,2.3,1.36},cScreenFrame={1.8,6.55,16,3.2,13.1,31.6},cScreenCloth={0.425,7.8,16,0.25,9.8,24.4},cScreenCurtain={1.15,7.3,16,0.9,12.6,32},cScreenFringe={1.05,8.717,16,1.56,7.733,32.231},cSeatBody={1.9,1.55,2,2.8,3.1,3.7},cSeatCushion={1.85,3.3,2,3.3,4.2,2.683},cSeatGold={1.625,4.275,2,2.69,2.45,3.7},cProjStand={2,1.663,2,2.528,3.374,2.528},cProjBody={2.375,4.225,2,2.95,1.75,1.6},cProjReels={1.95,6.15,2,3.5,1.873,0.6},cProjLens={3.9,4.3,2,0.14,0.72,0.72},cPosterFrame={0.225,6.7,2,0.45,5.4,3.4},cPosterSheet={0.45,6.7,2,0.1,4.6,2.6},cPosterBulbs={0.48,6.7,2,0.24,5.24,3.24},cPosterMoon={0.53,7.8,2.5,0.06,1.5,1.5},cPosterTown={0.54,5.95,1.975,0.08,3,2.45},cPosterCat={0.54,6.35,2,0.08,2.1,2.1},cSnackBody={1.95,1.5,6,2.1,3,11.4},cSnackStripes={3.015,1.525,5.775,0.13,2.65,10.15},cSnackTop={2,5.475,6,2.6,5.05,11.8},cSnackGlass={2,5.375,6,2,4.05,5},cSnackCorn={1.991,4.171,6,2.007,2.543,4.519},cSnackSign={3.12,7.735,6.002,0.14,0.698,4.327},cSnackTubs={2.1,3.75,6.05,0.92,0.9,10.42},cSnackTubCorn={2.115,4.373,6.059,0.929,0.736,10.267},dTubPaper={0,-0.125,0,1.04,0.95,1.04},dTubStripes={0,-0.12,0,1.178,0.944,1.178},dTubCorn={-0.011,0.469,0.019,1.041,0.676,0.927},vsignCinemaText={0.75,0.074,-0.064,0.24,1.428,7.304},vsignCinemaBoard={0.49,0,0,0.38,2.7,9.2},vsignCinemaBulbs={0.7,0,0,0.26,2.56,8.86},vwRoofBrick={-0.4,0.7,2,0.8,3.8,4},vwRoofCap={-0.375,2.8,2,1.25,0.4,4},vwRoofLight={0.08,2.475,2,0.12,0.15,4},rHut={-2.125,4,2,4.95,10.4,5.4},rHutRoof={-2.1,9.9,2,6,1.6,6.4},rSignFrame={0.141,9.195,2,1.619,18.409,3.4},rSignText={1.05,10.923,2,0.24,13.496,2.457},rSignLine={1.02,10.9,2,0.14,14.121,3.14},rFireBowl={4,0.9,4,5.4,1.8,5.4},rFireStones={4.107,1.5,3.937,3.958,0.42,3.649},rFireRed={4.374,3.317,3.941,2.908,3.634,3.711},rFireGold={4.137,2.744,3.988,2.622,2.488,2.305},rLoungeWood={2,0.75,4,2.84,1.5,6.8},rLoungePad={2,2.745,3.843,2.5,2.69,7.09},rLoungeBack={2,2.472,1.525,2.72,2.396,2.479},rStringPosts={2,4.45,4,1.4,8.9,8.132},rStringWire={2.005,7.695,4,0.09,1.684,6.861},rStringBulbs={2,7.05,4,0.48,1.38,5.556},rScopeLegs={2.014,2.184,1.714,2.291,4.432,2.038},rScopeTube={2.069,4.874,2,3.114,1.755,0.741},rScopeBrass={2.006,4.911,2,3.67,1.979,0.897},rPlanter={2,0.95,4,2.4,1.9,7.4},rPlanterGrass={1.99,3.474,3.92,2.562,3.447,6.766},sTowerA={0,42,0,16.7,84,16.7},sTowerALit={0,33.25,0,16.1,64.1,16.1},sTowerB={0,26.1,0,12.7,52.2,20.7},sTowerBLit={0,25.85,0,12.1,49.3,20.1},sTowerC={0,20.1,0,18.7,40.2,18.7},sTowerCLit={0,19.25,0,18.1,36.1,18.1},sTowerD={0,43,0,10.7,86,10.7},sTowerDLit={0,36.65,0,10.1,70.9,10.1},vsignRoofText={0.3,0.061,-0.051,0.24,1.2,7.541}}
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
return count .. " floors3 parts ready"
