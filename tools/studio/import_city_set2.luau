-- Puts the Blender city pieces, set 2 (lamp, hydrant, food cart, bench,
-- mailbox, bin) into ReplicatedStorage.CityModels. Paste into Studio's Command Bar if they ever
-- go missing. The game still runs without them (it draws simple blocks).
--
-- The pieces come from tools/blender/city_set2.py, uploaded as one model.
local ASSET_ID = 84257069323966
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {lampPost={1.6000,6.6291,0.0000,4.9000,13.2582,2.1000},lampLight={3.0000,11.1500,0.0000,1.6000,1.3000,1.6000},hydrantBody={0.0250,1.4000,0.0000,1.5500,2.8000,1.6400},hydrantCap={0.3800,1.9800,0.0000,1.0800,2.0800,1.9000},cartBody={0.0000,3.4000,0.0000,6.4000,3.8000,3.6000},cartDark={-0.4706,4.6500,0.0000,7.0412,9.3000,3.9000},cartShade={0.0000,9.6250,0.0000,9.4000,2.3500,9.4000},cartStripes={0.0000,9.5200,0.0000,9.4271,1.5000,9.4271},benchWood={-0.0650,2.7050,0.0000,2.5900,2.3100,6.8000},benchIron={-0.0880,1.9575,0.0000,3.0760,3.9493,6.2400},mailBody={0.0000,2.2500,0.0000,1.8000,4.5000,2.0000},mailTrim={0.0000,2.4250,0.0000,2.0000,3.1500,2.1000},binBody={0.0000,1.5750,0.0000,2.4400,3.1500,2.3788}}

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
