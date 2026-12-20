-- Puts the Blender city pieces, set 5 (umbrella, subway entrance, bicycle, newspaper box, bags) into ReplicatedStorage.CityModels. Paste into Studio's
-- Command Bar if they ever go missing.
--
-- The pieces come from tools/blender/city_set5.py, uploaded as one model.
local ASSET_ID = 74083166009804
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {umbrellaA={0.0000,3.3750,0.0000,4.6000,1.2500,4.6000},umbrellaB={0.0000,3.3750,0.0000,4.6000,1.2500,4.6000},umbrellaPole={0.1613,1.9174,0.0000,0.5118,4.8653,0.2200},subwayStepsA={0.0000,0.0600,3.1500,3.8000,0.0800,3.1000},subwayStepsB={0.0000,0.0600,0.0000,3.8000,0.0800,3.1000},subwayHole={0.0000,0.0500,-0.0500,4.0000,0.1000,10.1000},subwayRail={0.0000,3.2000,-0.0800,4.8400,6.4000,10.8400},subwayGlobe={0.0000,6.9000,5.1200,5.6000,1.2000,1.1699},subwayBoard={0.0000,4.6500,5.1200,3.9000,1.3000,0.4400},bikeFrame={0.0288,2.0451,0.0000,2.8104,2.3343,0.2000},bikeDark={0.0243,1.7044,0.0000,4.7388,3.4272,1.5272},newsBox={0.0000,1.8500,0.0000,1.4000,3.7000,1.6000},newsBoxGlass={0.7300,2.7500,0.0000,0.0600,1.3000,1.2000},bags={0.0980,1.4100,0.1510,2.6578,2.8200,5.3598}}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
local folder = ReplicatedStorage:FindFirstChild("CityModels")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "CityModels"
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
		p.Size = Vector3.new(math.max(d[4], 0.02), math.max(d[5], 0.02), math.max(d[6], 0.02))
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.Material = Enum.Material.SmoothPlastic
		p.DoubleSided = true
		p.Color = Color3.new(1, 1, 1)
		-- The pivot is the piece's own starting point, facing +X.
		-- (The importer turns meshes half way round.)
		p.PivotOffset = (CFrame.new(d[1], d[2], d[3]) * CFrame.Angles(0, math.pi, 0)):Inverse()
		p:PivotTo(CFrame.new())
		p.Parent = folder
		count += 1
	end
end
import:Destroy()
return count .. " city pieces ready"
