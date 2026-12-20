-- Puts the Blender parts of the carnival furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 83601674467584
local DATA = {carnsofaRed={2.075,3.985,3.875,3.25,5.369,6.75},carnsofaCream={2.025,3.635,4.05,3.15,6.069,6.9},carnsofaGold={2.095,3.481,4,3.13,7.002,7.32},carnteaCup={1.702,1.975,2,2.995,2.95,3.6},carnteaStripe={2,1.725,2,3.8,3.45,3.8},carnteaSeat={2,1.7,2,3,1.5,3},carnteaGold={1.797,2.545,2.243,3.273,2.07,4.156},carnhorseBody={2.088,3.475,2,3.824,4.649,1.3},carnhorseMane={1.596,3.962,2.27,2.968,3.977,1.06},carnhorseSaddle={2,2.15,2,3.2,3.6,3.2},carnhorseGold={1.99,3.985,2,3.72,7.97,3.7},carnhorseEye={2.04,3.07,2,3.88,4.5,1.28},carnstoolRed={2,1.125,2,2.9,1.85,2.9},carnstoolGold={2,1.13,2,3.26,2.24,3.26},carnstoolCream={2,1.66,2,3.104,1.6,3.104},carntableHat={2,1.16,2,3.6,2.32,3.6},carntableBand={2,1.84,2,2.9,1.08,2.9},carntableStar={2.226,1.828,2,1.989,1.204,1.807},carnlampRed={2,2.175,2,1.9,4.35,1.9},carnlampCream={2,4.4,2,0.6,6.1,2.568},carnlampBulb={2.275,6.215,2,0.41,2.431,2.542},carnwheelFrame={2,2.57,4,2.6,5.14,6},carnwheelRim={2,4.9,4,1.34,6.44,6.44},carnwheelCab1={2,7.695,4,1.12,1.29,1.12},carnwheelCab2={2,6.787,6.192,1.12,1.29,1.12},carnwheelCab3={2,4.595,7.1,1.12,1.29,1.12},carnwheelCab4={2,2.403,6.192,1.12,1.29,1.12},carnwheelCab5={2,1.495,4,1.12,1.29,1.12},carnwheelCab6={2,2.403,1.808,1.12,1.29,1.12},carnwheelCab7={2,4.595,0.9,1.12,1.29,1.12},carnwheelCab8={2,6.787,1.808,1.12,1.29,1.12},carnwheelBulb={2.94,4.9,4,0.76,6.361,6.361},carncartWood={1.682,1.966,2,2.835,2.033,2.5},carncartGold={2.02,1.21,2,2.44,2.42,3},carncartString={2.05,4.169,2.027,1.156,3.566,1.802},carncartRed={2.01,3.822,2.05,2.26,5.644,2.94},carncartBlue={1.9,5.15,2.35,2.04,1.988,1.94},carncartYellow={2.1,5.875,1.5,2.24,1.738,1.94},carncartPink={2.2,6.7,2.2,1.24,1.488,1.24},carntentRed={4,3.776,4,7.356,7.648,7.356},carntentCream={4,3.776,4,7.484,7.648,7.484},carntentGold={4,4.5,4,7.88,9,7.859},carntentFlag={4,4.445,4,6.84,8.91,6.84},carntentGlow={7.07,1.775,4,0.1,3.45,1.3},carnbellBoard={2.05,3.7,2,2.9,7.4,2.4},carnbellRed={2.34,3.025,2,1.96,5.45,1.24},carnbellYellow={1.45,5.355,2,1.7,6.61,1.7},carnbellWood={2.474,2.254,2.704,2.289,3.932,1.827},carncandyRed={2,3.575,2,3.671,6.15,3.785},carncandyCream={2,3.675,2,3.785,5.95,3.671},carncandyGold={2,3.475,2,2.56,6.95,2.74},carncandyPink={2.185,3.784,2,2.27,2.607,2.528},carncandyStick={2.9,3.175,2,0.4,1.35,2.08},carnrugRed={4,0.06,4,7.7,0.12,7.7},carnrugCream={4,0.05,4,7.634,0.1,7.634},carnrugGold={4,0.105,4,4.78,0.15,4.78}}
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
return count .. " carnival parts ready"
