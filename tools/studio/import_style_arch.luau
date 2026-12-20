-- Puts the Blender parts of the arch furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 139834230678866
local DATA = {archcolumnShaft={2,4.525,2,1.9,7.15,1.9},archcolumnTrim={2,4.5,2,2.755,9,2.757},archruinStone={2.056,2.24,2.143,3.126,4.479,3.101},archruinIvy={1.635,2.621,1.797,2.93,3.443,3.028},archwayWall={2,4.65,4,1.1,9.3,7.7},archwayTrim={2,4.75,4,1.7,9.5,8},archbrickMortar={2,4.425,4,1.3,8.85,7.6},archbrickBricks={2,4.655,4,1.6,9.19,7.76},archbrickIron={3.103,4.222,4,0.834,1.143,7.24},archbrickGlow={3.3,4.065,4,0.28,0.63,7.08},archhalfWall={2,1.8,4,1.04,3.6,8},archhalfCap={2,1.95,4,1.6,3.9,8},archrailStone={2,1.775,4,1.1,3.55,8},archrailBalls={2,4.035,4,0.84,0.97,7.94},archglassFrame={2,4.31,4,0.3,8.62,8},archglassPane={2,4.3,4,0.08,8.2,7.6},archwindowWall={0.55,4.7,4,0.9,9.4,8},archwindowTrim={0.875,4.8,4,1.75,9.6,8},archwindowSky={0.56,5.3,4,0.12,6.9,5.5},archwindowPot={1.42,2.235,4,0.66,0.57,4.244},archwindowLeaf={1.43,2.784,3.946,0.973,0.569,4.385},archstainStone={2,4.875,4,1.4,9.75,7.4},archstainSun={2,5.4,4,0.2,2.085,2.1},archstainRayA={2,6.218,4,0.16,5.141,5.615},archstainRayB={2,5.625,4,0.16,6.25,5.617},archstainWaveA={2,2.369,4,0.16,2.739,5.5},archstainWaveB={2,2.291,4,0.16,1.138,5.5},archfireStone={1.7,4.75,4,3.4,9.5,8},archfireDark={1.17,2.175,4,2.24,3.75,4.1},archfireLogs={1.325,1.1,4,1.13,0.956,2.8},archfireFlameA={1.35,2.25,3.986,1.008,2.5,2.327},archfireFlameB={1.72,1.725,3.97,0.68,1.45,1.4},archfireFrame={1.5,6.75,4,0.6,3.5,6.885},archfirePicture={1.495,7.05,4,0.07,2.4,2.7},archfireHills={1.535,6.525,4,0.07,1.35,2.7},archfireCandle={1.5,6.34,4,0.22,0.72,6.509},archstairSteps={4.002,4.8,4.004,6.896,8.9,6.888},archstairIron={4.027,6,4.017,6.856,12,6.776},archstageBody={4,0.55,4,7.8,1.1,7.8},archstageTop={4,1.19,4,7.56,0.18,7.56},archstageLights={4,0.84,4,7.52,0.24,7.52},archflowerFrame={2.001,4.219,4,1.478,8.438,7.062},archflowerLeaf={1.947,4.091,4.005,2.675,8.995,8.532},archflowerPink={1.961,4.779,4,2.899,7.958,7.918},archflowerWhite={2.018,4.934,3.988,2.877,7.619,7.76},archnicheWall={0.8,4.05,2,1.4,8.1,3.4},archnicheTrim={1.125,4.15,2,2.15,8.3,3.8},archnicheBack={0.325,5.425,2,0.35,4.45,2.6},archnicheBust={1.12,4.865,2,1.08,3.13,1.7},rbigrugBase={8,0.06,8,15.2,0.12,15.4},rbigrugStripes={8,0.075,8.008,15.8,0.15,15.175}}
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
return count .. " arch parts ready"
