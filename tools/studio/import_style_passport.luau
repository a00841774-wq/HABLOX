-- Puts the Blender parts of the passport furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 79491741422045
local DATA = {lhotelBase={2,0.2,2,3.92,0.4,3.92},lhotelBrick={2,4.245,2,2.36,7.69,2.36},lhotelTrim={2,4.285,2,2.68,7.77,2.68},lhotelGold={2.795,4.76,2,2.41,9.32,1},lhotelFlag={1.68,8.98,2.1,0.06,0.46,0.8},lhotelSign={3.38,4.872,2.9,0.14,3.347,0.669},lhotelSignBack={3.24,4.855,2.9,0.12,3.55,0.6},lhotelDoor={3.195,0.78,2,0.07,0.56,2},lhotelRow1={2,1.75,2,2.46,0.52,2.46},lhotelRow2={2,2.61,2,2.46,0.52,2.46},lhotelRow3={2,3.47,2,2.46,0.52,2.46},lhotelRow4={2,4.33,2,2.46,0.52,2.46},lhotelRow5={2,5.19,2,2.46,0.52,2.46},lhotelRow6={2,6.05,2,2.46,0.52,2.46},lhotelRow7={2,6.91,2,2.46,0.52,2.46}}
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
return count .. " passport parts ready"
