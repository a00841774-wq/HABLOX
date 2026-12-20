-- Puts the Blender parts of the zen furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 84628883077600
local DATA = {zengateRed={2,4.675,4,0.8,7.95,8.2},zengateDark={2,4.51,4,1.2,9.02,8.7},zengateRope={2.32,4.96,4,0.28,2.04,5.505},zenbridgeDeck={2,1.12,4,2.7,1.66,7.24},zenbridgeRed={2.01,1.915,4,3.24,3.77,7.328},zenbridgeGold={2.01,3.362,4,3.34,1.936,7.388},zenbridgeWater={2,0.01,4,3.4,0.26,4.8},zenbridgeStone={2.002,0.25,4.005,3.802,0.5,6.135},zenkoiStone={3.992,0.553,3.816,7.698,1.107,7.497},zenkoiWater={4,0.26,4,6.5,0.52,6.5},zenkoiWhite={3.81,0.545,4.394,3.671,0.19,3.814},zenkoiOrange={4.446,0.557,3.819,3.103,0.214,3.639},zenkoiRed={2.94,0.605,3.478,0.691,0.119,0.833},zenkoiPad={4,1.371,4.049,7.42,2.143,6.32},zenkoiLotus={3.988,0.857,4.4,4.18,0.341,0.8},zenlanternStone={2,3.2,2,3.4,6.4,2.945},zenlanternMoss={1.979,2.642,1.951,2.66,5.004,2.482},zenlanternGlow={2,3.86,2,1.32,1.12,1.143},zenblossomTrunk={2.064,2.997,2.09,1.628,5.15,2.898},zenblossomBed={2,0.31,2,3.2,0.62,3.2},zenblossomStone={2.048,0.37,2.006,3.854,0.74,3.797},zenblossomPink={2.05,6.301,2.117,3.572,3.284,4.341},zenblossomPale={2.034,3.993,2.067,3.797,7.946,4.402},zenspoutCane={2.05,2.4,2.087,2.801,4.4,2.425},zenspoutPin={1.37,3.115,2.059,1.42,2.485,2.381},zenspoutStone={2.019,0.575,2.185,3.562,1.15,3.268},zenspoutWater={2.75,2.368,1.55,1.4,2.775,1.331},zenspoutLeaf={1.941,2.735,2.272,4.135,4.77,3.777},zensandFrame={2,0.3,4,3.6,0.6,7.6},zensandSand={2,0.175,4,3.1,0.35,7.1},zensandLine={2.069,0.35,4.001,2.952,0.09,7.01},zensandStone={2.051,0.8,3.96,2.361,1.6,4.706},zensandMoss={2.2,0.959,3.889,2.163,1.46,4.763},zenbenchWood={1.017,4.1,4.558,4.765,8.2,8.315},zenbenchCloth={1.025,4.575,4.875,4.95,7.45,7.85},zenbenchWhite={1,4.94,5.225,3.8,5.68,6.05},zenbenchSweet={2.048,2.42,3.262,1.128,0.34,0.529},zenbenchPillow={2.05,2.265,5.45,2.1,0.37,1.5},zencushionCloth={2,0.45,2,3,0.8,3},zencushionDot={2,0.47,2,3.034,0.84,3.034},zendrumWood={2,3.6,2,2.3,3.44,3.44},zendrumSkin={2,3.6,2,2.4,2.84,2.84},zendrumStud={2.132,3.6,2,2.395,3.09,3.067},zendrumRed={2,1.2,2,2.2,2.466,3.512},zendrumStick={2.598,5.41,1.92,1.287,0.196,2.401},zencatWhite={2.125,2.861,1.775,2.55,4.821,3.25},zencatRed={2,2.549,2,3.5,5.098,3.481},zencatGold={3.08,1.884,2.25,0.52,1.992,1.44},zencatFace={3.068,2.749,2,0.484,2.798,2.816},zenmatStraw={4,0.05,4,7.4,0.1,7.4},zenmatEdge={4,0.085,4,7.4,0.11,7.4},zenmatGold={4,0.105,3.895,7.32,0.11,7.11}}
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
return count .. " zen parts ready"
