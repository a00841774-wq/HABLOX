-- Puts the Blender parts of the pets furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 134297632952667
local DATA = {petLegFur={0,-0.29,0,0.5,0.98,0.48},petLegPaw={0.075,-0.74,0,0.69,0.36,0.56},petCollar={0.82,0.36,0,0.983,1.216,1.48},petTag={1.28,-0.25,0,0.16,0.34,0.34},petEyes={0.89,0.73,0,0.26,0.46,1.26},petShine={1,0.82,0.05,0.1,0.16,1.08},petSleep={0.959,0.669,0,0.135,0.188,1.4},catBodyFur={-0.075,0.01,0,2.35,1.34,1.44},catBodyCream={0.775,-0.16,0,0.85,0.92,1.04},catHeadFur={0.21,0.758,0,1.58,1.916,2.047},catHeadPink={0.66,0.997,0,1.24,1.134,1.747},catHeadCream={0.97,0.28,0,0.5,0.52,0.88},catTailFur={-0.397,0.595,0,1.251,1.655,0.38},catTailTip={-0.67,1.465,0,0.527,0.567,0.46},dogBodyFur={-0.125,0.02,0,2.45,1.36,1.48},dogBodyCream={0.775,-0.17,0,0.85,0.94,1.08},dogHeadFur={0.19,0.58,0,1.58,1.56,1.84},dogHeadEar={0.05,0.625,0,0.74,1.474,2.386},dogHeadCream={0.98,0.64,0,0.96,1.32,0.92},dogHeadNose={1.43,0.49,0,0.26,0.26,0.4},dogHeadTongue={1.24,-0.06,0,0.252,0.324,0.32},dogTailFur={-0.211,0.295,0,0.983,1.067,0.42},dogTailTip={-0.475,0.91,0,0.519,0.581,0.48},bunBodyFur={-0.05,0.015,0,2.2,1.53,1.8},bunBodyCream={0.765,-0.17,0,0.83,0.94,1.08},bunHeadFur={0.21,1.272,0,1.58,2.943,1.88},bunHeadPink={0.645,1.458,0,1.25,2.075,1.205},bunHeadCream={0.96,0.23,0,0.48,0.62,0.92},bunTailTip={-0.11,0.15,0,0.78,0.8,0.8},petBowl={0,0.23,0,1.64,0.46,1.628},petBowlFood={0,0.35,0,1,0.5,1},petBall={0,0,0,0.84,0.84,0.84},petBallStripe={0,0,0,0.92,0.143,0.92}}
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
return count .. " pets parts ready"
