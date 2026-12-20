-- Puts the Blender parts of the diner furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 82278441995574
local DATA = {dinerboothRed={2.05,3.125,4,3.4,3.75,7},dinerboothWhite={2.045,3.475,4,3.59,3.85,7.2},dinerboothChrome={1.975,2.5,4,3.55,5,7.4},dinerstoolChrome={2,1.445,2,2.56,2.889,2.56},dinerstoolRed={2,2.85,2,2.44,0.7,2.44},dinertableTop={2,3.485,4,3.1,0.27,7.1},dinertableChrome={2,2.075,4,3.28,4.15,7.28},dinertablePlate={2.05,4.224,4.05,2.54,1.209,5.325},dinertableBun={2.05,4.025,4.05,1.92,0.69,4.92},dinertableMeat={2.05,4.104,4.05,1.94,0.595,4.94},dinertableLettuce={2.064,3.98,4.05,2.012,0.08,5.026},dinertableRed={1.957,4.373,3.882,1.672,1.505,3.222},dinercounterRed={1.95,2,4,2.5,3.2,7.7},dinercounterChrome={2.125,2.29,4,3.47,4.58,8.02},dinercounterTop={2.1,4.63,4,3.3,1.5,7.9},dinercounterCake={2,4.87,2,1.48,0.58,1.48},dinercounterCherry={2.004,5.44,2,1.233,0.24,1.102},dinercounterDome={2,5.39,2,1.84,1.62,1.827},dinerfountainRed={1.85,3.2,2,2.3,6.4,3},dinerfountainChrome={2,3.14,2,2.8,6.28,3.2},dinerfountainWhite={3,4.5,2,0.56,2.7,2.4},dinerfountainTaps={3.07,5.345,2,0.492,0.71,2.078},dinershakeGlass={2,2.21,2,2.72,4.42,2.72},dinershakeMilk={2,2.652,2,2.516,3.264,2.516},dinershakeCream={2,5.389,2,2.992,2.482,2.992},dinershakeCherry={2,7.306,2,1.02,1.896,1.02},dinershakeStraw={2.544,6.288,1.091,0.804,4.515,1.4},dinershakeSprinkle={1.953,5.108,1.839,2.849,1.562,2.74},dinergumA={1.95,4.646,2.042,2.043,1.824,2.058},dinergumB={2.029,4.646,2.024,2.306,1.793,2.226},dinergumC={2.057,4.718,1.948,2.266,1.649,2.152},dinergumD={2.126,4.625,2.083,2.223,1.733,1.956},dinergumRed={2,3.325,2,2.3,6.65,2.3},dinergumChrome={2.08,3.008,2,2.52,1.457,2.343},dinergumGlass={2,4.75,2,2.72,2.3,2.72},dinersignRed={2,7.15,2.125,0.6,4.3,3.55},dinersignYellow={2,6.6,3.6,0.4,5,1.2},dinersignLetters={2.305,6.765,1.98,0.11,3.17,1.5},dinersignBulbs={2.29,6.775,2.275,0.36,4.61,2.91},dinersignPole={2,2.55,1.85,2.4,5.1,2.376},dinerfridgeRed={1.8,3.95,2,2.6,7.5,3.3},dinerfridgeChrome={2.094,3.21,2,2.787,6.42,3},dinerfridgeLight={2.03,4.275,2,2.26,6.15,2.6},dinerfridgeSodaA={1.95,3.26,2,1.14,4.12,2.458},dinerfridgeSodaB={1.95,3.26,2,1.14,4.12,2.458},dinerfridgeSodaC={1.95,3.26,2,1.14,4.12,2.458},dinercarPaint={1.9,2.85,4,3.8,4.5,7.6},dinercarSeat={2.45,2.85,4,2.8,3.3,5.8},dinercarChrome={2,1.308,4,4,1.744,7.96},dinercarTyre={1.1,0.85,4,1.7,1.7,7.86},dinercarLight={2.913,2.669,4,2.054,2.477,7.39},dinerrugRed={4,0.05,4,7.7,0.1,7.7},dinerrugWhite={4,0.095,4,7,0.09,7},dinerrugBlack={4,0.125,4,4.56,0.05,4.56},dinerfriesBox={1.986,2.125,2,1.972,3.95,2.7},dinerfriesStripe={2.87,1.65,2,0.3,2.8,2.492},dinerfriesGlow={1.97,4.191,1.981,1.68,3.209,2.862}}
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
return count .. " diner parts ready"
