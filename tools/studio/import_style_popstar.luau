-- Puts the Blender parts of the popstar furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 101252679235748
local DATA = {popsofaVelvet={2.075,1.875,4,3.15,2.85,7.5},popsofaStar={0.75,4.091,4,1.1,3.618,7.404},popsofaGold={1.975,2.26,4,3.05,4.52,7.1},popdrumShell={2,1.1,2,3,2,2.987},popdrumSilver={2,1.11,2,3.36,2.12,3.346},popdrumSeat={2,2.3,2,2.92,0.6,2.92},poprecDisc={2,1.45,2,3.7,2.9,3.7},poprecGroove={2,2.9,2,3.22,0.04,3.22},poprecLabel={2,2.91,2,1.36,0.06,1.36},poprecGlow={2,1.465,2,3.58,2.61,3.58},poprecSilver={2,1.65,2,1.4,2.7,1.4},popcaseBody={2,1.675,4,3.1,2.25,7.1},popcaseSilver={2.074,1.7,4,3.488,2.54,7.319},popcaseDark={2,0.29,4,2.66,0.58,6.4},popcaseStar={2.385,2.043,3.76,2.389,1.595,5.023},popmicSilver={2.37,3.495,2,1.14,6.39,0.867},popmicDark={2.176,5.84,2,1.082,1.171,0.591},popmicStar={2.143,0.25,2,2.713,0.5,2.853},popmicScarf={2,3.497,2.011,0.5,2.806,1.095},popballCore={2,4.3,2,3,3,3},popballPink={1.994,4.3,2,3.132,3.121,3.14},popballBlue={1.994,4.3,2.002,3.132,3.121,3.136},popballWhite={1.991,4.3,1.998,3.125,3.121,3.136},popballStand={2,3.05,2,2.6,6.1,2.6},popampBody={1.75,3.325,2,2.7,6.35,3.4},popampGlow={3.055,3.45,2,0.31,5.94,3.04},popampCone={2.995,3.45,2,0.29,5.7,2.8},popampSilver={2.5,3.649,2,1.7,6.497,2.9},popdressWood={1.85,3.55,4,3.1,7.1,7.2},popdressMirror={0.76,5.05,4,0.12,2.9,4.5},popdressBulb={0.85,5.275,4,0.4,3.45,5.54},popdressGold={1.915,4.4,3.921,3.03,7.2,5.443},popdressPink={2.57,2.09,4,1.34,3.18,6.7},popdressDark={2.327,3.301,4.886,1.054,0.562,3.012},poprailSilver={1.9,3.425,4,2.68,6.85,7.28},poprailPink={1.9,4.025,1.6,1.7,3.65,1.674},poprailGold={1.935,4.775,3.116,1.09,2.35,4.052},poprailPurple={1.9,4.775,4.8,0.9,2.35,2.039},poprailBlue={1.9,4.025,6.4,1.7,3.65,1.674},popguitBody={1.9,2.767,2,1,3.166,3.329},popguitNeck={2.125,5.4,2,0.35,5,1},popguitSilver={2.215,4.655,2.14,0.45,5.71,1.5},popguitStand={1.645,2.139,2,2.484,4.176,2.587},popbarTruss={2,3.815,4,1.2,7.63,8},popbarDark={2.289,6.229,4,1.567,1.743,6.6},popbarPink={2.599,5.965,3.1,0.643,0.827,4.52},popbarBlue={2.599,5.965,4.9,0.643,0.827,4.52},popgoldEasel={1.516,3.35,2,2.468,6.559,2.857},popgoldFrame={2.25,4.05,2,0.2,3.7,3.1},popgoldMat={2.37,4.05,2,0.1,3.1,2.5},popgoldDisc={2.44,4.065,2,0.08,2.73,2.16},popgoldLabel={2.49,4.35,2,0.06,1.72,1.72},poprugPurple={4.377,0.06,4,7.146,0.12,7.513},poprugPink={4.296,0.13,4,5.608,0.06,5.897},poprugGold={4.143,0.17,4,2.713,0.06,2.853}}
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
return count .. " popstar parts ready"
