-- The middle of the hotel. Every hallway goes round it: past the railing you
-- look down on the floors below, a big chandelier and the marble hall at the
-- bottom, with as many floors under you as your own floor has (three at most).
-- Only drawn on this screen, like the city round the lobby.

local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local World3D = require(Shared.World3D)

local Atrium = {}

local STOREY = 14 -- studs from one floor to the next
local DEEPEST = 3
local WIDE = 3 -- tiles across a hallway
local WOOD, CREAM, GOLD = Color3.fromRGB(92, 50, 32), Color3.fromRGB(240, 226, 200), Color3.fromRGB(214, 164, 74)
local PLANKS, STONE = Color3.fromRGB(120, 78, 50), Color3.fromRGB(236, 226, 208)
-- What stands in the hall at the bottom: piece, tile, and which way it looks.
local FURNITURE = {
	{ "palm", 4, 4, 0 }, { "palm", 13, 4, 0 }, { "palm", 4, 13, 0 }, { "palm", 13, 13, 0 },
	{ "tradsofa", 3.6, 8, 0 }, { "tradsofa", 8, 3.6, 1 },
}
local SKY = Color3.fromRGB(96, 104, 170)
local TOWN = { Color3.fromRGB(58, 50, 92), Color3.fromRGB(70, 56, 100), Color3.fromRGB(50, 56, 98) }
local WARM = Color3.fromRGB(255, 206, 150)

local folder = Instance.new("Folder")
folder.Name = "HabloxAtrium"
folder.Parent = Workspace
local sides: { [string]: Folder } = {}
local hidden: { [string]: boolean } = {}
local room = 0

