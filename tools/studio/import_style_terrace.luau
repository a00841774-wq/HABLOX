-- Puts the Blender parts of the terrace furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 92758011935301
local DATA = {terraceSofaWood={2.04,2.075,4,3.48,4.15,7.52},terraceSofaFabric={2.076,3.009,4,3.287,3.178,6.56},terraceSofaPillow={1.525,3.025,4.025,1,1.375,6.253},terraceSofaThrow={0.989,3.73,4.1,1.258,2.26,1.3},terraceArmchairWood={2.04,2.075,2,3.48,4.15,3.52},terraceArmchairFabric={2.076,3.009,2,3.287,3.178,2.6},terraceArmchairPillow={1.525,3.025,2,0.935,1.361,1.392},terraceCoffeeWood={2,0.925,2.01,3.2,1.85,3.18},terraceCoffeeTray={2,1.95,2,1.9,0.2,1.9},terraceCoffeeCandles={2.01,2.34,2.074,0.92,0.8,0.98},terraceCoffeeFlames={2.025,2.65,2.05,0.69,0.7,0.734},terraceTableMetal={2,2.075,2,3.4,4.17,3.4},terraceTableGlass={2,4.53,2,0.68,0.74,0.68},terraceTableGlow={2,4.49,2,0.24,0.42,0.24},terraceChairMetal={1.92,2.449,2,2.5,4.917,2.16},terraceChairSlats={1.862,3.687,2,2.316,2.773,2.3},terraceParasolPole={2,4.66,2,3.534,9.32,3.534},terraceParasolA={2,7.83,2,6.24,2.341,6.24},terraceParasolB={2,7.83,2,6.24,2.341,6.24},terraceLanternFrame={2.05,1.785,2,2.25,3.57,2.45},terraceLanternCandle={2.076,0.677,2.04,1.756,1.075,1.971},terraceLanternFlame={2.087,1.17,2.055,1.547,1.137,1.784},terraceTreePot={2,1.085,2,2.3,2.17,2.3},terraceTreeSoil={2,2.09,2,1.9,0.38,1.9},terraceTreeTrunk={1.976,3.748,2.001,1.429,3.351,0.988},terraceTreeLeaf={2.033,5.877,1.928,3.955,2.24,3.697},terraceScreenWood={2,3.87,4,1.4,7.74,7.84},terraceScreenVine={2,3.599,3.52,1.305,6.432,6.74},terraceScreenFlower={2,3.676,3.58,1.32,6.221,6.509},terraceRugBase={4,0.06,4,7.4,0.12,7.4},terraceRugStripes={4,0.075,3.99,7.96,0.15,7.181},terracePoufWeave={2,1.1,2,3.12,2.2,3.097},terracePoufCushion={2,2.35,2,2.44,0.6,2.44},terraceHammockStand={2,2.062,4,2.6,4.123,7.807},terraceHammockRope={2,3.302,4,2.4,1.14,7.235},terraceHammockClothA={1.808,2.1,4,1.917,1.6,5},terraceHammockClothB={2.192,2.1,4,1.917,1.6,5}}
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
return count .. " terrace parts ready"
