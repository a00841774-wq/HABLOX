-- Puts the Blender city pieces (cars, people, trees) into
-- ReplicatedStorage.CityModels. Paste into Studio's Command Bar if they ever
-- go missing. The game still runs without them (it draws simple blocks).
--
-- The pieces come from tools/blender/city_assets.py, uploaded as one model.
local ASSET_ID = 130550314826129
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {carBody={0.0000,3.1000,0.0000,13.0000,4.4000,6.2400},carGlass={-0.3000,4.1250,0.0000,6.6400,1.3500,5.4000},carDark={0.0000,1.3000,0.0000,13.5000,2.6000,6.1000},vanBody={0.0500,3.6000,0.0000,14.9000,5.4000,6.6000},vanGlass={-0.3066,4.6000,0.0000,14.3069,2.1661,6.4800},vanDark={0.0500,1.4000,0.0000,15.4000,2.8000,6.5000},busBody={0.0000,4.6500,0.0000,26.0000,7.3000,7.2400},busGlass={0.0000,5.2000,0.0000,26.1600,3.2000,7.1200},busDark={0.0000,1.2500,0.0000,26.6000,2.5000,7.1000},busSign={13.0100,7.2750,0.0000,0.2200,0.6500,4.8000},pLeg={0.1900,-1.0500,0.0000,1.2200,2.5000,0.8400},pArm={0.0000,-0.7500,0.0000,0.6400,2.0000,0.5822},pHand={0.0000,-1.8750,0.0000,0.6000,0.5500,0.5380},pTorso={0.0000,3.3500,0.0000,1.2400,2.5000,1.9748},pCoat={0.0000,3.0750,0.0000,1.4000,3.1500,2.1355},pHead={0.0000,5.1750,0.0000,1.4400,1.6500,1.4913},pHairA={-0.1400,5.5400,0.0000,1.5200,1.2800,1.6504},pHairB={-0.1700,5.1000,0.0000,1.6600,2.2000,1.7290},pHat={0.0000,6.0900,0.0000,2.3000,0.8200,2.3000},treeTrunk={0.1553,4.5511,-0.2851,3.9682,9.1022,2.2851},treeLeaves={0.0500,11.5550,0.0500,10.7000,8.0100,10.3000}}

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