local function quiet(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
end

local function mesh(parent: Instance, name: string, at: CFrame, color: Color3, material: Enum.Material?, scale: Vector3?): MeshPart?
	local p = Meshes.place(parent, name, at, scale)
	if p then
		p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
		quiet(p)
	end
	return p
end

local function box(parent: Instance, from: Vector3, to: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Size = to - from
	p.Position = (from + to) / 2
	p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
	quiet(p)
	p.Parent = parent
	return p
end

local function lamp(parent: Instance, at: Vector3, range: number, brightness: number)
	local spot = box(parent, at - Vector3.one * 0.1, at + Vector3.one * 0.1, WARM)
	spot.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = WARM, range, brightness, false
	light.Parent = spot
end

-- One tile of a railing, or of the edge under it.
local function along(side: string, O: Vector3, plane: number, y: number, i: number): CFrame
	local T = World3D.TILE
	return if side == "x"
		then CFrame.new(O.X + plane, y, O.Z + i * T)
		else CFrame.new(O.X + (i + 1) * T, y, O.Z + plane) * CFrame.Angles(0, -math.pi / 2, 0)
end

local function build(grid: any, floor: number, mine: number)
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local top = World3D.tileTop(grid, 0, 0)
	local N = grid.width
	local L, W = N * T, WIDE * T
	local storeys = math.clamp(floor, 1, DEEPEST)
	local ground = top - storeys * STOREY
	local base = Instance.new("Folder")
	base.Name = "Middle"
	base.Parent = folder

	for k = 0, storeys do
		local y = top - k * STOREY
		-- The railing round the opening, and the moulding under it.
		if k < storeys then
			for _, side in ipairs({ "x", "z" }) do
				for i = WIDE, N - 1 do
					local at = along(side, O, W, y, i)
					mesh(base, "aRailWood", at, WOOD, Enum.Material.Wood)
					mesh(base, "aRailTurned", at, CREAM)
					mesh(base, "aRailBall", at, GOLD)
					mesh(base, "aEdge", at, WOOD, Enum.Material.Wood)
					mesh(base, "aEdgeGold", at, GOLD)
				end
				-- Columns from each floor to the one above.
				for i = WIDE, N, 4 do
					local at = if side == "x" then Vector3.new(O.X + W - 1.2, y - STOREY, O.Z + i * T) else Vector3.new(O.X + i * T, y - STOREY, O.Z + W - 1.2)
					if side == "x" or i > WIDE then
						mesh(base, "aColumn", CFrame.new(at), STONE, Enum.Material.Marble)
						mesh(base, "aColumnGold", CFrame.new(at), GOLD)
					end
				end
			end
		end
		if k > 0 then
			-- The floor below, with its own doors.
			if k < storeys then
				box(base, Vector3.new(O.X, y - 1, O.Z), Vector3.new(O.X + L, y, O.Z + W), PLANKS, Enum.Material.WoodPlanks)
				box(base, Vector3.new(O.X, y - 1, O.Z + W), Vector3.new(O.X + W, y, O.Z + L), PLANKS, Enum.Material.WoodPlanks)
				-- The same carpet as up here.
				local rugs = Instance.new("Folder")
				rugs.Name = "Rugs"
				for _, rug in ipairs(grid.rugs) do
					World3D.layRug(rugs, grid, rug)
				end
				for _, p in ipairs(rugs:GetDescendants()) do
					if p:IsA("BasePart") then
						quiet(p)
						p.Position -= Vector3.new(0, k * STOREY, 0)
					elseif p:IsA("Decal") then
						-- Dimmer, so our own floor stands out.
						p.Color3 = Color3.new(0.42, 0.4, 0.46)
					end
				end
				rugs.Parent = base
			end
			for _, side in ipairs({ "x", "z" }) do
				for i = 0, N - 1 do
					local kind = if side == "x" and i == 1 then "lift" elseif i >= 3 and i % 2 == 1 then "door" elseif i % 4 == 0 then "sconce" else nil
					World3D.hotelWall(sides[side], side, if side == "x" then O.X else O.Z, (if side == "x" then O.Z else O.X) + i * T, y, y - 1, y + STOREY - 1.4, kind, i)
				end
			end
			for i = 1, 3 do
				lamp(base, Vector3.new(O.X + 6, y + 9, O.Z + i * 18 - 4), 24, 0.5)
				lamp(base, Vector3.new(O.X + i * 18 + 2, y + 9, O.Z + 6), 24, 0.5)
			end
			if mine ~= room then
				return
			end
			task.wait()
			if mine ~= room then
				return
			end
		end
	end

	-- The marble hall at the bottom: a star, the fountain, and palms round it.
	local middle = Vector3.new(O.X + (W + L) / 2, ground, O.Z + (W + L) / 2)
	mesh(base, "aFloorA", CFrame.new(O.X, ground, O.Z), Color3.fromRGB(226, 210, 184), Enum.Material.Marble)
	mesh(base, "aFloorB", CFrame.new(O.X, ground, O.Z), Color3.fromRGB(104, 44, 48), Enum.Material.Marble)
	mesh(base, "aStarDisc", CFrame.new(middle), STONE, Enum.Material.Marble)
	mesh(base, "aStarGold", CFrame.new(middle), GOLD)
	mesh(base, "aStarRed", CFrame.new(middle), Color3.fromRGB(150, 42, 54))
	for _, f in ipairs(FURNITURE) do
		local ok, model = pcall(World3D.buildItem, grid, f[1], f[2], f[3], f[4], 0, -storeys * STOREY / World3D.PIXEL)
		if ok then
			for _, p in ipairs(model:GetDescendants()) do
				if p:IsA("BasePart") then
					quiet(p)
				end
			end
			model.Parent = base
		end
	end
	-- The chandelier hangs where you can look it in the eye.
	local hang = CFrame.new(middle.X, top - 9, middle.Z)
	local big = Vector3.new(1.5, 1.5, 1.5)
	mesh(base, "aChanGold", hang, GOLD, nil, big)
	mesh(base, "aChanGlow", hang, Color3.fromRGB(255, 214, 150), Enum.Material.Neon, big)
	local drops = mesh(base, "aChanDrops", hang, Color3.fromRGB(226, 240, 250), Enum.Material.Glass, big)
	if drops then
		drops.Transparency = 0.25
	end
	lamp(base, hang.Position + Vector3.new(0, 3, 0), 60, 0.9)
	lamp(base, middle + Vector3.new(0, 10, 0), 46, 0.7)

	-- The far walls close the hotel off; the windows look out on the town.
	for _, side in ipairs({ "fx", "fz" }) do
		local s = string.sub(side, 2)
		local plane = (if s == "x" then O.X else O.Z) + L
		for k = 0, 1 do
			local y = top - k * STOREY
			for i = 0, N - 1 do
				World3D.hotelFarWall(sides[side], s, plane, (if s == "x" then O.Z else O.X) + i * T, y, y - 2, if k == 0 then y + 13 else y + STOREY - 2, i % 4 == 1 or i % 4 == 2)
			end
		end
		local deep = top - STOREY - 2
		if ground < deep then
			local a, b = Vector3.new(O.X, ground - 1, O.Z), Vector3.new(O.X + L, deep, O.Z + L)
			box(sides[side], if s == "x" then Vector3.new(plane, a.Y, a.Z) else Vector3.new(a.X, a.Y, plane), if s == "x" then Vector3.new(plane + 0.8, b.Y, b.Z) else Vector3.new(b.X, b.Y, plane + 0.8), Color3.fromRGB(74, 42, 28), Enum.Material.WoodPlanks)
		end
		-- Behind each pair of windows: evening sky, and the rooftops of the town
		-- far off. (Small and flat against the glass, so that nothing of it
		-- shows over the top of the wall.) The higher the floor, the lower they are.
		local random = Random.new(if s == "x" then 3 else 5)
		for k = 0, 1 do
			local sill, lintel = top - k * STOREY + 6.4, if k == 0 then top + 10.8 else top - STOREY + 9.8
			for i = 1, N - 2, 4 do
				local from = (if s == "x" then O.Z else O.X) + i * T
				local sky = if s == "x"
					then box(sides[side], Vector3.new(plane + 0.82, sill, from), Vector3.new(plane + 0.95, lintel, from + 2 * T), SKY)
					else box(sides[side], Vector3.new(from, sill, plane + 0.82), Vector3.new(from + 2 * T, lintel, plane + 0.95), SKY)
				sky.Name = "Sky"
				local high = math.max(0.75 - (floor - k) * 0.05, 0.35)
				for j = 0, 5 do
					local kind = ({ "A", "B", "C", "D" })[random:NextInteger(1, 4)]
					local a = from + 0.7 + j * 1.32
					local tall = (lintel - sill) * high * random:NextNumber(0.7, 1) / 74
					local thin = if s == "x" then Vector3.new(0.012, tall, 0.085) else Vector3.new(0.085, tall, 0.012)
					local foot = if s == "x" then CFrame.new(plane + 0.66, sill, a) else CFrame.new(a, sill, plane + 0.66)
					mesh(sides[side], "sTower" .. kind, foot, TOWN[j % 3 + 1], nil, thin)
					-- A couple of lit windows each.
					for _ = 1, 2 do
						local at = foot.Position + Vector3.new(0, random:NextNumber(0.3, 0.8) * tall * 40, 0)
						local w = random:NextNumber(-0.3, 0.3)
						at += if s == "x" then Vector3.new(-0.1, 0, w) else Vector3.new(w, 0, -0.1)
						local half = if s == "x" then Vector3.new(0.03, 0.12, 0.09) else Vector3.new(0.09, 0.12, 0.03)
						box(sides[side], at - half, at + half, Color3.fromRGB(230, 180, 100), Enum.Material.Neon)
					end
				end
			end
		end
	end
	-- A low wall shows where they stand when they are out of the way.
	box(base, Vector3.new(O.X + L, top - 2, O.Z), Vector3.new(O.X + L + 0.6, top + 2.2, O.Z + W), WOOD, Enum.Material.Wood)
	box(base, Vector3.new(O.X, top - 2, O.Z + L), Vector3.new(O.X + W, top + 2.2, O.Z + L + 0.6), WOOD, Enum.Material.Wood)
	box(base, Vector3.new(O.X + L - 0.1, top + 2.2, O.Z), Vector3.new(O.X + L + 0.7, top + 2.45, O.Z + W), GOLD, Enum.Material.Metal)
	box(base, Vector3.new(O.X, top + 2.2, O.Z + L - 0.1), Vector3.new(O.X + W, top + 2.45, O.Z + L + 0.7), GOLD, Enum.Material.Metal)

	-- The camera moved while we were building: hide the right walls again.
	hidden = {}
end

-- Walls between the camera and the middle step out of the way.
local function hide(side: string, on: boolean)
	local f = sides[side]
	if not f or hidden[side] == on then
		return
	end
	hidden[side] = on
	for _, p in ipairs(f:GetDescendants()) do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = if on then 1 else 0
		elseif p:IsA("Light") then
			p.Enabled = not on
		end
	end
end

function Atrium.step(direction: Vector3)
	if next(sides) then
		hide("x", direction.X < -0.05)
		hide("z", direction.Z < -0.05)
		hide("fx", direction.X > 0.05)
		hide("fz", direction.Z > 0.05)
	end
end

function Atrium.setRoom(roomId: string, grid: any)
	room += 1
	folder:ClearAllChildren()
	sides, hidden = {}, {}
	if grid.style ~= "hall" then
		return
	end
	for _, side in ipairs({ "x", "z", "fx", "fz" }) do
		local f = Instance.new("Folder")
		f.Name = side
		f.Parent = folder
		sides[side] = f
	end
	task.spawn(build, grid, tonumber(string.match(roomId, "^hall:(%d+)")) or 1, room)
end

return Atrium
