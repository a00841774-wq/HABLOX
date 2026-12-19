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
local Meshes = require(script.Parent.Meshes)

local World3D = {}

World3D.TILE = 4 -- studs per tile
World3D.PIXEL = 0.2 -- studs per art pixel (furniture heights)
World3D.STEP = 1.2 -- studs per height level
World3D.ORIGIN = Vector3.new(0, 100, 0) -- where tile (0, 0) starts, high above the Baseplate
World3D.WALL_HEIGHT = 14

-- Room look. Level 0 is a warm wooden floor, raised levels are carpet.
local FLOOR_STYLE: { [number]: { color: Color3, alt: Color3, material: Enum.Material } } = {
	[0] = { color = Color3.fromRGB(186, 124, 76), alt = Color3.fromRGB(178, 116, 70), material = Enum.Material.WoodPlanks },
	[1] = { color = Color3.fromRGB(142, 59, 78), alt = Color3.fromRGB(134, 54, 72), material = Enum.Material.Fabric },
	[2] = { color = Color3.fromRGB(82, 156, 128), alt = Color3.fromRGB(74, 146, 118), material = Enum.Material.Fabric },
}
local SLAB_COLOR = Color3.fromRGB(92, 64, 52)
local PAPER_A = Color3.fromRGB(112, 140, 118) -- painted wall boards (sage green)
local PAPER_B = Color3.fromRGB(102, 130, 110)
local PANEL = Color3.fromRGB(120, 72, 44) -- lower wooden panels
local TRIM = Color3.fromRGB(150, 98, 60) -- wooden rails and the cap on top
local FRAME = Color3.fromRGB(250, 246, 236)
local DOOR_COLOR = Color3.fromRGB(26, 20, 36)
local BRASS = Color3.fromRGB(206, 160, 76)

-- The hotel's own rooms have other wallpaper, no garland, and their own floor.
type Style = { paperA: Color3, paperB: Color3, garland: boolean, floor: string, walls: ((side: string, i: number) -> string?)? }
local COSY: Style = { paperA = PAPER_A, paperB = PAPER_B, garland = true, floor = "wood" }
local STYLES: { [string]: Style } = {
	lobby = { paperA = Color3.fromRGB(206, 178, 134), paperB = Color3.fromRGB(196, 167, 124), garland = false, floor = "marble", walls = function(side, i)
		if side == "x" then
			return if i == 6 then "window" elseif i == 1 or i == 10 then "sconce" else nil
		end
		return if i == 0 or i == 3 or i == 10 or i == 12 then "sconce" else nil
	end },
	hall = { paperA = Color3.fromRGB(70, 108, 112), paperB = Color3.fromRGB(62, 99, 104), garland = false, floor = "carpet", walls = function(_side, i)
		return if i >= 4 and i % 4 == 0 then "sconce" else nil
	end },
}
local style = COSY -- of the room being built right now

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

-- Middle of all the tiles, for the camera.
function World3D.roomCenter(grid: RoomGrid.Grid): Vector3
	local T = World3D.TILE
	local sx, sy, n = 0, 0, 0
	RoomGrid.forEachTile(grid, function(x, y)
		sx += x + 0.5
		sy += y + 0.5
		n += 1
	end)
	return World3D.originOf(grid) + Vector3.new(sx / n * T, 2, sy / n * T)
end

-- Where windows and wall lamps go, by wall side and tile along the wall.
local WINDOWS = { x = { [3] = true, [8] = true }, z = { [7] = true } }
local SCONCES = { x = { [1] = true, [9] = true }, z = { [2] = true, [9] = true } }
local PATTERN = 10 -- the pattern repeats every 10 tiles, for longer walls
local PICTURES = { x = { [2] = "pictureB" }, z = { [1] = "pictureB", [3] = "pictureA", [6] = "pictureA" } }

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

-- Painted boards across one tile of wall, every other one a touch deeper.
local function wallBoards(parent: Instance, side: string, plane: number, a0: number, y0: number, y1: number, thick: number)
	local w = World3D.TILE / 4
	for i = 0, 3 do
		local even = i % 2 == 0
		wallPiece(parent, side, plane, a0 + i * w, a0 + (i + 1) * w, y0, y1, thick, if even then 0 else -0.06, if even then style.paperA else style.paperB, Enum.Material.Wood)
	end
