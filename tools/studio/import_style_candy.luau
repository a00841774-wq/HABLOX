-- Puts the Blender parts of the candy furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 126136785456352
local DATA = {candysofaBiscuit={2.025,2.6,4,3.55,5.2,7.4},candysofaCream={2.3,3.05,4,3.1,3.9,7.3},candysofaHole={3.8,0.775,3.99,0.152,0.51,6.632},candysofaSprinkle={2.53,3.532,3.987,2.22,2.445,6.564},candychairCup={2,0.875,2,3.36,1.75,3.326},candychairCream={2.04,3.375,2,3.42,3.75,3.4},candychairCherry={0.95,5.868,2.07,0.8,1.537,0.919},candychairSprinkle={2.349,2.43,2.046,2.72,0.318,3.234},candystoolShell={2,1.2,2,3.24,2.4,3.24},candystoolCream={2,1.075,2,3.42,0.91,3.362},candytableDough={2,1.394,2,3.68,2.788,3.68},candytableIcing={1.993,2.486,2.012,3.764,0.695,3.755},candytableSprinkle={1.859,2.724,2.058,3.27,0.404,3.783},candylollyStick={2,2.3,2,2.2,4.6,2.2},candylollyGlow={2,6,2,0.6,3.6,3.6},candylollySwirl={2.33,6,2,0.04,3.182,3.182},candylollyBow={2.2,3.695,2,0.39,1.27,1.901},candyarchWhite={2,4.805,4,0.84,9.61,7.319},candyarchRed={2,4.828,4,0.9,9.657,7.4},candyarchSweet={2.055,4.864,4,1.81,9.728,8},candyhouseGinger={2,2.65,2,2.4,4.9,2.6},candyhouseIcing={2,2.625,2,3.9,5.25,3.9},candyhouseRed={2.268,2.475,2,2.764,4.35,3.289},candyhouseGreen={2.343,2.195,2,2.115,3.99,3.7},candyhouseGlow={3.2,2.73,2,0.12,2.36,2.24},candyconeWafer={2,2.15,2,2.7,3.6,2.7},candyconePink={2,4.595,2,3.302,2.01,3.268},candyconeMint={2,5.95,2,2.664,1.9,2.534},candyconeChip={2.015,7.224,2.063,2.399,2.478,2.591},candyconeStand={2,3.72,2,2.4,7.44,2.4},candybearGummy={2.3,2.635,2,2.6,5.07,2.6},candybearBelly={2.79,2.72,2,1.94,4.72,2.325},candybearFace={3.085,3.975,2,0.564,0.61,1.081},candychocoChoc={2,2.975,2,3,4.05,2.984},candychocoSilver={2,2.2,2,3.44,4.4,3.44},candychocoBerry={2.008,1.405,2.144,3.448,0.488,3.314},candychocoLeaf={2.028,1.672,2.139,3.302,0.063,3.194},candyrugWhite={4,0.05,4,7.5,0.1,7.5},candyrugRed={4,0.1,4,7.5,0.08,7.5}}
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
return count .. " candy parts ready"
