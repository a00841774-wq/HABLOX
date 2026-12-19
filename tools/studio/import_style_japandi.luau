-- Puts the Blender parts of the japandi furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 92145621826537
local DATA = {japandiSofaFrame={1.91,1.925,4,3.38,3.35,7.4},japandiSofaFeet={2.025,0.15,4,2.55,0.3,6.8},japandiSofaFabric={2.065,2.18,4.02,3.171,2.26,6.2},japandiSofaBolster={1.75,1.95,2,0.76,0.741,1.8},japandiChairFrame={1.855,2.407,2,2.31,4.814,2.12},japandiChairSeat={2.02,2.365,2,1.8,0.21,1.86},japandiCushionBase={2,0.15,2,2.2,0.3,2.2},japandiCushionFabric={2,0.705,2,2,0.91,2},japandiTeaFrame={2,0.7,2,2.9,1.4,2.9},japandiTeaTop={2,1.405,2,2.3,0.09,2.3},japandiTeaSet={2,1.875,2.075,1.6,0.85,1.83},japandiTableFrame={2,1.925,4,3.1,3.85,7.4},japandiTableDecor={2,4.075,4,1.8,0.45,5.6},japandiLampFrame={2,3.15,2,1.4,6.3,1.4},japandiLampPaper={2,4.7,2,3.114,3,3.114},japandiShelfFrame={1.35,2.21,4,1.9,4.42,7.4},japandiShelfCeramic={1.3,4.235,3.65,1.44,3.43,5.34},japandiShelfDark={1.35,4.068,4.11,1.3,7.096,5.879},japandiRugBase={4,0.075,4,7.4,0.15,7.4},japandiRugLine={4,0.12,4,6.4,0.14,6.4},japandiBonsaiBowl={2,0.475,2,2.6,0.95,2.6},japandiBonsaiTrunk={2.102,2.343,2.15,1.771,3.393,1.477},japandiBonsaiLeaf={2.075,3.406,2.174,3.25,2.442,2.917},japandiSideboardFrame={1.4,1.95,4,2.1,3.3,7.5},japandiSideboardSlats={2.44,1.85,4,0.12,2.6,6.711},japandiSideboardDark={1.525,2.525,4,1.75,5.05,7},japandiSideboardCeramic={1.4,3.9,2.4,1.68,0.6,2.48},japandiScreenFrame={1.45,3.3,4,1.06,6.6,7.36},japandiScreenPaper={1.45,3.35,4,0.947,6.1,7.218}}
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
return count .. " japandi parts ready"
