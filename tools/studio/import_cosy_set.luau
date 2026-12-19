-- Puts the cosy Blender pieces into ReplicatedStorage.FurnitureModels.
-- Paste into Studio's Command Bar (View > Command Bar) if they ever go
-- missing. The game still runs without them (it draws simple blocks).
--
-- The pieces come from tools/blender/cosy_assets.py, uploaded as one model.
local ASSET_ID = 96596828136188
-- Middle and size of each piece, in studs from its tile corner.
local DATA = {chair={1.8900,3.2100,2.0000,2.9800,6.4200,2.6800},sofa={2.0450,2.6278,4.0824,3.6500,5.2555,8.0009},table={2.0000,2.6900,2.0000,3.5000,5.3800,3.4760},lamp={2.0000,5.0000,2.0000,3.1800,10.0000,3.1800},lampGlow={2.0000,8.1100,2.0000,3.0437,2.7800,3.0437},plant={1.9492,3.0915,1.9101,3.6498,6.1831,3.8972},rug={4.0000,0.1100,4.0000,7.7065,0.2400,7.7065},wallPanel={0.0600,1.8750,2.0000,0.7200,3.7500,4.0000},window={0.0800,8.4242,2.0000,1.7600,7.4716,5.1443},door={0.7750,3.9500,2.0000,3.1500,7.9000,4.2400},sconce={0.8525,8.5800,2.0000,1.7050,2.1600,1.4100},sconceGlow={1.0000,9.0500,2.0000,1.2800,1.1000,1.2800},garland={0.4403,12.6499,1.9934,0.4190,0.9658,4.2049},garlandGlow={0.5800,12.3400,2.0000,0.3000,0.7859,3.2853},pictureA={0.1100,7.8000,2.0000,0.2200,2.9000,3.3000},pictureB={0.1000,7.7800,2.1050,0.2000,3.1200,3.8700},floorA={2.0000,0.1000,2.0000,4.0000,0.2000,4.0000},floorB={2.0000,0.1000,2.0000,4.0000,0.2000,4.0000},carpetTile={2.0000,0.1000,2.0000,4.0000,0.2000,4.0000},fireplace={1.9755,5.9000,4.0000,3.1510,11.8000,7.6000},fireplaceGlow={1.7250,4.4050,3.1250,1.3100,6.1100,4.4100},bookshelf={1.4082,5.1000,4.0000,2.1836,10.2000,7.7000},logbasket={2.0000,1.4683,2.0000,3.1600,2.9366,3.1800}}

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = ServerStorage:FindFirstChild("CosySet1_Import")
if not import then
	import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
end
local folder = ReplicatedStorage:FindFirstChild("FurnitureModels")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "FurnitureModels"
	folder.Parent = ReplicatedStorage
end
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
return count .. " pieces ready"
