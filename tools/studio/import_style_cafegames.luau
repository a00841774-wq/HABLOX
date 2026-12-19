-- Puts the Blender parts of the cafegames furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 115287519111656
local DATA = {espressoCounter={2,1.6,2,3.16,3.2,3.36},espressoTop={2,3.35,2,3.36,0.3,3.52},espressoMachine={2.015,4.45,2.072,2.33,1.9,2.145},espressoRed={1.68,4.79,2,1.8,1.78,2.16},espressoBlack={2.928,4.35,2.18,0.857,1.7,1.961},espressoCups={1.975,4.89,2.067,1.95,2.38,1.514},espressoLight={1.72,4.67,2.964,1.68,1.08,0.233},pastryBase={2.03,1.4,4,2.86,2.8,7.36},pastryTrim={2,1.55,4,3.04,3.1,7.6},pastryTray={1.97,3.35,4,2.7,0.5,7.2},pastryBrass={2,4.185,4,2.98,2.17,7.511},pastryGlass={2.025,4.09,4,2.73,1.94,7.24},pastryPink={1.915,3.705,1.25,1.97,0.95,0.916},pastryBrown={1.4,3.535,4.489,1.4,0.73,5.095},pastryRed={1.76,3.82,4.757,1.88,0.72,3.687},pastryFrost={2.6,3.785,4.6,0.6,0.53,3.776},pastryYellow={1.984,3.85,2.921,1.831,0.66,3.935},bistrotableBase={2,1.475,2,1.7,2.95,1.674},bistrotableTop={2,3.15,2,3.12,0.3,3.12},bistrotableRim={2,2.99,2,3.24,0.18,3.24},bistrochairFrame={1.913,2.676,2,2.375,5.377,2.2},bistrochairSeat={2,2.105,2,2.16,0.31,2.16},bistrochairCurl={0.914,3.743,2,0.427,3.314,0.841},menuboardFrame={2,3.193,2,1.655,6.404,3},menuboardSlate={2.31,3.6,2,0.698,5.071,2.64},menuboardChalk={2.154,4.375,2,0.338,2.45,2},menuboardCup={2.449,1.899,2.05,0.165,0.999,1},teatrolleyWheels={2,0.32,2,2.64,0.63,2.54},teatrolleyFrame={1.796,2.665,2,2.511,4.69,2.22},teatrolleyShelves={2,2.425,2,2.3,2.45,2.44},teatrolleyPot={1.959,4.255,1.7,1.694,1.21,0.975},teatrolleyChina={2.115,2.73,2.205,1.63,2.56,1.775},teatrolleyBiscuits={2,1.67,2.05,0.84,0.28,0.819},foosballLegs={2,2.15,4,2.88,4.3,7.36},foosballBody={2,3.21,4,2.88,1.22,7.36},foosballFelt={2,3.85,4,2.4,0.1,6.88},foosballRods={2,4.45,4,3.6,0.078,5.21},foosballGrips={2,4.45,4,4,0.24,5.36},foosballRed={2,4.4,3.16,1.68,0.84,3.668},foosballBlue={2,4.4,4.84,1.68,0.84,3.668},foosballBall={2,4,4,2.4,0.22,1.12},popcornCart={2,4.05,2,3.04,6.5,3.2},popcornTrim={2,5.345,2,2.88,4.29,3.04},popcornWheels={1.521,1.526,2,2.759,3.052,3.34},popcornGlass={2,4.85,2,2.52,2.7,2.68},popcornCorn={2,4.202,2,2.3,1.504,2.403},popcornWhite={2.06,3.965,2,2.68,5.83,2.76},popcornBulb={2,5.25,2,0.4,0.4,0.4},pinballLegs={2.005,2.28,3.592,2.85,4.563,7.597},pinballCabinet={2,3.4,3.37,2.88,2.2,6.26},pinballField={2,3.748,3.435,2.52,0.851,6.03},pinballBack={2,4.95,7.08,3.04,5.3,1.2},pinballScreen={2,5.975,6.45,2.52,2.55,0.1},pinballTrim={2,5.1,3.98,3.2,5.6,7.56},pinballBumperPink={2.09,4.072,4.115,1.96,0.881,3.151},pinballBumperCyan={1.875,4.044,3.89,2.03,0.824,2.701},pinballFlippers={2,3.689,1.693,2.4,0.399,1.615},gameshelfWood={1.22,3.75,2,1.72,7.5,3.16},gameshelfRed={1.29,3.385,2,1.26,6.17,2.4},gameshelfBlue={1.28,3.21,2,1.24,4.82,2.32},gameshelfYellow={1.29,3.61,2,1.26,4.82,2.4},gameshelfGold={1.2,7.95,1.3,0.64,0.9,1.012},gameshelfDie={1.275,7.775,2.575,0.631,0.55,0.631},snacktableWood={2,1.447,4,3.2,2.907,7.52},snacktableCloth={2,2.94,4,3.4,1.48,7.6},snacktableWhite={2,2.6,4,3.44,0.8,4},snacktableBowl={2,3.235,1.2,1.6,0.49,1.6},snacktableCrisps={2,3.37,2.832,1.9,0.5,4.208},snacktableCrust={2,3.08,4,2.32,0.18,2.285},snacktableSweets={2.9,3.145,6.6,1,0.31,0.975},snacktableCandy={2.905,3.4,6.55,0.57,0.38,0.49},puzzlerugRed={2.4,0.09,2.36,4.2,0.18,4.12},puzzlerugBlue={5.85,0.08,2.15,3.7,0.16,3.7},puzzlerugYellow={2.15,0.08,5.85,3.7,0.16,3.7},puzzlerugGreen={5.6,0.09,5.64,4.2,0.18,4.12}}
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
return count .. " cafegames parts ready"
