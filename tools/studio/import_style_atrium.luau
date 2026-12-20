-- Puts the Blender parts of the atrium furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 99816398864282
local DATA = {aRailWood={0,1.825,1.74,1.04,3.65,4.52},aRailTurned={0,1.55,2.14,0.48,2.4,3.017},aRailBall={0,4,0,0.84,0.84,0.84},aEdge={0,-1.15,2,0.7,2.3,4},aEdgeGold={0.01,-0.5,2,0.82,0.24,4},aColumn={0,6.3,0,2.1,12.6,2.1},aColumnGold={0,6.2,0,1.72,10.44,1.694},aChanGold={0,11.45,0,11.16,26.1,11.16},aChanGlow={0,3.375,0,11,5.85,11},aChanDrops={0.013,1.775,0,10.564,5.75,10.577},aFloorA={30,-0.125,30,59.94,0.25,59.94},aFloorB={30,-0.125,30,59.94,0.25,59.94},aStarDisc={0,0.03,0,26.4,0.06,26.4},aStarGold={0,0.07,0,25.4,0.1,25.4},aStarRed={0,0.15,0,15.891,0,15.891}}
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
return count .. " atrium parts ready"
