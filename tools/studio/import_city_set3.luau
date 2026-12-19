-- Puts the Blender city pieces, set 3 (water tank, fire escape, roof
-- machines, billboard, bus shelter, news kiosk) into ReplicatedStorage.CityModels. Paste into Studio's Command Bar if they ever
-- go missing. The game still runs without them (it draws simple blocks).
--
-- The pieces come from tools/blender/city_set3.py, uploaded as one model.
local ASSET_ID = 98724124961200
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {tankWood={0.0000,7.9500,0.0000,7.2966,6.9000,7.4030},tankIron={0.1000,5.7880,0.0000,7.4400,11.6241,7.1300},tankRoof={0.0000,13.1000,0.0000,7.8000,3.6000,7.6815},escape={1.3500,4.3901,0.0000,2.8600,12.4975,9.3600},escapeLadder={2.2000,-3.0000,3.7000,0.1000,6.9000,1.1000},acBody={-0.0200,2.0000,0.0000,4.8400,3.0000,3.2000},acDark={0.1300,1.6900,0.0000,4.6600,3.3800,3.0000},roofVent={0.0000,1.7750,0.0000,2.2052,3.5500,2.2051},chimney={0.0000,3.3000,0.0000,2.9000,6.6000,2.9000},boardFrame={-1.4500,6.3000,0.0000,6.3000,12.9000,20.7000},boardFace={-0.3250,8.3000,0.0000,0.2500,8.2000,20.0000},boardLamps={0.7294,13.1053,0.0000,2.5412,0.9239,16.4000},shelterFrame={0.1500,4.2300,0.0000,4.9000,8.7400,12.6000},shelterGlass={-0.3300,4.4000,-0.0800,3.0600,7.6000,11.5600},shelterSeat={-0.8000,1.8000,0.0000,1.4000,0.2000,9.2000},shelterSign={-0.2500,4.4000,6.0000,2.7000,6.4000,0.2000},kioskBody={0.2000,4.0000,0.0000,5.4000,8.0000,8.0000},kioskRoof={0.8600,7.4250,0.0000,7.5200,2.1500,9.0000},kioskPapers={0.3100,5.4750,-0.0500,4.7800,3.7500,7.4000}}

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
		p.Size = Vector3.new(d[4], d[5], d[6])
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
