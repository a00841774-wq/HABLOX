-- Puts the Blender top pieces (harp, telescope, crystal lamp, aquarium,
-- crystal tree, sky balloon, galaxy orb) into ReplicatedStorage.FurnitureModels.
-- Paste into Studio's Command Bar if they ever go missing; the game still
-- runs without them (it draws the simple block versions instead).
--
-- The parts come from tools/blender/top_pieces.py, uploaded as one model.
local ASSET_ID = 108922478423577
-- Middle and size of each part, in studs from its piece's tile corner.
local DATA = {harpGold={2.0000,4.8750,2.0000,1.5000,9.7500,3.2000},harpStrings={2.0000,4.8329,1.8627,0.0533,7.8442,1.7707},harpGem={2.0000,10.2000,3.2000,0.5400,1.0000,0.4677},teleDark={1.5125,3.3000,2.0000,2.7250,6.6000,3.0651},teleTube={2.1191,6.5056,2.0000,3.4044,4.4088,1.1030},teleGold={2.1462,6.5413,2.0000,3.7108,4.7570,1.5200},teleLens={3.4142,8.4626,2.0000,0.8650,0.6391,0.9848},teleStar={3.5500,10.3000,2.0000,1.1000,1.1000,1.1000},clampGold={2.0000,5.1500,2.0000,3.0000,10.3000,2.6517},clampGlow={2.0000,9.9850,2.0000,2.8400,1.5300,2.4917},clampCrystalA={2.3250,7.7750,2.0000,2.3500,2.3500,2.5981},clampCrystalB={1.6750,8.0750,2.0000,2.3500,1.7500,2.5981},aquaBase={2.0000,3.9250,4.0000,3.1000,7.8500,7.8000},aquaTrim={2.0450,4.2600,4.0000,3.2500,6.0400,7.8600},aquaSand={2.0000,2.9000,4.0000,2.6800,0.6000,7.3800},aquaRock={1.9885,3.5475,3.9057,2.1860,1.5950,6.3821},aquaPlant={1.9500,4.5515,4.0085,2.0617,3.3367,6.5588},aquaGlass={2.0000,4.8500,4.0000,2.8000,4.5000,7.5000},aquaFishA={1.7000,4.5517,2.0850,0.4063,0.8625,1.5088},aquaFishB={2.3000,5.7450,3.9391,0.3533,0.7500,1.3120},aquaFishC={1.8198,4.3275,6.3746,0.9638,1.0490,1.4354},aquaFishD={1.9460,5.0563,3.1842,1.3476,3.0755,1.7162},ctreeBase={2.0000,0.4750,2.0000,2.1000,0.9500,2.0681},ctreeTrunk={2.0054,4.7834,2.1135,2.5415,8.2830,2.4620},ctreeCrystalA={2.8095,8.3216,1.7412,2.3390,4.5568,2.9377},ctreeCrystalB={2.1946,8.2243,2.7996,1.9357,3.3622,2.5436},ctreeCrystalC={0.7756,8.1243,2.5221,1.4730,4.1622,1.2807},ctreeCrystalD={1.2336,8.2243,0.8362,1.3453,3.3622,1.3516},balloonBase={2.0000,0.5750,2.0000,1.3000,1.1500,1.2739},balloonRope={2.0000,2.8007,2.0000,1.3600,4.6015,1.3259},balloonBasket={2.0000,5.7750,2.0000,1.2400,1.3500,1.2400},balloonLines={2.0000,7.4250,2.0033,1.1063,1.8584,1.1032},balloonGold={2.0000,10.5600,2.0000,3.8092,8.2800,3.8092},balloonFlame={2.0000,7.5500,2.0000,0.3400,1.2000,0.3400},balloonClothA={2.0000,11.0850,2.0000,3.6419,5.8700,3.6419},balloonClothB={2.0000,11.0850,2.0000,3.6419,5.8700,3.6419},orbStand={2.0000,1.6000,2.0000,2.2000,3.2000,2.2000},orbGold={2.0141,3.0892,1.8155,2.1982,3.7784,2.1690},orbCore={2.0000,6.3000,2.0000,2.2400,2.2400,2.2400},orbArmA={1.8025,6.5035,1.9058,3.0544,1.0865,3.5442},orbArmB={2.1975,6.0965,2.0942,3.0544,1.0865,3.5442},orbStars={1.9750,6.9300,1.8900,3.3500,3.7400,3.2200}}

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
return count .. " top parts ready"
