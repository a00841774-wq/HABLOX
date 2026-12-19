-- Puts the Blender parts of the tops2 furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 91353456115513
local DATA = {sclockCase={2,4.4,2,2.3,8.8,2.1},sclockGold={2,4.925,2,2.4,8.85,2.2},sclockFace={3.125,6.75,2,0.05,1.64,1.64},sclockHands={3.19,6.75,2,0.133,1.51,1.51},sclockGlass={2.82,3.1,2,0.04,3.7,1.04},sclockPendulum={2.2,3.335,2,0.12,3.13,0.749},sclockStars={3.025,5.025,2,0.43,5.75,1.733},rcloudPot={2,0.49,2,3.16,0.98,3.16},rcloudGrass={2,1.06,2,2.28,1.12,2.249},rcloudFlowers={1.99,1.2,2.05,1.695,0.09,1.654},rcloudCentres={1.981,1.23,2.05,1.484,0.12,1.438},rcloudBowA={2,1.732,2,0.17,1.583,3.169},rcloudBowB={2,1.647,2,0.17,1.413,2.829},rcloudBowC={2,1.562,2,0.17,1.243,2.489},rcloudCloud={2.045,5.592,2.045,2.73,1.876,3.193},deggNest={2.017,0.357,1.972,3.462,0.725,3.507},deggCoals={2,0.508,2,1.83,0.656,1.816},deggShell={2,2.4,2,2.173,3.4,2.173},deggScales={2,2.326,2,2.356,2.683,2.356},deggCracks={2.149,2.436,2.01,2.022,1.62,2.234}}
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
return count .. " tops2 parts ready"
