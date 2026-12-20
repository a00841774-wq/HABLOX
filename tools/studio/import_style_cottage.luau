-- Puts the Blender parts of the cottage furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 133665682670804
local DATA = {cottagesofaBody={1.921,2.845,4,3.659,4.289,7.9},cottagesofaSkirt={2.025,0.55,4,3.57,1,7.72},cottagesofaPetal={2.543,2.776,4,2.654,3.549,8},cottagesofaHeart={2.593,2.777,4,2.773,3.075,8.219},cottagechairWood={1.79,2.775,2,3.02,5.55,2.68},cottagechairCushion={2.025,2.575,2,2.71,0.55,2.66},cottagechairHeart={0.71,4.13,2,0.14,0.744,0.832},cottagetableCloth={2,2.5,2,4.025,2,4.025},cottagetableLace={2,2.445,2,4.144,2.31,4.144},cottagetableLeg={2,1.7,2,2.2,3.4,2.167},cottagetableTea={2.025,3.995,2.05,2.33,0.91,2.168},cottagetableCake={2.75,3.815,2.75,0.84,0.55,0.84},cottagebenchWood={2.05,2.6,4,2.9,5.2,7.6},cottagebenchPillow={1.275,2.85,4,0.832,1.498,6.5},cottagebenchFlower={1.655,2.902,4.1,0.34,1.067,6.266},cottagehutchWood={1.15,4.09,4,2.3,8.22,7.5},cottagehutchTop={1.275,2.075,4,2.55,3.05,7.8},cottagehutchKnob={2.46,2.2,4.405,0.24,1.64,5.77},cottagehutchPlate={0.871,5.686,4,0.939,4.173,6.68},cottagehutchBlue={1.008,5.551,4.133,1.023,3.902,6.373},cottagehutchFlower={1.12,4.98,7.017,0.97,0.551,0.902},cottagelampStem={2.282,3.353,1.853,1.56,5.116,1.988},cottagelampPot={2,0.65,2,2.2,1.3,2.2},cottagelampPetal={2.06,6.85,2,2.078,2.3,2.198},cottagelampGlow={2,6.95,2,0.9,1.5,0.88},cottagerugPetal={4,0.06,4,7.7,0.12,7.7},cottagerugLine={4,0.12,4,6.304,0.1,6.304},cottagerugHeart={4,0.085,4,2.8,0.17,2.8},cottagebarrowWood={1.805,1.243,2,3.389,2.515,2.7},cottagebarrowWheel={2.02,1.015,2,3.954,2.066,2.08},cottagebarrowLeaf={1.978,2.807,2.113,2.84,0.714,2.676},cottagebarrowPink={2.047,3.106,1.938,2.509,0.963,2.579},cottagebarrowYellow={2.212,3.102,2.27,2.59,0.899,1.958},cottagebarrowBlue={2.211,3.126,1.89,2.197,0.671,2.118},cottagestoveIron={1.95,4.384,2,2.8,8.831,2.8},cottagestoveDoor={3.336,1.95,2.055,0.432,1.8,1.91},cottagestoveFire={3.19,1.95,2,0.1,1.5,1.5},cottagestoveKettle={2.62,4.097,2,1.5,1.293,1.142},cottagebirdWood={2.1,3.55,2,2.3,7.1,2.2},cottagebirdRoof={2,6.611,2,2,1.538,2.756},cottagebirdHole={2.81,5.75,2,0.06,0.66,0.65},cottagebirdBird={2.876,5.205,2.55,0.948,0.95,0.64},cottagebirdBeak={3.125,5.314,2.25,0.75,0.432,0.62},cottagewellStone={3.989,1.175,4.014,5.231,2.35,5.095},cottagewellMortar={4,0.95,4,4.84,1.9,4.84},cottagewellWater={4,1.93,4,3.52,0.1,3.501},cottagewellWood={4.065,3.7,4.35,1.23,7.4,5.5},cottagewellRope={4.014,4.678,4,0.668,1.668,1.6},cottagewellRoof={4,7.77,4,5.46,2.26,5.54},cottagewellVine={5.147,2.964,4.563,3.767,5.661,4.709}}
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
return count .. " cottage parts ready"
