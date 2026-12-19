-- Puts the Blender parts of the neonsnow furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 110210765872907
local DATA = {neonheartStand={2,2.375,2,1.6,4.75,1.6},neonheartTube={2,4.525,2,0.26,2.803,3.076},lavalampMetal={2,3.275,2,1.56,6.55,1.56},lavalampGlass={2,3.35,2,1.44,3.7,1.44},lavalampBlobs={2.025,3.055,1.969,0.77,2.97,0.757},glowcubeBase={2,1.25,2,2.76,2.5,2.76},glowcubeBody={2,1.31,2,2.52,2.22,2.52},glowcubeTop={2,2.49,2,2.64,0.38,2.64},neonpalmBase={2,0.175,2,1.7,0.35,1.7},neonpalmTrunk={2.079,3.309,2.045,0.878,6.041,0.69},neonpalmLeaves={2.448,5.896,2.318,3.786,2.26,3.771},neonsignFrame={2,3.275,4,1.4,6.55,7.1},neonsignBorder={2.14,5,4,0.14,2.861,6.78},neonsignLetters={2.2,5,4.125,0.18,1.756,5.83},snowmanBody={2,2.576,2,2.6,5.148,2.561},snowmanScarf={2,4.069,2,1.72,2.663,1.694},snowmanHat={2.263,3.51,2,2.205,5.22,1.655},snowmanNose={3.03,4.4,2,0.7,0.26,0.26},snowmanArms={2.125,3.745,1.997,0.427,1.177,3.96},pinetreePot={2,1.05,2,1.6,2.1,1.6},pinetreeDark={2,4.3,2,3.5,5,3.5},pinetreeLight={2,5.725,2,2.9,4.65,2.9},pinetreeStar={2,8.448,2,0.2,0.904,0.951},pinetreeBulbsWarm={2.232,4.07,2,3.232,4.8,3.24},pinetreeBulbsCool={1.768,4.07,2,3.232,4.8,3.24},giftpileRed={1.4,0.9,1.5,2,1.8,2},giftpileTeal={3.1,0.7,2.8,1.2,1.4,1.4},giftpilePurple={1.4,2.4,1.6,1.49,1.2,1.49},giftpileRibbon={2.05,1.623,2,3.36,3.245,3.06},sledRunners={2,0.759,3.9,2.27,1.489,7.2},sledWood={2,1.76,4.085,2.7,1.28,6.27},sledRed={2,1.43,4.1,0.88,0.26,6.2},sledRope={2,1.322,0.681,2.087,0.639,0.863},cocoaCart={2,1.95,4,2.8,2.5,7.2},cocoaWood={2,3.625,4.284,3.28,7.25,7.569},cocoaTop={2,2.4,4,3.04,2.2,7.44},cocoaAwningRed={2.059,7.161,3,3.521,1.022,5.96},cocoaAwningWhite={2.059,7.161,5,3.521,1.022,5.96},cocoaUrn={2.191,4.55,1.795,1.622,2.1,1.69},cocoaMugs={2.106,3.826,5.35,1.772,0.652,2.66},cocoaDrink={2,4.035,5.35,1.46,0.07,2.56},icelanternIce={2,1.025,2,2.2,2.05,1.905},icelanternFlame={2,1.1,2,0.84,1.3,0.799},icelanternSnow={2,1.225,2,2.8,2.45,2.73}}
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
return count .. " neonsnow parts ready"
