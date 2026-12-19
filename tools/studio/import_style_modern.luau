-- Puts the Blender parts of the Modern furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 100784885836321
local DATA = {modernSofaBase={1.975,1.175,4,3.05,0.65,7.2},modernSofaLegs={1.974,0.45,4,2.674,0.937,6.935},modernSofaFabric={1.938,3.219,4.015,3.483,3.737,7.43},modernSofaPillow={1.6,3.425,3.999,1.005,1.382,5.81},modernArmchairLegs={2,0.662,2,2.741,1.377,2.741},modernArmchairFabric={1.916,3.241,2,3.407,3.882,3.3},modernArmchairPillow={1.6,3.4,2,0.892,1.316,1.3},modernChairLegs={2,2.291,2,2.475,4.628,2.475},modernChairShell={1.918,3.955,2,2.765,3.27,2.3},modernTableTop={2,4.16,4,3.2,0.32,7.4},modernTableLegs={2,2,4,2.799,4.015,6},modernCoffeeTop={2,1.44,2,3.16,1.48,3.16},modernCoffeeLegs={2.015,0.953,1.69,2.366,1.958,2.11},modernCoffeeDecor={2.025,2.65,1.975,1.45,0.94,1.45},modernLampBase={0.95,0.19,2,1.7,0.38,1.683},modernLampArm={2.196,4.408,2,2.772,8.057,0.266},modernLampShade={3.799,7.725,2,2.04,1.07,2.04},modernLampGlow={3.799,7.52,2,0.72,0.72,0.702},modernShelfFrame={1.17,4.65,4,1.64,9.3,7.14},modernShelfBoards={1.17,4.825,4,1.7,8.75,7.16},modernShelfBooksA={1.2,4.575,3.85,1.2,7.85,6.1},modernShelfBooksB={1.175,4.55,3.405,1.15,7.8,5.11},modernShelfDecor={1.15,6.75,3.426,1,6.5,1.427},modernShelfLeaf={1.095,9.98,3.078,2.61,0.786,2.69},modernRugBase={4,0.08,4,7.4,0.16,7.4},modernRugLinesA={3.1,0.125,3.1,4.4,0.15,4.4},modernRugLinesB={4.9,0.125,4.9,4.4,0.15,4.4},modernPlantStand={2.065,3.645,1.837,1.968,7.321,1.925},modernPlantPot={2,2.025,2,1.8,1.75,1.782},modernPlantLeaf={2.115,6.105,1.875,3.27,4.87,3.031},modernSideboardBody={1.35,2.4,4,1.9,2.6,7.3},modernSideboardDoors={2.33,2.4,3.995,0.14,2.16,6.89},modernSideboardMetal={1.561,1.894,4,1.884,4.112,7.009},modernMirrorFrame={0.631,3.585,2,0.882,7.19,2.36},modernMirrorGlass={0.699,3.585,2,0.565,6.93,2.1}}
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
return count .. " modern parts ready"
