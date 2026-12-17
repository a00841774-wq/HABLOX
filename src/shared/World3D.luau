--!strict
-- Builds the 3D version of the room and its furniture as Roblox parts.
--
-- It uses the same room heightmaps (Layouts) and the same furniture boxes
-- (Furniture) as the 2D version, so both versions share one set of rules.
-- Tile (x, y) becomes a square on the ground: x runs along world X and
-- y along world Z. Box heights (art pixels in 2D) are scaled into studs.

local RoomGrid = require(script.Parent.RoomGrid)
local Furniture = require(script.Parent.Furniture)

local World3D = {}

World3D.TILE = 4 -- studs per tile
World3D.PIXEL = 0.2 -- studs per art pixel (furniture heights)
World3D.STEP = 1.2 -- studs per height level
World3D.ORIGIN = Vector3.new(0, 100, 0) -- where tile (0, 0) starts, high above the Baseplate
World3D.WALL_HEIGHT = 14

local FLOOR_COLORS: { [number]: Color3 } = {
	[0] = Color3.fromRGB(217, 180, 138),
	[1] = Color3.fromRGB(180, 134, 201),
	[2] = Color3.fromRGB(143, 193, 169),
}
local WALL_COLOR = Color3.fromRGB(184, 212, 240)
local DOOR_COLOR = Color3.fromRGB(26, 20, 36)

local function hexColor(c: number): Color3
	return Color3.fromRGB((c // 65536) % 256, (c // 256) % 256, c % 256)
end

local function shade(c: Color3, f: number): Color3
	return Color3.new(c.R * f, c.G * f, c.B * f)
end

local function part(name: string, size: Vector3, center: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = center
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Height (in studs, world Y) of the top of a tile.
function World3D.tileTop(grid: RoomGrid.Grid, x: number, y: number): number
	local h = RoomGrid.height(grid, x, y) or 0
	return World3D.ORIGIN.Y + h * World3D.STEP
end

-- World position of the middle of a tile's top.
function World3D.tileCenter(grid: RoomGrid.Grid, x: number, y: number): Vector3
	local T = World3D.TILE
	return Vector3.new(World3D.ORIGIN.X + (x + 0.5) * T, World3D.tileTop(grid, x, y), World3D.ORIGIN.Z + (y + 0.5) * T)
end

-- Which tile is under a world position (ignores height).
function World3D.tileAt(pos: Vector3): (number, number)
	local T = World3D.TILE
	return math.floor((pos.X - World3D.ORIGIN.X) / T), math.floor((pos.Z - World3D.ORIGIN.Z) / T)
end

-- Middle of the whole room, for the camera.
function World3D.roomCenter(grid: RoomGrid.Grid): Vector3
	local T = World3D.TILE
	return World3D.ORIGIN + Vector3.new(grid.width * T / 2, 2, grid.depth * T / 2)
end

-- The floor tiles and the two back walls.
function World3D.buildRoom(grid: RoomGrid.Grid): Model
	local T = World3D.TILE
	local O = World3D.ORIGIN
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
		local color = FLOOR_COLORS[h] or FLOOR_COLORS[0]
		local cx, cz = O.X + (x + 0.5) * T, O.Z + (y + 0.5) * T
		-- A darker slab with a slightly smaller top plate makes the tile grid.
		local slab = part("Slab", Vector3.new(T, top - bottom, T), Vector3.new(cx, (top + bottom) / 2, cz), shade(color, 0.82), floor)
		local plate = part("Tile", Vector3.new(T - 0.25, 0.2, T - 0.25), Vector3.new(cx, top - 0.05, cz), color, floor)
		for _, p in ipairs({ slab, plate }) do
			p:SetAttribute("TileX", x)
			p:SetAttribute("TileY", y)
		end
	end)

	-- Walls along the first tile of each row (x side) and column (z side).
	local thick = 0.8
	for y = 0, grid.depth - 1 do
		for x = 0, grid.width - 1 do
			if RoomGrid.exists(grid, x, y) then
				local wx = O.X + x * T - thick / 2
				local cz = O.Z + (y + 0.5) * T
				if x == grid.door.x and y == grid.door.y then
					local doorTop = World3D.tileTop(grid, x, y) + 7
					part("Doorway", Vector3.new(thick, doorTop - bottom, T), Vector3.new(wx, (doorTop + bottom) / 2, cz), DOOR_COLOR, model)
					part("Wall", Vector3.new(thick, wallTop - doorTop, T), Vector3.new(wx, (wallTop + doorTop) / 2, cz), WALL_COLOR, model)
				else
					part("Wall", Vector3.new(thick, wallTop - bottom, T), Vector3.new(wx, (wallTop + bottom) / 2, cz), WALL_COLOR, model)
				end
				break
			end
		end
	end
	for x = 0, grid.width - 1 do
		for y = 0, grid.depth - 1 do
			if RoomGrid.exists(grid, x, y) then
				local cx = O.X + (x + 0.5) * T
				local wz = O.Z + y * T - thick / 2
				part("Wall", Vector3.new(T, wallTop - bottom, thick), Vector3.new(cx, (wallTop + bottom) / 2, wz), shade(WALL_COLOR, 0.9), model)
				break
			end
		end
	end
	if RoomGrid.exists(grid, 0, 0) then
		part("Corner", Vector3.new(thick, wallTop - bottom, thick), Vector3.new(O.X - thick / 2, (wallTop + bottom) / 2, O.Z - thick / 2), WALL_COLOR, model)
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
	local O = World3D.ORIGIN
	local base = Vector3.new(O.X + x * T, World3D.tileTop(grid, x, y), O.Z + y * T)
	local model = Instance.new("Model")
	model.Name = def.name
	for _, b in ipairs(Furniture.boxes(def, rot, state)) do
		local u0, v0, z0, u1, v1, z1 = b[1], b[2], b[3], b[4], b[5], b[6]
		local height = math.max((z1 - z0) * P, 0.1)
		local size = Vector3.new((u1 - u0) * T, height, (v1 - v0) * T)
		local center = base + Vector3.new((u0 + u1) / 2 * T, z0 * P + height / 2, (v0 + v1) / 2 * T)
		local p = part("Block", size, center, hexColor(b[7]), model)
		-- Players walk through seats and rugs; other pieces are solid
		-- (the server's pathfinding keeps people away from them anyway).
		p.CanCollide = not def.walkable
		if def.toggle and state == 1 and z1 >= 30 then
			p.Material = Enum.Material.Neon
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 220, 130)
			light.Range = 14
			light.Brightness = 1.5
			light.Parent = p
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