end

-- Where a Blender wall piece goes: its back on the wall, facing the room.
local function wallFrame(side: string, plane: number, a0: number, y: number): CFrame
	if side == "x" then
		return CFrame.new(plane, y, a0)
	end
	return CFrame.new(a0 + World3D.TILE, y, plane) * CFrame.Angles(0, -math.pi / 2, 0)
end

-- An elevator: a brass frame around two closed doors, and a lit dial.
local function liftTile(parent: Instance, side: string, plane: number, a0: number, y0: number, wallTop: number)
	local a1 = a0 + World3D.TILE
	local top = y0 + 8
	wallPiece(parent, side, plane - 0.5, a0, a1, y0, top, 0.3, 0, Color3.fromRGB(60, 44, 40), nil, "Cabin")
	local mid = (a0 + a1) / 2
	for name, span in pairs({ LiftL = { a0 + 0.35, mid - 0.03 }, LiftR = { mid + 0.03, a1 - 0.35 } }) do
		wallPiece(parent, side, plane - 0.3, span[1], span[2], y0, top - 0.6, 0.25, 0, Color3.fromRGB(196, 168, 120), Enum.Material.Metal, name)
	end
	wallPiece(parent, side, plane, a0, a0 + 0.4, y0, top, 0.8, 0.25, BRASS, Enum.Material.Metal, "Trim")
	wallPiece(parent, side, plane, a1 - 0.4, a1, y0, top, 0.8, 0.25, BRASS, Enum.Material.Metal, "Trim")
	wallPiece(parent, side, plane, a0, a1, top - 0.6, top, 0.8, 0.25, BRASS, Enum.Material.Metal, "Trim")
	wallPiece(parent, side, plane, mid - 0.7, mid + 0.7, top + 0.15, top + 0.65, 0.8, 0.2, Color3.fromRGB(255, 190, 92), Enum.Material.Neon, "Dial")
	wallBoards(parent, side, plane, a0, top, wallTop, 0.8)
end

