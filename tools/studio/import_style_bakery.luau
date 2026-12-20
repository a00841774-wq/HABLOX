-- Puts the Blender parts of the bakery furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 77782281433771
local DATA = {baksofaCrust={1.825,1.38,4.002,4.25,3,7.855},baksofaSeat={2.575,1.175,4,2.55,2.05,5},baksofaJam={1.875,2.675,4,0.801,1.272,4.2},bakcupCase={2,0.8,2,3.033,1.6,3.08},bakcupCream={2,2.05,2,3.32,1.1,3.32},bakcupSprinkle={1.919,2.581,2.082,1.662,0.143,1.915},baktoastCrust={2.025,3.18,2,3.15,3.961,2.939},baktoastCrumb={2.175,3.182,2,2.45,3.564,2.539},baktoastButter={2.3,2.125,2,1.492,0.35,1.492},baktoastLeg={2.05,0.65,2,2.723,1.3,2.44},bakcaseWood={2,2.575,4,3.2,5.15,7.4},bakcaseTrim={2,2.537,4,3.4,5.075,7.6},bakcaseGlass={3.12,3.725,4,0.76,2.55,7.2},bakcaseGlow={0.85,4.91,4,0.3,0.1,6.8},bakcaseCake={2.04,3.292,4.004,1.68,1.715,6.292},bakcasePink={1.975,3.38,3.929,1.93,1.78,6.202},bakovenBrick={1.85,4.1,4,3.3,8.2,7.2},bakovenStone={1.975,5.3,4,3.55,6.2,7.4},bakovenDark={3.23,2.235,4,0.66,3.77,3.12},bakovenFire={3.45,3.125,3.985,0.84,1.15,1.74},bakovenBread={2.95,1.857,4.05,1.5,2.785,6.7},bakmixCupboard={2.05,1.25,2,3.1,2.5,3},bakmixTop={2.059,2.055,2,3.417,1.33,3.3},bakmixBody={2.05,4.2,2,2.7,3.1,1.4},bakmixSteel={2.595,4.24,2,1.73,2.38,1.623},bakmixDough={2.55,3.975,2,1.3,0.45,1.3},bakcakeCream={2,2.775,2,3.1,4.65,3.083},bakcakePink={2.006,2.775,2,3.488,4.85,3.447},bakcakePlate={2,0.23,2,3.8,0.46,3.784},bakcakeBerry={2.066,4.04,2,2.928,3.82,2.974},bakcakeLeaf={2.013,6.038,2,0.594,0.336,0.614},bakrackWood={1.875,3.95,4,2.95,7.9,7.3},bakrackLoaf={1.825,2.6,4.05,2.15,3.5,6.6},bakrackBaguette={1.15,6.475,3.82,0.909,2.474,6.34},bakrackFlour={1.539,4.827,4.049,1.838,6.087,6.026},bakdonutDough={1.95,3.2,2,1.028,3.54,3.525},bakdonutIcing={2.16,3.2,2,0.994,3.5,3.485},bakdonutSprinkle={2.612,3.199,1.95,0.211,2.822,2.815},bakdonutBase={2,0.75,2,2.4,1.5,2.4},bakcookieDough={2,2.36,2,3.76,0.52,3.744},bakcookieChip={2.236,2.57,1.691,2.838,0.3,2.351},bakcookieMilk={2,1.1,2,2.1,2.2,2.1},bakgingerBody={1.85,2.6,2,1.1,5.2,3.867},bakgingerIcing={2.319,2.671,2,0.314,3.959,2.84},bakgingerCandy={2.375,2.79,2,0.45,2.02,1.42},bakrugBase={4,0.04,4,7.5,0.08,7.5},bakrugGrid={4,0.1,4,7.5,0.12,7.5},bakrugSyrup={4.1,0.105,3.8,6.2,0.17,5.8},bakrugButter={4,0.17,4,1.915,0.14,1.915}}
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
return count .. " bakery parts ready"
