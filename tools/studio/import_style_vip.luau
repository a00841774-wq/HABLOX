-- Puts the Blender parts of the vip furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 99359918759848
local DATA = {vipchairVelvet={1.985,3.3,2,3.13,4.8,3.52},vipchairGold={1.97,3.825,2,3.34,7.65,3.64},vipchairGem={0.825,5.695,2,1.03,4.59,3.38},vipsofaVelvet={1.975,3.225,4,3.25,4.75,7.466},vipsofaGold={1.975,3.5,4,3.05,7,7.19},vipsofaGem={0.96,5.44,4,0.72,3.68,4.8},vipsofaPillow={1.475,3.425,4,0.835,1.463,5.3},viplampGold={2.09,3.12,4,2.58,6.24,7.167},viplampBlue={2.265,3.1,4,1.83,3.5,1.3},viplampGreen={1.125,4.157,4,0.25,4.425,7.55},viplampGlow={1.31,4.347,4,0.22,3.527,6.91},viplampEye={2.215,4.347,4,1.63,3.047,6.434},viptableGold={2,2.135,4,3,4.27,6.93},viptableGlass={2,2.51,4,2.68,0.18,4.2},viptableRed={2.025,3.368,4,1.141,1.376,7.538},viptableWhite={2,2.73,3.95,1.68,0.26,1.68},vipfountGold={2,3.005,2,3.44,6.01,3.44},vipfountChoc={2,3.94,2,3,3.16,3},vipfountBerry={1.993,2.67,2.042,3.63,0.5,3.574},vipfountLeaf={1.993,2.98,2.042,3.57,0.2,3.485},vipcrownWood={2,1.425,2,2.9,2.85,2.9},vipcrownCushion={2,3.175,2,2.1,0.75,2.1},vipcrownGold={2,3.61,2,2.86,4.82,2.86},vipcrownGem={2,4.257,2,2.16,1.474,2.16},vipcrownGlass={2,4.34,2,2.68,2.92,2.68},vipropeGold={2,2.275,4,1.5,4.55,8.5},vipropeRope={2,3.112,4,0.4,1.605,6.99}}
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
return count .. " vip parts ready"
