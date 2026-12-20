--!strict
-- Builds the 3D version of the room and its furniture as Roblox parts.
--
-- It uses the same room heightmaps (Layouts) and the same furniture boxes
-- (Furniture) as the 2D version, so both versions share one set of rules.
-- Tile (x, y) becomes a square on the ground: x runs along world X and
-- y along world Z. Box heights (art pixels in 2D) are scaled into studs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoomGrid = require(script.Parent.RoomGrid)
local Furniture = require(script.Parent.Furniture)
local Config = require(script.Parent.Config)
local Meshes = require(script.Parent.Meshes)
local Assets = require(script.Parent.Assets) :: { [string]: string }
local Looks = require(script.Parent.Looks)
local Venues = require(script.Parent.Venues)

local World3D = {}

World3D.TILE = 4 -- studs per tile
World3D.PIXEL = 0.2 -- studs per art pixel (furniture heights)
World3D.STEP = 1.2 -- studs per height level
World3D.ORIGIN = Vector3.new(0, 300, 0) -- where tile (0, 0) starts, high above the Baseplate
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

-- The hotel's own rooms share one look: dark panels, flowered paper, old
-- floorboards. Only the suites differ, because players make those.
type Style = { garland: boolean, floor: string, plain: boolean?, open: boolean?, grand: boolean?, height: number?, walls: ((side: string, i: number) -> string?)?, chandeliers: { [string]: { number } }?, venue: Venues.Style? }
local COSY: Style = { garland = true, floor = "wood" }
local LOBBY_WALLS: { [string]: { [number]: string } } = {
	x = { [2] = "tall", [3] = "tall", [5] = "tall", [6] = "tall", [9] = "sconce", [12] = "sconce", [16] = "sconce", [20] = "sconce" },
	z = { [2] = "sconce", [7] = "sconce", [9] = "sconce", [19] = "tall", [20] = "tall", [22] = "tall", [23] = "tall", [25] = "tall", [26] = "tall" },
}
local STYLES: { [string]: Style } = {
	lobby = { garland = false, floor = "dark", grand = true, height = 20, walls = function(side, i)
		return LOBBY_WALLS[side][i]
	end, chandeliers = { x = { 4.5 }, z = { 21.5, 24.5 } } },
	hall = { garland = false, floor = "dark", grand = true, height = 13, walls = function(_side, i)
		return if i >= 4 and i % 4 == 0 then "sconce" elseif i == 2 then nil elseif i > 4 and i % 4 == 2 then "pictureB" else nil
	end },
	-- A suite before its owner decorates it: bare walls, one floor, no lamps.
	plain = { garland = false, floor = "plain", plain = true, walls = function()
		return nil
	end },
	-- Outdoors: the building's wall behind you, a railing on the other sides.
	balcony = { garland = false, floor = "deck", plain = true, open = true, walls = function()
		return nil
	end },
}
-- The public floors bring their own walls and floor (shared/Venues).
for name, venue in pairs(Venues.STYLES) do
	STYLES[name] = { garland = false, floor = "venue", height = venue.height, venue = venue }
end

-- Rooms with four whole walls. Each screen hides the two nearest the camera.
function World3D.walledIn(name: string?): boolean
	return name == "lobby" or (name ~= nil and Venues.STYLES[name] ~= nil and not Venues.STYLES[name].outdoors)
end
local PLAIN_WALL, PLAIN_TRIM = Color3.fromRGB(226, 220, 210), Color3.fromRGB(250, 246, 238)
local PLAIN_FLOOR = { color = Color3.fromRGB(196, 170, 138), alt = Color3.fromRGB(190, 164, 132), material = Enum.Material.SmoothPlastic }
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
World3D.ROOM_SPACING = 600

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
	if style.plain then
		wallPiece(parent, side, plane, a0, a0 + World3D.TILE, y0, y1, thick, 0, PLAIN_WALL, nil, "Paint")
		return
	end
	local w = World3D.TILE / 4
	for i = 0, 3 do
		local even = i % 2 == 0
		wallPiece(parent, side, plane, a0 + i * w, a0 + (i + 1) * w, y0, y1, thick, if even then 0 else -0.06, if even then PAPER_A else PAPER_B, Enum.Material.Wood)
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
local function liftTile(parent: Instance, side: string, plane: number, a0: number, y0: number)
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
end

-- Wood darkened by age, for the hotel's own rooms.
local OLD_WOOD = Color3.fromRGB(74, 42, 28)

-- A stretch of flowered paper. Repeats every 2 tiles.
local function paper(parent: Instance, side: string, plane: number, a0: number, y0: number, y1: number)
	local p = wallPiece(parent, side, plane, a0, a0 + World3D.TILE, y0, y1, 0.8, 0, Color3.fromRGB(62, 110, 112), nil, "Paper")
	local picture = Instance.new("Texture")
	picture.Texture = Assets.wallpaper
	picture.Face = if side == "x" then Enum.NormalId.Right else Enum.NormalId.Back
	picture.StudsPerTileU, picture.StudsPerTileV = 8, 8
	picture.Color3 = Color3.fromRGB(176, 176, 184)
	picture.OffsetStudsU = math.floor(a0 / World3D.TILE + 0.5) % 2 * World3D.TILE
	picture.Parent = p
end

-- The wall of the hotel's own rooms: tall dark panels, flowered paper, and
-- beam ends under the cap. kind "tall" is a high window with steel bars.
local function grandTile(parent: Instance, side: string, plane: number, a0: number, floorTop: number, bottom: number, wallTop: number, kind: string?, i: number)
	local T = World3D.TILE
	local a1, am = a0 + T, a0 + T / 2
	local frame = wallFrame(side, plane, a0, floorTop)
	wallPiece(parent, side, plane, a0, a1, bottom, floorTop, 0.8, 0, SLAB_COLOR)
	local paperFrom = floorTop + 6.4
	if kind == "lift" then
		liftTile(parent, side, plane, a0, floorTop)
		paperFrom = floorTop + 8
	elseif kind == "door" then
		Meshes.place(parent, "door", frame, nil, Assets.doorDark)
		paperFrom = floorTop + 7.9
	else
		if not Meshes.place(parent, "wallPanel", frame, Vector3.new(1, 1.7, 1), Assets.wallPanelDark) then
			wallPiece(parent, side, plane, a0, a1, floorTop, paperFrom, 0.8, 0.1, OLD_WOOD, Enum.Material.WoodPlanks, "Panel")
		end
	end
	if kind == "tall" then
		local sill, lintel = floorTop + 6.2, wallTop - 2.2
		-- See-through: the city is outside.
		local pane = wallPiece(parent, side, plane - 0.45, a0, a1, sill, lintel, 0.2, 0, Color3.fromRGB(190, 220, 235), Enum.Material.SmoothPlastic, "Pane")
		pane.Transparency = 0.82
		pane.CanQuery = false
		wallPiece(parent, side, plane, a0, a1, sill - 0.4, sill, 0.8, 0.7, OLD_WOOD, Enum.Material.Wood, "Sill")
		wallPiece(parent, side, plane, a0, a1, lintel, lintel + 0.4, 0.8, 0.3, OLD_WOOD, Enum.Material.Wood, "Frame")
		local steel = Color3.fromRGB(40, 36, 42)
		for j = 0, 2 do
			local a = a0 + j * T / 2
			wallPiece(parent, side, plane, math.max(a0, a - 0.1), math.min(a1, a + 0.1), sill, lintel, 0.4, 0, steel, nil, "Bar")
		end
		for j = 1, 3 do
			local y = sill + (lintel - sill) * j / 4
			wallPiece(parent, side, plane, a0, a1, y - 0.08, y + 0.08, 0.4, 0, steel, nil, "Bar")
		end
		paperFrom = lintel + 0.4
	end
	paper(parent, side, plane, a0, paperFrom, wallTop)
	if kind == "sconce" then
		local shadePart = Meshes.place(parent, "sconceGlow", frame * CFrame.new(0, 1, 0))
		Meshes.place(parent, "sconce", frame * CFrame.new(0, 1, 0))
		if shadePart then
			Meshes.glow(shadePart, Color3.fromRGB(255, 196, 112), Color3.fromRGB(255, 206, 156), 16, 0.5)
		end
	elseif kind == "pictureA" or kind == "pictureB" then
		Meshes.place(parent, kind, frame * CFrame.new(0, -1.5, -0.6), Vector3.new(1, 1.3, 1.3))
	end
	wallPiece(parent, side, plane, a0, a1, wallTop - 0.6, wallTop + 0.4, 0.8, 0.5, OLD_WOOD, Enum.Material.Wood, "Trim")
	if i % 2 == 0 then
		wallPiece(parent, side, plane, am - 0.45, am + 0.45, wallTop - 1.5, wallTop - 0.4, 0.8, 2.2, shade(OLD_WOOD, 1.2), Enum.Material.Wood, "Beam")
	end
end

World3D.hotelWall = grandTile -- (the floors you see from a hallway use it too)

-- A ring of shaded candles on a chain, hanging from a beam in the wall.
local function chandelier(parent: Instance, side: string, plane: number, am: number, top: number)
	local reach, drop = 9, 4.5
	wallPiece(parent, side, plane, am - 0.45, am + 0.45, top - 1.5, top - 0.5, 0.8, reach + 1, shade(OLD_WOOD, 1.2), Enum.Material.Wood, "Beam")
	local at = if side == "x" then Vector3.new(plane + reach, top - 1.5 - drop, am) else Vector3.new(am, top - 1.5 - drop, plane + reach)
	part("Chain", Vector3.new(0.14, drop, 0.14), at + Vector3.new(0, drop / 2, 0), BRASS, parent, Enum.Material.Metal)
	local function disc(size: number, y: number, h: number)
		local d = part("Ring", Vector3.new(h, size, size), at + Vector3.new(0, y, 0), BRASS, parent, Enum.Material.Metal)
		d.Shape = Enum.PartType.Cylinder
		d.CFrame = CFrame.new(d.Position) * CFrame.Angles(0, 0, math.pi / 2)
	end
	disc(0.9, 0.3, 0.8)
	for j = 0, 5 do
		local out = CFrame.Angles(0, j * math.pi / 3, 0)
		local arm = part("Arm", Vector3.new(2, 0.16, 0.16), at, BRASS, parent, Enum.Material.Metal)
		arm.CFrame = CFrame.new(at) * out * CFrame.new(1, 0, 0)
		local bulb = part("Shade", Vector3.new(0.75, 0.85, 0.75), at, Color3.fromRGB(255, 214, 150), parent, Enum.Material.Neon)
		bulb.CFrame = CFrame.new(at) * out * CFrame.new(2, 0.6, 0)
		bulb.CastShadow = false
	end
	local lamp = part("Glow", Vector3.new(0.4, 0.4, 0.4), at, BRASS, parent, Enum.Material.Metal)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 206, 150)
	light.Range = 26
	light.Brightness = 0.45
	light.Parent = lamp
