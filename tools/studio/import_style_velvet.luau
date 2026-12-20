-- Puts the Blender parts of the velvet furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 123412075285141
local DATA = {archcolumnRibs={2,4.525,2,1.957,7.15,1.957},archcolumnGroove={2,4.37,2,2.52,7.46,2.52},archruinRibs={1.7,2.425,1.8,1.792,2.95,1.792},archruinGroove={1.7,2.525,1.8,1.6,3.15,1.6},archruinBase={2.056,2.163,2.143,3.126,4.326,3.101},archfirePanels={1.875,5,4,1.25,7.9,7.4},velvetsofaSeat={2.25,1.725,4,3,1.45,6.5},velvetsofaBack={1.75,3.2,4,3.1,4.4,7.66},velvetsofaBrass={2.2,0.54,4,2.9,1.08,6.9},velvetsofaPillow={1.75,2.85,4,0.84,0.819,5.6},velvetchairSeat={2.1,1.75,2,2.8,1.5,2.78},velvetchairBack={1.444,2.725,2,2.087,3.55,3.396},velvetchairBrass={2.1,0.525,2,2.84,1.05,2.84},velvetstoolSeat={1.936,3.8,2,2.227,1.8,2.296},velvetstoolBrass={2,1.475,2,2,2.95,2},velvettableTop={2,3.515,2,3.24,0.33,3.24},velvettableBrass={2,2.1,2,3.4,4.2,3.4},velvettableLamp={2,4.6,2,1.04,0.9,1.024},velvetcoffeeTop={2,1.9,4,3.12,0.3,5.928},velvetcoffeeBrass={2,0.875,4,1.7,1.75,4.883},velvetcoffeeGlass={2.05,2.45,4,0.98,0.8,2.28},velvetcoffeeFlower={2.013,2.795,4.2,0.894,1.49,0.907},velvetlampBrass={2,4.36,2,3.2,8.72,3.2},velvetlampShade={2,7.4,2,3.255,2,3.255},velvetlampFringe={2,6.05,2,3.18,0.6,3.18},velvetlampGlow={2,6.75,2,0.84,0.84,0.819},velvetrugBase={4,0.06,4,7.6,0.12,7.6},velvetrugGold={4,0.135,4,7.6,0.07,7.6},velvetscreenFrame={1.95,3.46,3.995,1,6.92,7.291},velvetscreenCloth={1.95,3.65,3.966,0.823,6.2,6.944},velvetscreenFan={1.95,6.233,3.966,0.83,0.734,6.859},velvetcartBrass={2,2.14,2.059,3.44,4.279,3.539},velvetcartShelf={2,2.16,2,3.24,2,3.222},velvetcartOrange={2.034,2.87,2.084,1.859,3.22,1.94},velvetcartBerry={1.933,2.76,2.066,1.793,3,1.576},velvetcartFruit={2,3.565,2.7,1.2,0.81,1.182},velvetpalmPot={2,1.15,2,2.04,2.3,2.04},velvetpalmStem={1.782,4.125,2.227,4.502,4.263,4.711},velvetpalmLeaf={1.784,5.21,2.224,6.132,2.076,6.256},velvetjukeBody={1.55,2.825,2,2.5,5.65,3.1},velvetjukeTube={2.68,3.13,2,0.28,4.86,2.72},velvetjukeGold={2.775,1.775,2,0.45,1.95,2},velvetjukeGlass={2.595,4.075,2,0.09,2.15,1.9},velvetjukeDisc={2.65,4.1,2,0.06,1.44,1.429},velvetjukeLabel={2.67,3.705,1.99,0.1,1.31,1.58}}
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
return count .. " velvet parts ready"
