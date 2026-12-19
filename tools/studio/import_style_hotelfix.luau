-- Puts the Blender parts of the hotelfix furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 113077409078830
local DATA = {hdeskBody={2.1,1.925,8,2.6,3.85,16},hdeskPanels={3.28,2.05,8,0.2,2.3,15},hdeskTop={2.1,4,8,3.4,0.4,16.1},hdeskBrass={2.55,3.066,8,1.94,5.153,15.4},hdeskShade={2.375,5.625,2.4,0.75,0.35,1.7},hdeskBook={2.35,4.26,12,1.3,0.121,2.2},hdeskPages={2.444,4.293,12.304,1.328,0.173,2.648},hboardFrame={1.1,4.2,4,1.6,8.4,7.9},hboardCork={1.23,4.85,4,0.1,4.4,6.6},hboardNoteCream={1.295,5.65,2.05,0.03,2.014,1.828},hboardNoteYellow={1.295,5.9,4.5,0.03,1.95,1.95},hboardNoteTeal={1.295,5.3,6.3,0.03,1.717,1.361},hboardNotePink={1.295,3.7,4.05,0.03,1.576,1.576},hboardNoteWhite={1.295,3.55,2,0.03,1.395,1.487},hboardNoteBlue={1.295,3.45,6.15,0.03,1.152,1.538},hboardPins={1.34,5.225,4.15,0.18,2.93,4.456},hcoffeeLegs={2,0.8,4,2.78,1.6,7.056},hcoffeeTop={2,1.8,4,3.2,0.4,7.5},hcoffeeBookA={2,2.065,1.6,1.774,0.13,1.603},hcoffeeBookB={2.125,2.19,1.675,1.569,0.12,1.391},hcoffeeVase={2,2.55,3.9,0.72,1.1,0.702},hcoffeeStems={2.025,3.547,3.973,0.609,1.117,0.605},hcoffeeBlossom={2.037,3.925,3.975,1.005,0.504,0.988},hcoffeeCentres={2.025,3.955,3.975,0.71,0.51,0.689},hcoffeeCups={2,2.2,6.23,2.04,0.4,1.3}}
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
return count .. " hotelfix parts ready"