end

-- Reception's wall of pigeonholes, a brass key in each, under the hotel's name.
local function keyWall(parent: Instance, plane: number, a0: number, a1: number, y0: number)
	local rows, cols = 5, 18
	local y1 = y0 + 6.2
	wallPiece(parent, "z", plane, a0 - 0.4, a1 + 0.4, y0 - 0.4, y1 + 0.4, 0.2, 0.15, Color3.fromRGB(58, 22, 24), Enum.Material.Wood, "Keys")
	for r = 0, rows do
		local y = y0 + (y1 - y0) * r / rows
		wallPiece(parent, "z", plane, a0 - 0.4, a1 + 0.4, y - 0.1, y + 0.1, 0, 0.9, Color3.fromRGB(112, 46, 40), Enum.Material.Wood, "Keys")
	end
	for c = 0, cols do
		local a = a0 + (a1 - a0) * c / cols
		wallPiece(parent, "z", plane, a - 0.08, a + 0.08, y0, y1, 0, 0.8, Color3.fromRGB(112, 46, 40), Enum.Material.Wood, "Keys")
	end
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			if (r * 5 + c * 3) % 7 ~= 0 then -- some guests are out with their key
				local a = a0 + (a1 - a0) * (c + 0.5) / cols
				local y = y0 + (y1 - y0) * (r + 0.5) / rows
				wallPiece(parent, "z", plane, a - 0.16, a + 0.16, y - 0.4, y + 0.25, -0.5, 0.65, if (r + c) % 3 == 0 then Color3.fromRGB(238, 226, 200) else BRASS, Enum.Material.Metal, "Key")
			end
		end
	end
	local board = wallPiece(parent, "z", plane, a0 - 0.4, a1 + 0.4, y1 + 0.9, y1 + 4.1, 0.2, 0.4, OLD_WOOD, Enum.Material.Wood, "HotelSign")
	for _, y in ipairs({ y1 + 0.75, y1 + 4.05 }) do
		wallPiece(parent, "z", plane, a0 - 0.7, a1 + 0.7, y, y + 0.3, 0.2, 0.55, BRASS, Enum.Material.Metal, "HotelSign")
	end
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Back
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 34
	face.LightInfluence = 0.1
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

-- Rugs lie flat on the floor and never get in the way of a click.
local function layRug(parent: Instance, grid: RoomGrid.Grid, rug: any)
	local T = World3D.TILE
	local w, d = rug.w * T, rug.d * T
	local top = World3D.tileTop(grid, math.floor(rug.x + 0.5), math.floor(rug.y + 0.5))
	local O = World3D.originOf(grid)
	-- Runners are drawn going along z and the other rugs wide along x: turn them
	-- when they are laid the other way.
	local runs = if rug.kind == "runner" then rug.w > rug.d else rug.d > rug.w
	local p = part("Rug", if runs then Vector3.new(d, 0.1, w) else Vector3.new(w, 0.1, d), Vector3.zero, Color3.fromRGB(110, 40, 44), parent, Enum.Material.Fabric)
	p.CFrame = CFrame.new(O.X + rug.x * T + w / 2, top + 0.09, O.Z + rug.y * T + d / 2) * CFrame.Angles(0, if rug.kind == "runnerCorner" then math.pi elseif runs then math.pi / 2 else 0, 0)
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	local picture: any = Instance.new(if rug.kind == "runner" then "Texture" else "Decal")
	picture.Texture = Assets[rug.kind]
	picture.Face = Enum.NormalId.Top
	picture.Color3 = Color3.fromRGB(190, 182, 182)
	if rug.kind == "runner" then
		picture.StudsPerTileU = math.min(w, d)
		-- Half a picture is one diamond. Fit a whole number of them, so that the
		-- pattern meets a corner piece (or the carpet's end) in the same place.
		local long, half = math.max(w, d), math.min(w, d) / 3
		picture.StudsPerTileV = 2 * long / math.max(1, math.round(long / half))
	end
	picture.Parent = p
end
World3D.layRug = layRug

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
		liftTile(parent, side, plane, a0, floorTop)
		wallBoards(parent, side, plane, a0, floorTop + 8, wallTop, thick)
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
	elseif style.plain then
		wallPiece(parent, side, plane, a0, a1, bottom, floorTop, thick, 0, SLAB_COLOR)
		wallPiece(parent, side, plane, a0, a1, floorTop, floorTop + 0.7, thick, 0.15, PLAIN_TRIM, nil, "Skirting")
		wallBoards(parent, side, plane, a0, floorTop + 0.7, wallTop, thick)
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
	wallPiece(parent, side, plane, a0, a1, wallTop - 0.4, wallTop + 0.4, thick, 0.45, if style.plain then PLAIN_TRIM else TRIM, if style.plain then Enum.Material.SmoothPlastic else Enum.Material.Wood, "Trim")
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

-- Paints a player's room the way its owner chose (shared/Looks): wall and
-- floor material and colour, and the colour of the trim. Works on a room
-- that is already built, so changing a colour doesn't rebuild anything.
function World3D.paintRoom(model: Instance, given: any)
	local look = Looks.cleanLook(given)
	local wall, floor = Looks.wall(look.wall), Looks.floor(look.floor)
	local wallColor, floorColor, trimColor = Looks.color(look.wallColor), Looks.color(look.floorColor), Looks.color(look.trimColor)
	local wallMaterial, floorMaterial = materialNamed(wall.material), materialNamed(floor.material)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			if p.Name == "Paint" then
				p.Color, p.Material = wallColor, wallMaterial
			elseif p.Name == "Skirting" or p.Name == "Trim" or p.Name == "Corner" then
				p.Color = trimColor
			elseif p.Name == "Tile" then
				local even = ((p:GetAttribute("TileX") or 0) + (p:GetAttribute("TileY") or 0)) % 2 == 0
				p.Color, p.Material = if even then floorColor else shade(floorColor, 0.95), floorMaterial
			elseif p.Name == "Slab" then
				p.Color = shade(floorColor, 0.62)
			end
		end
	end
end

-- The floor tiles and the two back walls. Each wall side is its own
-- folder (WallsX / WallsZ) so the camera can hide the one in front of it.
-- One tile of a wall on the far edge of the floor (the room is on the low
-- side of `plane`). Simpler than the two main walls: panels, paper, and a
-- big see-through window on some tiles.
local function farTile(parent: Instance, side: string, plane: number, a0: number, floorTop: number, bottom: number, wallTop: number, window: boolean)
	local a1 = a0 + World3D.TILE
	local function piece(b0: number, b1: number, y0: number, y1: number, thick: number, out: number, color: Color3, material: Enum.Material?, name: string?): Part
		local depth = thick + out
		local mid = plane + (thick - out) / 2
		local p = if side == "x"
			then part(name or "Wall", Vector3.new(depth, y1 - y0, b1 - b0), Vector3.new(mid, (y0 + y1) / 2, (b0 + b1) / 2), color, parent, material)
			else part(name or "Wall", Vector3.new(b1 - b0, y1 - y0, depth), Vector3.new((b0 + b1) / 2, (y0 + y1) / 2, mid), color, parent, material)
		p.CanQuery = false
		return p
	end
	piece(a0, a1, bottom, floorTop, 0.8, 0, SLAB_COLOR)
	local panelTop = floorTop + 6.4
	piece(a0, a1, floorTop, panelTop, 0.8, 0.1, OLD_WOOD, Enum.Material.WoodPlanks, "Panel")
	local paperFrom = panelTop
	if window then
		local sill, lintel = panelTop, wallTop - 2.2
		local pane = piece(a0, a1, sill, lintel, 0.5, -0.3, Color3.fromRGB(190, 220, 235), Enum.Material.SmoothPlastic, "Pane")
		pane.Transparency = 0.82
		piece(a0, a1, sill - 0.4, sill, 0.8, 0.7, OLD_WOOD, Enum.Material.Wood, "Sill")
		piece(a0, a1, lintel, lintel + 0.4, 0.8, 0.3, OLD_WOOD, Enum.Material.Wood, "Frame")
		local steel = Color3.fromRGB(40, 36, 42)
		for j = 0, 2 do
			local a = a0 + j * World3D.TILE / 2
			piece(math.max(a0, a - 0.1), math.min(a1, a + 0.1), sill, lintel, 0.4, 0, steel, nil, "Bar")
		end
		for j = 1, 3 do
			local y = sill + (lintel - sill) * j / 4
			piece(a0, a1, y - 0.08, y + 0.08, 0.4, 0, steel, nil, "Bar")
		end
		paperFrom = lintel + 0.4
	end
	local p = piece(a0, a1, paperFrom, wallTop, 0.8, 0, Color3.fromRGB(62, 110, 112), nil, "Paper")
	local picture = Instance.new("Texture")
	picture.Texture = Assets.wallpaper
	picture.Face = if side == "x" then Enum.NormalId.Left else Enum.NormalId.Front
	picture.StudsPerTileU, picture.StudsPerTileV = 8, 8
	picture.Color3 = Color3.fromRGB(176, 176, 184)
	picture.Parent = p
	piece(a0, a1, wallTop - 0.6, wallTop + 0.4, 0.8, 0.5, OLD_WOOD, Enum.Material.Wood, "Trim")
end
World3D.hotelFarWall = farTile

-- The hotel's outside wall behind a balcony: brick with stone bands, tall lit
-- windows, lanterns by the door and a striped awning over it.
local BRICK = Color3.fromRGB(150, 96, 78)
local STONE = Color3.fromRGB(222, 210, 190)
local WARM = Color3.fromRGB(255, 214, 150)
local function terraceTile(parent: Instance, plane: number, a0: number, floorTop: number, bottom: number, wallTop: number, kind: string, door: boolean)
	local T = World3D.TILE
	local a1 = a0 + T
	local function piece(b0: number, b1: number, y0: number, y1: number, out: number, color: Color3, material: Enum.Material?, name: string?): Part
		local p = wallPiece(parent, "x", plane, b0, b1, y0, y1, 0.8, out, color, material, name)
		p.CanQuery = false
		return p
	end
	piece(a0, a1, bottom, floorTop, 0, SLAB_COLOR)
	piece(a0, a1, floorTop, floorTop + 1, 0.2, STONE, Enum.Material.Concrete, "Base")
	piece(a0, a1, wallTop - 1, wallTop + 0.5, 0.45, STONE, Enum.Material.Concrete, "Cornice")
	if door then
		local doorTop = floorTop + 7.5
		if not Meshes.place(parent, "door", wallFrame("x", plane, a0, floorTop)) then
			wallPiece(parent, "x", plane, a0, a1, floorTop, doorTop, 0.8, 0, DOOR_COLOR, nil, "Doorway")
		end
		piece(a0, a1, doorTop, wallTop - 1, 0, BRICK, Enum.Material.Brick)
		-- The awning: red and cream stripes, sloping out over the step.
		for i = 0, 5 do
			local w = (T + 2) / 6
			local stripe = part("Awning", Vector3.new(3.4, 0.25, w), Vector3.new(0, 0, 0), if i % 2 == 0 then Color3.fromRGB(176, 52, 52) else Color3.fromRGB(244, 234, 214), parent, Enum.Material.Fabric)
			stripe.CFrame = CFrame.new(plane + 1.6, doorTop + 1.0, a0 - 1 + (i + 0.5) * w) * CFrame.Angles(0, 0, math.rad(-22))
			stripe.CanQuery = false
			stripe.CanCollide = false
			local skirt = part("Awning", Vector3.new(0.2, 0.7, w), Vector3.new(plane + 3.2, doorTop + 0.05, a0 - 1 + (i + 0.5) * w), stripe.Color, parent, Enum.Material.Fabric)
			skirt.CanQuery = false
			skirt.CanCollide = false
		end
		return
	end
	if kind == "window" then
		local sill, lintel = floorTop + 1, floorTop + 10.2
		piece(a0, a0 + 0.5, sill, lintel, 0, BRICK, Enum.Material.Brick)
		piece(a1 - 0.5, a1, sill, lintel, 0, BRICK, Enum.Material.Brick)
		piece(a0, a1, lintel, wallTop - 1, 0, BRICK, Enum.Material.Brick)
		piece(a0 + 0.3, a1 - 0.3, lintel, lintel + 0.5, 0.3, STONE, Enum.Material.Concrete, "Lintel")
		-- A warm room behind the glass, a curtain on each side.
		local glow = piece(a0 + 0.5, a1 - 0.5, sill, lintel, -0.3, WARM, Enum.Material.Neon, "Glow")
		glow.Color = Color3.fromRGB(240, 190, 120)
		for _, b in ipairs({ a0 + 0.5, a1 - 1.3 }) do
			piece(b, b + 0.8, sill, lintel, -0.15, Color3.fromRGB(150, 60, 60), Enum.Material.Fabric, "Curtain")
		end
		for _, b in ipairs({ a0 + 0.5, a0 + T / 2 - 0.1, a1 - 0.7 }) do
			piece(b, b + 0.2, sill, lintel, 0.05, FRAME, Enum.Material.Wood, "Frame")
		end
		for _, y in ipairs({ sill, sill + 3.2, sill + 6.3, lintel - 0.2 }) do
			piece(a0 + 0.5, a1 - 0.5, y, y + 0.2, 0.05, FRAME, Enum.Material.Wood, "Frame")
		end
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Right
		light.Color = Color3.fromRGB(255, 196, 120)
		light.Range = 9
		light.Brightness = 0.35
		light.Angle = 120
		light.Parent = glow
		return
	end
	piece(a0, a1, floorTop + 1, wallTop - 1, 0, BRICK, Enum.Material.Brick)
	if kind == "lantern" then
		local am, h = a0 + T / 2, floorTop + 6.6
		piece(am - 0.25, am + 0.25, h + 1.2, h + 1.5, 0.9, Color3.fromRGB(40, 40, 44), Enum.Material.Metal, "Lantern")
		piece(am - 0.45, am + 0.45, h + 1.0, h + 1.2, 1.2, Color3.fromRGB(40, 40, 44), Enum.Material.Metal, "Lantern")
		local lamp = part("Lantern", Vector3.new(0.7, 1.1, 0.7), Vector3.new(plane + 0.75, h + 0.45, am), WARM, parent, Enum.Material.Neon)
		lamp.CanQuery = false
		piece(am - 0.45, am + 0.45, h - 0.3, h - 0.1, 1.2, Color3.fromRGB(40, 40, 44), Enum.Material.Metal, "Lantern")
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 190, 120)
		light.Range = 12
		light.Brightness = 0.6
		light.Parent = lamp
	end
