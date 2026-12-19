-- Puts the Blender moving pieces into the place: the fireplace's six flame
-- frames (ReplicatedStorage.FurnitureModels) and the wheel spokes
-- (ReplicatedStorage.CityModels). Paste into Studio's Command Bar if they
-- ever go missing; the game still runs without them (still flames, plain
-- wheels).
--
-- The pieces come from tools/blender/anim_frames.py, uploaded as one model.
local ASSET_ID = 96347116894994
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {fire1={1.6963,4.3889,3.1245,1.3674,6.0778,4.4141},fireCore1={1.7500,2.0034,4.0324,0.5161,1.3069,2.4742},fire2={1.7128,4.4189,3.1611,1.3343,6.1378,4.4860},fireCore2={1.7500,2.0681,4.0128,0.4994,1.4362,2.3379},fire3={1.7304,4.4350,3.1692,1.2992,6.1699,4.4757},fireCore3={1.7500,2.0820,4.0017,0.5012,1.4641,2.2759},fire4={1.7380,4.4211,3.1246,1.2840,6.1422,4.3611},fireCore4={1.7500,1.9980,4.0058,0.5644,1.2961,2.3212},fire5={1.7372,4.3911,3.0974,1.2857,6.0822,4.3080},fireCore5={1.7500,1.9204,4.0244,0.5911,1.1407,2.3569},fire6={1.7085,4.3750,3.1054,1.3431,6.0501,4.3508},fireCore6={1.7500,1.9422,4.0399,0.5548,1.1844,2.4479},wheelHub={0.0383,0.0000,0.0000,1.4033,1.4755,0.1400}}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
local city = ReplicatedStorage:FindFirstChild("CityModels")
local furniture = ReplicatedStorage:FindFirstChild("FurnitureModels")
local count = 0
for _, source in import:GetDescendants() do
	local d = source:IsA("MeshPart") and DATA[source.Name]
	if d then
		local folder = if source.Name == "wheelHub" then city else furniture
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
