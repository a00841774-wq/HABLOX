-- Puts the Blender parts of the lodge furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 112222660544757
local DATA = {lodgesofaLog={2.05,2.15,4,3.5,4.3,7.7},lodgesofaEnd={2.097,3.405,4,3.486,1.87,7.58},lodgesofaCushion={2.25,2.65,3.995,3,3.1,6.49},lodgesofaPlaid={2.315,2.7,6.2,3.13,3.2,1.8},lodgesofaStripe={2.68,2.715,6.2,2.46,3.23,1.84},lodgechairWood={1.902,2.591,2,3.194,5.271,3},lodgechairFleece={1.998,3.147,2.037,2.835,3.694,2.398},lodgechairPillow={1.6,2.8,2,0.606,1.206,1.3},lodgestoolBark={2,0.925,2,2.7,1.85,2.659},lodgestoolWood={2,1.87,2,2.4,0.06,2.364},lodgestoolWool={2.008,2.12,2,2.904,0.66,2.852},lodgesledWood={2.015,1.85,3.85,2.53,0.2,6.7},lodgesledRun={2,1,4.013,2.26,1.96,7.425},lodgesledMug={2,2.275,2.705,1.64,0.65,1.65},lodgesledWhite={2,2.305,4.056,1.6,0.71,4.072},lodgesledCookie={2.063,2.1,5.3,1.194,0.12,1.255},lodgefireStone={0.85,4.35,4,1.5,8.1,7},lodgefireRock={1.56,4.243,4,0.52,7.826,6.94},lodgefireWood={1.675,2.475,4,3.25,4.95,7.6},lodgefireDark={0.225,1.825,4,0.25,3.05,4.3},lodgefireFlame={1.35,1.7,4.03,1,1.8,1.825},lodgefireSock={2.46,3.9,4.19,0.32,1.4,5.66},lodgefireFluff={1.43,4.775,3.51,2.46,0.75,6.42},lodgeskiRack={1.01,2.597,2,1.492,5.242,3.6},lodgeskiRed={1.7,3.56,1.05,1,6.92,0.74},lodgeskiBlue={1.7,3.16,2.9,1,6.12,0.9},lodgeskiPole={1.633,2.831,2.425,1.236,5.581,1.549},lodgecarShell={2,3.7,4,3.6,6.6,7.6},lodgecarSeat={1.8,2.15,4,2.4,2.7,6.7},lodgecarMetal={2,8.005,4,0.3,2.011,7.8},lodgecarStripe={2,4.85,4,3.24,4.9,7.4},lodgeiglooSnow={3.314,1.644,4,5.934,3.221,6.185},lodgeiglooIce={3.4,1.51,4,5.84,3.02,5.808},lodgeiglooDoor={6.63,0.808,4,1.76,1.559,2.699},lodgeiglooGlow={5.95,0.57,4,0.1,1.14,1.9},lodgeiglooFlag={3.4,4.25,4.665,0.121,2.3,1.47},lodgebearFur={2.2,2.6,2,2.8,5.2,2.94},lodgebearDark={3.294,2.315,2,0.922,4.31,2.46},lodgebearScarf={2.002,2.56,2,2.583,1.72,2.48},lodgebearFish={3.13,2.35,2.65,0.26,0.7,0.64},lodgepengDark={1.95,2.075,2,1.9,3.65,2.816},lodgepengBelly={2.46,2,2,1.12,3,1.64},lodgepengBeak={2.75,1.604,2,1.3,3.209,1.76},lodgepengEye={2.9,3.1,2,0.234,0.24,0.983},lodgepengHat={1.95,3.975,2,1.84,0.95,1.821},lodgepengPom={1.95,4.125,2,2,1.55,1.98},lodgelampWood={2,2.525,2,2.3,5.05,2.3},lodgelampGlow={2,3.26,2,1.16,1.88,1.131},lodgelampSnow={2,2.65,2,3,5.3,3},lodgelampPine={2.047,2.287,2,3.104,0.485,3.152},lodgecocoaWood={1.95,3.45,4,3.3,6.9,7.6},lodgecocoaRoof={2.05,6.55,3.513,3.644,0.948,6.825},lodgecocoaWhite={2.036,5.1,4.05,3.672,4.2,7.7},lodgecocoaPot={2.147,3.875,2.2,2.195,1.75,1.7},lodgecocoaSign={3.325,1.55,4,0.15,1.6,2.2},lodgecocoaMug={3.42,1.582,4.085,0.08,1.164,0.97},lodgeglobeBase={2,0.7,2,3.5,1.4,3.481},lodgeglobeGold={2,2.95,2,3.24,4.6,3.222},lodgeglobeGlass={2,3.25,2,3.9,3.9,3.9},lodgeglobeSnow={2,3.1,2,2.6,3.2,2.6},lodgeglobeTree={2,3.425,2,1.9,2.35,1.9},lodgeglobeFlakeA={1.859,3.422,2.03,2.621,2.3,2.921},lodgeglobeFlakeB={1.917,3.465,1.886,3.117,2.392,2.529},lodgewoodBark={2,1.82,3.91,3,3.62,7.1},lodgewoodEnd={2,1.82,3.91,3.08,3.493,6.951},lodgewoodRing={3.55,1.82,3.91,0.04,3.14,6.607},lodgewoodSnow={2,2.75,3.91,2.8,2.14,5.8},lodgerugBase={4,0.05,4,7.5,0.1,7.5},lodgerugFlake={4,0.105,4,7.24,0.09,7.24}}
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
return count .. " lodge parts ready"
