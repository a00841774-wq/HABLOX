-- Puts the Blender parts of the sign furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 91546222727900
local DATA = {sigplaqueWood={1.71,2.8,2,2.674,5.679,2.8},sigplaqueBoard={2.25,3.3,2,0.74,2.568,2.9},sigplaqueGold={2.377,3.326,2,0.605,2.433,2.78},sigmodelWood={2,0.475,2,3.5,0.95,3.485},sigmodelRoom={2,1.71,2,2,1.58,2},sigmodelSofa={1.5,1.515,2.125,0.7,0.87,1.25},sigmodelGold={1.965,2.685,1.766,1.65,3.27,1.338},sigmodelRug={2.015,1.715,2.1,1.83,1.27,1.16},sigmodelGlass={2,2.475,2,3.1,3.05,3.087},sigdeskWood={2.085,2.001,4,3.297,4.003,7},sigdeskPaper={2.036,3.217,4.2,2.345,1.306,6},sigdeskLine={2.052,3.248,3.3,1.813,1.009,3.5},sigdeskGold={1.685,4.815,5.299,2.295,3.904,3.495},sigdeskGlow={2.05,6.25,6.1,0.52,0.52,0.507},sigwallWood={2,3.375,4,2.4,6.75,7.2},sigwallRed={1.81,4.25,3.37,0.22,3.8,4.84},sigwallGold={1.81,4.925,4.63,0.22,2.45,4.84},sigwallGreen={1.81,4.25,3.37,0.22,3.8,4.84},sigwallBlue={1.81,4.25,4,0.22,3.8,3.58},sigwallPink={1.81,4.925,5.26,0.22,2.45,3.58},sigwallWhite={1.81,3.575,4,0.22,2.45,6.1},sigwallViolet={1.81,3.575,3.37,0.22,2.45,2.32},sigwallPot={2.2,1.7,3.85,0.76,0.6,5.848},sigkeyStone={2,0.975,2,2.9,1.95,2.9},sigkeyVelvet={2,2.275,2,2.4,0.75,2.4},sigkeyGold={2,4.71,2,2.54,5.56,2.769},sigkeyGem={2,6.1,2,0.64,0.64,0.64}}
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
return count .. " sign parts ready"
