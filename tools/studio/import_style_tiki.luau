-- Puts the Blender parts of the tiki furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 139472333573133
local DATA = {cottagelampPetals={2.06,6.85,2,2.078,2.3,2.198},tikisofaCane={2.025,2.35,4,3.25,4.7,7.6},tikisofaCushion={2.148,2.82,4,3.005,2.94,6.76},tikisofaLeaf={2.329,3.185,3.94,2.284,1.63,5.182},tikichairRattan={1.885,3.294,2,3.43,6.589,4.005},tikichairWeave={1.819,3.045,2,2.921,5.25,2.632},tikichairCushion={2.043,2.998,2,2.714,1.995,2.388},tikistoolWood={2,1.225,2,2.4,2.45,2.382},tikistoolSkin={2,1.51,2,2.52,2.46,2.502},tikistoolRope={2,1.399,1.996,2.524,2.023,2.52},tikitableBoard={2,1.875,4,2.7,0.25,7.4},tikitableStripe={2,2.015,4,2.497,0.05,7},tikitableLegs={2,0.875,4,1.992,1.925,3.725},tikitableCoconut={2,2.34,3.95,1.44,0.68,2.14},tikitableMilk={2.026,2.924,3.95,1.231,0.678,1.865},tikitableFlower={1.797,2.74,3.85,1.016,0.2,1.733},tikihutCane={1.75,3.45,4,2.925,6.9,7.825},tikihutTop={2.025,1.9,4,3.25,2.8,7.8},tikihutThatch={2.016,7.773,4.001,4.997,3.054,8.41},tikihutRidge={1.95,8.069,4,3.442,2.962,8.4},tikihutFruit={2.6,3.862,3.801,0.92,1.275,5.899},tikihutLeaf={2.699,4.115,2.913,0.963,1.71,3.933},tikitorchCane={2.226,3.234,2,1.62,6.569,1.821},tikitorchBand={2,5.98,2,1.24,1.16,1.221},tikitorchFlameA={2,7.375,2,0.92,1.85,0.897},tikitorchFlameB={2.1,7,2,0.48,1,1.016},tikisurfStand={1.825,2.575,2,2.15,5.15,3.7},tikisurfA={1.72,4.5,1.1,1.16,8,1.5},tikisurfAStripe={1.733,4.6,1.1,0.638,3.4,1.52},tikisurfB={1.78,4,2.9,1.04,7,1.5},tikisurfBFlower={1.964,4.053,2.908,0.45,3.743,1.058},tikipalmTrunk={2.354,4.812,1.88,1.311,6.533,0.984},tikipalmPot={2,0.875,2,2.8,1.75,2.78},tikipalmSand={2,1.7,2,2.32,0.3,2.32},tikipalmLeaf={2.88,7.837,1.653,5.413,1.433,5.298},tikipalmNut={2.749,7.658,1.574,1.263,0.64,1.187},tikiparrotStand={2,3.043,2,1.9,6.086,3.199},tikiparrotBody={2.076,4.687,2,1.087,2.349,0.9},tikiparrotWing={1.767,3.868,2,0.62,1.794,1.63},tikiparrotTail={1.468,2.9,2,0.621,1.628,0.924},tikiparrotFace={2.42,5.2,2,0.39,0.4,0.811},tikiparrotBeak={2.713,5.095,2,0.451,0.47,0.73},tikiclamShell={2.154,2.273,2,3.531,4.245,3.583},tikiclamBed={2.1,0.925,2,2,0.85,2.1},tikiclamPearl={2.15,1.75,2,1.1,1.1,1.089},tikirugLeaf={5.367,0.06,4,5.167,0.12,6.286},tikirugVein={4.8,0.1,4,5.2,0.16,4.626},tikicanoeHull={1.49,4.525,2,2.02,9.05,3.34},tikicanoeShelf={1.45,4.525,2,1.3,5.65,2.84},tikicanoeA={1.6,5.175,1.885,0.84,2.85,2.01},tikicanoeB={1.51,4.8,2.16,1.02,5.9,1.92},tikicanoeLeaf={1.594,6.844,1.867,1.402,2.388,1.474}}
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
return count .. " tiki parts ready"