-- One tile-wide stretch of wall: wooden panels, a rail, painted boards, a
-- top cap with a string of lights, and maybe a window, a doorway, a wall
-- lamp or a picture.
local function wallTile(parent: Instance, side: string, plane: number, a0: number, floorTop: number, bottom: number, wallTop: number, kind: string?, picture: string?)
	local T = World3D.TILE
	local a1 = a0 + T
	local thick = 0.8
	local panelTop = floorTop + 3.4
	local frame = wallFrame(side, plane, a0, floorTop)
	-- Under the floor and the doorway.
	if kind == "lift" then
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		liftTile(parent, side, plane, a0, floorTop, wallTop)
	elseif kind == "door" then
		local doorTop = floorTop + 7.5
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		if not Meshes.place(parent, "door", frame) then
			wallPiece(parent, side, plane, a0, a1, floorTop, doorTop, thick, 0, DOOR_COLOR, nil, "Doorway")
			wallPiece(parent, side, plane, a0, a0 + 0.3, floorTop, doorTop, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
			wallPiece(parent, side, plane, a1 - 0.3, a1, floorTop, doorTop, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
			wallPiece(parent, side, plane, a0, a1, doorTop, doorTop + 0.4, thick, 0.25, FRAME, Enum.Material.Wood, "Trim")
		end
		wallBoards(parent, side, plane, a0, doorTop + 0.4, wallTop, thick)
	else
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		if not Meshes.place(parent, "wallPanel", frame) then
			wallPiece(parent, side, plane, a0, a1, floorTop, floorTop + 0.6, thick, 0.2, PANEL, Enum.Material.Wood, "Skirting")
			wallPiece(parent, side, plane, a0, a1, floorTop + 0.6, panelTop, thick, 0.05, shade(PANEL, 1.12), Enum.Material.WoodPlanks, "Panel")
			wallPiece(parent, side, plane, a0, a1, panelTop, panelTop + 0.35, thick, 0.25, TRIM, Enum.Material.Wood, "Rail")
		end
		local y0 = panelTop + 0.35
		if kind == "window" then
			local sill, lintel = floorTop + 5.5, floorTop + 11.5
			wallBoards(parent, side, plane, a0, y0, sill, thick)
			wallBoards(parent, side, plane, a0, lintel, wallTop, thick)
			-- Frame, cross bars and a see-through pane: the city shows behind it.
			if not Meshes.place(parent, "window", frame) then
				wallPiece(parent, side, plane, a0, a1, sill - 0.3, sill, thick, 0.45, FRAME, Enum.Material.Wood, "Sill")
				wallPiece(parent, side, plane, a0, a1, lintel, lintel + 0.3, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
				wallPiece(parent, side, plane, a0, a0 + 0.3, sill, lintel, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
				wallPiece(parent, side, plane, a1 - 0.3, a1, sill, lintel, thick, 0.2, FRAME, Enum.Material.Wood, "Frame")
				wallPiece(parent, side, plane, a0 + T / 2 - 0.1, a0 + T / 2 + 0.1, sill, lintel, thick, 0.1, FRAME, Enum.Material.Wood, "Frame")
				wallPiece(parent, side, plane, a0, a1, (sill + lintel) / 2 - 0.1, (sill + lintel) / 2 + 0.1, thick, 0.1, FRAME, Enum.Material.Wood, "Frame")
			end
			local glass = wallPiece(parent, side, plane - 0.3, a0 + 0.3, a1 - 0.3, sill, lintel, 0.1, 0, Color3.fromRGB(170, 210, 255), Enum.Material.Glass, "Glass")
			glass.Transparency = 0.75
			glass.CastShadow = false
		else
			wallBoards(parent, side, plane, a0, y0, wallTop, thick)
			if picture then
				Meshes.place(parent, picture, frame)
			end
		end
		local sconceGlow = kind == "sconce" and Meshes.place(parent, "sconceGlow", frame)
		if sconceGlow then
			Meshes.place(parent, "sconce", frame)
			Meshes.glow(sconceGlow, Color3.fromRGB(255, 196, 112), Color3.fromRGB(255, 214, 170), 13, 0.4)
		elseif kind == "sconce" then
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
	wallPiece(parent, side, plane, a0, a1, wallTop - 0.4, wallTop + 0.4, thick, 0.45, TRIM, Enum.Material.Wood, "Trim")
	if not style.garland then
		return
	end
	-- A leafy string of little bulbs just under the cap.
	local lights = wallFrame(side, plane, a0, wallTop - 14)
	Meshes.place(parent, "garland", lights)
	local bulbs = Meshes.place(parent, "garlandGlow", lights)
	if bulbs then
		Meshes.glow(bulbs, Color3.fromRGB(255, 200, 110), Color3.fromRGB(255, 220, 180), 8, 0.14)
	end
end

-- The floor tiles and the two back walls. Each wall side is its own
-- folder (WallsX / WallsZ) so the camera can hide the one in front of it.
function World3D.buildRoom(grid: RoomGrid.Grid): Model
	style = STYLES[grid.style or ""] or COSY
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
		local level = FLOOR_STYLE[h] or FLOOR_STYLE[0]
		local color = if (x + y) % 2 == 0 then level.color else level.alt
		local cx, cz = O.X + (x + 0.5) * T, O.Z + (y + 0.5) * T
		-- A darker slab with a slightly smaller top plate makes the tile grid.
		local slab = part("Slab", Vector3.new(T, top - bottom, T), Vector3.new(cx, (top + bottom) / 2, cz), shade(color, 0.62), floor)
		-- Real planks downstairs, patterned carpet on the raised parts.
		local turned = (x * 7 + y * 3) % 4 < 2
		local corner = CFrame.new(cx, top - 0.15, cz) * CFrame.Angles(0, if turned then math.pi else 0, 0) * CFrame.new(-T / 2, 0, -T / 2)
		local plate: BasePart?
		if style.floor == "marble" then
			local pale = (x + y) % 2 == 0
			plate = part("Tile", Vector3.new(T - 0.08, 0.2, T - 0.08), Vector3.new(cx, top - 0.05, cz), if pale then Color3.fromRGB(226, 208, 178) else Color3.fromRGB(158, 98, 74), floor, Enum.Material.Marble)
		else
			plate = Meshes.place(floor, if h > 0 or style.floor == "carpet" then "carpetTile" elseif (x + y) % 2 == 0 then "floorA" else "floorB", corner)
		end
		if plate then
			plate.Name = "Tile"
		else
			plate = part("Tile", Vector3.new(T - 0.18, 0.2, T - 0.18), Vector3.new(cx, top - 0.05, cz), color, floor, level.material)
		end
		for _, p in ipairs({ slab, plate :: BasePart }) do
			p:SetAttribute("TileX", x)
			p:SetAttribute("TileY", y)
		end
		-- A step edge where a raised floor meets a lower one.
		local function edge(nx: number, ny: number, size: Vector3, offset: Vector3)
			local nh = RoomGrid.height(grid, nx, ny)
			if nh and nh < h then
				local e = part("Edge", size, Vector3.new(cx, top - 0.1, cz) + offset, Color3.fromRGB(150, 98, 60), floor, Enum.Material.Wood)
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

	local function doorIn(wall: string, x: number, y: number)
		local door = RoomGrid.doorAt(grid, x, y)
		return if door and door.wall == wall then door else nil
	end

	-- A door you can use gets its own folder, so a click on any part of it
	-- can find out which one it is, and a spot above it for its sign.
	local function doorFolder(parent: Instance, door: any, top: number): Folder
		local folder = Instance.new("Folder")
		folder.Name = "Door"
		folder:SetAttribute("DoorX", door.x)
		folder:SetAttribute("DoorY", door.y)
		folder.Parent = parent
		local at = if door.wall == "x"
			then Vector3.new(O.X + door.x * T + 0.4, top + 9, O.Z + (door.y + 0.5) * T)
			else Vector3.new(O.X + (door.x + 0.5) * T, top + 9, O.Z + door.y * T + 0.4)
		local sign = part("DoorSign", Vector3.new(0.2, 0.2, 0.2), at, TRIM, folder)
		sign.Transparency = 1
		sign.CanCollide = false
		sign.CanQuery = false
		sign:SetAttribute("Kind", door.kind)
		sign:SetAttribute("To", door.to)
		if door.kind == "suite" then
			-- A little lamp over the door shows if you can walk in.
			local at2 = if door.wall == "x"
				then Vector3.new(O.X + 0.1, top + 8.3, O.Z + (door.y + 0.5) * T)
				else Vector3.new(O.X + (door.x + 0.5) * T, top + 8.3, O.Z + 0.1)
			local lamp = part("DoorLamp", Vector3.new(0.7, 0.7, 0.7), at2, Color3.fromRGB(70, 64, 70), folder)
			lamp.Shape = Enum.PartType.Ball
		end
		return folder
	end

	-- Walls along the first tile of each row (x side) and column (z side).
	for y = 0, grid.depth - 1 do
		for x = 0, grid.width - 1 do
			if RoomGrid.exists(grid, x, y) then
				local i = y % PATTERN
				local door = doorIn("x", x, y)
				local kind = if door or (x == grid.door.x and y == grid.door.y)
					then (if door and door.kind == "lift" then "lift" else "door")
					elseif style.walls then style.walls("x", y)
					elseif WINDOWS.x[i] then "window"
					elseif SCONCES.x[i] then "sconce"
					else nil
				local top = World3D.tileTop(grid, x, y)
				wallTile(if door then doorFolder(wallsX, door, top) else wallsX, "x", O.X + x * T, O.Z + y * T, top, bottom, wallTop, kind, if style.walls or doorIn("x", x, y - 1) or doorIn("x", x, y + 1) then nil else PICTURES.x[i])
				break
			end
		end
	end
	for x = 0, grid.width - 1 do
		for y = 0, grid.depth - 1 do
			if RoomGrid.exists(grid, x, y) then
				local i = x % PATTERN
				local door = doorIn("z", x, y)
				local kind = if door then "door" elseif style.walls then style.walls("z", x) elseif WINDOWS.z[i] then "window" elseif SCONCES.z[i] then "sconce" else nil
				local top = World3D.tileTop(grid, x, y)
				wallTile(if door then doorFolder(wallsZ, door, top) else wallsZ, "z", O.Z + y * T, O.X + x * T, top, bottom, wallTop, kind, if style.walls or doorIn("z", x - 1, y) or doorIn("z", x + 1, y) then nil else PICTURES.z[i])
				break
			end
		end
	end
	local corner = part("Corner", Vector3.new(1.1, wallTop + 0.45 - bottom, 1.1), Vector3.new(O.X - 0.4, (wallTop + 0.45 + bottom) / 2, O.Z - 0.4), TRIM, model, Enum.Material.Wood)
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
	light.Color = Color3.fromRGB(255, 232, 212)
	light.Range = 44
	light.Brightness = 0.2
	light.Parent = glow
	if not style.garland then
		-- No strings of lights here: soft ceiling lamps instead.
		RoomGrid.forEachTile(grid, function(x, y)
			if x % 5 == 1 and y % 5 == 1 then
				local spot = Instance.new("Attachment")
				spot.Parent = glow
				spot.WorldPosition = World3D.tileCenter(grid, x, y) + Vector3.new(T / 2, 9, T / 2)
				local lamp = Instance.new("PointLight")
				lamp.Color = Color3.fromRGB(255, 214, 166)
				lamp.Range = 24
				lamp.Brightness = 0.45
				lamp.Parent = spot
			end
		end)
	end
	if grid.style == "lobby" then
		-- The hotel's name in brass letters above reception.
		local board = part("HotelSign", Vector3.new(15, 3, 0.3), O + Vector3.new(6 * T, 11, 0.2), Color3.fromRGB(74, 42, 34), wallsZ, Enum.Material.Wood)
		part("HotelSign", Vector3.new(15.6, 0.3, 0.45), O + Vector3.new(6 * T, 12.6, 0.2), BRASS, wallsZ, Enum.Material.Metal)
		part("HotelSign", Vector3.new(15.6, 0.3, 0.45), O + Vector3.new(6 * T, 9.4, 0.2), BRASS, wallsZ, Enum.Material.Metal)
		local face = Instance.new("SurfaceGui")
		face.Face = Enum.NormalId.Back
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 40
		face.LightInfluence = 0.15
		face.Parent = board
		local letters = Instance.new("TextLabel")
		letters.BackgroundTransparency = 1
		letters.Size = UDim2.fromScale(1, 1)
		letters.Font = Enum.Font.Arcade
		letters.Text = "HABLOX"
		letters.TextSize = 100
		letters.TextColor3 = Color3.fromRGB(255, 208, 104)
		letters.Parent = face
	end
	return model
end

-- Writes a hallway door's name plate and lights its lamp.
-- access: "in", "ring", "closed", or nil when nobody lives there.
local LAMPS = { ["in"] = Color3.fromRGB(104, 222, 130), ring = Color3.fromRGB(255, 190, 80), closed = Color3.fromRGB(232, 84, 76) }
function World3D.setSuiteDoor(room: Instance, spot: number, label: string, access: string?)
	for _, folder in ipairs(room:GetDescendants()) do
		local sign = folder.Name == "Door" and folder:FindFirstChild("DoorSign")
		if sign and sign:GetAttribute("Kind") == "suite" and sign:GetAttribute("To") == spot then
			sign:SetAttribute("Label", label)
			local lamp = folder:FindFirstChild("DoorLamp") :: BasePart
			lamp.Material = if access then Enum.Material.Neon else Enum.Material.SmoothPlastic
			lamp.Color = if access then LAMPS[access] else Color3.fromRGB(70, 64, 70)
			return
		end
	end
end

-- Direction a rotation faces, as a world vector (same as the 2D directions).
local FACING = {
	[0] = Vector3.new(1, 0, 0),
	[1] = Vector3.new(0, 0, 1),
	[2] = Vector3.new(-1, 0, 0),
	[3] = Vector3.new(0, 0, -1),
}
World3D.FACING = FACING

-- The Blender version of a piece, if there is one. Some have a second mesh
-- that glows when the piece is on (the lamp's shade, the fire).
local function buildMeshItem(model: Model, def: Furniture.Def, base: Vector3, rot: number, state: number): boolean
	if not Meshes.has(def.id) then
		return false
	end
	local T = World3D.TILE
	local w, d = Furniture.footprint(def, rot)
	local at = CFrame.new(base + Vector3.new(w * T / 2, 0, d * T / 2))
		* CFrame.Angles(0, -rot * math.pi / 2, 0)
		* CFrame.new(-def.footprint.w * T / 2, 0, -def.footprint.d * T / 2)
	local body = Meshes.place(model, def.id, at) :: MeshPart
	body.CanCollide = not def.walkable
	if def.id == "lamp" then
		local shadePart = Meshes.place(model, "lampGlow", at)
		if shadePart then
			shadePart.CanCollide = false
			shadePart.Color = Color3.fromRGB(241, 227, 196)
			if state == 1 then
				Meshes.glow(shadePart, Color3.fromRGB(255, 200, 120), Color3.fromRGB(255, 216, 172), 19, 0.6)
			end
		end
	elseif def.id == "fireplace" and state == 1 then
		local flames = Meshes.place(model, "fireplaceGlow", at)
		if flames then
			flames.CanCollide = false
			Meshes.glow(flames, Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 190, 140), 22, 0.75, true)
			local hearth = Instance.new("Attachment")
			hearth.Parent = flames
			hearth.WorldPosition = (at * CFrame.new(1.7, 1.5, 4)).Position
			local sparks = Instance.new("ParticleEmitter")
			sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			sparks.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 90, 40))
			sparks.LightEmission = 1
			sparks.Size = NumberSequence.new(0.22, 0)
			sparks.Lifetime = NumberRange.new(0.8, 1.6)
			sparks.Rate = 7
			sparks.Speed = NumberRange.new(1.5, 3)
			sparks.SpreadAngle = Vector2.new(18, 18)
			sparks.Parent = hearth
		end
	end
	return true
end

-- Builds a furniture piece at tile (x, y).
function World3D.buildItem(grid: RoomGrid.Grid, typeId: string, x: number, y: number, rot: number, state: number): Model
	local def = Furniture.defs[typeId]
	local T, P = World3D.TILE, World3D.PIXEL
	local O = World3D.originOf(grid)
	local base = Vector3.new(O.X + x * T, World3D.tileTop(grid, x, y), O.Z + y * T)
	local model = Instance.new("Model")
	model.Name = def.name
	local boxes = if buildMeshItem(model, def, base, rot, state) then {} else Furniture.boxes(def, rot, state)
	for _, b in ipairs(boxes) do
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
	return model
end

-- Where someone's feet go on a tile (a little higher on a rug or booth).
function World3D.standSpot(grid: RoomGrid.Grid, x: number, y: number, typeId: string?): Vector3
	local lift = if typeId == "teleporter" then 0.4 elseif typeId == "rug" then 0.22 else 0.05
	return World3D.tileCenter(grid, x, y) + Vector3.new(0, lift, 0)
end

-- Where someone sits on a seat's tile: on top of the cushion, in front of
-- the backrest.
function World3D.seatSpot(grid: RoomGrid.Grid, typeId: string, x: number, y: number, rot: number): Vector3
	local def = Furniture.defs[typeId]
	return World3D.tileCenter(grid, x, y) + Vector3.new(0, def.seatHeight * World3D.PIXEL, 0) + FACING[rot] * (def.seatForward or 0)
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
					if p:IsA("MeshPart") then
						p.TextureID = "" -- so the red shows
					end
					p.Color = Color3.fromRGB(255, 77, 77)
				end
			end
		elseif p:IsA("Light") then
			p:Destroy()
		end
	end
end


return World3D
