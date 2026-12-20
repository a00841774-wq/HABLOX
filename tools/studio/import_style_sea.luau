-- Puts the Blender parts of the sea furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 110754419208909
local DATA = {seaboatWhite={2,1.55,4,3.24,2.7,7.5},seaboatBlue={2,2.025,4,3.175,1.15,7.47},seaboatWood={1.903,2,4,3.563,4,7.56},seaboatCushion={1.93,2.901,4,2.541,2.403,4.6},seaboatRope={3.451,1.933,4,0.698,0.675,6.107},seachairWood={1.875,2.288,2,3.149,4.624,3.593},seachairCushion={2.15,2.425,2,2.4,0.55,2.6},seachairAnchor={0.771,4.026,2,0.098,0.748,0.817},seabarrelWood={2,1.2,2,2.839,2.4,2.781},seabarrelIron={2,1.2,2,2.88,2,2.88},seabarrelCushion={2,2.615,2,2.44,0.53,2.44},seatableWood={2,1.475,4,3.2,2.95,7.2},seatableBrass={2,2.916,4,3.3,0.732,7.3},seatableMap={2.05,3.06,3.96,2.4,0.26,5.58},seatableInk={1.927,3.005,3.151,1.845,0.05,2.78},seatableRed={2.282,3.085,4.14,1.765,0.146,4.78},sealightWhite={2,3.31,2,2.281,5.22,2.281},sealightRed={2,5.025,2,2.094,6.45,2.094},sealightRock={1.969,0.4,2.025,3.363,0.8,3.171},sealightIron={2.065,3.79,2,2.23,6.38,2.1},sealightGlow={2,6.43,2,1.04,1.02,1.024},seawheelWood={2,3.28,2,2.4,6.56,4.715},seawheelBrass={2.195,3.31,2,1.43,4.88,3.1},seaanchorIron={2,2.885,2,2.6,5.77,4.239},seaanchorWood={2,4.35,2,0.546,0.56,3.019},seaanchorRope={2.595,2.839,2.615,2.11,5.651,2.15},seaportBrass={1.912,3.4,2,1.825,3.7,3.7},seaportWood={1.9,1.2,2,2.2,2.4,2.8},seaportWater={2.24,3.4,2,0.02,2.8,2.8},seaportFish={2.425,3.386,2.002,0.25,1.532,2.348},seaportWeed={2.4,3.444,2.001,0.2,2.272,1.957},seaportGlass={2.56,3.4,2,0.28,2.8,2.8},seacrateWood={1.55,1.85,1.45,2.1,3.7,2.1},seacrateNet={2.66,1.273,1.5,0.2,2.231,2.48},seacrateRed={2.062,0.89,2.144,2.565,1.78,3.334},seacrateWhite={1.815,2.225,2.253,2.33,3.55,3.194},seacrateBand={1.5,3.875,1.5,1.523,0.31,1.523},seagullPost={2.015,1.65,2.06,2.55,3.3,2.382},seagullRope={2.015,2.066,2.06,2.83,1.262,2.655},seagullWhite={2.134,4.486,2,1.932,1.728,1},seagullGrey={1.522,4.2,2,1.83,0.868,1.28},seagullBeak={2.723,4.185,2,1.546,1.81,0.7},seagullEye={2.84,5.05,2,0.17,0.17,0.81},seabottleGlass={2,2.25,3.825,2.6,2.586,6.15},seabottleWood={2,1.675,4.35,2.2,3.35,6.3},seabottleSail={2.07,2.69,2.975,0.14,0.98,2.22},seabottleSea={2,1.435,3.025,1.7,0.63,3.85},searugBlue={4,0.05,4,7.6,0.1,7.6},searugWhite={4,0.095,4,7,0.09,7},searugRed={4,0.11,4,5.8,0.12,5.8}}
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
return count .. " sea parts ready"
