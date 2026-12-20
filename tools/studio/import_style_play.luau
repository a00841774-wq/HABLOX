-- Puts the Blender parts of the play furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 114265889743819
local DATA = {playstoolBase={2,1.225,2,2.7,2.45,2.7},playstoolButton={2,2.71,2,2.16,0.62,2.16},playstoolRing={2,2.12,2,2.84,0.2,2.84},playbagBody={1.974,2.043,2,3.552,4.086,3.2},playbagPatch={2.259,2.995,1.999,2.798,2.73,2.583},playbenchBody={2.15,1.2,4,3.1,2.4,7.2},playbenchDark={2,2.41,2.85,1.5,0.22,3.7},playbenchRed={2.55,2.415,6.2,0.6,0.27,0.6},playbenchBlue={2,2.415,5.65,0.6,0.27,0.6},playbenchYellow={2,2.415,6.75,0.6,0.27,0.6},playbenchGreen={1.45,2.415,6.2,0.6,0.27,0.6},playtableFrame={2,1.85,2,3.4,3.7,3.4},playtableGlow={2,2.54,2,3.52,2.08,3.52},playtableSnake={1.89,3.73,2,1.54,0.06,1.76},playtableFood={2,3.73,2,1.76,0.06,1.76},playclawBody={2,4.3,2,3.4,8.6,3.4},playclawTrim={2.11,3.705,2,3.78,7.11,3.56},playclawSign={3.72,7.93,2,0.08,0.96,1.12},playclawStick={3.8,3.249,1.867,0.48,0.903,1.734},playclawGlass={2,5.2,2,3.16,4,3.16},playclawArm={2,6.037,2,2.8,2.127,1.071},playclawToyA={1.95,3.795,1.85,2.54,1.33,2.34},playclawToyB={1.6,3.82,2.45,1.64,1.38,1.74},playclawToyC={1.9,3.87,1.6,2.74,1.48,1.64},playhockeyBody={2,1.45,4,3.2,2.9,7.6},playhockeyTop={2,2.905,4,2.7,0.11,7.1},playhockeyRail={2,3.025,4,3.2,0.35,7.6},playhockeyLines={2,2.96,4,2.68,0.08,7.008},playhockeyRed={1.94,3.285,2.293,1.2,0.63,2.295},playhockeyBlue={2.2,3.285,6.4,0.72,0.63,0.709},playhoopFrame={1.95,4.4,2,3.5,8.8,3.54},playhoopBoard={0.475,7.4,2,0.55,3.6,3.4},playhoopRed={1.195,6.534,2,1.429,1.372,1.42},playhoopScore={0.765,8.76,1.96,0.05,0.8,1.12},playhoopNet={1.2,5.39,2,1.328,0.997,1.328},playhoopBall={2.575,1.443,2,1.87,1.034,2.92},playlampStar={2,3.95,2,0.6,2.7,3.3},playlampBase={2,1.7,2,2,3.4,2},playlampShine={2.31,4.1,1.55,0.06,1.2,1.2},playtokenBody={1.5,3.7,2,2.4,7.4,3.3},playtokenPanel={2.52,3.4,2,0.16,5,2.3},playtokenGold={2.8,3.2,2,0.8,4.9,2},playtokenStamp={2.65,4.95,2,0.1,0.64,0.8},playtokenGlow={2.71,5.295,2,0.3,3.39,2.78},playracerShell={2.1,2.05,2,3.6,4.1,3},playracerSeat={1.274,2.991,2,2.453,4.781,2.5},playracerStripe={1.26,3.17,2.01,2.28,4.54,2.876},playracerScreen={3.33,3.175,2,0.12,1.45,2.5},playracerRoad={3.25,2.9,2,0.06,0.8,1.8},playracerWheel={3.029,2.35,1.999,0.658,1.02,1.178},playrugBase={4,0.06,4,7.6,0.12,7.6},playrugLine={4,0.13,4,7.6,0.06,7.6},playrugFill={3.8,0.125,4,4.4,0.05,5.6},playshelfFrame={1.05,3.8,4,1.7,7.6,7.6},playshelfA={1.075,2.555,3.93,1.15,4.15,6.56},playshelfB={1.075,2.555,4.2,1.15,4.15,6.5},playshelfC={1.1,2.555,4.05,1.2,4.15,5.48},playshelfCup={1.05,6.155,4,1.25,1.75,6.599}}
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
return count .. " play parts ready"
