-- Puts the Blender aura pieces (rune ring, crystal, star) into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing; the game still runs without them (plain shapes instead).
--
-- The pieces come from tools/blender/aura_pieces.py, uploaded as one model.
local ASSET_ID = 90574275310373
-- The size of each piece in studs; each is built round its own middle.
local SIZE = { auraRing = Vector3.new(1.07, 0.024, 1.07), auraShard = Vector3.new(0.3234, 1, 0.3075), auraStar = Vector3.new(1, 1, 1) }

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
local folder = ReplicatedStorage:FindFirstChild("FurnitureModels")
local count = 0
for _, source in import:GetDescendants() do
	local size = source:IsA("MeshPart") and SIZE[source.Name]
	if size then
		local old = folder:FindFirstChild(source.Name)
		if old then
			old:Destroy()
		end
		local p = source:Clone()
		p.Size = size
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.Material = Enum.Material.Neon
		p.DoubleSided = true
		p.Color = Color3.new(1, 1, 1)
		p.CFrame = CFrame.new()
		p.Parent = folder
		count += 1
	end
end
import:Destroy()
return count .. " aura pieces ready"
