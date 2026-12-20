-- Puts the Blender parts of the dino furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 77346867722080
local DATA = {dinosofaGreen={2.05,2.55,4.17,3.5,5.1,7.549},dinosofaBelly={2.35,2.625,4.509,2.7,2.25,6.518},dinosofaSpike={2.151,3.199,4.233,3.478,6.298,6.605},dinosofaEye={3.135,3.95,7.275,1.19,0.42,1.47},dinoeggShell={2.001,3.159,2,3.639,5.817,3.638},dinoeggSeat={2,1.56,2,3.24,2.12,3.24},dinoeggSpot={1.992,2.739,2.015,3.709,3.699,3.767},dinoeggNest={2,0.4,2,3.74,0.8,3.713},dinorockStone={2.002,1.1,1.997,3.564,2.2,3.364},dinorockMoss={2.039,2.09,2,3.162,1.02,3.169},dinoslabStone={2,2.575,4,3.2,0.45,7.2},dinoslabBone={2,1.25,4,2.872,2.372,6.376},dinoslabPrint={2.235,2.81,3.8,1.919,0.06,4.488},dinovolcRock={2.019,2.075,1.966,3.87,4.15,3.871},dinovolcLava={2.18,2.725,1.96,3.03,3.35,2.646},dinovolcSmoke={2.075,5.845,2.015,1.55,2.589,1.653},dinopalmTrunk={1.955,2.76,2,1.79,5.12,1.7},dinopalmLeaf={2.06,5.207,2.1,4.04,1.887,3.902},dinoskullRock={1.962,1.25,2,3.475,2.5,3.316},dinoskullBone={2.325,2.65,2,2.85,2.9,2.285},dinoskullDark={2.6,3.125,2,2.14,1.09,2.579},dinotrikeBlue={2.016,1.175,2,4.468,2.35,2.929},dinotrikeFrill={2.91,1.815,2,1.305,2.861,3.138},dinotrikeHorn={2.79,1.193,2,3.18,2.346,2.78},dinotrikeEye={3.65,1.45,2,0.32,0.32,1.764},dinotrikeSaddle={1.65,1.75,2,1.8,1.7,3.16},dinonestStraw={2,0.64,2,3.92,1.26,3.891},dinonestEgg={2.076,1.504,2.025,2.927,1.708,2.9},dinonestSpot={2.66,1.615,1.97,2.08,1.23,2.307},dinonestBaby={2.875,2.275,2,1.35,2.15,1.388},dinonestFace={3.376,2.893,2,0.413,0.275,1.147},dinonestHat={2.873,3.399,1.988,1.202,0.71,1.212},dinofenceBone={2,1.8,4,0.616,3.516,7.678},dinofenceRope={2,1.565,4,0.72,1.37,7.302},dinosignWood={1.9,2.925,4,0.56,5.85,7},dinosignText={2.15,3.993,3.965,0.22,0.852,6.354},dinosignLeaf={1.9,2.965,4,1.7,6.07,7.499},dinosignHead={2.1,5.7,4,1.6,1.6,2.483},dinosignEye={2.724,5.885,4,0.428,0.47,1.323},dinosignSpike={1.89,6.593,4,1.285,0.78,0.418},dinorugSand={4,0.06,4,7.4,0.12,7.4},dinorugGreen={4.67,0.135,4,4.991,0.07,4.231},dinorugEdge={4,0.135,4,7.16,0.07,7.16},dinorexGreen={1.68,2.3,2.078,3.599,4.6,3.443},dinorexHead={2.25,5.7,2,3.3,2.8,2.588},dinorexBelly={2.325,2.65,2,1.45,3.1,1.7},dinorexWhite={2.94,2.63,2,1.78,5.24,3},dinorexEye={3.05,6.275,2,1.68,0.83,2.58},dinorexSpike={1.615,5.115,2,2.909,4.83,2.44}}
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
return count .. " dino parts ready"
