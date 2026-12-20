-- Puts the Blender parts of the museum furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 125201127004016
local DATA = {museumdinoBone={4,4.385,4,7.5,7.23,2.417},museumdinoTooth={6.85,6.495,4,1.456,0.91,0.98},museumdinoEye={6.534,7.5,4,1.843,0.5,1.455},museumdinoPlinth={4,0.39,4,7.4,0.78,6.2},museumdinoBrass={5.03,2.2,4,4.981,3.6,2},museumbenchWood={2,0.775,4,2.8,1.55,7.3},museumbenchLeather={2.015,2,4.015,2.93,1,7.416},museumbenchButton={2,1.995,4.01,2.94,1.03,7.141},museumropeBrass={2,1.8,2,0.9,3.6,3.986},museumropeRope={2,2.38,2,0.28,1.239,3.298},museumcaseWood={2,1.575,2,2.6,3.15,2.6},museumcaseBrass={2,3.785,2,2.32,3.77,2.32},museumcaseGlass={2,4.375,2,2.2,2.45,2.2},museumcasePillow={2,3.435,2,1.7,0.63,1.7},museumcaseCrown={1.955,4.245,2,1.65,1.19,1.667},museumcaseGem={1.931,4.05,2,1.583,0.28,1.649},museumknightSteel={2,3.625,2,1.96,6.45,3.04},museumknightDark={2.062,4.835,2,1.725,2.57,1.6},museumknightBase={2.05,0.2,2,2.7,0.4,2.8},museumknightPlume={1.641,6.65,2,1.44,1.664,0.4},museumknightSword={2.77,1.725,2,0.1,2.55,0.2},museumknightGold={2.826,3.813,2,0.412,1.727,1.1},museumglobeSea={2,3.5,2,2.8,2.8,2.785},museumglobeLand={2.136,3.709,2.016,2.598,2.386,2.809},museumglobeWood={2,0.975,2,2.3,1.95,2.3},museumglobeBrass={2,3.469,2.462,0.4,3.345,2.486},museumvaseClay={2,4.375,2,2,3.55,1.989},museumvaseBlack={2,4.394,1.996,2.097,3.068,2.25},museumvaseStone={2,1.3,2,2.4,2.6,2.4},museumbustStone={2,1.2,2,2.4,2.4,2.4},museumbustMarble={2.075,4.169,2,1.57,3.537,2.284},museumbustPhones={2.05,5.358,2,0.84,1.544,1.76},museumbustShine={2.05,5,2,0.4,0.4,1.86},museumeaselWood={1.625,3.45,2.004,2.462,6.949,2.809},museumeaselCanvas={2.21,4.253,2,0.815,3.865,3.1},museumeaselSky={2.103,4.944,2,0.532,2.098,2.7},museumeaselHill={2.305,3.888,2.001,0.431,1.364,2.701},museumeaselSun={2.323,3.938,2.025,0.814,3.232,2.05},museummeteorRock={1.967,3.558,1.968,2.587,2.823,2.696},museummeteorGlow={2.005,3.514,2.06,2.326,2.378,2.32},museummeteorStand={2,1.451,2,3,2.902,3},museumrugRed={4,0.05,4,7.4,0.1,7.4},museumrugGold={4,0.095,4,6.8,0.09,6.8},museumrugFringe={4.03,0.025,4,7.26,0.05,7.8},museumlampBrass={2.049,3.645,2,1.798,7.29,1.683},museumlampShade={3.148,6.708,2,1.416,1.028,1.5},museumlampBulb={3.1,6.55,2,0.65,0.66,0.634}}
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
return count .. " museum parts ready"