end

-- One tile of a public floor's wall. The parts stand on the room's lowest
-- floor, so the pattern runs straight on behind a stage.
local function venueTile(parent: Instance, side: string, far: boolean, plane: number, a0: number, y0: number, bottom: number, wallTop: number, lift: boolean, i: number)
	local look = style.venue :: Venues.Style
	local T = World3D.TILE
	local frame = if not far
		then wallFrame(side, plane, a0, y0)
		elseif side == "x" then CFrame.new(plane, y0, a0 + T) * CFrame.Angles(0, math.pi, 0)
		else CFrame.new(a0, y0, plane) * CFrame.Angles(0, math.pi / 2, 0)
	local function lay(kit: Venues.WallKit)
		for _, k in ipairs(kit) do
			local p = Meshes.place(parent, k[1], frame)
			if p then
				p.Color, p.Material = hexColor(k[2]), materialNamed(k[3])
				p.CanCollide, p.CanQuery = false, false
				if k[4] then
					Meshes.glow(p, p.Color, p.Color, k[4], 0.45)
				end
			end
		end
	end
	if lift then
		wallPiece(parent, side, plane, a0, a0 + T, bottom, y0, 0.8, 0, SLAB_COLOR)
		liftTile(parent, side, plane, a0, y0)
		if wallTop > y0 + 8 then
			wallPiece(parent, side, plane, a0, a0 + T, y0 + 8, wallTop, 0.8, 0, hexColor(look.fill))
		end
		lay(look.overDoor)
		return
	end
	lay(look.tile)
	local sign = look.sign
	if sign and not far and sign.side == side and math.abs(i + 0.5 - sign.at) < 2.6 then
		return -- nothing behind the neon letters
	end
	for _, more in ipairs(look.extras or {}) do
		local on = more.on
		local here = if on then not far and table.find(on[side] or {}, i) ~= nil else i % (more.every or 1) == (more.from or 0)
		if here then
			lay(more.kit)
		end
	end
end

