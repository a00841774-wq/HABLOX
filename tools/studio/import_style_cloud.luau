-- Puts the Blender parts of the cloud furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 94853430983664
local DATA = {cldsofaCloud={1.7,2.839,4,4.4,5.478,7.972},cldsofaSeat={2.55,2.05,4,2.5,0.9,4.9},cldsofaStar={2.15,3.226,2.2,0.6,1.447,1.522},cldmoonMoon={1.9,2.824,2.006,1.3,5.047,5.283},cldmoonSeat={2.05,2.15,1.875,2.2,0.8,2.25},cldmoonCloud={1.8,0.606,2,2.3,1.212,3.382},cldstarTop={2.167,2.1,2,3.166,0.7,3.329},cldstarLeg={2,0.95,2,2,1.9,1.98},cldtableCloud={2.05,1,2.074,3.4,2,3.226},cldtableTop={2,2.275,2,3.5,0.35,3.485},cldtableStar={2.004,2.47,2.087,1.807,0.1,1.726},cldlampMoon={2,5.497,1.901,0.8,3.191,3.001},cldlampPole={2,3.725,2.533,0.32,6.45,1.347},cldlampCloud={2.025,0.68,2.05,2.45,1.36,2.982},cldbowRed={2,3.175,4,0.8,5.55,6.7},cldbowYellow={2,2.965,4,0.8,5.13,5.86},cldbowGreen={2,2.755,4,0.8,4.71,5.02},cldbowBlue={2,2.545,4,0.8,4.29,4.18},cldbowCloud={1.95,0.826,4,2.7,1.653,7.882},cldsheepWool={1.845,2.048,1.974,2.735,2.805,2.604},cldsheepFace={2.305,1.575,2,2.59,3.15,2.14},cldsheepEye={3.5,2.72,2,0.26,0.26,0.767},cldsheepPink={2.93,2.1,2,1.54,0.88,1.162},cldjarGlass={2,1.85,2,2.7,3.5,2.7},cldjarStar={1.975,1.645,1.989,1.05,2.67,1.777},cldjarLid={2.025,3.533,2,2.19,1.033,2.14},cldcastleCloud={2.075,0.971,4.025,3.65,1.942,7.523},cldcastleWall={1.7,3.15,4,1.955,4.7,5.626},cldcastleRoof={1.7,5.64,4,2.295,3.32,5.874},cldcastleGold={2.085,4.35,4,1.07,6.3,4.485},cldcastleGlow={2.463,3.735,4,0.174,2.17,4.52},cldswingCloud={2.025,7.317,3.925,2.65,2.835,6.62},cldswingRope={2.125,4.35,4,1.688,4.726,5.14},cldswingWood={2.1,2.825,4,2.5,2.15,5.7},cldswingSeat={2.2,2.275,4,2.1,0.55,4.8},cldrugCloud={4.025,0.11,4,7.55,0.1,7.581},cldrugEdge={4.025,0.05,4,7.85,0.1,7.88},cldrugStar={4.204,0.18,4.094,3.772,0.12,3.494}}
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
return count .. " cloud parts ready"
