-- Puts the Blender parts of the grand furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 100991385292282
local DATA = {ghtsofaVelvet={1.95,3.025,4,3.3,4.95,7.485},ghtsofaGold={2.34,3.755,4,2.36,1.91,7.1},ghtsofaWood={1.9,0.325,4,2.72,0.65,6.72},ghtsofaPillow={1.425,3.275,4,0.835,1.463,5.4},ghtwingVelvet={1.925,3.45,2,3.25,5.7,3.709},ghtwingGold={2.29,4.27,2,2.42,2.68,3.429},ghtwingWood={1.9,0.35,2,2.72,0.7,2.92},ghtchairWood={2.03,2.907,2,2.84,5.89,2.8},ghtchairSeat={2.075,2.41,2,2.45,0.42,2.4},ghttableMarble={2,2.985,2,3.56,0.27,3.56},ghttableIron={2,1.43,2,1.9,2.86,1.9},ghttableGold={2,1.535,2,3.68,3.01,3.68},ghtteaMarble={2,2.25,4,3,0.3,6.6},ghtteaGold={2,1.25,4,2.7,2.58,6.18},ghtteaWhite={2.085,2.86,4.12,1.49,0.92,4.389},ghtteaRose={2.035,3.625,2.375,1.17,0.709,1.164},ghtteaLeaf={2.01,2.9,2.923,1.22,1,2.454},ghtlampBrass={2,4.13,2,2.84,8.26,2.84},ghtlampShade={2,6.85,2,2.72,1.7,2.72},ghtlampGlow={2,6.33,2,2.56,0.54,2.541},ghtclockWood={1.3,5.075,2,2,10.15,3},ghtclockFace={2.15,7.7,2,0.1,2.1,2.1},ghtclockGold={1.655,5.845,2,1.21,9.85,2.9},ghtclockHands={2.207,7.7,2,0.147,1.82,1.795},ghtclockPendulum={1.27,4.345,2,0.22,3.21,0.92},ghtvaseMarble={2,1.375,2,2.4,2.75,2.4},ghtvaseGold={2,3.96,2,1.8,2.48,1.8},ghtvaseLeaf={2.035,6.16,2,3.429,2.85,3.464},ghtvaseRose={1.994,6.8,1.88,3.796,1.794,3.38},ghtvaseCream={2.018,6.907,2.196,3.541,2.036,3.461},ghtcafeWood={1.85,1.7,4,2.9,3.4,7.6},ghtcafeMarble={1.925,3.525,4,3.35,0.35,7.9},ghtcafeGold={1.965,4.05,3.96,2.83,6.5,6.88},ghtcafeDark={2.15,4.795,1.9,2.9,2.23,2.904},ghtcafeCake={2.135,4.78,3.94,2.43,2.16,5.47},ghtcafeBerry={1.9,5.1,5.7,2.12,0.88,2.108},ghtcafeGlass={1.9,5.34,5.7,2.44,1.82,2.427},ghtumbBrass={2,1.35,2,1.9,2.7,1.886},ghtumbRed={2.459,2.626,2.597,0.717,3.285,0.891},ghtumbGreen={1.589,2.617,1.298,0.698,3.273,0.999},ghtumbCream={2.702,2.619,1.636,1,3.276,0.679},ghtumbWood={2.339,4.856,2.188,1.897,1.482,2.837},ghthedgeWood={2,0.85,4,2.4,1.7,7.5},ghthedgeGold={2.01,1.255,4,2.58,1.13,7.66},ghthedgeLeaf={2,3.075,4,2.2,2.95,7.2},ghthedgeFlower={2.544,3.12,4.101,1.113,1.94,7.157},ghtbellGold={2,1.343,2,3.36,1.486,3.346},ghtbellWood={2,0.31,2,3.2,0.62,3.2},ghtbellSeat={2,2.275,2,2.1,0.65,2.1},ghtrugRed={4,0.06,4,7.6,0.12,7.6},ghtrugGold={4,0.14,4,7.2,0.08,7.2},ghtrugGreen={4,0.15,4,6.08,0.1,6.08}}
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
return count .. " grand parts ready"
