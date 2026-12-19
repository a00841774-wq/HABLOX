-- Puts the Blender parts of the bau furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 96259495999532
local DATA = {bauSofaMetal={2,2.2,4,3.2,4.4,7.3},bauSofaLeather={2.023,2.708,4,3.153,3.015,6.5},bauSofaAccent={2,2.65,4,2,1.35,7.54},bauArmchairMetal={2,2.25,2,3,4.5,3.1},bauArmchairSling={1.935,2.686,2,2.83,3.329,3.3},bauChairMetal={2,2.505,2,2.18,4.99,2.08},bauChairSling={1.965,3.685,2,1.97,2.53,2},bauStoolMetal={2,0.9,2,2.18,1.78,2.08},bauStoolPad={2,1.935,2,2.1,0.43,2.1},bauTableMetal={2,1.885,4,2.8,3.769,6.2},bauTableTop={2,3.865,4,3.1,0.23,7.4},bauTableDecor={2,4.44,4.02,0.9,0.92,3.659},bauCoffeeMetal={2,0.845,2,2.38,1.49,2.38},bauCoffeeGlass={2,1.69,2,3.3,0.18,3.3},bauLampMetal={2,3.075,2,2.48,6.15,2.48},bauLampShade={2,6.675,2,2.3,1.15,2.3},bauShelfMetal={1.25,3.725,4,1.639,7.45,7.36},bauShelfWhite={1.25,3.88,4,1.6,7.04,7.1},bauShelfRed={1.16,3.7,3.9,1.48,6.4,6.8},bauShelfYellow={1.085,3.825,4.306,1.33,6.65,6.388},bauShelfBlue={1.11,3.325,4.95,1.38,5.55,4.1},bauRugBase={4,0.07,4,7.4,0.14,7.4},bauRugRed={5.3,0.16,2.7,3.4,0.08,3.4},bauRugYellow={2.6,0.155,5.65,3.2,0.07,2.7},bauRugBlue={2.2,0.145,2.2,2.4,0.09,2.4},bauRugLine={4,0.158,4,6.6,0.115,6.6},bauPlantPot={2,0.95,2,1.8,1.9,1.8},bauPlantLeaf={2.003,3.572,1.992,1.294,3.837,1.282},bauCabinetBody={1.4,2.4,4,2,3,7.3},bauCabinetMetal={1.54,1.225,4,1.86,2.43,7},bauCabinetWhite={2.43,2.41,3.99,0.14,2.72,6.98},bauCabinetRed={2.43,2.41,3.99,0.14,2.72,6.98},bauCabinetYellow={1.65,4.035,4.525,1.7,3.13,4.531},bauCabinetBlue={1.75,2.7,3.46,1.5,3.3,4.52}}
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
return count .. " bau parts ready"
