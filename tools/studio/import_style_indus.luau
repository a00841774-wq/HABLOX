-- Puts the Blender parts of the indus furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 96923131285599
local DATA = {indusSofaMetal={2,0.475,4,3.079,1.229,7.279},indusSofaLeather={1.985,2.848,4,3.33,3.696,7.3},indusSofaThrow={2.345,3.007,4.521,2.55,1.614,6.458},indusArmchairMetal={1.833,2.292,2,3.213,4.864,3.079},indusArmchairLeather={1.79,3.011,2,3.31,3.219,3.2},indusChairMetal={1.915,2.593,2,2.425,5.201,2.12},indusChairSeat={2.05,2.375,2,2,0.25,2},indusTableWood={2,3.95,4,3.04,0.4,7.5},indusTableMetal={2,1.86,4,2.679,3.999,6.079},indusCartWood={2,1.675,2,2.54,0.35,3},indusCartMetal={2,0.88,2,2.9,2.039,3.3},indusCartWheels={2.8,0.82,2,1.64,1.615,3.44},indusLampMetal={2.083,4.288,1.898,2.566,8.824,2.579},indusLampBulb={2,7.25,2,0.84,1.008,0.819},indusShelfMetal={1.25,4.8,4,1.779,9.879,7.079},indusShelfWood={1.25,4.44,4,1.84,7.48,7.3},indusShelfStuff={1.25,4.99,3.9,1.5,8.02,6},indusShelfAccent={1.21,5.09,3.65,1.38,8.22,5.1},indusRugBase={4,0.07,4,7.4,0.14,7.4},indusRugPattern={4,0.115,4,6.4,0.13,6.4},indusRugWorn={4,0.13,4,5,0.16,5},indusPlantBucket={2,1.469,2,2.04,2.938,2.354},indusPlantLeaf={1.949,3.497,1.952,2.317,3.485,2.231},indusLockerBody={1.4,4.1,2,2,8.2,3.3},indusLockerDoors={2.43,4.25,2,0.14,7.4,3},indusLockerDark={2.56,5.75,2.05,0.12,3.7,2.5},indusChestMetal={1.4,1.722,4,2,3.755,7.2},indusChestDrawers={2.43,2.11,4,0.14,2.62,6.8},indusChestWood={1.4,3.75,4,2.14,0.3,7.4},indusChestAccent={1.78,3.24,3.73,1.56,4.52,4.74}}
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
return count .. " indus parts ready"
