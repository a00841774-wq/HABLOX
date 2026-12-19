-- Puts the Blender parts of the partybase furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 79087899677993
local DATA = {arcadeBody={2.2,5,2,3.28,10,2.76},arcadeTrim={2.2,5.03,2,3.4,10.06,3.04},arcadeScreen={2.865,6.775,2,0.23,2.45,2.1},arcadeMarquee={3.32,9.25,2,0.08,1.1,2.3},arcadeStick={3.41,5.41,1.732,0.36,0.82,1.203},arcadeButtons={3.45,3.74,2.127,0.26,2.88,2.094},arcadeDark={2,4.08,2,3,8.16,2.88},balloonsWeight={2,0.31,2,0.9,0.62,0.9},balloonsStrings={2.05,3.625,2.1,1.236,6.155,0.936},balloonsRed={1.8,6.044,1.75,1.64,2.048,1.64},balloonsYellow={2.65,7.244,1.65,1.64,2.048,1.64},balloonsBlue={1.45,7.644,2.55,1.64,2.048,1.64},barBody={2,1.91,4,2.4,3.82,7.84},barSlats={2.01,1.75,4,2.58,3.5,7.96},barNeon={3.34,2.073,4,0.18,3.261,7.3},barTop={2.04,4.01,4,3.06,0.38,8},barRail={3.535,1,4,0.47,0.121,7.2},beanbagBody={2,0.805,2,3.1,1.61,3.1},beanbagBack={1.25,1.9,2,1.771,2.386,2.726},dancefloorFrame={4,0.12,4,8,0.24,8},dancefloorA={2.04,0.22,2.04,3.68,0.16,3.68},dancefloorB={5.96,0.22,2.04,3.68,0.16,3.68},dancefloorC={2.04,0.22,5.96,3.68,0.16,3.68},dancefloorD={5.96,0.22,5.96,3.68,0.16,3.68},dicePedestal={2,1,2,2.1,2,2.068},diceCube={2,2.6,2,1.2,1.2,1.2},diceDots={2.127,2.6,2,0.975,0.74,1.23},dicePips1={2,3.212,2,0.3,0.025,0.285},dicePips2={2,3.212,2,0.8,0.025,0.79},dicePips3={2,3.212,2,0.8,0.025,0.79},dicePips4={2,3.212,2,0.8,0.025,0.79},dicePips5={2,3.212,2,0.8,0.025,0.79},dicePips6={2,3.212,2,0.8,0.025,0.79},djdeckBody={2.03,1.71,4,2.46,3.42,7.68},djdeckEq={3.3,1.75,3.98,0.12,2.5,6.86},djdeckTop={2.04,3.704,4,2.96,0.609,8},djdeckPlatters={2,3.881,4,1.96,0.162,6.94},djdeckCyan={1.99,4.035,2.33,0.78,0.17,2.18},djdeckPink={1.99,4.035,5.67,0.78,0.17,2.18},djdeckMixer={2.35,4.222,4,1.9,0.843,1.7},fountainStone={4,2.65,4,7.56,5.3,7.56},fountainWater={4,2.425,4,6.52,2.849,6.52},fountainGold={4,3.615,4,7.68,5.19,7.68},gametableBase={4,1.2,4,2.6,2.4,2.561},gametableTop={4,2.7,4,6.4,0.6,6.4},gametableBoard={4,3.06,4,5.44,0.12,5.44},gametableLines={4,3.145,4,5.2,0.05,5.2},gametableCross={2.24,3.31,2.24,1.133,0.38,1.133},gametableRing={2.24,3.32,2.24,1.28,0.38,1.28},giftboxBox={2,0.925,2,2.56,1.85,2.56},giftboxLid={2,2.1,2,2.88,0.6,2.88},giftboxRibbon={2,1.452,2,2.96,2.905,2.96},giftboxGlow={2.011,2.46,2.012,1.927,0.2,1.876},glowtubeBase={2,4.2,2,1.64,8.4,1.64},glowtubeTube={2,4.225,2,0.74,7.45,0.74},hotelsignFrame={2,3.6,4,1.6,7.2,7.2},hotelsignPosts={2.175,3.635,4,0.63,6.57,6.621},hotelsignLetters={2.48,5.25,4.15,0.2,2.073,6.1},hotelsignO={2.48,5.25,5.35,0.2,2.072,1.1},hotelsignBorder={2.42,5.2,4,0.12,3.664,6.92},jukeboxBody={1.93,3.6,2,2.82,7.2,3},jukeboxGold={3.3,3.738,2,0.26,6.875,2.78},jukeboxGlow={3.29,4.8,2,0.06,3.2,1.6},jukeboxStrip={3.3,4.915,2,0.14,3.831,2.18},jukeboxGrille={3.295,2.875,2,0.11,4.55,2.2},luggageDeck={2,0.62,2,3.04,0.4,2.88},luggageWheels={2,0.3,2,2.8,0.591,2.74},luggageBrass={2,4.69,2,2.89,7.78,2.75},luggageBrown={2,1.81,1.55,2.3,1.98,1.4},luggageTeal={2.025,1.61,2.8,1.95,1.58,0.8},luggagePurple={2,3.45,1.525,1.8,1.3,1.135},luggageStraps={2,2.63,2.102,1.8,3.62,2.563},punchBowl={2,0.875,2,2.4,1.75,2.376},punchDrink={2,1.185,2,2.1,0.67,2.079},punchFruit={2.053,1.55,2.028,1.386,0.24,1.296},punchCups={3.15,0.36,1.85,1.04,0.72,2.214},punchLadle={1.914,1.929,2.733,1.196,1.198,1.09},sidetableBase={2,1.06,2,1.76,2.12,1.76},sidetableTop={2,2.25,2,2.5,0.3,2.5},speakerBox={1.96,2.6,2,2.8,5.2,2.88},speakerCones={3.43,2.75,2,0.18,4.3,2.1},speakerCaps={3.429,2.6,2,0.222,4.72,2.399},stoolMetal={2,1.21,2,1.64,2.42,1.64},stoolSeat={2,2.72,2,1.96,0.64,1.96},teleporterFrame={2,4.5,2,3.54,9,3.54},teleporterPad={2,4.35,2,3.5,8.1,3.5},teleporterBeam={2,4.25,2,2.4,7.7,2.4},throneGold={2,5.56,2,3.2,11.28,3.26},throneSeat={2,4.4,2,2.72,7.6,2.4},throneCushion={2.25,2.55,2,2.3,0.8,2.32},throneOrbs={3.1,4.75,2,0.6,0.6,3.351},throneGem={1.035,8.03,2,0.99,7.84,0.52},trophyBase={2,0.4,2,2.08,0.8,2.08},trophyPlinth={2,1,2,1.6,0.4,1.6},trophyCup={2,2.775,2,2.12,5.05,3.255},trophyGem={2,5.575,2,0.84,0.75,0.728},tvStand={1.922,0.782,4,2.277,1.636,6.4},tvPanel={1.8,3.8,4,1,4.4,7.04},tvScreen={2.02,4,4,0.08,3.44,6.56},tvKnobs={2.591,1.476,4.841,1.205,1.418,5.152},vendingBody={1.96,4.6,2,2.96,9.2,3.2},vendingDark={2.09,4.025,2,3.3,8.05,3.28},vendingCansA={3.6,5.4,1.76,0.3,4.2,1.82},vendingCansB={3.6,5.4,1.76,0.3,4.2,1.82},vendingGlass={3.78,5.6,1.75,0.04,4.9,2},vendingLight={3.47,8.625,2,0.1,0.65,2.6},vendingPanel={3.62,5.6,2.055,0.4,4.98,2.69},welcomematBorder={2,0.05,2,3.64,0.1,2.72},welcomematField={2,0.13,2,2.88,0.06,2.24},welcomematEmblem={2,0.172,2,2.54,0.025,1.94}}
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
return count .. " partybase parts ready"
