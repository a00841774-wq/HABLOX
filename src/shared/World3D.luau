--!strict
-- Builds the 3D version of the room and its furniture as Roblox parts.
--
-- It uses the same room heightmaps (Layouts) and the same furniture boxes
-- (Furniture) as the 2D version, so both versions share one set of rules.
-- Tile (x, y) becomes a square on the ground: x runs along world X and
-- y along world Z. Box heights (art pixels in 2D) are scaled into studs.

local RoomGrid = require(script.Parent.RoomGrid)
local Furniture = require(script.Parent.Furniture)
local Config = require(script.Parent.Config)

local World3D = {}

World3D.TILE = 4 -- studs per tile
World3D.PIXEL = 0.2 -- studs per art pixel (furniture heights)
World3D.STEP = 1.2 -- studs per height level
World3D.ORIGIN = Vector3.new(0, 100, 0) -- where tile (0, 0) starts, high above the Baseplate
World3D.WALL_HEIGHT = 14

-- Room look. Level 0 is a warm wooden floor, raised levels are carpet.
local FLOOR_STYLE: { [number]: { color: Color3, alt: Color3, material: Enum.Material } } = {
	[0] = { color = Color3.fromRGB(196, 138, 88), alt = Color3.fromRGB(184, 126, 78), material = Enum.Material.WoodPlanks },
	[1] = { color = Color3.fromRGB(128, 82, 168), alt = Color3.fromRGB(118, 74, 158), material = Enum.Material.Fabric },
	[2] = { color = Color3.fromRGB(82, 156, 128), alt = Color3.fromRGB(74, 146, 118), material = Enum.Material.Fabric },
}
local SLAB_COLOR = Color3.fromRGB(92, 64, 52)
local PAPER_A = Color3.fromRGB(242, 214, 170) -- wallpaper stripes
local PAPER_B = Color3.fromRGB(230, 196, 150)
local PANEL = Color3.fromRGB(120, 72, 44) -- lower wooden panels
local TRIM = Color3.fromRGB(250, 238, 214)
local FRAME = Color3.fromRGB(250, 246, 236)
local DOOR_COLOR = Color3.fromRGB(26, 20, 36)

