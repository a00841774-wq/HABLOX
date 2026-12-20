-- Puts the Blender parts of the fairy furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 97779876910784
local DATA = {fairysofaBark={2,2.266,4,3.699,4.549,7.6},fairysofaRing={2,1.35,4,3.24,3.24,7.98},fairysofaMoss={2.076,3.12,4,3.627,2.66,7.2},fairysofaCap={2.1,2.88,3.874,3.8,3.96,5.529},fairysofaDot={2.157,2.707,4,3.705,4.313,6.19},fairystoolStem={2,0.875,2,1.736,1.75,1.736},fairystoolCap={2,2.2,2,3.2,1.2,3.177},fairystoolDot={2.085,2.202,2.061,3.146,1.304,3.076},fairytulipPetal={1.909,3.24,2,2.781,4.28,3.099},fairytulipSeat={2.175,2,2,2.45,1.2,2.3},fairytulipStem={2.086,0.8,1.732,3.103,1.6,3.226},fairytableBark={2,1.05,2.116,3.798,2.1,3.603},fairytableTop={2,2.11,2,2.52,0.06,2.502},fairytableRing={2.05,2.135,1.97,2.18,0.07,2.18},fairytableCup={2.005,2.52,2.1,1.91,0.76,1.72},fairytableCap={1.823,2,2.537,2.918,2.8,1.976},fairylampStem={2.015,2.15,2.06,2.723,4.3,2.573},fairylampGlow={2,3.45,2.075,3.7,4.3,3.538},fairylampDot={2.098,3.521,2.136,3.553,4.142,3.264},fairylampMoss={2,0.317,2,3.671,0.634,3.5},fairyhouseWall={2,1.7,2,2.9,3.4,2.879},fairyhouseRoof={2,4.275,2,4,2.75,3.978},fairyhouseDot={2.142,4.078,1.958,4.083,2.396,3.906},fairyhouseWood={2.421,2.813,2,3.058,5.625,2.486},fairyhouseGlow={2.973,1.553,2,1.093,1.446,2.306},fairyhouseLeaf={1.648,0.268,2.009,2.804,0.536,3.481},fairyjarGlass={2,2.275,2,2.6,3.55,2.6},fairyjarLid={2.045,2.809,2,2.909,5.618,2.954},fairyjarFly={2.13,2.585,1.978,1.492,1.741,1.554},fairyjarFern={2,1.064,2,2.2,1.088,2.2},fairytreeBark={2,2.3,2,3.602,4.6,3.882},fairytreeEye={2.95,2.625,2,0.4,1.55,1.24},fairytreeLeaf={2.151,6.409,2.05,4.068,3.622,4.612},fairytreeMoss={2.128,2.59,1.708,2.344,4.46,3.145},fairysnailBody={2.19,1.512,2,3.58,3.024,1.2},fairysnailShell={1.6,1.95,2,2.8,2.8,1.4},fairysnailSwirl={1.728,2.029,2,2.078,2.234,1.589},fairysnailWindow={3.747,2.575,2,0.506,1.35,1.235},fairyrugMoss={3.978,0.05,4.219,7.463,0.1,7.269},fairyrugDark={3.95,0.09,3.919,5.743,0.08,6.109},fairyrugFlower={3.682,0.105,4.301,5.898,0.11,5.282},fairyrugDot={3.679,0.12,4.313,5.504,0.14,4.925},fairyswingWood={2,3.884,4,2.325,8.001,7.678},fairyswingVine={1.998,4.953,3.943,1.266,5.738,7.652},fairyswingFlower={2.248,5.463,4.315,0.351,5.34,4.742},fairyswingPillow={2.1,2.375,4,1.9,0.45,3.6}}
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
return count .. " fairy parts ready"