function World3D.buildRoom(grid: RoomGrid.Grid): Model
	style = STYLES[grid.style or ""] or COSY
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local model = Instance.new("Model")
	model.Name = "Room"
	local floor = Instance.new("Folder")
	floor.Name = "Floor"
	floor.Parent = model

	local maxH, minH = 0, 0
	RoomGrid.forEachTile(grid, function(_x, _y, h)
		maxH = math.max(maxH, h)
		minH = math.min(minH, h)
	end)
	local wallTop = O.Y + (if style.venue then 0 else maxH * World3D.STEP) + (style.height or World3D.WALL_HEIGHT)
	local bottom = O.Y + minH * World3D.STEP - 1

	RoomGrid.forEachTile(grid, function(x, y, h)
		local top = World3D.tileTop(grid, x, y)
		local level = if style.plain then PLAIN_FLOOR else FLOOR_STYLE[h] or FLOOR_STYLE[0]
		local color = if (x + y) % 2 == 0 then level.color else level.alt
		local cx, cz = O.X + (x + 0.5) * T, O.Z + (y + 0.5) * T
		-- A darker slab with a slightly smaller top plate makes the tile grid.
		local slab = part("Slab", Vector3.new(T, top - bottom, T), Vector3.new(cx, (top + bottom) / 2, cz), if style.floor == "dark" then OLD_WOOD else shade(color, 0.62), floor)
		-- Real planks downstairs, patterned carpet on the raised parts.
		local turned = (x * 7 + y * 3) % 4 < 2
		local corner = CFrame.new(cx, top - 0.15, cz) * CFrame.Angles(0, if turned then math.pi else 0, 0) * CFrame.new(-T / 2, 0, -T / 2)
		local plate: BasePart?
		local old = style.floor == "dark"
		local board = if (x + y) % 2 == 0 then "floorA" else "floorB"
		if old and h > 1 then
			-- The cafe has its own tiled floor.
			plate = part("Tile", Vector3.new(T - 0.06, 0.2, T - 0.06), Vector3.new(cx, top - 0.05, cz), if (x + y) % 2 == 0 then Color3.fromRGB(196, 172, 140) else Color3.fromRGB(112, 62, 48), floor, Enum.Material.Marble)
		elseif style.floor == "deck" then
			-- Outdoor boards, laid in pairs, some a little sun-bleached.
			local tone = (x * 5 + y * 3) % 4
			plate = part("Tile", Vector3.new(T - 0.08, 0.2, T - 0.08), Vector3.new(cx, top - 0.05, cz), shade(Color3.fromRGB(158, 108, 70), 0.94 + tone * 0.04), floor, Enum.Material.WoodPlanks)
			slab.Color = Color3.fromRGB(84, 58, 42)
		elseif style.venue then
			local c, m = style.venue.floor(x, y, h)
			plate = part("Tile", Vector3.new(T - 0.06, 0.2, T - 0.06), Vector3.new(cx, top - 0.05, cz), hexColor(c), floor, materialNamed(m))
			slab.Color = shade(hexColor(c), 0.6)
			local kit, turn = nil, 0
			if style.venue.floorKit then
				kit, turn = style.venue.floorKit(x, y, h)
			end
			for _, k in ipairs(kit or {}) do
				local p = Meshes.place(floor, k[1], CFrame.new(cx, top + 0.05, cz) * CFrame.Angles(0, turn * math.pi / 2, 0))
				if p then
					p.Color, p.Material = hexColor(k[2]), materialNamed(k[3])
					p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
				end
			end
		elseif not style.plain then
			plate = Meshes.place(floor, if h > 0 and not old then "carpetTile" else board, corner, nil, if old then Assets[board .. "Dark"] else nil)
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
		-- A step edge where a raised floor meets a lower one. It stands a little
		-- proud of the tile and the slab: two faces in the same spot would flicker.
		local function edge(nx: number, ny: number, size: Vector3, offset: Vector3)
			local nh = RoomGrid.height(grid, nx, ny)
			if nh and nh < h then
				local e = part("Edge", size, Vector3.new(cx, top - 0.05, cz) + offset, if style.venue then hexColor(style.venue.line) elseif old then BRASS else Color3.fromRGB(150, 98, 60), floor, if style.venue and style.venue.lineGlows then Enum.Material.Neon elseif old or style.venue then Enum.Material.Metal else Enum.Material.Wood)
				e:SetAttribute("TileX", x)
				e:SetAttribute("TileY", y)
			end
		end
		edge(x + 1, y, Vector3.new(0.25, 0.3, T), Vector3.new(T / 2 - 0.065, 0, 0))
		edge(x, y + 1, Vector3.new(T, 0.3, 0.25), Vector3.new(0, 0, T / 2 - 0.065))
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
			elseif door.wall == "fx" then Vector3.new(O.X + (door.x + 1) * T - 0.4, top + 9, O.Z + (door.y + 0.5) * T)
			elseif door.wall == "fz" then Vector3.new(O.X + (door.x + 0.5) * T, top + 9, O.Z + (door.y + 1) * T - 0.4)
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
				if style.open then
					local isDoor = kind == "door"
					local nextTo = y == grid.door.y - 1 or y == grid.door.y + 1
					local far = math.abs(y - grid.door.y)
					terraceTile(if door then doorFolder(wallsX, door, top) else wallsX, O.X + x * T, O.Z + y * T, top, bottom, wallTop, if nextTo then "lantern" elseif far >= 2 and far % 2 == 0 then "window" else "wall", isDoor)
				elseif style.venue then
					venueTile(if door then doorFolder(wallsX, door, top) else wallsX, "x", false, O.X + x * T, O.Z + y * T, O.Y, bottom, wallTop, kind == "lift", y)
				elseif style.grand then
					grandTile(if door then doorFolder(wallsX, door, top) else wallsX, "x", O.X + x * T, O.Z + y * T, top, bottom, wallTop, kind, y)
				else
					wallTile(if door then doorFolder(wallsX, door, top) else wallsX, "x", O.X + x * T, O.Z + y * T, top, bottom, wallTop, kind, if style.walls or doorIn("x", x, y - 1) or doorIn("x", x, y + 1) then nil else PICTURES.x[i])
				end
				break
			end
		end
	end
	for x = 0, grid.width - 1 do
		for y = 0, grid.depth - 1 do
			if RoomGrid.exists(grid, x, y) and not style.open then
				local i = x % PATTERN
				local door = doorIn("z", x, y)
				local kind = if door then (if door.kind == "lift" then "lift" else "door") elseif style.walls then style.walls("z", x) elseif WINDOWS.z[i] then "window" elseif SCONCES.z[i] then "sconce" else nil
				local top = World3D.tileTop(grid, x, y)
				if style.venue then
					venueTile(if door then doorFolder(wallsZ, door, top) else wallsZ, "z", false, O.Z + y * T, O.X + x * T, O.Y, bottom, wallTop, kind == "lift", x)
				elseif style.grand then
					grandTile(if door then doorFolder(wallsZ, door, top) else wallsZ, "z", O.Z + y * T, O.X + x * T, top, bottom, wallTop, kind, x)
				else
					wallTile(if door then doorFolder(wallsZ, door, top) else wallsZ, "z", O.Z + y * T, O.X + x * T, top, bottom, wallTop, kind, if style.walls or doorIn("z", x - 1, y) or doorIn("z", x + 1, y) then nil else PICTURES.z[i])
				end
				break
			end
		end
	end
	if style.open then
		local rails = Instance.new("Folder")
		rails.Name = "Rails"
		rails.Parent = model
		local W, D = grid.width * T, grid.depth * T
		local y0 = World3D.tileTop(grid, 0, 0)
		local iron, glass, teak = Color3.fromRGB(34, 36, 40), Color3.fromRGB(214, 236, 244), Color3.fromRGB(122, 78, 50)
		local function quiet(p: Part): Part
			p.CanQuery = false
			return p
		end
		-- One side: a stone curb, slim iron posts, clear glass, a teak handrail,
		-- and flower boxes hung on the outside.
		local function rail(x0: number, x1: number, z0: number, z1: number, ox: number, oz: number)
			local function bit(ya: number, yb: number, grow: number, color: Color3, material: Enum.Material?): Part
				return quiet(part("Rail", Vector3.new(x1 - x0 + grow, yb - ya, z1 - z0 + grow), Vector3.new(O.X + (x0 + x1) / 2, y0 + (ya + yb) / 2, O.Z + (z0 + z1) / 2), color, rails, material))
			end
			bit(bottom - y0, 0.35, 0.5, STONE, Enum.Material.Concrete)
			local pane = bit(0.35, 3.1, -0.08, glass, Enum.Material.Glass)
			pane.Transparency = 0.86
			pane.CastShadow = false
			bit(3.1, 3.45, 0.45, teak, Enum.Material.Wood)
			local longX = x1 - x0 > z1 - z0
			local along = if longX then x1 - x0 else z1 - z0
			local n = math.max(1, math.floor(along / T + 0.5))
			for i = 0, n do
				local a = along * i / n
				local px = if longX then x0 + a else (x0 + x1) / 2
				local pz = if longX then (z0 + z1) / 2 else z0 + a
				quiet(part("Rail", Vector3.new(0.28, 2.8, 0.28), Vector3.new(O.X + px, y0 + 1.75, O.Z + pz), iron, rails, Enum.Material.Metal))
				if i < n and i % 2 == 0 then
					-- A flower box over this tile.
					local mx = if longX then x0 + a + T / 2 else (x0 + x1) / 2 + ox * 0.75
					local mz = if longX then (z0 + z1) / 2 + oz * 0.75 else z0 + a + T / 2
					local size = if longX then Vector3.new(T - 0.8, 0.9, 1.1) else Vector3.new(1.1, 0.9, T - 0.8)
					quiet(part("Box", size, Vector3.new(O.X + mx, y0 + 2.2, O.Z + mz), Color3.fromRGB(96, 62, 44), rails, Enum.Material.Wood))
					for k = -1, 1 do
						local bx = O.X + mx + (if longX then k * 0.95 else 0)
						local bz = O.Z + mz + (if longX then 0 else k * 0.95)
						local bush = quiet(part("Leaf", Vector3.new(1.25, 1.25, 1.25), Vector3.new(bx, y0 + 2.95, bz), Color3.fromRGB(70, 132, 74), rails, Enum.Material.Grass))
						bush.Shape = Enum.PartType.Ball
						local bloom = quiet(part("Bloom", Vector3.new(0.5, 0.5, 0.5), Vector3.new(bx + ((i + k) % 2) * 0.3 - 0.15, y0 + 3.55, bz + (k % 2) * 0.3 - 0.15), ({ Color3.fromRGB(240, 110, 130), Color3.fromRGB(255, 214, 110), Color3.fromRGB(250, 246, 236) })[(i // 2 + k + 1) % 3 + 1], rails))
						bloom.Shape = Enum.PartType.Ball
					end
				end
			end
		end
		-- A string of warm bulbs from pole to pole, round the open sides.
		local poleTop = 10.5
		local corners = { Vector3.new(0.2, 0, -0.2), Vector3.new(W + 0.2, 0, -0.2), Vector3.new(W + 0.2, 0, D + 0.2), Vector3.new(0.2, 0, D + 0.2) }
		for i, c in ipairs(corners) do
			if i == 2 or i == 3 then
				quiet(part("Pole", Vector3.new(0.3, poleTop - 3.3, 0.3), Vector3.new(O.X + c.X, y0 + (poleTop + 3.3) / 2, O.Z + c.Z), iron, rails, Enum.Material.Metal))
			end
		end
		local BULBS = { Color3.fromRGB(255, 214, 150), Color3.fromRGB(255, 190, 120), Color3.fromRGB(255, 232, 190) }
		for i = 1, 3 do
			local from, to = corners[i], corners[i + 1]
			local count = math.max(4, math.floor((to - from).Magnitude / 2.2))
			local last: Vector3? = nil
			for k = 0, count do
				local t = k / count
				local sag = 1.6 * 4 * t * (1 - t)
				local at = Vector3.new(O.X, y0 + poleTop - 0.2 - sag, O.Z) + from:Lerp(to, t)
				if last then
					local wire = quiet(part("Wire", Vector3.new(0.08, 0.08, (at - last).Magnitude), at, iron, rails))
					wire.CFrame = CFrame.lookAt((at + last) / 2, at)
					wire.CastShadow = false
				end
				last = at
				if k > 0 and k < count then
					local bulb = quiet(part("Bulb", Vector3.new(0.5, 0.5, 0.5), at - Vector3.new(0, 0.3, 0), BULBS[k % 3 + 1], rails, Enum.Material.Neon))
					bulb.Shape = Enum.PartType.Ball
					bulb.CastShadow = false
					if k % 3 == 1 then
						local light = Instance.new("PointLight")
						light.Color = Color3.fromRGB(255, 196, 130)
						light.Range = 9
						light.Brightness = 0.22
						light.Parent = bulb
					end
				end
			end
		end
		rail(0, W, -0.3, -0.1, 0, -1)
		rail(W + 0.1, W + 0.3, 0, D, 1, 0)
		rail(0, W, D + 0.1, D + 0.3, 0, 1)
	end

	-- The lobby is a whole room: it has all four walls. The ones nearest the
	-- camera are hidden on each screen, and a low wall shows where they stand.
	if World3D.walledIn(grid.style) or style.venue then
		local W, D = grid.width, grid.depth
		local venue = style.venue
		local lowColor, lineColor = if venue then hexColor(venue.trim) else OLD_WOOD, if venue then hexColor(venue.line) else BRASS
		local lineMaterial = if venue and venue.lineGlows then Enum.Material.Neon else Enum.Material.Metal
		local farX = Instance.new("Folder")
		farX.Name = "WallsFX"
		farX.Parent = model
		local farZ = Instance.new("Folder")
		farZ.Name = "WallsFZ"
		farZ.Parent = model
		for y = 0, D - 1 do
			if venue then
				venueTile(farX, "x", true, O.X + W * T, O.Z + y * T, O.Y, bottom, wallTop, false, y)
				continue
			end
			farTile(farX, "x", O.X + W * T, O.Z + y * T, World3D.tileTop(grid, W - 1, y), bottom, wallTop, y % 4 == 1 or y % 4 == 2)
		end
		for x = 0, W - 1 do
			if venue then
				venueTile(farZ, "z", true, O.Z + D * T, O.X + x * T, O.Y, bottom, wallTop, false, x)
				continue
			end
			farTile(farZ, "z", O.Z + D * T, O.X + x * T, World3D.tileTop(grid, x, D - 1), bottom, wallTop, x % 4 == 1 or x % 4 == 2)
		end
		for _, at in ipairs({ { W, 0, farX }, { 0, D, farZ }, { W, D, farX }, { W, D, farZ } }) do
			part("Post", Vector3.new(1.1, wallTop + 0.45 - bottom, 1.1), Vector3.new(O.X + at[1] * T + (if at[1] > 0 then 0.4 else -0.4), (wallTop + 0.45 + bottom) / 2, O.Z + at[2] * T + (if at[2] > 0 then 0.4 else -0.4)), lowColor, at[3], Enum.Material.Wood).CanQuery = false
		end
		-- (outdoors the walls are low already)
		local low = Instance.new("Folder")
		low.Name = "LowWalls"
		low.Parent = model
		-- (runs of tiles at one height share one piece)
		local function lowRun(side: string, far: boolean, n: number, topAt: (number) -> number?)
			if venue and venue.outdoors then
				return
			end
			local from, h = 0, topAt(0)
			for i = 1, n do
				local now = if i < n then topAt(i) else nil
				if i == n or now ~= h then
					if h then
						local plane = if side == "x" then O.X + (if far then W * T + 0.4 else -0.4) else O.Z + (if far then D * T + 0.4 else -0.4)
						local base = if side == "x" then O.Z else O.X
						for _, bit in ipairs({ { bottom, h + 2.2, 0.6, lowColor, if venue then Enum.Material.SmoothPlastic else Enum.Material.Wood }, { h + 2.2, h + 2.45, 0.8, lineColor, lineMaterial } }) do
							local size = if side == "x" then Vector3.new(bit[3], bit[2] - bit[1], (i - from) * T) else Vector3.new((i - from) * T, bit[2] - bit[1], bit[3])
							local mid = base + (from + i) / 2 * T
							local center = if side == "x" then Vector3.new(plane, (bit[1] + bit[2]) / 2, mid) else Vector3.new(mid, (bit[1] + bit[2]) / 2, plane)
							part("Low", size, center, bit[4], low, bit[5]).CanQuery = false
						end
					end
					from, h = i, now
				end
			end
		end
		lowRun("x", false, D, function(y)
			return if doorIn("x", 0, y) then nil else World3D.tileTop(grid, 0, y)
		end)
		lowRun("z", false, W, function(x)
			return if doorIn("z", x, 0) then nil else World3D.tileTop(grid, x, 0)
		end)
		lowRun("x", true, D, function(y)
			return World3D.tileTop(grid, W - 1, y)
		end)
		lowRun("z", true, W, function(x)
			return World3D.tileTop(grid, x, D - 1)
		end)
	end

	-- Doors in the two open front sides stand by themselves on the edge of
	-- the floor, facing into the room.
	local front = Instance.new("Folder")
	front.Name = "FrontDoors"
	front.Parent = model
	for _, door in ipairs(grid.doors) do
		if door.wall == "fx" or door.wall == "fz" then
			local top = World3D.tileTop(grid, door.x, door.y)
			local folder = doorFolder(front, door, top)
			local side = if door.wall == "fx" then "x" else "z"
			local plane = if side == "x" then O.X + (door.x + 1) * T else O.Z + (door.y + 1) * T
			local a0 = if side == "x" then O.Z + door.y * T else O.X + door.x * T
			local frame = if side == "x"
				then CFrame.new(plane, top, a0 + T) * CFrame.Angles(0, math.pi, 0)
				else CFrame.new(a0, top, plane) * CFrame.Angles(0, math.pi / 2, 0)
			wallPiece(folder, side, plane, a0, a0 + T, bottom, top, 0, 0.8, SLAB_COLOR, nil, "Step")
			if not Meshes.place(folder, "door", frame) then
				local doorTop = top + 7.5
				wallPiece(folder, side, plane, a0, a0 + T, top, doorTop, 0, 0.5, DOOR_COLOR, nil, "Doorway")
				wallPiece(folder, side, plane, a0, a0 + 0.3, top, doorTop, 0.25, 0.5, FRAME, Enum.Material.Wood, "Trim")
				wallPiece(folder, side, plane, a0 + T - 0.3, a0 + T, top, doorTop, 0.25, 0.5, FRAME, Enum.Material.Wood, "Trim")
				wallPiece(folder, side, plane, a0, a0 + T, doorTop, doorTop + 0.4, 0.25, 0.5, FRAME, Enum.Material.Wood, "Trim")
			end
		end
	end
	for side, spots in pairs(style.chandeliers or {}) do
		for _, i in ipairs(spots) do
			chandelier(if side == "x" then wallsX else wallsZ, side, if side == "x" then O.X else O.Z, (if side == "x" then O.Z else O.X) + i * T, wallTop)
		end
	end
	local sign = style.venue and style.venue.sign
	if sign then
		-- The floor's name in neon letters, high on the wall.
		local onX = sign.side == "x"
		local frame = if onX
			then CFrame.new(O.X, O.Y + sign.y, O.Z + sign.at * T)
			else CFrame.new(O.X + sign.at * T, O.Y + sign.y, O.Z) * CFrame.Angles(0, -math.pi / 2, 0)
		for _, k in ipairs(sign.kit) do
			local p = Meshes.place(if onX then wallsX else wallsZ, k[1], frame)
			if p then
				p.CanCollide, p.CanQuery = false, false
				Meshes.glow(p, hexColor(k[2]), hexColor(k[2]), 14, 0.3)
			end
		end
	end
	if grid.style == "lobby" then
		keyWall(wallsZ, O.Z, O.X + 10.3 * T, O.X + 17.7 * T, World3D.tileTop(grid, 10, 0) + 6.8)
	end
	for _, rug in ipairs(grid.rugs) do
		layRug(floor, grid, rug)
	end
	local corner = part("Corner", Vector3.new(1.1, wallTop + 0.45 - bottom, 1.1), Vector3.new(O.X - 0.4, (wallTop + 0.45 + bottom) / 2, O.Z - 0.4), if style.venue then hexColor(style.venue.trim) elseif style.grand then OLD_WOOD elseif style.plain then PLAIN_TRIM else TRIM, model, if style.plain then Enum.Material.SmoothPlastic else Enum.Material.Wood)
	corner:SetAttribute("Corner", true)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and not p:IsDescendantOf(floor) then
			p.CastShadow = false -- keep the sun's wall shadows off the floor
		end
	end

	if style.plain then
		World3D.paintRoom(model, grid.look)
	end

	-- A warm overhead glow so the room is cosy at night.
	local glow = part("RoomLight", Vector3.new(1, 1, 1), O + Vector3.new(grid.width * T / 2, (style.height or World3D.WALL_HEIGHT) + 2, grid.depth * T / 2), Color3.new(1, 1, 1), model)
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
			if x % 7 == 3 and y % 7 == 3 or grid.style == "hall" and (x == 1 and y % 5 == 1 or y == 1 and x % 5 == 1) then
				local spot = Instance.new("Attachment")
				spot.Parent = glow
				spot.WorldPosition = World3D.tileCenter(grid, x, y) + Vector3.new(T / 2, 9, T / 2)
				local lamp = Instance.new("PointLight")
				lamp.Color = Color3.fromRGB(255, 214, 166)
				lamp.Range = 30
				lamp.Brightness = 0.25
				lamp.Parent = spot
			end
		end)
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

-- What comes through a hallway door from the room behind it: its song (and
-- when it started), the colour of its light, and whether it is a party.
-- nil = a quiet door. Each screen draws it itself (client/Leak).
function World3D.setDoorLeak(room: Instance, spot: number, leak: { song: string, since: number?, mood: string, party: boolean }?)
	for _, folder in ipairs(room:GetDescendants()) do
		local sign = folder.Name == "Door" and folder:FindFirstChild("DoorSign")
		if sign and sign:GetAttribute("Kind") == "suite" and sign:GetAttribute("To") == spot then
			folder:SetAttribute("LeakSong", leak and leak.song)
			folder:SetAttribute("LeakSince", leak and leak.since)
			folder:SetAttribute("LeakMood", leak and leak.mood)
			folder:SetAttribute("LeakParty", leak and leak.party)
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
	local mesh = def.mesh or def.id
	if not Meshes.has(mesh) then
		return false
	end
	local T = World3D.TILE
	local w, d = Furniture.footprint(def, rot)
	local at = CFrame.new(base + Vector3.new(w * T / 2, 0, d * T / 2))
		* CFrame.Angles(0, -rot * math.pi / 2, 0)
		* CFrame.new(-def.footprint.w * T / 2, 0, -def.footprint.d * T / 2)
	if def.scale then
		-- Stretched from its corner, so move it back to the middle (against the
		-- wall for wide pieces).
		local t = World3D.TILE / 2
		if def.footprint.w == 1 and def.footprint.d == 1 then
			at *= CFrame.new(t - t * def.scale.X, 0, t - t * def.scale.Z)
		end
	end
	local body = Meshes.place(model, mesh, at, def.scale, if def.texture then Assets[def.texture] else nil) :: MeshPart
	body.CanCollide = not def.walkable
	if mesh == "lamp" then
		local shadePart = Meshes.place(model, "lampGlow", at)
		if shadePart then
			shadePart.CanCollide = false
			shadePart.Color = Color3.fromRGB(241, 227, 196)
			if state == 1 then
				Meshes.glow(shadePart, Color3.fromRGB(255, 200, 120), Color3.fromRGB(255, 216, 172), 19, 0.6)
			end
		end
	elseif mesh == "fireplace" and state == 1 then
		-- Six frames of flame made in Blender, shown one after another
		-- (client/Alive); the old still flames if they are missing.
		local flames = Meshes.place(model, "fire1", at, def.scale)
		local ember = Color3.fromRGB(255, 150, 50)
		if flames then
			ember = Color3.fromRGB(255, 92, 22)
			flames:SetAttribute("Frame", 1)
			flames:AddTag("HabloxFlame")
			for i = 1, 6 do
				local core = Meshes.place(model, "fireCore" .. i, at, def.scale)
				local outer = if i == 1 then flames else Meshes.place(model, "fire" .. i, at, def.scale)
				for _, frame in ipairs({ outer, core }) do
					if frame then
						frame.CanCollide = false
						frame.CanQuery = false
						frame.CastShadow = false
						frame.Material = Enum.Material.Neon
						frame.Color = if frame == core then Color3.fromRGB(255, 206, 84) else Color3.fromRGB(255, 92, 22)
						frame.Transparency = if i == 1 then 0 else 1
						frame:SetAttribute("Frame", i)
						frame:AddTag("HabloxFlame")
					end
				end
			end
		else
			flames = Meshes.place(model, "fireplaceGlow", at, def.scale)
		end
		if flames then
			flames.CanCollide = false
			Meshes.glow(flames, ember, Color3.fromRGB(255, 190, 140), 22, 0.75, true)
			local hearth = Instance.new("Attachment")
			hearth.Parent = flames
			hearth.WorldPosition = (at * CFrame.new(Vector3.new(1.7, 1.5, 4) * (def.scale or Vector3.one))).Position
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

-- A piece made of several Blender parts, each one painted here (def.kit).
-- Some parts float, twinkle or are see-through.
local function buildKitItem(model: Model, def: Furniture.Def, base: Vector3, rot: number, tint: number?, state: number?): boolean
	local kit = def.kit
	if not kit then
		return false
	end
	for _, k in ipairs(kit) do
		if not Meshes.has(k[1]) then
			return false
		end
	end
	local T = World3D.TILE
	local w, d = Furniture.footprint(def, rot)
	local at = CFrame.new(base + Vector3.new(w * T / 2, 0, d * T / 2))
		* CFrame.Angles(0, -rot * math.pi / 2, 0)
		* CFrame.new(-def.footprint.w * T / 2, 0, -def.footprint.d * T / 2)
	local lights = 0
	local hub: Vector3? = nil
	for i, k in ipairs(kit) do
		local p = Meshes.place(model, k[1], if k[7] then at * CFrame.new(k[7]) * CFrame.Angles(0, k[8] or 0, 0) else at) :: MeshPart
		local material = materialNamed(k[3])
		-- Flags, several allowed ("hue bob"): clear, bob, twinkle, sway, dance,
		-- on / screen (lit only while switched on), hue (takes the colour the
		-- player picked with Use), state1, state2... (only shown in that state).
		local flags: string = if type(k[4]) == "string" then " " .. k[4] .. " " else " "
		local function has(word: string): boolean
			return string.find(flags, " " .. word .. " ", 1, true) ~= nil
		end
		local now = state or 0
		local only = string.match(flags, " state(%d+) ")
		if only and tonumber(only) ~= now then
			p:Destroy()
			continue
		end
		local colour = hexColor(if i == def.tint and tint and Furniture.TINTS[tint] then Furniture.TINTS[tint] else k[2])
		local lit = not def.toggle or now >= 1
		if has("swap") and now >= 1 and k[5] then
			colour = hexColor(k[5]) -- a second colour while it is switched over
		elseif has("hue") and lit and Furniture.NEONS[now] then
			colour = hexColor(Furniture.NEONS[now])
		elseif (has("on") or has("screen") or has("hue")) and not lit then
			material = if has("clear") then Enum.Material.Glass else Enum.Material.SmoothPlastic
			colour = if has("screen") then colour:Lerp(Color3.fromRGB(24, 22, 30), 0.88) else colour:Lerp(Color3.fromRGB(70, 66, 78), if has("hue") then 0.7 else 0.45)
		end
		p.Material = material
		p.Color = colour
		p.CanCollide = false
		if has("swing") then
			p:AddTag("HabloxSwing") -- a pendulum: hangs from its top (client/Alive)
		elseif has("sway") then
			p:SetAttribute("Phase", (i * 3 + #model:GetChildren()) % 10)
			p:AddTag("HabloxSway")
		elseif has("screen") and lit then
			p:SetAttribute("Phase", i * 3)
			p:AddTag("HabloxScreen")
		elseif has("dance") then
			p:SetAttribute("Phase", i)
			p:AddTag("HabloxDance")
		end
		if has("clear") then
			p.Transparency = 0.6
			p.CastShadow = false
		end
		if has("cell") then
			-- A game token: the model sits on the first square of a 3 x 3
			-- board; show one on every square this player holds.
			local pitch = (k[6] or 0.44) * T
			for cell = 0, 8 do
				if now // 3 ^ cell % 3 == k[5] then
					local copy = p:Clone()
					copy:PivotTo(at * CFrame.new((cell % 3) * pitch, 0, (cell // 3) * pitch))
					copy.Parent = model
				end
			end
			p:Destroy()
			continue
		end
		if has("turn") and lit then
			p:SetAttribute("Hub", Vector3.zero)
			p:AddTag("HabloxTurn") -- a big wheel: goes round facing the front
			hub = hub or p.Position
		elseif has("orbit") and lit and hub then
			-- A cabin of that wheel: round the hub too, but always upright. It
			-- hangs a little under its hook.
			p:SetAttribute("Hub", p.CFrame:PointToObjectSpace(hub - Vector3.new(0, 0.305, 0)))
			p:AddTag("HabloxTurn")
		end
		if has("spin") and lit then
			p:AddTag("HabloxSpin") -- goes round its own middle (client/Alive)
		end
		if has("bob") then
			p:SetAttribute("Phase", k[5] or i)
			p:SetAttribute("Reach", k[6] or 1)
			p:AddTag("HabloxBob")
		elseif has("twinkle") and lit then
			p:SetAttribute("Phase", i)
			p:SetAttribute("Soft", 0.2)
			p:AddTag("HabloxTwinkle")
		end
		if material == Enum.Material.Neon then
			p.CastShadow = false
			if lights < 2 and not has("dance") then
				lights += 1
				local light = Instance.new("PointLight")
				light.Color = p.Color
				light.Range = 7
				light.Brightness = 0.35
				light.Shadows = false
				light.Parent = p
			end
		end
	end
	if def.walkable then
		return true
	end
	-- One plain block to bump into, so nobody walks through it.
	local size = Vector3.new(w * T - 0.6, 3, d * T - 0.6)
	local solid = part("Solid", size, base + Vector3.new(w * T / 2, 1.5, d * T / 2), Color3.new(), model, Enum.Material.SmoothPlastic)
	solid.Transparency = 1
	solid.CanQuery = false
	solid.CastShadow = false
	return true
end

-- Builds a furniture piece at tile (x, y).
-- Makes a piece look as special as it is. Finishes repaint it; from Epic up
-- it gives off light, and the rarer it is the more it shows.
-- tier, finish = entries of shared/Rarity (not required here: it needs us).
-- The effect each top piece has. It fits what the piece is; pieces not
-- listed get a quiet golden glint.
local EFFECT: { [string]: string } = {
	toyduck = "bubbles", wizorb = "stars", movscreen = "dust", popball = "shimmer", harp = "notes", djdeck = "pulse", telescope = "stars", crystallamp = "shimmer",
	wintrophy = "snow", arcade = "pixels", aquarium = "bubbles", crystaltree = "snow", fountain = "mist",
	skyballoon = "flame", galaxyorb = "galaxy", throne = "royal",
	starclock = "dust", raincloud = "rain", emberegg = "embers",
}

-- A polished piece (shared/Polish): each star makes it shinier, and from the
-- third star on a few soft twinkles wander over it.
function World3D.polish(model: Model, stars: number)
	model:SetAttribute("Stars", stars)
	if stars < 2 then
		return
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Material ~= Enum.Material.Neon then
			d.Reflectance = math.max(d.Reflectance, 0.035 * (stars - 1))
		end
	end
	if stars < 3 then
		return
	end
	local at, size = model:GetBoundingBox()
	local box = Instance.new("Part")
	box.Name = "PolishBox"
	box.Anchored, box.CanCollide, box.CanQuery, box.CanTouch, box.CastShadow = true, false, false, false, false
	box.Transparency = 1
	box.Size = size
	box.CFrame = at
	local twinkle = Instance.new("ParticleEmitter")
	twinkle.Name = "PolishTwinkle"
	twinkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	twinkle.Color = ColorSequence.new(Color3.fromRGB(255, 226, 140))
	twinkle.LightEmission = 1
	twinkle.Shape = Enum.ParticleEmitterShape.Box
	twinkle.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	twinkle.Rate = (stars - 2) * 0.9
	twinkle.Lifetime = NumberRange.new(0.6, 1)
	twinkle.Speed = NumberRange.new(0, 0.1)
	twinkle.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 0) })
	twinkle.Parent = box
	box.Parent = model
end

function World3D.dress(model: Model, tier: any, finish: any?, typeId: string?)
	model:SetAttribute("Tier", tier.id)
	model:SetAttribute("Finish", finish and finish.id)
	local biggest: BasePart? = nil
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if not biggest or d.Size.Magnitude > biggest.Size.Magnitude then
				biggest = d
			end
			if finish and d.Transparency < 1 then
				local glowing = d.Material == Enum.Material.Neon
				if d:IsA("MeshPart") then
					d.TextureID = ""
				end
				if finish.id == "gold" then
					d.Color = if glowing then Color3.fromRGB(255, 240, 180) else finish.color:Lerp(d.Color, 0.15)
					d.Material = if glowing then Enum.Material.Neon else Enum.Material.Metal
					d.Reflectance = 0.25
				elseif finish.id == "neon" then
					d.Color = if glowing then Color3.fromRGB(120, 255, 240) else finish.color:Lerp(d.Color, 0.25)
					d.Material = Enum.Material.Neon
				else
					d.Color = finish.color:Lerp(d.Color, 0.3)
					d.Material = Enum.Material.Glass
					d.Transparency = 0.35
					d.Reflectance = 0.4
					d:AddTag("HabloxHolo") -- a rainbow moves through it (client/Vibe)
				end
			end
		end
	end
	local rank = table.find({ "epic", "legendary", "exotic", "mythic" }, tier.id)
	if not biggest or not (rank or finish) then
		return
	end
	local color = if finish then finish.color else tier.color
	local light = Instance.new("PointLight")
	light.Name = "RarityGlow"
	light.Color = color
	light.Range = 7 + (rank or 1) * 2
	light.Brightness = 0.5 + (rank or 1) * 0.3
	light.Parent = biggest
	if finish then
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "RaritySparks"
		sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparks.Color = ColorSequence.new(color)
		sparks.LightEmission = 1
		sparks.Rate = 2 + (rank or 1) * 2
		sparks.Lifetime = NumberRange.new(1, 1.8)
		sparks.Speed = NumberRange.new(0.6, 1.6)
		sparks.SpreadAngle = Vector2.new(180, 180)
		sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		sparks.Parent = biggest
	end
	if not rank or rank < 2 then
		return
	end
	-- Legendary, Exotic and Mythic pieces each have an effect of their own
	-- that comes from what the piece is (EFFECT above): notes rise from the
	-- harp, bubbles from the fish tank, stars turn around the galaxy orb.
	-- The rarer the piece, the richer its effect. client/Alive moves them.
	local tierColor: Color3 = tier.color
	model:SetAttribute("AuraColor", tierColor)
	model:SetAttribute("AuraRank", rank)
	local rich = rank - 1 -- 1 Legendary, 2 Exotic, 3 Mythic
	local pale = tierColor:Lerp(Color3.new(1, 1, 1), 0.45)
	local boxAt, boxSize = model:GetBoundingBox()
	local wide = math.max(boxSize.X, boxSize.Z)
	local tall = boxSize.Y
	local floor = boxAt.Position - Vector3.new(0, tall / 2, 0)
	local function hidden(name: string, at: Vector3, size: Vector3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Transparency = 1
		p.Size = size
		p.CFrame = CFrame.new(at)
		p.Parent = model
		return p
	end
	local core = hidden("RarityCore", floor, Vector3.new(0.2, 0.2, 0.2))
	core:AddTag("HabloxAura")
	-- Particles that come out of a hidden box `high` studs above the floor.
	local function emit(high: number, size: Vector3, set: { [string]: any }): ParticleEmitter
		local e = Instance.new("ParticleEmitter")
		e.Name = "RarityEffect"
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.LightEmission = 1
		e.EmissionDirection = Enum.NormalId.Top
		e.Shape = Enum.ParticleEmitterShape.Box
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
		for key, value in pairs(set) do
			(e :: any)[key] = value
		end
		e.Parent = hidden("RarityBed", floor + Vector3.new(0, high, 0), size)
		return e
	end
	local function fade(from: number): NumberSequence
		return NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, from), NumberSequenceKeypoint.new(0.7, from), NumberSequenceKeypoint.new(1, 1) })
	end
	-- A small Blender star or crystal that circles a point above the piece.
	local function circling(name: string, across: number, c: Color3, radius: number, high: number, speed: number, phase: number, tilt: number): BasePart?
		local folder = ReplicatedStorage:FindFirstChild("FurnitureModels")
		local source = folder and folder:FindFirstChild(name)
		if not (source and source:IsA("MeshPart")) then
			return nil
		end
		local p = source:Clone()
		p.PivotOffset = CFrame.new()
		p.Name = "RarityAura"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = c
		p.Size = Vector3.one * across
		p.CFrame = core.CFrame
		p:SetAttribute("Radius", radius)
		p:SetAttribute("Height", high)
		p:SetAttribute("Speed", speed)
		p:SetAttribute("Phase", phase)
		p:SetAttribute("Tilt", tilt)
		p:SetAttribute("Bob", 0.12)
		p:AddTag("HabloxOrbit")
		p.Parent = model
		return p
	end
	local GOLDEN = Color3.fromRGB(255, 214, 110)
	local effect = EFFECT[typeId or ""] or "glint"
	if effect == "notes" then
		-- Music notes drift up from the strings.
		for i = 1, 3 + rich do
			local gui = Instance.new("BillboardGui")
			gui.Name = "RarityNote"
			gui.Size = UDim2.fromScale(1.9, 1.9)
			gui.LightInfluence = 0
			gui.Adornee = core
			gui:SetAttribute("Phase", i * 0.37)
			gui:SetAttribute("From", tall * 0.55)
			gui:SetAttribute("Rise", 3.2)
			gui:SetAttribute("Side", (i % 3 - 1) * 0.7)
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.Font = Enum.Font.GothamBold
			label.TextScaled = true
			label.Text = if i % 2 == 0 then "\u{266A}" else "\u{266B}"
			label.TextColor3 = if i % 2 == 0 then GOLDEN else Color3.fromRGB(190, 250, 255)
			label.Parent = gui
			gui:AddTag("HabloxRise")
			gui.Parent = core
		end
		emit(tall * 0.5, Vector3.new(wide * 0.5, tall * 0.5, wide * 0.5), { Color = ColorSequence.new(GOLDEN), Rate = 2, Lifetime = NumberRange.new(1.5, 2.2), Speed = NumberRange.new(0.3, 0.7) })
	elseif effect == "pulse" then
		-- Coloured sparks jump off the decks like sound.
		emit(tall, Vector3.new(wide * 0.6, 0.2, wide * 0.6), {
			Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 200)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 230, 90)) }),
			Rate = 7, Lifetime = NumberRange.new(0.7, 1.2), Speed = NumberRange.new(2.5, 4.5), SpreadAngle = Vector2.new(18, 18),
		})
	elseif effect == "stars" then
		-- A little patch of night sky to look at.
		for i = 1, 4 + rich do
			circling("auraStar", 0.28 + 0.12 * (i % 3), if i % 2 == 0 then pale else Color3.new(1, 1, 1), 0.7 + 0.45 * (i % 3), tall + 0.9 + 0.5 * (i % 4), 0.12, i * 1.9, 0.25)
		end
	elseif effect == "shimmer" then
		-- Light glitters down off the crystals.
		emit(tall * 0.9, Vector3.new(wide * 0.6, 0.3, wide * 0.6), { Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), tierColor), Rate = 5, Lifetime = NumberRange.new(1.4, 2), Speed = NumberRange.new(0.5, 0.9), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(30, 30) })
	elseif effect == "pixels" then
		-- Bright bits pop out of the screen.
		emit(tall * 0.75, Vector3.new(wide * 0.5, 0.3, wide * 0.5), {
			Color = ColorSequence.new(Color3.fromRGB(90, 255, 220), Color3.fromRGB(255, 90, 200)), Rate = 6, Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(1.5, 3),
			SpreadAngle = Vector2.new(40, 40), Size = NumberSequence.new(0.22), Transparency = fade(0),
		})
	elseif effect == "bubbles" then
		-- Bubbles rise out of the water, and water light plays on the floor.
		emit(tall * 0.9, Vector3.new(wide * 0.6, 0.2, wide * 0.3), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(215, 245, 255)), LightEmission = 0.6, Rate = 4,
			Lifetime = NumberRange.new(1.6, 2.4), Speed = NumberRange.new(0.8, 1.4), SpreadAngle = Vector2.new(12, 12), Size = NumberSequence.new(0.16, 0.3), Transparency = fade(0.35),
		})
		local water = hidden("RarityWater", floor + Vector3.new(0, 0.6, 0), Vector3.new(0.2, 0.2, 0.2))
		water.Color = Color3.fromRGB(90, 220, 255)
		local wl = Instance.new("PointLight")
		wl.Color = Color3.fromRGB(90, 220, 255)
		wl.Range = wide + 7
		wl.Parent = water
		water:SetAttribute("Phase", 1)
		water:AddTag("HabloxTwinkle")
	elseif effect == "snow" then
		-- Glitter falls slowly from the crown of the tree.
		emit(tall, Vector3.new(wide * 0.9, 0.3, wide * 0.9), { Color = ColorSequence.new(Color3.new(1, 1, 1), pale), Rate = 6, Lifetime = NumberRange.new(2.5, 3.5), Speed = NumberRange.new(0.5, 0.9), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(20, 20), Size = NumberSequence.new(0.22, 0.1) })
	elseif effect == "mist" then
		-- Cool mist rolls off the water.
		emit(0.6, Vector3.new(wide * 0.8, 0.3, wide * 0.8), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(215, 245, 255)), LightEmission = 0.3, Rate = 3,
			Lifetime = NumberRange.new(2.5, 3.5), Speed = NumberRange.new(0.2, 0.5), SpreadAngle = Vector2.new(80, 80), Size = NumberSequence.new(1.2, 2.2), Transparency = fade(0.82),
		})
		emit(tall * 0.8, Vector3.new(wide * 0.3, 0.3, wide * 0.3), { Color = ColorSequence.new(Color3.fromRGB(200, 245, 255)), Rate = 4, Lifetime = NumberRange.new(0.8, 1.2), Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(35, 35), Acceleration = Vector3.new(0, -6, 0), Size = NumberSequence.new(0.18, 0.05) })
	elseif effect == "flame" then
		-- The burner roars under the balloon and little clouds drift by.
		emit(tall * 0.36, Vector3.new(0.4, 0.2, 0.4), {
			Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(255, 110, 60)), Rate = 14,
			Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(2, 3.2), SpreadAngle = Vector2.new(8, 8), Size = NumberSequence.new(0.7, 0.15), Transparency = fade(0.2),
		})
		emit(tall * 0.75, Vector3.new(wide + 3, 0.5, wide + 3), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.new(1, 1, 1)), LightEmission = 0.2, Rate = 0.8,
			Lifetime = NumberRange.new(5, 7), Speed = NumberRange.new(0.3, 0.6), EmissionDirection = Enum.NormalId.Right, SpreadAngle = Vector2.new(10, 10), Size = NumberSequence.new(1.6, 2.4), Transparency = fade(0.7),
		})
	elseif effect == "dust" then
		-- Slow golden dust falls past the clock, as if time were settling.
		emit(tall + 0.6, Vector3.new(wide + 0.8, 0.2, wide + 0.8), {
			Color = ColorSequence.new(GOLDEN, Color3.fromRGB(190, 210, 255)), Rate = 3, Lifetime = NumberRange.new(3.5, 5), Speed = NumberRange.new(0.5, 0.9),
			EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(6, 6), Size = NumberSequence.new(0.2, 0.05), Transparency = fade(0.1),
		})
		for i = 0, 1 do
			circling("auraStar", 0.3, GOLDEN, 0.75, tall + 0.7, 0.35, i * math.pi, 0.2)
		end
	elseif effect == "rain" then
		-- Rain falls from the cloud onto the garden, and a little mist
		-- lifts off the grass.
		emit(tall * 0.72, Vector3.new(wide * 0.5, 0.2, wide * 0.5), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(150, 205, 255)), LightEmission = 0.5, Rate = 16,
			Lifetime = NumberRange.new(0.55, 0.7), Speed = NumberRange.new(5.5, 6.5), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(1, 1),
			Size = NumberSequence.new(0.09), Squash = NumberSequence.new(2.2), Transparency = fade(0.15),
		})
		emit(0.9, Vector3.new(wide * 0.5, 0.1, wide * 0.5), {
			Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.new(1, 1, 1)), LightEmission = 0.3, Rate = 1.2,
			Lifetime = NumberRange.new(1.5, 2.2), Speed = NumberRange.new(0.2, 0.4), Size = NumberSequence.new(0.5, 0.9), Transparency = fade(0.8),
		})
	elseif effect == "embers" then
		-- Embers climb out of the coals, the nest glows, and three sparks
		-- keep watch around the egg.
		emit(0.6, Vector3.new(wide * 0.6, 0.2, wide * 0.6), {
			Color = ColorSequence.new(Color3.fromRGB(255, 200, 90), Color3.fromRGB(255, 80, 40)), Rate = 9, Lifetime = NumberRange.new(1.6, 2.6), Speed = NumberRange.new(1, 2),
			SpreadAngle = Vector2.new(22, 22), Size = NumberSequence.new(0.16, 0.03), Drag = 0.6, Acceleration = Vector3.new(0, 0.8, 0), Transparency = fade(0),
		})
		emit(0.5, Vector3.new(wide * 0.5, 0.2, wide * 0.5), {
			Texture = "rbxasset://textures/particles/fire_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 90, 40)), Rate = 5,
			Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0.6, 1.2), SpreadAngle = Vector2.new(25, 25), Size = NumberSequence.new(0.55, 0.1), Transparency = fade(0.45),
		})
		local heat = Instance.new("PointLight")
		heat.Name = "RarityHeat"
		heat.Color = Color3.fromRGB(255, 130, 60)
		heat.Range = 12
		heat.Brightness = 1.4
		heat.Parent = core
		for i = 0, 2 do
			circling("auraStar", 0.34, Color3.fromRGB(255, 170, 70), wide * 0.5 + 0.5, tall * 0.55, 0.6, i * 2 * math.pi / 3, 0.3)
		end
	elseif effect == "galaxy" then
		-- Stars turn slowly around the orb on two tilted paths, in star dust.
		local mid = tall * 0.55
		for i = 0, 3 do
			circling("auraStar", 0.42, if i % 2 == 0 then pale else Color3.new(1, 1, 1), wide * 0.5 + 0.8, mid, 0.5, i * math.pi / 2, 0.45)
		end
		for i = 0, 2 do
			circling("auraStar", 0.3, Color3.fromRGB(200, 170, 255), wide * 0.5 + 1.5, mid, -0.3, i * 2 * math.pi / 3, -0.6)
		end
		emit(mid, Vector3.new(wide + 2, tall * 0.5, wide + 2), { Color = ColorSequence.new(Color3.fromRGB(200, 170, 255), Color3.fromRGB(255, 150, 220)), Rate = 8, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(0.1, 0.3), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.16, 0) })
	elseif effect == "royal" then
		-- Light falls on the throne from above, gold dust rises, and a
		-- crown of small stars turns over it.
		for i = 0, 4 do
			circling("auraStar", 0.36, GOLDEN, 0.95, tall + 0.9, 0.5, i * 2 * math.pi / 5, 0)
		end
		emit(0.3, Vector3.new(wide * 0.8, 0.2, wide * 0.8), { Color = ColorSequence.new(GOLDEN, tierColor), Rate = 6, Lifetime = NumberRange.new(2, 3), Speed = NumberRange.new(0.8, 1.5), SpreadAngle = Vector2.new(12, 12), Size = NumberSequence.new(0.24, 0) })
		local base, top = Instance.new("Attachment"), Instance.new("Attachment")
		top.Position = Vector3.new(0, tall + 12, 0)
		base.Parent, top.Parent = core, core
		local beam = Instance.new("Beam")
		beam.Name = "RarityBeam"
		beam.Attachment0, beam.Attachment1 = base, top
		beam.Color = ColorSequence.new(GOLDEN)
		beam.LightEmission = 1
		beam.FaceCamera = true
		beam.Width0, beam.Width1 = wide * 0.8, wide * 0.35
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 1) })
		beam.Parent = core
	else
		-- A slow, rich glint of gold.
		emit(tall * 0.6, Vector3.new(wide * 0.7, tall * 0.6, wide * 0.7), { Color = ColorSequence.new(GOLDEN, pale), Rate = 2 + rich * 2, Lifetime = NumberRange.new(1.2, 2), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.4, 0) })
	end