local function hexColor(c: number): Color3
	return Color3.fromRGB((c // 65536) % 256, (c // 256) % 256, c % 256)
end

local function shade(c: Color3, f: number): Color3
	return Color3.new(math.min(c.R * f, 1), math.min(c.G * f, 1), math.min(c.B * f, 1))
end

local function part(name: string, size: Vector3, center: Vector3, color: Color3, parent: Instance, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = center
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function materialNamed(name: string?): Enum.Material
	if name then
		local ok, m = pcall(function()
			return (Enum.Material :: any)[name]
		end)
		if ok and m then
			return m
		end
	end
	return Enum.Material.SmoothPlastic
end

-- Rooms sit side by side in the world, far apart; slot 0 is at ORIGIN.
World3D.ROOM_SPACING = 400

function World3D.originForSlot(slot: number): Vector3
	return World3D.ORIGIN + Vector3.new(slot * World3D.ROOM_SPACING, 0, 0)
end

-- Where tile (0, 0) of this room starts in the world.
function World3D.originOf(grid: RoomGrid.Grid): Vector3
	return grid.origin or World3D.ORIGIN
end

-- Height (in studs, world Y) of the top of a tile.
function World3D.tileTop(grid: RoomGrid.Grid, x: number, y: number): number
	local h = RoomGrid.height(grid, x, y) or 0
	return World3D.originOf(grid).Y + h * World3D.STEP
end

-- World position of the middle of a tile's top.
function World3D.tileCenter(grid: RoomGrid.Grid, x: number, y: number): Vector3
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	return Vector3.new(O.X + (x + 0.5) * T, World3D.tileTop(grid, x, y), O.Z + (y + 0.5) * T)
end

-- Which tile is under a world position (ignores height).
function World3D.tileAt(grid: RoomGrid.Grid, pos: Vector3): (number, number)
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	return math.floor((pos.X - O.X) / T), math.floor((pos.Z - O.Z) / T)
end

-- Middle of the whole room, for the camera.
function World3D.roomCenter(grid: RoomGrid.Grid): Vector3
	local T = World3D.TILE
	return World3D.originOf(grid) + Vector3.new(grid.width * T / 2, 2, grid.depth * T / 2)
end

-- Where windows and wall lamps go, by wall side and tile along the wall.
-- (Picked for the lounge; other rooms can list their own later.)
local WINDOWS = { x = { [3] = true, [8] = true }, z = { [5] = true, [7] = true } }
local SCONCES = { x = { [1] = true, [9] = true }, z = { [2] = true, [9] = true } }

-- Adds one piece to a wall. side "x" = the wall running along Z at world
-- X = plane; side "z" = the wall running along X at world Z = plane.
-- The wall is `thick` deep behind the plane; `out` makes trims stick out
-- into the room.
local function wallPiece(parent: Instance, side: string, plane: number, a0: number, a1: number, y0: number, y1: number, thick: number, out: number, color: Color3, material: Enum.Material?, name: string?): Part
	local depth = thick + out
	local mid = plane + (out - thick) / 2
	if side == "x" then
		return part(name or "Wall", Vector3.new(depth, y1 - y0, a1 - a0), Vector3.new(mid, (y0 + y1) / 2, (a0 + a1) / 2), color, parent, material)
	else
		return part(name or "Wall", Vector3.new(a1 - a0, y1 - y0, depth), Vector3.new((a0 + a1) / 2, (y0 + y1) / 2, mid), color, parent, material)
	end
end

-- One tile-wide stretch of wall: wooden panels, a rail, striped wallpaper,
-- a top trim, and maybe a window, a doorway or a wall lamp.
local function wallTile(parent: Instance, side: string, plane: number, a0: number, floorTop: number, bottom: number, wallTop: number, kind: string?)
	local T = World3D.TILE
	local a1 = a0 + T
	local thick = 0.8
	local panelTop = floorTop + 3.4
	-- Under the floor and the doorway.
	if kind == "door" then
		local doorTop = floorTop + 7.5
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		wallPiece(parent, side, plane, a0, a1, floorTop, doorTop, thick, 0, DOOR_COLOR, nil, "Doorway")
		wallPiece(parent, side, plane, a0, a0 + 0.3, floorTop, doorTop, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
		wallPiece(parent, side, plane, a1 - 0.3, a1, floorTop, doorTop, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
		wallPiece(parent, side, plane, a0, a1, doorTop, doorTop + 0.4, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
		for i = 0, 1 do
			wallPiece(parent, side, plane, a0 + i * T / 2, a0 + (i + 1) * T / 2, doorTop + 0.4, wallTop, thick, 0, if i == 0 then PAPER_A else PAPER_B)
		end
	else
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		wallPiece(parent, side, plane, a0, a1, floorTop, floorTop + 0.6, thick, 0.2, PANEL, Enum.Material.Wood, "Skirting")
		wallPiece(parent, side, plane, a0, a1, floorTop + 0.6, panelTop, thick, 0.05, shade(PANEL, 1.12), Enum.Material.WoodPlanks, "Panel")
		wallPiece(parent, side, plane, a0, a1, panelTop, panelTop + 0.35, thick, 0.25, TRIM, Enum.Material.Wood, "Rail")
		local y0 = panelTop + 0.35
		if kind == "window" then
			local sill, lintel = floorTop + 5.5, floorTop + 11.5
			for i = 0, 1 do
				local s0, s1 = a0 + i * T / 2, a0 + (i + 1) * T / 2
				local c = if i == 0 then PAPER_A else PAPER_B
				wallPiece(parent, side, plane, s0, s1, y0, sill, thick, 0, c)
				wallPiece(parent, side, plane, s0, s1, lintel, wallTop, thick, 0, c)
			end
			-- Frame, cross bars and a see-through pane: the city shows behind it.
			wallPiece(parent, side, plane, a0, a1, sill - 0.3, sill, thick, 0.45, FRAME, Enum.Material.Wood, "Sill")
			wallPiece(parent, side, plane, a0, a1, lintel, lintel + 0.3, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
			wallPiece(parent, side, plane, a0, a0 + 0.3, sill, lintel, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
			wallPiece(parent, side, plane, a1 - 0.3, a1, sill, lintel, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
			wallPiece(parent, side, plane, a0 + T / 2 - 0.1, a0 + T / 2 + 0.1, sill, lintel, thick, 0.1, FRAME, Enum.Material.Wood, "Frame")
			wallPiece(parent, side, plane, a0, a1, (sill + lintel) / 2 - 0.1, (sill + lintel) / 2 + 0.1, thick, 0.1, FRAME, Enum.Material.Wood, "Frame")
			local glass = wallPiece(parent, side, plane - 0.3, a0 + 0.3, a1 - 0.3, sill, lintel, 0.1, 0, Color3.fromRGB(170, 210, 255), Enum.Material.Glass, "Glass")
			glass.Transparency = 0.75
			glass.CastShadow = false
		else
			for i = 0, 1 do
				wallPiece(parent, side, plane, a0 + i * T / 2, a0 + (i + 1) * T / 2, y0, wallTop, thick, 0, if i == 0 then PAPER_A else PAPER_B)
			end
		end
		if kind == "sconce" then
			-- A small brass wall lamp with a warm glow.
			local am = a0 + T / 2
			local h = floorTop + 8.5
			wallPiece(parent, side, plane, am - 0.35, am + 0.35, h - 0.6, h + 0.4, thick, 0.25, Color3.fromRGB(200, 160, 70), Enum.Material.Metal, "Sconce")
			local shadePart = wallPiece(parent, side, plane + 0.35, am - 0.45, am + 0.45, h, h + 1.1, 0, 0.7, Color3.fromRGB(255, 214, 140), Enum.Material.Neon, "Sconce")
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 190, 120)
			light.Range = 16
			light.Brightness = 1.2
			light.Shadows = true
			light.Parent = shadePart
		end
	end
	wallPiece(parent, side, plane, a0, a1, wallTop - 0.5, wallTop, thick, 0.3, TRIM, Enum.Material.Wood, "Trim")
end

-- The floor tiles and the two back walls. Each wall side is its own
-- folder (WallsX / WallsZ) so the camera can hide the one in front of it.
function World3D.buildRoom(grid: RoomGrid.Grid): Model
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local model = Instance.new("Model")
	model.Name = "Room"
	local floor = Instance.new("Folder")
	floor.Name = "Floor"
	floor.Parent = model

	local maxH = 0
	RoomGrid.forEachTile(grid, function(_x, _y, h)
		maxH = math.max(maxH, h)
	end)
	local wallTop = O.Y + maxH * World3D.STEP + World3D.WALL_HEIGHT
	local bottom = O.Y - 1

	RoomGrid.forEachTile(grid, function(x, y, h)
		local top = World3D.tileTop(grid, x, y)
		local style = FLOOR_STYLE[h] or FLOOR_STYLE[0]
		local color = if (x + y) % 2 == 0 then style.color else style.alt
		local cx, cz = O.X + (x + 0.5) * T, O.Z + (y + 0.5) * T
		-- A darker slab with a slightly smaller top plate makes the tile grid.
		local slab = part("Slab", Vector3.new(T, top - bottom, T), Vector3.new(cx, (top + bottom) / 2, cz), shade(color, 0.62), floor)
		local plate = part("Tile", Vector3.new(T - 0.18, 0.2, T - 0.18), Vector3.new(cx, top - 0.05, cz), color, floor, style.material)
		for _, p in ipairs({ slab, plate }) do
			p:SetAttribute("TileX", x)
			p:SetAttribute("TileY", y)
		end
		-- A step edge where a raised floor meets a lower one.
		local function edge(nx: number, ny: number, size: Vector3, offset: Vector3)
			local nh = RoomGrid.height(grid, nx, ny)
			if nh and nh < h then
				local e = part("Edge", size, Vector3.new(cx, top - 0.1, cz) + offset, Color3.fromRGB(240, 200, 90), floor, Enum.Material.Metal)
				e:SetAttribute("TileX", x)
				e:SetAttribute("TileY", y)
			end
		end
		edge(x + 1, y, Vector3.new(0.25, 0.3, T), Vector3.new(T / 2 - 0.125, 0, 0))
		edge(x, y + 1, Vector3.new(T, 0.3, 0.25), Vector3.new(0, 0, T / 2 - 0.125))
	end)

	local wallsX = Instance.new("Folder")
	wallsX.Name = "WallsX"
	wallsX.Parent = model
	local wallsZ = Instance.new("Folder")
	wallsZ.Name = "WallsZ"
	wallsZ.Parent = model

	-- Walls along the first tile of each row (x side) and column (z side).
	for y = 0, grid.depth - 1 do
		for x = 0, grid.width - 1 do
			if RoomGrid.exists(grid, x, y) then
				local kind = if x == grid.door.x and y == grid.door.y
					then "door"
					elseif WINDOWS.x[y] then "window"
					elseif SCONCES.x[y] then "sconce"
					else nil
				wallTile(wallsX, "x", O.X + x * T, O.Z + y * T, World3D.tileTop(grid, x, y), bottom, wallTop, kind)
				break
			end
		end
	end
	for x = 0, grid.width - 1 do
		for y = 0, grid.depth - 1 do
			if RoomGrid.exists(grid, x, y) then
				local kind = if WINDOWS.z[x] then "window" elseif SCONCES.z[x] then "sconce" else nil
				wallTile(wallsZ, "z", O.Z + y * T, O.X + x * T, World3D.tileTop(grid, x, y), bottom, wallTop, kind)
				break
			end
		end
	end
	local corner = part("Corner", Vector3.new(1.1, wallTop - bottom, 1.1), Vector3.new(O.X - 0.4, (wallTop + bottom) / 2, O.Z - 0.4), TRIM, model, Enum.Material.Wood)
	corner:SetAttribute("Corner", true)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and not p:IsDescendantOf(floor) then
			p.CastShadow = false -- keep the sun's wall shadows off the floor
		end
	end

	-- A warm overhead glow so the room is cosy at night.
	local glow = part("RoomLight", Vector3.new(1, 1, 1), O + Vector3.new(grid.width * T / 2, World3D.WALL_HEIGHT + 2, grid.depth * T / 2), Color3.new(1, 1, 1), model)
	glow.Transparency = 1
	glow.CanCollide = false
	glow.CanQuery = false
	glow.CanTouch = false
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 214, 170)
	light.Range = 40
	light.Brightness = 0.8
	light.Parent = glow
	return model
end

-- A night city far below the room (instead of an empty grey void):
-- blocks of buildings with lit windows, all out of reach.
function World3D.buildCity(grid: RoomGrid.Grid): Model
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local model = Instance.new("Model")
	model.Name = "City"
	local rng = Random.new(1997)
	local roomW, roomD = grid.width * T, grid.depth * T
	local ground = part("Ground", Vector3.new(World3D.ROOM_SPACING, 2, 900), Vector3.new(O.X + roomW / 2, 1, O.Z + roomD / 2), Color3.fromRGB(34, 30, 44), model, Enum.Material.Asphalt)
	ground.CanQuery = false
	local bodyColors = {
		Color3.fromRGB(96, 88, 140),
		Color3.fromRGB(118, 98, 150),
		Color3.fromRGB(80, 98, 136),
		Color3.fromRGB(138, 104, 140),
		Color3.fromRGB(100, 114, 160),
	}
	local lightColors = {
		Color3.fromRGB(255, 214, 120),
		Color3.fromRGB(255, 196, 96),
		Color3.fromRGB(120, 220, 255),
		Color3.fromRGB(255, 120, 190),
	}
	local cell = 22
	for gx = -7, 8 do
		for gz = -7, 8 do
			local cx = O.X + roomW / 2 + gx * cell
			local cz = O.Z + roomD / 2 + gz * cell
			-- Leave a gap under the room and streets between blocks.
			local nearRoom = math.abs(cx - (O.X + roomW / 2)) < roomW / 2 + 14 and math.abs(cz - (O.Z + roomD / 2)) < roomD / 2 + 14
			if not nearRoom and rng:NextNumber() < 0.8 then
				local w = rng:NextNumber(10, 17)
				local d = rng:NextNumber(10, 17)
				local dist = math.max(math.abs(gx), math.abs(gz))
				-- Taller towers behind the room, lower ones in front.
				local behind = (gx + gz) < 0
				local hMax = if behind then 92 else 60
				local h = rng:NextNumber(18, hMax) * (0.75 + 0.25 * math.min(dist, 6) / 6)
				local body = part("Building", Vector3.new(w, h, d), Vector3.new(cx, 2 + h / 2, cz), bodyColors[rng:NextInteger(1, #bodyColors)], model, Enum.Material.Concrete)
				body.CanQuery = false
				local lc = lightColors[rng:NextInteger(1, #lightColors)]
				local floors = rng:NextInteger(2, 4)
				for i = 1, floors do
					local yy = 2 + h * (i / (floors + 1))
					local band = part("Windows", Vector3.new(w + 0.2, 1.2, d + 0.2), Vector3.new(cx, yy, cz), lc, model, Enum.Material.Neon)
					band.CanQuery = false
					band.CastShadow = false
				end
				local roof = part("Roof", Vector3.new(w * 0.5, 2, d * 0.5), Vector3.new(cx, 2 + h + 1, cz), shade(body.Color, 0.8), model, Enum.Material.Metal)
				roof.CanQuery = false
				if rng:NextNumber() < 0.3 then
					local tip = part("Beacon", Vector3.new(0.8, 0.8, 0.8), Vector3.new(cx, 2 + h + 3, cz), Color3.fromRGB(255, 70, 70), model, Enum.Material.Neon)
					tip.CanQuery = false
				end
			end
		end
	end
	return model
end

-- Direction a rotation faces, as a world vector (same as the 2D directions).
local FACING = {
	[0] = Vector3.new(1, 0, 0),
	[1] = Vector3.new(0, 0, 1),
	[2] = Vector3.new(-1, 0, 0),
	[3] = Vector3.new(0, 0, -1),
}
World3D.FACING = FACING

-- Builds a furniture piece at tile (x, y). Seats get an invisible Seat part.
function World3D.buildItem(grid: RoomGrid.Grid, typeId: string, x: number, y: number, rot: number, state: number): Model
	local def = Furniture.defs[typeId]
	local T, P = World3D.TILE, World3D.PIXEL
	local O = World3D.originOf(grid)
	local base = Vector3.new(O.X + x * T, World3D.tileTop(grid, x, y), O.Z + y * T)
	local model = Instance.new("Model")
	model.Name = def.name
	for _, b in ipairs(Furniture.boxes(def, rot, state)) do
		local u0, v0, z0, u1, v1, z1 = b[1], b[2], b[3], b[4], b[5], b[6]
		local height = math.max((z1 - z0) * P, 0.1)
		local size = Vector3.new((u1 - u0) * T, height, (v1 - v0) * T)
		local center = base + Vector3.new((u0 + u1) / 2 * T, z0 * P + height / 2, (v0 + v1) / 2 * T)
		local material = materialNamed(b[8])
		local p = part("Block", size, center, hexColor(b[7]), model, material)
		if b[9] == "cyl" then
			-- Roblox cylinders lie along X: stand it up.
			local dia = math.min(size.X, size.Z)
			p.Shape = Enum.PartType.Cylinder
			p.Size = Vector3.new(height, dia, dia)
			p.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.pi / 2)
		elseif b[9] == "ball" then
			p.Shape = Enum.PartType.Ball
			local dia = (size.X + size.Y + size.Z) / 3
			p.Size = Vector3.new(dia, dia, dia)
			p.Position = center
		end
		-- Players walk through seats and rugs; other pieces are solid
		-- (the server's pathfinding keeps people away from them anyway).
		p.CanCollide = not def.walkable
		if material == Enum.Material.Neon then
			local light = Instance.new("PointLight")
			light.Color = p.Color
			-- The lamp's bulb lights the room; other glowing bits just shimmer.
			local big = def.id == "lamp"
			light.Range = if big then 18 else 6
			light.Brightness = if big then 2 else 0.35
			light.Shadows = big
			light.Parent = p
		end
	end
	if def.id == "jukebox" and state == 1 then
		-- Music notes floating up, and the music itself (if one is set).
		local top = Instance.new("Part")
		top.Name = "Speaker"
		top.Anchored = true
		top.CanCollide = false
		top.CanQuery = false
		top.CanTouch = false
		top.Transparency = 1
		top.Size = Vector3.new(1, 0.2, 1)
		top.Position = base + Vector3.new(T / 2, 36 * P + 0.3, T / 2)
		top.Parent = model
		local notes = Instance.new("ParticleEmitter")
		notes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		notes.Color = ColorSequence.new(Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 220, 255))
		notes.LightEmission = 1
		notes.Size = NumberSequence.new(0.5, 0.2)
		notes.Transparency = NumberSequence.new(0.1, 1)
		notes.Lifetime = NumberRange.new(1.2, 1.8)
		notes.Rate = 4
		notes.Speed = NumberRange.new(1.5, 2.5)
		notes.SpreadAngle = Vector2.new(25, 25)
		notes.EmissionDirection = Enum.NormalId.Top
		notes.Parent = top
		if Config.JUKEBOX_MUSIC_ID ~= "" then
			local music = Instance.new("Sound")
			music.Name = "Music"
			music.SoundId = Config.JUKEBOX_MUSIC_ID
			music.Looped = true
			music.Volume = 0.5
			music.RollOffMaxDistance = 120
			music.Playing = true
			music.Parent = top
		end
	end
	if def.seat then
		local w, d = Furniture.footprint(def, rot)
		for dy = 0, d - 1 do
			for dx = 0, w - 1 do
				local seat = Instance.new("Seat")
				seat.Name = "Seat"
				seat.Anchored = true
				seat.CanCollide = false
				seat.CanTouch = false -- only the server seats people, when they stop here
				seat.Transparency = 1
				seat.Size = Vector3.new(1, 0.2, 1)
				local pos = base + Vector3.new((dx + 0.5) * T, def.seatHeight * P, (dy + 0.5) * T)
				seat.CFrame = CFrame.lookAt(pos, pos + FACING[rot])
				seat:SetAttribute("TileX", x + dx)
				seat:SetAttribute("TileY", y + dy)
				seat.Parent = model
			end
		end
	end
	return model
end

-- Makes a model see-through (for the placing preview).
function World3D.ghostify(model: Model, bad: boolean)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			if p.Transparency < 1 then
				p.Transparency = 0.45
				if bad then
					p.Color = Color3.fromRGB(255, 77, 77)
				end
			end
		elseif p:IsA("Light") then
			p:Destroy()
		end
	end
end


return World3D
