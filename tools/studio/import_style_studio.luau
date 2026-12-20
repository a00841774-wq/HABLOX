-- Puts the Blender parts of the studio furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 123657615495222
local DATA = {studiodeskBody={2,2.85,4,3.4,5.7,7.6},studiodeskScreen={1.21,4.75,4,0.04,1.66,6.14},studiodeskPicture={1.24,4.64,3.9,0.04,1.38,5.8},studiodeskGlow={3.47,1.635,4,0.58,2.67,7.3},studiodeskKeys={2.65,3.16,4.425,0.9,0.28,3.05},studiochairShell={1.884,3.995,2,2.933,4.19,3.12},studiochairColour={2.049,4,2,2.502,3.6,1.7},studiochairBase={2.136,0.975,2,2.959,1.95,3.072},studiosofaBody={1.975,1.95,4,3.45,3.9,7.6},studiosofaCushion={2.3,2.65,4,2.9,2.6,6.3},studiosofaGlow={2.01,0.47,4,3.22,0.14,7.4},studiosofaPillow={1.7,2.75,4,0.674,1.301,6.1},studiomixBody={2,2.05,4,2.8,4.1,7.4},studiomixTop={2.027,2.306,4,2.951,3.412,6.8},studiomixKnob={2.111,3.188,4.005,1.742,0.349,6.33},studiomixLine={2.625,3.06,4.005,0.958,0.251,6.16},studiomixGlow={1.03,3.523,4.005,0.233,0.661,6.35},studiomicStand={2.325,2.614,2,2.95,5.229,2.283},studiomicBody={3,4.275,2,0.84,1.75,0.84},studiomicGrill={3,4.6,2,0.84,0.8,0.84},studiomicFilter={3.75,4.4,2,0.06,1.04,1.04},studiospeakBox={1.95,3.3,2,2.9,6.6,2.8},studiospeakCone={3.27,3.453,2,0.1,5.054,1.537},studiospeakRing={3.26,3.425,2,0.16,5.25,1.8},studiospeakCap={3.24,3.561,2,0.576,4.298,0.562},studiopanelFrame={1.15,3.6,4,2.1,7.2,7.6},studiopanelA={1.15,3.749,3.949,0.4,6.698,6.698},studiopanelB={1.15,3.749,3.949,0.4,6.698,6.698},studioringStand={1.672,3.804,2,2.195,7.632,3.44},studioringGlow={2.1,5.9,2,0.12,3.28,3.28},studioringScreen={2.11,5.9,2,0.04,1.1,0.58},studiocamBody={2.04,5.635,2,2.92,2.47,1.1},studiocamLegs={2.362,2.19,2,2.495,4.42,2.832},studiocamHole={2.167,5.708,2,2.765,1.996,0.67},studiocamLight={2.72,5.5,2.35,0.214,0.22,0.204},studiosignBox={1.9,2.95,2,2.2,5.9,3.7},studiosignGlow={2.36,5.059,1.921,0.12,0.767,3.062},studiosignRim={2.33,5.06,2,0.1,1.4,3.4},studiohexFrame={1.25,3.53,4.025,1.9,7.06,6.982},studiohexA={1.28,3.78,4.025,0.16,6.2,6.67},studiohexB={1.28,3.02,4.025,0.16,4.68,6.67},studiohexC={1.28,3.78,3.585,0.16,6.2,4.05},studiosynthBody={2.2,1.823,4,2.4,3.754,7.2},studiosynthWhite={2.71,3.45,4.018,1.42,0.14,6.735},studiosynthBlack={2.425,3.57,4.021,0.85,0.14,6.298},studiosynthKnob={1.45,3.77,2.58,0.26,0.16,3.607},studiosynthGlow={1.475,3.715,6.1,0.55,0.05,2.2},studioshelfBody={1.25,3.315,4,2.1,6.63,7.6},studioshelfRecA={1.275,2.195,3.983,1.75,3.73,6.966},studioshelfRecB={1.275,2.195,3.874,1.75,3.73,6.496},studioshelfRecC={1.275,2.195,4.014,1.75,3.73,6.495},studioshelfGold={1.18,4.325,3.668,1.039,3.85,5.563},studioshelfMark={1.32,4.13,6.053,1.16,2.861,2.494},studiocaseBody={2,1.4,2,3.1,1.8,3.1},studiocaseMetal={2,1.41,2,3.39,2.18,3.371},studiocaseWheel={2,1.748,2,2.8,3.484,2.54},studiocaseEar={2.39,2.72,1.89,1.62,0.84,1.98},studiorugBase={4,0.05,4,7.4,0.1,7.4},studiorugA={4,0.095,4,5.492,0.09,6.3},studiorugB={4,0.095,4,4.923,0.09,5.44}}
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
return count .. " studio parts ready"