end

-- Pieces with something moving on top: z = art pixels up, wide = studs.
local LIFE: { [string]: { kind: string, z: number, wide: number, rate: number } } = {
	fountain = { kind = "water", z = 33, wide = 0.6, rate = 60 },
	lobbyfountain = { kind = "water", z = 33, wide = 0.6, rate = 60 },
	birdbath = { kind = "water", z = 20, wide = 0.3, rate = 3 },
	cocoa = { kind = "steam", z = 22, wide = 0.8, rate = 3 },
	espresso = { kind = "steam", z = 30, wide = 0.5, rate = 2.5 },
	teatrolley = { kind = "steam", z = 24, wide = 0.3, rate = 2 },
	coffee = { kind = "steam", z = 12, wide = 0.3, rate = 1.5 },
}

local SWAYS = { monstera = true, fernstand = true, planterbench = true, terrarium = true, cactus = true }

function World3D.buildItem(grid: RoomGrid.Grid, typeId: string, x: number, y: number, rot: number, state: number, z: number?, tint: number?): Model
	local def = Furniture.defs[typeId]
	local T, P = World3D.TILE, World3D.PIXEL
	local O = World3D.originOf(grid)
	local base = Vector3.new(O.X + x * T, World3D.tileTop(grid, x, y) + (z or 0) * P, O.Z + y * T)
	local model = Instance.new("Model")
	model.Name = def.name
	local boxes = if buildKitItem(model, def, base, rot, tint, state) or buildMeshItem(model, def, base, rot, state) then {} else Furniture.boxes(def, rot, state)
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
		if def.clear and material == Enum.Material.Glass then
			p.Transparency = 0.55
			p.CastShadow = false
		end
		-- Players walk through seats and rugs; other pieces are solid
		-- (the server's pathfinding keeps people away from them anyway).
		p.CanCollide = not def.walkable
		-- A little life (client/Alive): leaves sway, balloons bob, bulbs twinkle.
		if material == Enum.Material.Grass and SWAYS[def.id] then
			p:SetAttribute("Phase", (x * 7 + y * 13 + #model:GetChildren()) % 10)
			p:AddTag("HabloxSway")
		elseif material == Enum.Material.Neon and def.id == "pinetree" then
			p:SetAttribute("Phase", #model:GetChildren())
			p:AddTag("HabloxTwinkle")
		elseif (def.id == "balloons" and z0 >= 24) or (def.bob and z0 >= def.bob and (not def.clear or material == Enum.Material.Neon)) then
			p:SetAttribute("Phase", #model:GetChildren() * 1.9 + x + y)
			p:AddTag("HabloxBob")
		elseif material == Enum.Material.Neon and def.twinkle then
			p:SetAttribute("Phase", #model:GetChildren())
			p:SetAttribute("Soft", 0.2) -- a gentle shimmer, not a flash
			p:AddTag("HabloxTwinkle")
		elseif material == Enum.Material.Neon and (def.id == "tv" or def.id == "arcade" or (def.id == "pinball" and z1 >= 30)) then
			p:SetAttribute("Phase", x * 3 + y * 5)
			p:AddTag("HabloxScreen") -- the picture changes (client/Alive)
		end
		if material == Enum.Material.Neon and def.dance then
			-- Lit squares that change colour with the music (client/Vibe).
			p:SetAttribute("Phase", math.floor(u0 + 0.5) + 2 * math.floor(v0 + 0.5) + x + y)
			p:AddTag("HabloxDance")
		elseif material == Enum.Material.Neon then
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
	-- A little life: water that splashes, drinks that steam.
	local life = LIFE[def.id]
	if life then
		local w, d = Furniture.footprint(def, rot)
		local spot = Instance.new("Part")
		spot.Name = "Life"
		spot.Anchored = true
		spot.CanCollide = false
		spot.CanQuery = false
		spot.CanTouch = false
		spot.Transparency = 1
		spot.Size = Vector3.new(life.wide, 0.2, life.wide)
		spot.Position = base + Vector3.new(w * T / 2, life.z * P, d * T / 2)
		spot.Parent = model
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.EmissionDirection = Enum.NormalId.Top
		e.Rotation = NumberRange.new(0, 360)
		if life.kind == "water" then
			e.Color = ColorSequence.new(Color3.fromRGB(190, 240, 255))
			e.LightEmission = 0.8
			local big = life.wide >= 0.5 -- the fountain: a proper jet
			e.Size = NumberSequence.new(if big then 0.6 else 0.3, if big then 0.25 else 0.12)
			e.Transparency = NumberSequence.new(0, 0.6)
			e.Lifetime = if big then NumberRange.new(1.0, 1.3) else NumberRange.new(0.7, 1.0)
			e.Speed = if big then NumberRange.new(9, 11) else NumberRange.new(5, 6.5)
			e.SpreadAngle = if big then Vector2.new(14, 14) else Vector2.new(22, 22)
			e.Acceleration = Vector3.new(0, if big then -20 else -16, 0)
			e.Rate = life.rate
		else
			-- steam
			e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
			e.Size = NumberSequence.new(0.35, 0.9)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.7), NumberSequenceKeypoint.new(1, 1) })
			e.Lifetime = NumberRange.new(1.6, 2.4)
			e.Speed = NumberRange.new(0.6, 1)
			e.SpreadAngle = Vector2.new(10, 10)
			e.RotSpeed = NumberRange.new(-20, 20)
			e.Rate = life.rate
		end
		e.Parent = spot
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

-- Where someone's feet go on a tile. lift = art pixels up (RoomRules.liftAt),
-- for a rug, a dance floor or a booth.
function World3D.standSpot(grid: RoomGrid.Grid, x: number, y: number, lift: number?): Vector3
	return World3D.tileCenter(grid, x, y) + Vector3.new(0, math.max(0.05, (lift or 0) * World3D.PIXEL), 0)
end

-- Where someone sits on a seat's tile: on top of the cushion, in front of
-- the backrest.
-- The seat this person is on looks this way. (A round sofa looks outwards.)
function World3D.seatLook(item: any, x: number, y: number): Vector3
	local def = Furniture.defs[item.type]
	if def and def.seatOut then
		local w, d = Furniture.footprint(def, item.rot)
		return Vector3.new(x + 0.5 - item.x - w / 2, 0, y + 0.5 - item.y - d / 2).Unit
	end
	return FACING[item.rot]
end

function World3D.seatSpot(grid: RoomGrid.Grid, typeId: string, x: number, y: number, rot: number, z: number?, look: Vector3?): Vector3
	local def = Furniture.defs[typeId]
	return World3D.tileCenter(grid, x, y) + Vector3.new(0, (def.seatHeight + (z or 0)) * World3D.PIXEL, 0) + (look or FACING[rot]) * (def.seatForward or 0)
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
