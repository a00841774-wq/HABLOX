-- Puts the Blender parts of the space furniture style into
-- ReplicatedStorage.FurnitureModels. Paste into Studio's Command Bar if they
-- ever go missing. The parts come from tools/blender/style_sets.py.
local ASSET_ID = 97996106739640
local DATA = {spacepodFoot={2,0.8,2,2.8,1.6,2.78},spacepodShell={1.645,3.449,2,3.385,4.194,4.177},spacepodRim={2.733,3.661,2,1.39,3.897,4.057},spacepodCushion={1.987,3.236,2,2.725,2.573,2.5},spacerocketPad={2,1.104,2,2.4,2.209,2.382},spacerocketFlame={2.04,1.24,2,1.54,1.72,1.579},spacerocketBody={2,3.9,2,2,3.6,2},spacerocketRed={2.357,4.425,2,2.525,6.15,2.916},spacerocketFrame={2,4.35,2,2.16,1,0.985},spacerocketWindow={2,4.35,2,2.06,0.74,0.729},spacetableFoot={2,1.9,2,2,3.8,2},spacetablePlanet={2,1.85,2,2.9,2.9,2.879},spacetableBands={1.98,1.886,1.972,2.914,2.503,2.854},spacetableRing={2,1.85,2,3.786,1.361,3.84},spacetableTop={2,3.95,2,3.6,0.3,3.585},spacerugBase={4,0.06,4,7.5,0.12,7.5},spacerugOrbits={4,0.125,4,6.7,0.05,6.7},spacerugSun={4,0.14,4,1.6,0.08,1.591},spacerugWarm={3.202,0.145,5.253,4.96,0.09,1.626},spacerugCool={4.93,0.145,1.944,4.456,0.09,1.412},spacebotBody={2,2.15,2,1.7,2,2.1},spacebotHead={2,4.25,2,1.8,1.5,2.4},spacebotDark={2,2.36,2,2.3,4.72,2.5},spacebotEyes={2.985,4.196,2,0.11,0.609,1.093},spacebotOrange={2.325,3.85,2.188,1.35,4.3,3.623},spacebotPanel={2.86,2.125,2,0.12,0.95,1.1},spacebotHeart={2.93,2.091,2,0.1,0.629,0.704},spacesuitStand={2,0.2,2,2.6,0.4,2.8},spacesuitCloth={1.95,3.785,2,2.04,5.97,3.107},spacesuitOrange={1.95,2.7,2,1.8,4.64,3.383},spacesuitPack={1.75,4.38,2,2,3.26,2.52},spacesuitVisor={2.58,5.75,2,0.96,1.1,1.548},spacesuitLights={2.76,3.715,2,0.18,0.51,0.74},spaceflagMoon={2,0.575,2,3,1.15,2.97},spaceflagCraters={2.206,0.823,1.726,2.426,0.512,2.312},spaceflagPole={2,3.315,2.15,0.3,5.03,2.4},spaceflagCloth={2,4.515,2.245,0.34,1.53,2.15},spaceflagStar={2,4.568,2.25,0.24,0.904,0.951}}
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
return count .. " space parts ready"
