-- Puts the Blender parts of the wizard furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 132321321466479
local DATA = {wizsofaWood={2.015,3.85,4,3.07,7.7,7.54},wizsofaBack={0.74,4.375,4,0.24,5.75,6.5},wizsofaSeat={2.225,2.1,4,2.75,1,6.3},wizsofaGold={0.75,5.206,4,0.6,2.868,7.485},wizchairWood={1.975,3.7,2,3.05,7.4,3.48},wizchairVelvet={2.175,4.125,2,2.75,5.15,2.6},wizchairGold={2.045,5.325,2,3.29,4.95,3.6},wizstoolRed={2,0.425,2,3.38,0.85,3.38},wizstoolGreen={2,1.25,2,3.354,0.8,3.354},wizstoolPurple={2,2.025,2,3.326,0.75,3.326},wizstoolPage={1.98,1.2,2,3.129,2.2,3.129},wizstoolGold={2.03,2.42,2.052,1.606,0.08,1.585},wizdeskWood={2,1.55,4,3.3,3.1,7.4},wizdeskPaper={1.93,3.54,4.772,2.14,0.92,4.724},wizdeskGold={2.105,2.695,4.445,3.01,1.11,5.895},wizdeskInk={1.2,3.415,1.5,0.84,0.67,0.84},wizdeskQuill={1.205,4.725,1.675,0.07,2.05,0.55},wizdeskFlame={1.1,4.325,6.9,0.26,0.65,0.247},wizpotIron={2,1.565,2,3.4,3.111,4.109},wizpotBrew={2,2.935,2,2.48,0.67,2.48},wizpotBubble={2.03,4.28,2.07,1.02,1.64,1.02},wizpotSpoon={1.492,3.858,3.053,1.004,2.204,0.896},wizballBall={2,3.75,2,2.1,2.1,2.1},wizballGold={2,2.672,2,3.12,2.725,3.12},wizballCloth={2,1.26,2,3,2.52,3},wizballStar={2,3.798,2,0.36,0.904,0.951},wizshelfWood={1.25,3.65,4,1.9,7.3,7.4},wizshelfGreen={1.35,2.925,3.79,1.04,4.95,6.22},wizshelfPink={1.35,2.9,4.71,1.04,4.9,5.22},wizshelfBlue={1.35,2.95,3.46,1.04,5,5.12},wizshelfCork={1.25,3.585,4,1.3,4.07,5.961},wizshelfGold={1.245,4.784,4,1.39,4.368,7.48},wizowlFeather={1.775,4.125,2,2.05,4.05,2.4},wizowlCream={2.55,4.185,2,0.84,2.47,1.64},wizowlEye={2.9,5,2,0.4,0.4,1.16},wizowlGold={2,2.475,2,2.6,4.95,2.6},wizowlWood={2,1.491,2,0.34,2.382,3},wizbookWood={2,1.25,2,2.5,2.5,2.482},wizbookCover={2,3.748,2,2.5,0.697,3.3},wizbookPage={2,3.943,2,2.24,0.807,3},wizbookGlow={2,5.396,2.034,0.32,1.268,2.049},wizhatHat={2,4.225,2,3.7,3.15,3.7},wizhatGold={2,2.99,2.111,2.3,5.98,2.521},wizhatGlow={2,2.3,2,1.5,1.2,1.5},wizorbBase={2,1.8,2,2.8,3.6,2.8},wizorbRing={2,4.2,2,3.49,0.09,3.49},wizorbSun={2,4.2,2,1.2,1.2,1.188},wizorbRed={2,4.2,2,2.251,0.34,0.922},wizorbBlue={2,4.2,2,0.671,0.48,3.161},wizorbGold={2,4.2,2,3.284,0.56,2.581},wizrugNight={4,0.05,4,7.7,0.1,7.658},wizrugPurple={4,0.09,4,5,0.1,4.973},wizrugGold={4,0.12,4,7.34,0.16,7.34}}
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
return count .. " wizard parts ready"
