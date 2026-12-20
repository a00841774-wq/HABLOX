-- Puts the Blender city pieces, set 4 (New York house fronts, stepped and
-- glass towers) into ReplicatedStorage.CityModels. Paste into Studio's
-- Command Bar if they ever go missing.
--
-- The pieces come from tools/blender/city_set4.py, uploaded as one model.
local ASSET_ID = 93742586827298
-- Middle and size of each piece, in studs from its own starting point.
local DATA = {nyWalkAGlass={0.1400,31.2000,0.0000,0.0000,37.2000,21.1000},nyWalkALit={0.2000,31.2000,0.0000,0.0000,37.2000,21.1000},nyWalkAFrame={0.1700,31.3400,0.0000,0.3400,37.4800,21.6600},nyWalkATrim={0.4500,31.0000,0.0000,0.9000,40.2000,24.0000},nyWalkAShop={0.5000,5.3000,0.0000,1.0000,10.6000,23.2000},nyWalkAShopGlass={0.4000,5.1500,0.0000,0.0000,7.1000,22.4000},nyWalkAAwning={2.6500,7.7750,0.0000,3.5000,2.8500,22.4000},nyWalkACornice={1.4500,55.5500,0.0000,2.9000,5.9000,24.0000},nyWalkBGlass={0.1400,27.1000,0.0000,0.0000,29.0000,21.0000},nyWalkBLit={0.2000,27.1000,3.0000,0.0000,29.0000,15.0000},nyWalkBFrame={0.1700,27.2400,0.0000,0.3400,29.2800,21.5600},nyWalkBTrim={0.4000,26.8750,0.0000,0.8000,31.9500,24.0000},nyWalkBShop={0.5000,5.3000,0.0000,1.0000,10.6000,23.2000},nyWalkBShopGlass={0.4000,5.1500,0.0000,0.0000,7.1000,22.4000},nyWalkBAwning={2.6500,7.7750,0.0000,3.5000,2.8500,22.4000},nyWalkBCornice={-0.0500,47.3500,0.0000,2.1000,5.5000,24.0000},nyLoftGlass={0.1400,33.9000,0.0000,0.0000,42.6000,28.6000},nyLoftLit={0.2000,33.9000,0.0000,0.0000,42.6000,28.6000},nyLoftFrame={0.1700,33.9000,0.0000,0.3400,42.6000,29.1600},nyLoftTrim={0.6500,34.2500,0.0000,1.3000,46.7000,31.4000},nyLoftShop={0.5000,5.3000,0.0000,1.0000,10.6000,29.2000},nyLoftShopGlass={0.4000,5.1500,0.0000,0.0000,7.1000,28.4000},nyLoftAwning={2.6500,7.7750,0.0000,3.5000,2.8500,28.4000},nyLoftCornice={1.0000,58.9000,0.0000,2.0000,2.6000,30.0000},nyFlatsGlass={0.1400,51.1000,0.0000,0.0000,77.0000,24.3000},nyFlatsLit={0.2000,51.1000,0.0000,0.0000,77.0000,24.3000},nyFlatsFrame={0.1700,51.2400,0.0000,0.3400,77.2800,24.8600},nyFlatsTrim={0.4000,47.7500,0.0000,0.8000,73.7000,28.0000},nyFlatsShop={0.5000,5.3000,0.0000,1.0000,10.6000,27.2000},nyFlatsShopGlass={0.4000,5.1500,0.0000,0.0000,7.1000,26.4000},nyFlatsAwning={2.6500,7.7750,0.0000,3.5000,2.8500,26.4000},nyFlatsCornice={1.0000,93.9000,0.0000,2.0000,2.6000,28.0000},nyBrownGlass={0.1400,24.9000,0.0000,0.0000,22.6000,15.8000},nyBrownLit={0.2000,33.3000,-6.4000,0.0000,5.8000,3.0000},nyBrownFrame={0.1700,25.0400,0.0000,0.3400,22.8800,16.3600},nyBrownTrim={0.4500,24.2000,0.0000,0.9000,26.6000,20.0000},nyBrownCornice={1.4500,41.7500,0.0000,2.9000,5.9000,20.0000},nyBrownStoop={4.1000,6.0000,0.1000,8.2000,12.0000,19.8000},nyBrownDoor={0.1250,7.4500,-6.4000,0.2500,5.9000,4.0000},nyBrownIron={4.9750,3.8750,0.2000,5.4100,6.5500,19.6000},nyBrownLow={0.1600,6.1000,3.4000,0.0000,9.8000,9.0000},nyDecoABody={0.0000,73.6500,0.0000,43.8000,147.3000,43.8000},nyDecoADark={0.0000,78.5300,0.0000,42.2400,135.0600,42.2400},nyDecoAGlass={0.0000,74.9200,0.0000,42.4000,125.8400,42.4000},nyDecoALit={0.0000,74.9200,0.0000,42.5600,125.8400,42.5600},nyDecoBBody={0.0000,59.6500,0.0000,43.8000,119.3000,37.8000},nyDecoBDark={0.0000,64.5300,0.0000,42.2400,107.0600,36.2400},nyDecoBGlass={0.0000,61.4200,0.0000,42.4000,98.8400,36.4000},nyDecoBLit={0.0000,61.4200,0.0000,42.5600,98.8400,36.5600},nyDecoCBody={0.0000,57.6500,0.0000,41.8000,115.3000,41.8000},nyDecoCDark={0.0000,62.5300,0.0000,40.2400,103.0600,40.2400},nyDecoCGlass={0.0000,58.9200,0.0000,40.4000,93.8400,40.4000},nyDecoCLit={0.0000,58.9200,0.0000,40.5600,93.8400,40.5600},nyDecoACrown={0.0000,171.5000,0.0000,17.2000,49.0000,17.2000},nyDecoAGlow={0.0000,153.9150,0.0000,15.2000,11.8300,15.2000},nyDecoBCrown={0.0000,140.5000,0.0000,19.0000,43.0000,19.0000},nyDecoBGlow={0.0000,130.1000,0.0000,16.4000,15.0000,16.4000},nyDecoCCrown={0.0000,143.5000,0.0000,18.4000,57.0000,18.4000},nyDecoCGlow={0.0000,123.5000,0.0000,16.2400,13.0000,16.2400},nyGlassABody={0.0000,78.5000,0.0000,36.8000,157.0000,26.8000},nyGlassAGlass={0.0000,74.3800,0.0000,36.2400,130.7600,26.2400},nyGlassATrim={0.0000,76.7500,0.0000,36.8000,137.5000,26.8000},nyGlassALit={0.0000,74.3800,0.0000,36.4000,130.7600,26.4000},nyGlassBBody={0.0000,98.5000,0.0000,16.8000,197.0000,16.8000},nyGlassBGlass={0.0000,95.3800,0.0000,16.2400,172.7600,16.2400},nyGlassBTrim={0.0000,96.7500,0.0000,16.8000,177.5000,16.8000},nyGlassBLit={0.0000,95.3800,0.0000,16.4000,172.7600,16.4000},nyBlockABody={0.0000,26.7000,0.0000,40.0000,53.4000,40.0000},nyBlockATrim={0.0000,33.6000,0.0000,42.4000,46.0000,42.4000},nyBlockADark={0.0000,33.4500,0.0000,40.3000,41.7000,40.3000},nyBlockALit={0.0000,25.8000,0.0000,40.5000,47.6000,40.5000},nyBlockBBody={0.0000,22.7000,0.0000,32.0000,45.4000,42.0000},nyBlockBTrim={0.0000,29.6000,0.0000,34.4000,38.0000,44.4000},nyBlockBDark={0.0000,29.4500,0.0000,32.3000,33.7000,42.3000},nyBlockBLit={0.0000,21.8000,0.0000,32.5000,39.6000,42.5000},stairHouse={0.0000,3.7500,0.0000,8.0000,7.5000,5.2000},stairHouseDark={2.6500,4.0000,0.0000,3.7000,8.0000,6.0000},steamStack={0.0000,4.2000,0.0000,3.0000,8.4000,2.9248},steamStackBands={0.0000,4.4500,0.0000,2.0000,5.7000,1.9499}}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local import = game:GetObjects("rbxassetid://" .. ASSET_ID)[1]
local folder = ReplicatedStorage:FindFirstChild("CityModels")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "CityModels"
	folder.Parent = ReplicatedStorage
end
local count = 0
for _, source in import:GetDescendants() do
	local d = source:IsA("MeshPart") and DATA[source.Name]
	if d then
		local old = folder:FindFirstChild(source.Name)
		if old then
			old:Destroy()
		end
		local p = source:Clone()
		p.Size = Vector3.new(math.max(d[4], 0.02), math.max(d[5], 0.02), math.max(d[6], 0.02))
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.Material = Enum.Material.SmoothPlastic
		p.DoubleSided = true
		p.Color = Color3.new(1, 1, 1)
		-- The pivot is the piece's own starting point, facing +X.
		-- (The importer turns meshes half way round.)
		p.PivotOffset = (CFrame.new(d[1], d[2], d[3]) * CFrame.Angles(0, math.pi, 0)):Inverse()
		p:PivotTo(CFrame.new())
		p.Parent = folder
		count += 1
	end
end
import:Destroy()
return count .. " city pieces ready"
