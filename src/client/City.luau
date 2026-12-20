--!strict
-- The city around the hotel: streets, buildings, cars and people, seen from
-- the lobby. Everything here lives on this screen only and nobody can walk
-- in it, so it costs the server nothing.
--
-- Built to be looked at from another height later (hallways, lounges): all
-- of it hangs off one origin and one floor rectangle.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local World3D = require(Shared.World3D)
local Text = require(Shared.Text)
local Weather = require(Shared.Weather)
local Falling = require(script.Parent.Falling)

local City = {}

-- Sizes, in studs, measured outwards from the hotel's walls.
local WALK = 26 -- the hotel's own sidewalk
local ROAD = 34 -- curb to curb: parking, two lanes, parking
local FAR_WALK = 14 -- the sidewalk across the street
local REACH = 240 -- how far the streets run on past the crossings
local SEEN = 250 -- things further than this from the lobby are not moved

local GREEN, YELLOW, ALL_RED = 12, 3, 2
-- From Roblox's free sound library:
local STREET_SOUND = "rbxassetid://9112819963" -- night traffic
local PEOPLE_SOUND = "rbxassetid://9112786813" -- people talking as they walk by
local WIND_SOUND = "rbxassetid://9112867198" -- a windy city, far off
-- A balcony hangs off the hotel's own tower: the block the streets go round
-- is the tower's footprint plus the balcony.
local TOWER = 70
local SIDE = 30

local rgb = Color3.fromRGB
local BRICKS = { rgb(146, 62, 46), rgb(164, 78, 52), rgb(122, 62, 48), rgb(112, 76, 56), rgb(178, 122, 86), rgb(134, 54, 46) }
local STONES = { rgb(230, 217, 191), rgb(214, 200, 172), rgb(196, 188, 174) }
local IRONS = { rgb(232, 224, 204), rgb(189, 184, 170), rgb(169, 184, 160), rgb(216, 199, 160), rgb(56, 84, 72) } -- painted iron fronts
local BROWNS = { rgb(104, 66, 52), rgb(122, 80, 62), rgb(92, 59, 46), rgb(196, 180, 150) }
local LIMES = { rgb(201, 180, 143), rgb(184, 160, 122), rgb(217, 208, 188), rgb(172, 128, 98) } -- the tall stepped towers
local LEDGES = { rgb(59, 54, 50), rgb(63, 90, 74), rgb(78, 52, 40), rgb(214, 202, 178) }
local SIGNS = { "MINT DELI", "FLOWERS", "PIZZA", "BOOKS", "LAUNDRY", "BAKERY", "NOODLES", "SHOES", "RECORDS", "GROCERY", "TAILOR", "CAMERAS", "TOYS", "HATS" }
-- Rooftop billboards: a line from Text, the board's colour, the ink.
local BOARDS: { { any } } = {
	{ "city.ad.1", rgb(34, 60, 54), rgb(255, 214, 120) },
	{ "city.ad.2", rgb(238, 224, 196), rgb(150, 40, 46) },
	{ "city.ad.3", rgb(42, 74, 140), rgb(244, 240, 230) },
	{ "city.ad.4", rgb(214, 160, 48), rgb(40, 30, 24) },
	{ "city.ad.5", rgb(120, 60, 130), rgb(250, 236, 200) },
}
local AWNINGS = { rgb(186, 52, 52), rgb(40, 110, 96), rgb(42, 74, 140), rgb(214, 160, 48), rgb(120, 60, 130) }
local PAINTS = { rgb(196, 54, 48), rgb(44, 92, 168), rgb(226, 226, 222), rgb(40, 42, 50), rgb(60, 130, 96), rgb(150, 154, 160), rgb(120, 60, 130), rgb(228, 132, 44) }
local BROLLIES = { rgb(198, 52, 52), rgb(44, 92, 168), rgb(240, 190, 60), rgb(40, 44, 56), rgb(60, 140, 110), rgb(214, 110, 160), rgb(40, 44, 56) }
local CAB = rgb(246, 196, 38)
local SHIRTS = { rgb(206, 70, 70), rgb(70, 120, 200), rgb(240, 200, 80), rgb(90, 170, 110), rgb(230, 230, 230), rgb(60, 60, 70), rgb(200, 120, 180), rgb(240, 140, 60), rgb(110, 90, 160) }
local SKINS = { rgb(244, 204, 170), rgb(214, 160, 120), rgb(160, 110, 80), rgb(110, 76, 56), rgb(250, 222, 196) }
local HATS = { rgb(60, 60, 70), rgb(120, 72, 44), rgb(186, 52, 52), rgb(40, 90, 110) }
local HAIRS = { rgb(40, 30, 26), rgb(96, 60, 36), rgb(200, 160, 80), rgb(150, 150, 156), rgb(170, 60, 40), rgb(30, 60, 110) }
local WINDOW_DAY = rgb(150, 186, 208)
local WINDOW_DARK = rgb(36, 40, 58)
local WINDOW_LIT = { rgb(184, 134, 68), rgb(180, 148, 98), rgb(182, 122, 64), rgb(176, 142, 84), rgb(112, 130, 152) }

local folder: Folder? = nil -- everything, once built
local shownFor: any = nil
local origin = Vector3.zero
local W, D = 0, 0
local outdoors = false -- a balcony (the lobby looks out through glass)
local height = 0 -- how far the room is above the street
local gallery = false -- a hallway: up the tower like a balcony, but behind glass
local roomAt = Vector3.zero
local roomW, roomD = 0, 0
local random = Random.new(7)

type Limb = { part: BasePart, joint: CFrame, swing: number }
type Ent = { limbs: { Limb }?, s: number, v: number, vmax: number, half: number, off: number, side: number, model: Model, phase: number, taxi: boolean?, hold: number, skip: boolean, aside: boolean, head: BasePart?, beam: BasePart?, tail: BasePart?, act: number?, next: number?, brolly: { BasePart }? }
type Lane = { len: number, axis: string?, stops: { number }, ents: { Ent }, car: boolean, at: (s: number) -> (number, number, number, number) }
local lanes: { Lane } = {}
local buckets: { [string]: { folder: Folder, bu: number, bv: number, shown: boolean } } = {}
-- What changes colour with the hour and the weather. `far` is how deep in the
-- haze it stands, `snow` how white it gets, `wet` how dark the rain makes it.
local tinted: { { part: BasePart, color: Color3, far: number, snow: number, wet: number } } = {}
local caps: { BasePart } = {} -- snow lying on the roofs
local puddles: { BasePart } = {}
local brollies: { { BasePart } } = {} -- umbrellas, up when it rains
local mist: { { part: BasePart, full: number } } = {}
local windows: { { frame: Frame, lit: Color3? } } = {}
local panes: { BasePart } = {} -- window glass: the sky by day, dark at night
local litParts: { { part: BasePart, on: boolean } } = {} -- windows with somebody home
local nightParts: { { part: BasePart, on: number } } = {} -- see-through by day, glowing at night
local signals: { { axis: string, lamps: { BasePart } } } = {}
local night: boolean? = nil
local shade = ""
local lightState: { [string]: string } = { u = "", v = "" }
local sounds: { [string]: Sound } = {}
local muted = false
local builtKey = ""
local busy = false
local leaves: Part? = nil
local wantUp = 0

-- The Blender pieces (tools/blender/city_assets.py). Each is one plain
-- colour and faces +X; without them the city falls back to simple blocks.
local FACE = CFrame.Angles(0, math.pi / 2, 0) -- turns +X to where a model looks
local function piece(name: string, parent: Instance, cf: CFrame, color: Color3, scale: (number | Vector3)?): MeshPart?
	local models = ReplicatedStorage:FindFirstChild("CityModels")
	local source = models and models:FindFirstChild(name)
	if not (source and source:IsA("MeshPart")) then
		return nil
	end
	local p = source:Clone()
	if scale then
		p.Size *= scale
		p.PivotOffset = p.PivotOffset.Rotation + p.PivotOffset.Position * (scale :: any)
	end
	p.Color = color
	p:PivotTo(cf)
	p.Parent = parent
	return p
end

local function at(u: number, y: number, v: number): Vector3
	return Vector3.new(origin.X + u, origin.Y + y, origin.Z + v)
end

-- Where a Blender piece stands: at (u, v), on the pavement unless `y` says
-- higher, with its front (+X in Blender) turned towards (du, dv).
local function facing(u: number, v: number, du: number, dv: number, y: number?): CFrame
	return CFrame.new(at(u, y or 0.4, v)) * CFrame.Angles(0, math.atan2(-dv, du), 0)
end

local function P(parent: Instance, size: Vector3, pos: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Parent = parent
	return p
end

-- A box from two corners on the ground (u, v) and two heights.
local function box(parent: Instance, u0: number, u1: number, v0: number, v1: number, y0: number, y1: number, color: Color3, material: Enum.Material?): Part
	return P(parent, Vector3.new(u1 - u0, y1 - y0, v1 - v0), at((u0 + u1) / 2, (y0 + y1) / 2, (v0 + v1) / 2), color, material)
end

-- Tall things belong to the side of the hotel they stand on, so the ones
-- between the camera and the lobby can be put away.
local function bucket(u: number, v: number): Folder
	local bu = if u < 0 then -1 elseif u > W then 1 else 0
	local bv = if v < 0 then -1 elseif v > D then 1 else 0
	local key = bu .. "," .. bv
	local b = buckets[key]
	if not b then
		local f = Instance.new("Folder")
		f.Name = "Tall" .. key
		f.Parent = folder
		b = { folder = f, bu = bu, bv = bv, shown = true }
		buckets[key] = b
	end
	return b.folder
end

local function tint(p: BasePart, snow: number?, wet: number?): BasePart
	local u, v = p.Position.X - origin.X, p.Position.Z - origin.Z
	local away = math.max(-u, u - W, -v, v - D, 0)
	-- (the ground is one big sheet: only tall things fade into the distance)
	local far = if wet then 0 else math.clamp((away - WALK) / 190, 0, 1)
	table.insert(tinted, { part = p, color = p.Color, far = far, snow = snow or 0, wet = wet or 0 })
	return p
end

----------------------------------------------------------------------------
-- Buildings
----------------------------------------------------------------------------

-- The hotel's own windows: rows that line up with its floors, each with a
-- pale frame and a sill.
local function towerWindows(body: Part, face: Enum.NormalId, wide: number, high: number, lowest: number, step: number)
	local PX = 4
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(wide * PX, high * PX)
	gui.LightInfluence = 0
	gui.Parent = body
	local cols = math.max(2, math.floor((wide - 4) / 8))
	local gap = (wide - cols * 4) / (cols + 1)
	for k = lowest, 5 do
		local sill = height + k * step + 2.5 -- above the street
		for c = 0, cols - 1 do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Size = UDim2.fromOffset(4 * PX, 8 * PX)
			f.Position = UDim2.fromOffset((gap + c * (4 + gap)) * PX, (high + 0.4 - sill - 8) * PX)
			f.BackgroundColor3 = WINDOW_DAY
			f.Parent = gui
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Color = rgb(232, 222, 204)
			stroke.Parent = f
			local bar = Instance.new("Frame")
			bar.BorderSizePixel = 0
			bar.BackgroundColor3 = rgb(232, 222, 204)
			bar.Size = UDim2.new(1, 0, 0, 2)
			bar.Position = UDim2.fromScale(0, 0.45)
			bar.Parent = f
			table.insert(windows, { frame = f, lit = if random:NextNumber() < 0.5 then WINDOW_LIT[random:NextInteger(1, #WINDOW_LIT)] else nil })
		end
	end
end

-- Glass, and the windows with somebody home.
local function glaze(parent: Instance, name: string, cf: CFrame, scale: Vector3)
	local glass = piece(name .. "Glass", parent, cf, WINDOW_DAY, scale)
	if glass then
		table.insert(panes, glass)
	end
	local lit = piece(name .. "Lit", parent, cf, WINDOW_LIT[random:NextInteger(1, #WINDOW_LIT)], scale)
	if lit then
		lit.Material = Enum.Material.Neon
		lit.Transparency = 1
		table.insert(litParts, { part = lit, on = false })
	end
end

-- The kinds of house in a New York street (tools/blender/city_set4.py): how
-- wide the front was drawn, where the roof is, how high its floors are.
local HOUSES: { [string]: any } = {
	nyWalkA = { wide = 24, roof = 56, floors = 5, pitch = 8, shop = true, escape = 0.85 },
	nyWalkB = { wide = 24, roof = 47.4, floors = 4, pitch = 8, shop = true, escape = 0.6 },
	nyLoft = { wide = 30, roof = 60, floors = 5, pitch = 9, shop = true, escape = 0.35 },
	nyFlats = { wide = 28, roof = 95, floors = 10, pitch = 8, shop = true, escape = 0 },
	nyBrown = { wide = 20, roof = 42.4, floors = 3, pitch = 8.4, shop = false, escape = 0 },
}

-- One front, hung on a wall: its middle at (u, v), looking towards (du, dv).
local function hang(parent: Instance, kind: string, u: number, v: number, du: number, dv: number, wide: number, tall: number, look: any)
	local h = HOUSES[kind]
	local cf = facing(u, v, du, dv)
	local scale = Vector3.new(1, tall, wide / h.wide)
	local function put(part: string, color: Color3, snow: number?)
		local p = piece(kind .. part, parent, cf, color, scale)
		if p then
			tint(p, snow)
		end
	end
	glaze(parent, kind, cf, scale)
	put("Frame", look.frame)
	put("Trim", look.trim, 0.25)
	put("Cornice", look.ledge, 0.3)
	if h.shop then
		put("Shop", look.shop)
		put("Awning", AWNINGS[random:NextInteger(1, #AWNINGS)], 0.5)
		local glass = piece(kind .. "ShopGlass", parent, cf, rgb(120, 150, 170), scale)
		if glass then
			table.insert(nightParts, { part = glass, on = 0.15 })
		end
		-- The shop's name.
		local board = P(parent, Vector3.new(0.3, 1.9 * tall, wide - 2), Vector3.zero, look.shop:Lerp(Color3.new(0, 0, 0), 0.35))
		board.CFrame = cf * CFrame.new(1.05, 9.65 * tall, 0)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Right
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 16
		gui.LightInfluence = 0
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.Arcade
		label.TextSize = 26
		label.TextColor3 = rgb(255, 236, 200)
		label.Text = SIGNS[random:NextInteger(1, #SIGNS)]
		label.Parent = gui
	else
		put("Stoop", look.trim, 0.6)
		put("Door", rgb(64, 38, 26))
		put("Iron", rgb(32, 32, 36))
		local low = piece(kind .. "Low", parent, cf, WINDOW_DAY, scale)
		if low then
			table.insert(panes, low)
		end
	end
	if random:NextNumber() < h.escape then
		-- An iron fire escape zig-zags up the middle, landing by landing.
		local iron = rgb(34, 34, 38)
		for r = 0, h.floors - 2 do
			local at0 = cf * CFrame.new(0.45, (12.5 + r * h.pitch) * tall, 0)
			piece("escape", parent, at0, iron, Vector3.new(1, tall * h.pitch / 8, 1))
			if r == 0 then
				piece("escapeLadder", parent, at0, iron)
			end
		end
	end
end

-- A house on a lot, with a front on every side in `fronts` ({ du, dv }).
local function building(u0: number, u1: number, v0: number, v1: number, kind: string, fronts: { { number } })
	local cu, cv = (u0 + u1) / 2, (v0 + v1) / 2
	local parent = bucket(cu, cv)
	local h = HOUSES[kind]
	local tall = random:NextNumber(0.95, 1.07) -- (no two roofs in line)
	local high = h.roof * tall
	local black = Color3.new(0, 0, 0)
	local colors = if kind == "nyLoft" then IRONS elseif kind == "nyBrown" then BROWNS elseif kind == "nyFlats" then LIMES else BRICKS
	local color = colors[random:NextInteger(1, #colors)]
	local stone = STONES[random:NextInteger(1, #STONES)]
	local look = {
		frame = if random:NextNumber() < 0.6 then rgb(228, 222, 208) else rgb(48, 56, 52),
		trim = if kind == "nyLoft" then color:Lerp(Color3.new(1, 1, 1), 0.12) elseif kind == "nyBrown" then color:Lerp(stone, 0.18) else stone,
		ledge = if kind == "nyLoft" then color elseif kind == "nyWalkB" then color:Lerp(black, 0.18) elseif kind == "nyFlats" then stone else LEDGES[random:NextInteger(1, #LEDGES)],
		shop = ({ rgb(40, 62, 54), rgb(52, 42, 38), rgb(36, 48, 74), rgb(96, 40, 38), rgb(38, 38, 42) })[random:NextInteger(1, 5)],
	}
	if kind == "nyBrown" then
		-- Set back from the pavement, so there is room for the steps.
		for _, f in ipairs(fronts) do
			if f[1] > 0 then u1 -= 5 elseif f[1] < 0 then u0 += 5 elseif f[2] > 0 then v1 -= 5 else v0 += 5 end
		end
	end
	local smooth = kind == "nyLoft" or kind == "nyBrown" or kind == "nyFlats"
	tint(box(parent, u0, u1, v0, v1, 0.4, high, color, if smooth then Enum.Material.Concrete else Enum.Material.Brick))
	for _, f in ipairs(fronts) do
		local du, dv = f[1], f[2]
		local long = if du ~= 0 then v1 - v0 else u1 - u0
		local n = math.max(1, math.floor(long / h.wide + 0.4))
		for i = 1, n do
			local a = (i - 0.5) * long / n
			if du ~= 0 then
				hang(parent, kind, if du > 0 then u1 else u0, v0 + a, du, 0, long / n, tall, look)
			else
				hang(parent, kind, u0 + a, if dv > 0 then v1 else v0, 0, dv, long / n, tall, look)
			end
		end
	end
	-- The roof: tar or silver paint inside a low wall.
	local roof = high + 0.1
	local tar = ({ rgb(84, 78, 80), rgb(104, 92, 84), rgb(150, 150, 152), rgb(92, 60, 54) })[random:NextInteger(1, 4)]
	tint(box(parent, u0 + 0.8, u1 - 0.8, v0 + 0.8, v1 - 0.8, high - 0.1, roof, tar))
	local wall = color:Lerp(black, 0.12)
	for _, r in ipairs({ { u0, u0 + 0.9, v0, v1 }, { u1 - 0.9, u1, v0, v1 }, { u0, u1, v0, v0 + 0.9 }, { u0, u1, v1 - 0.9, v1 } }) do
		tint(box(parent, r[1], r[2], r[3], r[4], high - 0.1, high + 1.7, wall), 0.6)
	end
	local cap = tint(box(parent, u0 + 0.9, u1 - 0.9, v0 + 0.9, v1 - 0.9, roof, roof + 0.5, rgb(244, 248, 252)))
	cap.Transparency = 1
	table.insert(caps, cap)
	local ru, rv = (u0 + u1) / 2, (v0 + v1) / 2
	local hu, hv = (u1 - u0) / 2, (v1 - v0) / 2
	local function spin(a: number, b: number): CFrame
		return CFrame.new(at(ru + a * hu, roof, rv + b * hv)) * CFrame.Angles(0, random:NextInteger(0, 3) * math.pi / 2, 0)
	end
	-- Things on the roof, each in a corner of its own.
	local metal = rgb(168, 172, 178)
	local s1, s2 = if random:NextNumber() < 0.5 then 1 else -1, if random:NextNumber() < 0.5 then 1 else -1
	local stairs = spin(0.45 * s1, 0.5 * s2)
	local house = piece("stairHouse", parent, stairs, color:Lerp(stone, 0.35))
	if house then
		tint(house, 0.5)
		piece("stairHouseDark", parent, stairs, rgb(56, 52, 54))
	end
	local ac = spin(-0.5 * s1, 0.55 * s2)
	if piece("acBody", parent, ac, metal) then
		piece("acDark", parent, ac, rgb(44, 46, 52))
	end
	for _ = 1, 2 do
		piece("roofVent", parent, spin(0.5 * s1 + random:NextNumber(-0.2, 0.2), random:NextNumber(-0.7, 0.1) * s2), metal)
	end
	local stack = piece("chimney", parent, spin(-0.62 * s1, -0.05), color:Lerp(black, 0.2))
	if stack then
		stack.Material = Enum.Material.Brick
		tint(stack)
	end
	if kind ~= "nyBrown" and random:NextNumber() < 0.55 then
		-- A wooden water tank.
		local cf = spin(-0.42 * s1, -0.5 * s2)
		local wood = piece("tankWood", parent, cf, rgb(138, 92, 58):Lerp(rgb(104, 78, 58), random:NextNumber()))
		if wood then
			wood.Material = Enum.Material.Wood
			tint(wood)
			piece("tankIron", parent, cf, rgb(40, 40, 46))
			local lid = piece("tankRoof", parent, cf, rgb(74, 62, 56))
			if lid then
				tint(lid, 0.9)
			end
		end
	end
	if kind == "nyWalkB" then
		-- Some low roofs carry a billboard that looks at the hotel.
		if random:NextNumber() < 0.5 and math.min(u1 - u0, v1 - v0) >= 22 then
			local du, dv = 0, 0
			local bu, bv = cu, cv
			if cu < 0 then
				du, bu = 1, u1 - 2.5
			elseif cu > W then
				du, bu = -1, u0 + 2.5
			elseif cv < 0 then
				dv, bv = 1, v1 - 2.5
			else
				dv, bv = -1, v0 + 2.5
			end
			local cf = facing(bu, bv, du, dv, roof)
			if piece("boardFrame", parent, cf, rgb(40, 40, 46)) then
				local ad = BOARDS[random:NextInteger(1, #BOARDS)]
				local face = P(parent, Vector3.new(0.25, 8.2, 20), Vector3.zero, ad[2])
				face.CFrame = cf * CFrame.new(-0.325, 8.3, 0)
				local gui = Instance.new("SurfaceGui")
				gui.Face = Enum.NormalId.Right
				gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
				gui.CanvasSize = Vector2.new(400, 164)
				gui.LightInfluence = 0
				gui.Parent = face
				-- The paint is on the picture, not the part, so the board
				-- keeps its colours at night without glaring.
				local paint = Instance.new("Frame")
				paint.BorderSizePixel = 0
				paint.Size = UDim2.fromScale(1, 1)
				paint.BackgroundColor3 = ad[2]
				paint.Parent = gui
				local edge = Instance.new("UIStroke")
				edge.Thickness = 5
				edge.Color = ad[3]
				edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				edge.Parent = paint
				local label = Instance.new("TextLabel")
				label.BackgroundTransparency = 1
				label.Size = UDim2.new(1, -36, 1, -28)
				label.Position = UDim2.fromOffset(18, 14)
				label.Font = Enum.Font.Arcade
				label.TextScaled = true
				label.TextColor3 = ad[3]
				label.Text = Text.get(ad[1])
				label.Parent = paint
				piece("boardLamps", parent, cf, rgb(40, 40, 46))
			end
		end
	end
end

-- The tall ones that stand behind: stepped stone, glass, or a plain block.
local CROWNS = { nyDecoA = rgb(184, 190, 196), nyDecoB = rgb(201, 160, 88), nyDecoC = rgb(92, 150, 130) }
local function tower(name: string, u: number, v: number, scale: number)
	local parent = bucket(u, v)
	local cf = CFrame.new(at(u, 0.4, v)) * CFrame.Angles(0, random:NextInteger(0, 3) * math.pi / 2, 0)
	local size = Vector3.one * scale
	local function put(part: string, color: Color3)
		local p = piece(name .. part, parent, cf, color, size)
		if p then
			tint(p)
		end
	end
	local deco = CROWNS[name] ~= nil
	local glass = name:find("nyGlass") ~= nil
	local color = if deco then LIMES[random:NextInteger(1, #LIMES)] elseif glass then rgb(74, 92, 108) else BRICKS[random:NextInteger(1, #BRICKS)]
	put("Body", color)
	put("Dark", if deco then rgb(82, 74, 70) else rgb(86, 78, 78))
	put("Trim", if glass then rgb(166, 176, 184) else STONES[random:NextInteger(1, #STONES)])
	put("Crown", CROWNS[name] or color)
	glaze(parent, name, cf, size)
	local glow = piece(name .. "Glow", parent, cf, rgb(224, 170, 92), size)
	if glow then
		glow.Material = Enum.Material.Neon
		table.insert(nightParts, { part = glow, on = 0 })
	end
end

----------------------------------------------------------------------------
-- Streets
----------------------------------------------------------------------------

-- The four roads, as { is it along v?, low edge, high edge }.
local function roads(): { { any } }
	return {
		{ true, -WALK - ROAD, -WALK },
		{ true, W + WALK, W + WALK + ROAD },
		{ false, -WALK - ROAD, -WALK },
		{ false, D + WALK, D + WALK + ROAD },
	}
end

local function buildGround(parent: Instance)
	local lowU, highU = -WALK - ROAD - REACH, W + WALK + ROAD + REACH
	local lowV, highV = -WALK - ROAD - REACH, D + WALK + ROAD + REACH
	local asphalt = rgb(52, 52, 60)
	local concrete = rgb(190, 186, 178)
	tint(box(parent, lowU, highU, lowV, highV, -3, -0.2, asphalt, Enum.Material.Asphalt), 0.35, 0.42)
	if outdoors then
		tint(box(parent, -WALK, W + WALK, -WALK, D + WALK, -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
	else
		-- The hotel's sidewalk, as four strips around the lobby floor.
		tint(box(parent, -WALK, W + WALK, -WALK, -0.8, -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
		tint(box(parent, -WALK, W + WALK, D + 0.8, D + WALK, -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
		tint(box(parent, -WALK, -0.8, -0.8, D + 0.8, -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
		tint(box(parent, W + 0.8, W + WALK, -0.8, D + 0.8, -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
	end
	-- The eight blocks around it.
	local us = { { lowU, -WALK - ROAD }, { -WALK, W + WALK }, { W + WALK + ROAD, highU } }
	local vs = { { lowV, -WALK - ROAD }, { -WALK, D + WALK }, { D + WALK + ROAD, highV } }
	for i, ur in ipairs(us) do
		for j, vr in ipairs(vs) do
			if not (i == 2 and j == 2) then
				tint(box(parent, ur[1], ur[2], vr[1], vr[2], -1, 0.4, concrete, Enum.Material.Concrete), 0.85, 0.3)
			end
		end
	end
	-- Paint: a double yellow line down each road, and striped crossings.
	local yellow, white = rgb(222, 180, 60), rgb(214, 214, 210)
	for _, road in ipairs(roads()) do
		local mid = (road[2] + road[3]) / 2
		local spans = if road[1] then vs else us
		for _, span in ipairs(spans) do
			for _, off in ipairs({ -0.5, 0.5 }) do
				if road[1] then
					box(parent, mid + off - 0.2, mid + off + 0.2, span[1], span[2], -0.2, -0.14, yellow)
				else
					box(parent, span[1], span[2], mid + off - 0.2, mid + off + 0.2, -0.2, -0.14, yellow)
				end
			end
		end
		-- (crossings sit just outside each junction)
		local crossAt = if road[1] then { vs[1][2] - 9, vs[2][1] + 1, vs[2][2] - 9, vs[3][1] + 1 } else { us[1][2] - 9, us[2][1] + 1, us[2][2] - 9, us[3][1] + 1 }
		for _, c in ipairs(crossAt) do
			for k = 0, 6 do
				local a = road[2] + 2.5 + k * 4.6
				if road[1] then
					box(parent, a, a + 2.4, c, c + 8, -0.2, -0.13, white)
				else
					box(parent, c, c + 8, a, a + 2.4, -0.2, -0.13, white)
				end
			end
		end
	end
end

local tree: (u: number, v: number) -> ()

local function buildBlocks()
	local near, deep = WALK + ROAD + FAR_WALK, WALK + ROAD + FAR_WALK + 58
	if outdoors then
		-- The hotel's own tower, behind the balcony's door.
		local f = Instance.new("Folder")
		f.Name = "Tower"
		f.Parent = folder
		buckets.tower = { folder = f, bu = -1, bv = 0, shown = true }
		local top = height + 92
		local brick, stone = rgb(150, 96, 78), rgb(222, 210, 190)
		local body = tint(box(f, 0, TOWER - 1, 0, D, 0.4, top, brick, Enum.Material.Brick)) :: Part
		tint(box(f, -0.8, TOWER - 0.2, -0.8, D + 0.8, top, top + 2, stone, Enum.Material.Concrete))
		tint(box(f, -0.4, TOWER - 0.6, -0.4, D + 0.4, 0.4, 14, stone, Enum.Material.Concrete))
		-- Floors are 16 studs apart and line up with the balcony's own.
		local FLOOR = 16
		local lowest = -math.floor((height - 16) / FLOOR)
		for k = lowest, 5 do
			local y = height + k * FLOOR
			-- A stone band at each floor.
			tint(box(f, -0.3, TOWER - 0.7, -0.3, D + 0.3, y - 1.4, y - 0.6, stone, Enum.Material.Concrete))
		end
		towerWindows(body, Enum.NormalId.Right, D, top - 0.4, lowest, FLOOR)
		towerWindows(body, Enum.NormalId.Front, TOWER - 1, top - 0.4, lowest, FLOOR)
		towerWindows(body, Enum.NormalId.Back, TOWER - 1, top - 0.4, lowest, FLOOR)
		if gallery then
			-- A hallway sits in the inside corner of the hotel: a second
			-- wing stands behind its other row of doors.
			local wide = roomW + 6
			local wing = tint(box(f, TOWER - 1, TOWER - 1 + wide, 0, SIDE - 0.4, 0.4, top, brick, Enum.Material.Brick)) :: Part
			tint(box(f, TOWER - 1, TOWER - 0.2 + wide, -0.8, SIDE + 0.4, top, top + 2, stone, Enum.Material.Concrete))
			tint(box(f, TOWER - 1, TOWER - 0.6 + wide, -0.4, SIDE, 0.4, 14, stone, Enum.Material.Concrete))
			for k = lowest, 5 do
				local y = height + k * FLOOR
				tint(box(f, TOWER - 1, TOWER - 0.7 + wide, -0.3, SIDE - 0.1, y - 1.4, y - 0.6, stone, Enum.Material.Concrete))
			end
			towerWindows(wing, Enum.NormalId.Back, wide, top - 0.4, lowest, FLOOR)
			towerWindows(wing, Enum.NormalId.Right, SIDE - 0.4, top - 0.4, lowest, FLOOR)
		end
		-- The neighbours' balconies, above, below and beside ours.
		local iron = rgb(34, 36, 40)
		local function neighbour(v0: number, v1: number, y: number, deep: number)
			box(f, TOWER - 1, TOWER - 1 + deep, v0, v1, y - 1.2, y, stone, Enum.Material.Concrete)
			box(f, TOWER - 1 + deep - 0.2, TOWER - 1 + deep, v0, v1, y, y + 3.2, iron, Enum.Material.Metal).Transparency = 0.45
			box(f, TOWER - 1, TOWER - 1 + deep, v0, v0 + 0.2, y, y + 3.2, iron, Enum.Material.Metal).Transparency = 0.45
			box(f, TOWER - 1, TOWER - 1 + deep, v1 - 0.2, v1, y, y + 3.2, iron, Enum.Material.Metal).Transparency = 0.45
			local teak = rgb(122, 78, 50)
			box(f, TOWER - 1 + deep - 0.3, TOWER - 1 + deep + 0.1, v0 - 0.1, v1 + 0.1, y + 3.2, y + 3.5, teak, Enum.Material.Wood)
			box(f, TOWER - 1, TOWER - 1 + deep, v0 - 0.1, v0 + 0.3, y + 3.2, y + 3.5, teak, Enum.Material.Wood)
			box(f, TOWER - 1, TOWER - 1 + deep, v1 - 0.3, v1 + 0.1, y + 3.2, y + 3.5, teak, Enum.Material.Wood)
			-- Somebody's plant and chair.
			local pot = P(f, Vector3.new(2.2, 2.6, 2.2), at(TOWER + deep - 3, y + 2.4, v0 + 2.2), rgb(70, 132, 74), Enum.Material.Grass)
			pot.Shape = Enum.PartType.Ball
			box(f, TOWER + deep - 3.8, TOWER + deep - 2.2, v0 + 1.4, v0 + 3, y, y + 1.3, rgb(176, 96, 64))
		end
		for k = lowest, if gallery then lowest - 1 else 4 do
			local y = height + k * FLOOR
			if k ~= 0 and k ~= 1 then
				neighbour(SIDE + 2, SIDE + roomD - 2, y, 6)
			end
			neighbour(5, SIDE - 9, y, 7)
			neighbour(SIDE + roomD + 9, D - 5, y, 7)
		end
		-- What holds our balcony up: a slab and two stone brackets.
		if not gallery then
			box(f, TOWER - 1, TOWER + roomW + 0.6, SIDE - 0.6, SIDE + roomD + 0.6, height - 2.6, height - 1, stone, Enum.Material.Concrete)
		end
		for _, v in ipairs(if gallery then {} else { SIDE + 3, SIDE + roomD - 3 }) do
			local bracket = P(f, Vector3.new(roomW * 0.7, 1.2, 1.6), at(0, 0, 0), stone, Enum.Material.Concrete)
			bracket.CFrame = CFrame.new(at(TOWER - 1 + roomW * 0.3, height - 2.6 - roomW * 0.17, v)) * CFrame.Angles(0, 0, math.rad(28))
		end
		-- The hotel's sign, down the corner of the tower.
		local blade = box(f, TOWER - 1, TOWER + 5, D - 3.2, D - 2, height + 20, height + 68, rgb(40, 24, 28), Enum.Material.Metal)
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			gui.CanvasSize = Vector2.new(60, 480)
			gui.LightInfluence = 0
			gui.Brightness = 2
			gui.Parent = blade
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.Font = Enum.Font.Arcade
			label.TextSize = 58
			label.LineHeight = 1.15
			label.TextColor3 = rgb(255, 214, 120)
			label.Text = "H\nA\nB\nL\nO\nX"
			label.Parent = gui
		end
		-- Down at the door: a red canopy, a carpet, trees along the curb.
		local cv = SIDE + roomD / 2
		box(f, TOWER - 1, TOWER + 20, cv - 7, cv + 7, 12, 13, rgb(176, 52, 52), Enum.Material.Fabric)
		box(f, TOWER - 1, TOWER + 20.4, cv - 7.4, cv + 7.4, 11.2, 12, rgb(206, 160, 76), Enum.Material.Metal)
		for _, v in ipairs({ cv - 6.6, cv + 6.6 }) do
			box(f, TOWER + 19, TOWER + 19.6, v - 0.3, v + 0.3, 0.4, 11.2, rgb(206, 160, 76), Enum.Material.Metal)
		end
		box(folder, TOWER - 1, W + WALK - 4, cv - 4, cv + 4, 0.4, 0.5, rgb(150, 40, 46), Enum.Material.Fabric)
		for v = 8, D - 8, 22 do
			if math.abs(v - cv) > 10 then
				tree(W + WALK - 9, v)
			end
		end
	end
	-- Every street is a row of narrow houses, wall to wall, no two alike.
	local last = ""
	local function pick(wide: number): string
		local list = if wide < 21.5 then { "nyBrown", "nyWalkB", "nyBrown", "nyWalkA" } else { "nyWalkA", "nyWalkB", "nyLoft", "nyWalkA", "nyFlats", "nyWalkB", "nyBrown" }
		local kind
		repeat
			kind = list[random:NextInteger(1, #list)]
		until kind ~= last
		last = kind
		return kind
	end
	local function row(u0: number, u1: number, v0: number, v1: number, du: number, dv: number)
		local a0, a1 = if du ~= 0 then v0 else u0, if du ~= 0 then v1 else u1
		local widths, sum = {}, 0
		for i = 1, math.max(1, math.floor((a1 - a0) / 24 + 0.5)) do
			widths[i] = random:NextNumber(0.84, 1.16)
			sum += widths[i]
		end
		local a = a0
		for _, share in ipairs(widths) do
			local b = a + share * (a1 - a0) / sum
			local back = random:NextNumber(0, 14) -- the yards behind differ
			local kind = pick(b - a)
			if du ~= 0 then
				building(if du > 0 then u0 + back else u0, if du > 0 then u1 else u1 - back, a, b, kind, { { du, 0 } })
			else
				building(a, b, if dv > 0 then v0 + back else v0, if dv > 0 then v1 else v1 - back, kind, { { 0, dv } })
			end
			a = b
			task.wait()
		end
	end
	local edge = -WALK + FAR_WALK
	row(-deep, -near, edge, D - edge, 1, 0)
	row(W + near, W + deep, edge, D - edge, -1, 0)
	row(edge, W - edge, -deep, -near, 0, 1)
	row(edge, W - edge, D + near, D + deep, 0, -1)
	-- A bigger house on each corner, with a front on both streets, and the
	-- rows going on past it.
	local corner = { "nyFlats", "nyLoft", "nyWalkA", "nyLoft" }
	for i, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		local su, sv = c[1], c[2]
		local function rect(n0: number, n1: number, m0: number, m1: number): (number, number, number, number)
			return if su < 0 then -n1 else W + n0, if su < 0 then -n0 else W + n1, if sv < 0 then -m1 else D + m0, if sv < 0 then -m0 else D + m1
		end
		local u0, u1, v0, v1 = rect(near, deep, near, deep)
		building(u0, u1, v0, v1, corner[i], { { -su, 0 }, { 0, -sv } })
		u0, u1, v0, v1 = rect(near, deep, deep, deep + 120)
		row(u0, u1, v0, v1, -su, 0)
		u0, u1, v0, v1 = rect(deep, deep + 120, near, deep)
		row(u0, u1, v0, v1, 0, -sv)
	end
	-- Behind them the city goes on: brick blocks, and two clumps of towers.
	local names = { "nyDecoA", "nyBlockA", "nyGlassA", "nyDecoC", "nyBlockB", "nyDecoB", "nyBlockA", "nyGlassB", "nyBlockB" }
	local k = 0
	local function behind(u: number, v: number)
		k += 1
		tower(names[(k - 1) % #names + 1], u, v, random:NextNumber(1, 1.15))
	end
	local out = deep + 34
	for a = 20, W, 54 do
		behind(a, -out)
		behind(a, D + out)
	end
	for a = 20, D, 54 do
		behind(-out, a)
		behind(W + out, a)
	end
	for _, su in ipairs({ -1, 1 }) do
		for _, sv in ipairs({ -1, 1 }) do
			for _, s in ipairs({ { 0, 0 }, { 56, 0 }, { 0, 56 }, { 56, 56 } }) do
				behind(if su < 0 then -out - s[1] else W + out + s[1], if sv < 0 then -out - s[2] else D + out + s[2])
			end
		end
	end
end

local function lamp(u: number, v: number, du: number, dv: number)
	local parent = bucket(u, v)
	local dark = rgb(34, 44, 40)
	local cf = facing(u, v, du, dv)
	if piece("lampPost", parent, cf, dark) then
		local glow = piece("lampLight", parent, cf, rgb(255, 214, 150))
		if glow then
			glow.Material = Enum.Material.Neon
			table.insert(nightParts, { part = glow, on = 0 })
		end
		return
	end
	box(parent, u - 0.3, u + 0.3, v - 0.3, v + 0.3, 0.4, 13, dark, Enum.Material.Metal)
	box(parent, math.min(u, u + du * 3) - 0.2, math.max(u, u + du * 3) + 0.2, math.min(v, v + dv * 3) - 0.2, math.max(v, v + dv * 3) + 0.2, 12.6, 13, dark, Enum.Material.Metal)
	local head = box(parent, u + du * 3 - 0.9, u + du * 3 + 0.9, v + dv * 3 - 0.9, v + dv * 3 + 0.9, 12, 12.6, rgb(255, 214, 150), Enum.Material.Neon)
	table.insert(nightParts, { part = head, on = 0 })
end

function tree(u: number, v: number)
	local parent = bucket(u, v)
	box(parent, u - 1.8, u + 1.8, v - 1.8, v + 1.8, 0.4, 0.9, rgb(84, 78, 74), Enum.Material.Concrete)
	local leaf = if random:NextNumber() < 0.3 then rgb(206, 130, 50) else rgb(64, 130, 72)
	local grown = random:NextNumber(0.85, 1.15)
	local turn = CFrame.new(at(u, 0.9, v)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
	if piece("treeTrunk", parent, turn, rgb(90, 62, 44), grown) then
		local top = piece("treeLeaves", parent, turn, leaf:Lerp(rgb(40, 90, 50), random:NextNumber(0, 0.3)), grown)
		if top then
			tint(top, 0.6)
		end
		return
	end
	box(parent, u - 0.5, u + 0.5, v - 0.5, v + 0.5, 0.9, 8, rgb(90, 62, 44), Enum.Material.Wood)
	for i, r in ipairs({ 7.5, 5.5 }) do
		local ball = P(parent, Vector3.new(r, r, r), at(u + (i - 1) * 1.2, 9 + i * 2.2, v - (i - 1) * 0.8), leaf:Lerp(Color3.new(0, 0, 0), (i - 1) * 0.12), Enum.Material.Grass)
		ball.Shape = Enum.PartType.Ball
	end
end

local function signal(u: number, v: number, axis: string)
	local parent = bucket(u, v)
	local dark = rgb(30, 32, 36)
	box(parent, u - 0.35, u + 0.35, v - 0.35, v + 0.35, 0.4, 10.5, dark, Enum.Material.Metal)
	box(parent, u - 0.8, u + 0.8, v - 0.8, v + 0.8, 10.5, 15.6, rgb(226, 176, 40))
	local lamps = {}
	for i = 1, 3 do
		local y = 15.6 - i * 1.6
		lamps[i] = box(parent, u - 1, u + 1, v - 1, v + 1, y, y + 1.2, dark)
	end
	table.insert(signals, { axis = axis, lamps = lamps })
end

local function steam(u: number, v: number)
	local lid = P(folder :: Folder, Vector3.new(0.1, 4, 4), at(u, -0.14, v), rgb(40, 40, 44), Enum.Material.Metal)
	lid.Shape = Enum.PartType.Cylinder
	lid.Orientation = Vector3.new(0, 0, 90)
	local puff = Instance.new("ParticleEmitter")
	puff.Texture = "rbxasset://textures/particles/smoke_main.dds"
	puff.Rate = 5
	puff.Lifetime = NumberRange.new(2.5, 4)
	puff.Speed = NumberRange.new(2.5, 4)
	puff.SpreadAngle = Vector2.new(14, 14)
	puff.EmissionDirection = Enum.NormalId.Right -- (the lid lies on its side)
	puff.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 8) })
	puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	puff.Color = ColorSequence.new(rgb(236, 236, 240))
	puff.LightEmission = 0.1
	puff.Rotation = NumberRange.new(0, 360)
	puff.Parent = lid
end

-- The way down to the trains: green railings and two lit globes.
local function subway(u: number, v: number, du: number, dv: number)
	local parent = bucket(u, v)
	local cf = facing(u, v, du, dv)
	piece("subwayHole", parent, cf, rgb(16, 16, 20))
	piece("subwayStepsA", parent, cf, rgb(128, 124, 120))
	piece("subwayStepsB", parent, cf, rgb(66, 64, 66))
	piece("subwayRail", parent, cf, rgb(40, 88, 62))
	local globes = piece("subwayGlobe", parent, cf, rgb(90, 190, 110))
	if globes then
		table.insert(nightParts, { part = globes, on = 0 })
	end
	if piece("subwayBoard", parent, cf, rgb(26, 28, 34)) then
		local face = P(parent, Vector3.new(3.8, 1.2, 0.05), Vector3.zero, rgb(26, 28, 34))
		face.Size = Vector3.new(3.8, 1.2, 0.56)
		face.CFrame = cf * CFrame.new(0, 4.65, 5.12)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(190, 60)
		gui.LightInfluence = 0
		gui.Parent = face
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.Arcade
		label.TextSize = 38
		label.TextColor3 = rgb(244, 240, 230)
		label.Text = "SUBWAY"
		label.Parent = gui
		local behind = gui:Clone()
		behind.Face = Enum.NormalId.Front
		behind.Parent = face
	end
end

-- An orange and white chimney that lets the street's steam out.
local function stack(u: number, v: number)
	local parent = folder :: Folder
	local cf = CFrame.new(at(u, -0.2, v))
	piece("steamStack", parent, cf, rgb(226, 98, 40))
	piece("steamStackBands", parent, cf, rgb(238, 234, 226))
	local mouth = P(parent, Vector3.new(0.4, 0.4, 0.4), at(u, 8, v), rgb(60, 60, 60))
	mouth.Transparency = 1
	local puff = Instance.new("ParticleEmitter")
	puff.Texture = "rbxasset://textures/particles/smoke_main.dds"
	puff.Rate = 6
	puff.Lifetime = NumberRange.new(3, 5)
	puff.Speed = NumberRange.new(4, 6)
	puff.SpreadAngle = Vector2.new(10, 10)
	puff.Acceleration = Vector3.new(0.8, 0, 0.5)
	puff.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 9) })
	puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) })
	puff.Color = ColorSequence.new(rgb(240, 240, 244))
	puff.Rotation = NumberRange.new(0, 360)
	puff.Parent = mouth
end

-- Small things people leave on the pavement.
local function clutter(u: number, v: number, du: number, dv: number, kind: string)
	local parent = bucket(u, v)
	local cf = facing(u, v, du, dv)
	if kind == "bike" then
		piece("bikeFrame", parent, cf, PAINTS[random:NextInteger(1, #PAINTS)])
		piece("bikeDark", parent, cf, rgb(34, 34, 38))
	elseif kind == "bags" then
		local p = piece("bags", parent, cf, rgb(36, 36, 44))
		if p then
			tint(p, 0.6)
		end
	else
		for i, color in ipairs({ rgb(196, 54, 48), rgb(44, 92, 168), rgb(240, 190, 60) }) do
			local one = cf * CFrame.new(0, 0, (i - 2) * 1.9)
			piece("newsBox", parent, one, color)
			piece("newsBoxGlass", parent, one, rgb(220, 226, 230))
		end
	end
end

local function hydrant(u: number, v: number)
	local f = folder :: Folder
	local cf = facing(u, v, 0, 1)
	if piece("hydrantBody", f, cf, rgb(200, 50, 44)) then
		piece("hydrantCap", f, cf, rgb(232, 190, 70))
		return
	end
	box(f, u - 0.6, u + 0.6, v - 0.6, v + 0.6, 0.4, 2.4, rgb(200, 50, 44))
	box(f, u - 0.9, u + 0.9, v - 0.35, v + 0.35, 1.5, 2, rgb(170, 40, 36))
end

-- Shallow puddles that fill up when it rains.
local function puddle(u: number, v: number, wide: number, long: number)
	local p = P(folder :: Folder, Vector3.new(0.06, wide, long), at(u, -0.17, v), rgb(70, 82, 104))
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.06, wide, wide)
	p.Orientation = Vector3.new(0, 0, 90)
	p.Reflectance = 0.25
	p.Transparency = 1
	table.insert(puddles, p)
	local q = p:Clone()
	q.Size = Vector3.new(0.06, wide * 0.7, wide * 0.7)
	q.Position += Vector3.new(wide * 0.36, 0.005, long)
	q.Parent = folder
	table.insert(puddles, q)
end

-- Thin sheets of fog lying over the streets, one above the other.
local function mists()
	local far = WALK + ROAD + REACH
	for i, y in ipairs({ 4, 9, 15, 22, 31, 42, 56 }) do
		for _, r in ipairs({ { -far, -8, -far, D + far }, { W + 8, W + far, -far, D + far }, { -8, W + 8, -far, -8 }, { -8, W + 8, D + 8, D + far } }) do
			-- (the high ones go in their side's folder, so none hangs in front of the lobby)
			local sheet = box(if i <= 2 then folder :: Folder else bucket((r[1] + r[2]) / 2, (r[3] + r[4]) / 2), r[1], r[2], r[3], r[4], y, y + 0.05, rgb(200, 206, 212))
			sheet.Transparency = 1
			table.insert(mist, { part = sheet, full = if i <= 4 then 0.2 else 0.14 })
		end
	end
end

-- It rains and snows all round the lobby, never in it.
local function sky()
	local far = WALK + ROAD + 60
	local low, high = at(-far, 0.4, -far), at(W + far, 72, D + far)
	Falling.set("city", { low = low, high = high, roomLow = at(0, 0, 0), roomHigh = at(W, 0, D), roofed = true, loud = 0.5 })
end

-- A food cart with a striped umbrella, and somebody selling.
local function cart(u: number, v: number, du: number?, dv: number?)
	local f = folder :: Folder
	local cf = facing(u, v, du or 1, dv or 0)
	if piece("cartBody", f, cf, rgb(206, 70, 70)) then
		piece("cartDark", f, cf, rgb(40, 40, 46))
		piece("cartShade", f, cf, rgb(244, 240, 230))
		piece("cartStripes", f, cf, rgb(214, 60, 56))
		return
	end
	box(f, u - 3, u + 3, v - 1.6, v + 1.6, 1.4, 4.2, rgb(196, 200, 206), Enum.Material.Metal)
	box(f, u - 3.2, u + 3.2, v - 1.8, v + 1.8, 4.2, 4.6, rgb(206, 70, 70))
	box(f, u - 2.6, u - 1.6, v - 1.9, v + 1.9, 0.4, 2.2, rgb(30, 30, 34))
	box(f, u + 1.6, u + 2.6, v - 1.9, v + 1.9, 0.4, 2.2, rgb(30, 30, 34))
	box(f, u - 0.15, u + 0.15, v - 0.15, v + 0.15, 4.6, 9.4, rgb(90, 90, 96), Enum.Material.Metal)
	local shadeDisc = P(f, Vector3.new(0.5, 9, 9), at(u, 9.6, v), rgb(214, 60, 56))
	shadeDisc.Shape = Enum.PartType.Cylinder
	shadeDisc.Orientation = Vector3.new(0, 0, 90)
	box(f, u - 0.4, u + 0.4, v - 0.4, v + 0.4, 9.8, 10.3, rgb(244, 240, 230))
end

-- Small things that make a pavement a street: a bench to sit on, a bin
-- beside it, a mailbox now and then. Only with the Blender pieces. They are
-- low, so they stay out even on the camera's side of the hotel.
local function bench(u: number, v: number, du: number, dv: number)
	local parent = folder :: Folder
	local cf = facing(u, v, du, dv)
	if piece("benchWood", parent, cf, rgb(150, 98, 58)) then
		piece("benchIron", parent, cf, rgb(34, 44, 40))
	end
end

local function bin(u: number, v: number)
	piece("binBody", folder :: Folder, facing(u, v, 1, 0), rgb(46, 92, 66))
end

local function mailbox(u: number, v: number, du: number, dv: number)
	local parent = folder :: Folder
	local cf = facing(u, v, du, dv)
	if piece("mailBody", parent, cf, rgb(44, 86, 170)) then
		piece("mailTrim", parent, cf, rgb(28, 54, 120))
	end
end

-- A bus shelter with a lit poster, open towards the road.
local function shelter(u: number, v: number, du: number, dv: number)
	local parent = folder :: Folder
	local cf = facing(u, v, du, dv)
	if piece("shelterFrame", parent, cf, rgb(34, 44, 40)) then
		local glass = piece("shelterGlass", parent, cf, rgb(170, 200, 214))
		if glass then
			glass.Transparency = 0.6
		end
		piece("shelterSeat", parent, cf, rgb(150, 98, 58))
		local sign = piece("shelterSign", parent, cf, rgb(255, 226, 150))
		if sign then
			table.insert(nightParts, { part = sign, on = 0 })
		end
	end
end

-- A news kiosk: green booth, striped awning, papers on the counter.
local function kiosk(u: number, v: number, du: number, dv: number)
	local parent = folder :: Folder
	local cf = facing(u, v, du, dv)
	if piece("kioskBody", parent, cf, rgb(40, 92, 70)) then
		piece("kioskRoof", parent, cf, rgb(176, 52, 52))
		piece("kioskPapers", parent, cf, rgb(240, 236, 224))
	end
end

-- The nearest free spot along a far pavement, between a lamp and a tree.
local function slot(a: number): number
	return math.round((a + 2.5) / 15) * 15 - 2.5
end

----------------------------------------------------------------------------
-- Cars and people
----------------------------------------------------------------------------

-- Built at the world's middle, nose towards -Z, wheels on y = 0.
local function carModel(kind: string, color: Color3): (Model, BasePart, BasePart, BasePart, { Limb }?)
	local m = Instance.new("Model")
	local long = if kind == "bus" then 26 elseif kind == "van" then 15 else 13
	local function b(x: number, y: number, z: number, cy: number, cz: number, c: Color3, material: Enum.Material?): Part
		return P(m, Vector3.new(x, y, z), Vector3.new(0, cy, cz), c, material)
	end
	local glass = rgb(46, 58, 76)
	local set = if kind == "bus" then "bus" elseif kind == "van" then "van" else "car"
	if piece(set .. "Body", m, FACE, color) then
		piece(set .. "Glass", m, FACE, glass)
		piece(set .. "Dark", m, FACE, rgb(24, 24, 28))
		if kind == "bus" then
			local sign = piece("busSign", m, FACE, rgb(255, 226, 140))
			if sign then
				sign.Material = Enum.Material.Neon
			end
		elseif kind == "taxi" then
			b(2.2, 0.8, 1, 5.7, 0.8, rgb(255, 244, 200), Enum.Material.Neon)
			b(6.12, 0.5, long - 5, 2.2, 0.3, rgb(30, 30, 34))
		end
		local top = if kind == "bus" then 2.6 else 2.4
		local wide = if kind == "bus" then 1.5 else 1.3
		local head = b(5.4, 0.6, 0.3, top, -long / 2 + 0.02, rgb(255, 244, 200))
		local tail = b(5.4, 0.5, 0.3, top, long / 2 - 0.02, rgb(190, 30, 30))
		-- (only the two ends of each bar show: the middle is behind the grille)
		b(5.4 - 2 * wide, 0.7, 0.34, top, -long / 2 + 0.02, rgb(24, 24, 28))
		b(5.4 - 2 * wide, 0.6, 0.34, top, long / 2 - 0.02, color)
		local beam = b(6, 0.06, 11, 0.06, -long / 2 - 5.6, rgb(255, 236, 170), Enum.Material.Neon)
		beam.Transparency = 1
		-- Spokes on every wheel, so you can see them turn.
		local hubs: { Limb } = {}
		local axle = if kind == "bus" then { -8.5, 8.5, 3.55, 1.25 } elseif kind == "van" then { -4.6, 4.9, 3.25, 1.1 } else { -4.0, 4.0, 3.05, 1.05 }
		for i = 1, 2 do
			for _, side in ipairs({ -1, 1 }) do
				local joint = FACE * CFrame.new(axle[i], axle[4], side * (axle[3] + 0.05))
				local hub = piece("wheelHub", m, joint, rgb(200, 204, 210), axle[4] / 1.05)
				if hub then
					table.insert(hubs, { part = hub, joint = joint, swing = 1 / axle[4] })
				end
			end
		end
		m.WorldPivot = CFrame.new()
		return m, head, beam, tail, if #hubs > 0 then hubs else nil
	end
	if kind == "bus" then
		b(7, 6.6, long, 4.3, 0, color)
		b(7.2, 2.4, long - 3, 5.4, 0.4, glass)
		b(6.4, 2.2, 0.3, 5.2, -long / 2 - 0.05, glass)
	elseif kind == "van" then
		b(6.4, 5, long, 3.5, 0, color)
		b(6.5, 1.8, 3.4, 4.6, -long / 2 + 2.4, glass)
	else
		b(6, 2.2, long, 2.1, 0, color)
		b(5.5, 1.9, 6.4, 4.1, 0.8, glass)
		b(5.3, 0.3, 5.4, 5.2, 0.8, color)
		if kind == "taxi" then
			b(2.2, 0.8, 1, 5.7, 0.8, rgb(255, 244, 200), Enum.Material.Neon)
			b(6.1, 0.5, long - 5, 2.2, 0.3, rgb(30, 30, 34))
		end
	end
	local black = rgb(22, 22, 26)
	b(if kind == "bus" then 7.4 else 6.5, 2, 2.6, 1, -long / 2 + 2.6, black)
	b(if kind == "bus" then 7.4 else 6.5, 2, 2.6, 1, long / 2 - 2.6, black)
	local top = if kind == "sedan" or kind == "taxi" then 2.6 else 2.2
	local head = b(5, 0.6, 0.3, top, -long / 2 - 0.05, rgb(255, 244, 200))
	local tail = b(5, 0.5, 0.3, top, long / 2 + 0.05, rgb(190, 30, 30))
	local beam = b(6, 0.06, 11, 0.06, -long / 2 - 5.6, rgb(255, 236, 170), Enum.Material.Neon)
	beam.Transparency = 1
	m.WorldPivot = CFrame.new()
	return m, head, beam, tail, nil
end

-- The people in the street are Roblox characters: a round head with the
-- classic smile, a block of a body, arms and legs that swing. No two need
-- look alike: each gets clothes from the lists below.
local PANTS = { rgb(44, 52, 78), rgb(60, 86, 130), rgb(60, 56, 52), rgb(34, 34, 40), rgb(150, 128, 92), rgb(84, 96, 70), rgb(110, 44, 52), rgb(120, 122, 130) }
local SHOES = { rgb(30, 30, 34), rgb(240, 240, 236), rgb(110, 70, 44), rgb(200, 60, 60) }
local function personModel(): (Model, { Limb }?, { BasePart })
	local m = Instance.new("Model")
	local tall = random:NextNumber(0.9, 1.08)
	local s = (4.4 * tall + 0.65) / 4.5 -- one Roblox stud of this person
	local skin, hair = SKINS[random:NextInteger(1, #SKINS)], HAIRS[random:NextInteger(1, #HAIRS)]
	local shirt, pants = SHIRTS[random:NextInteger(1, #SHIRTS)], PANTS[random:NextInteger(1, #PANTS)]
	local second = SHIRTS[random:NextInteger(1, #SHIRTS)]
	local shoes = SHOES[random:NextInteger(1, #SHOES)]
	-- Now and then, the plain yellow, blue and green of the oldest avatars.
	local classic = random:NextNumber() < 0.07
	if classic then
		skin, shirt, pants, shoes = rgb(245, 205, 48), rgb(13, 105, 172), rgb(75, 151, 75), rgb(75, 151, 75)
	end
	local PLASTIC = Enum.Material.Plastic
	local function still(size: Vector3, pos: Vector3, color: Color3): Part
		return P(m, size * s, pos * s, color, PLASTIC)
	end
	-- Body and head.
	still(Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), shirt)
	local head = still(Vector3.new(2, 1, 1), Vector3.new(0, 4.5, 0), skin)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Head
	round.Scale = Vector3.new(1.25, 1.25, 1.25)
	round.Parent = head
	local face = Instance.new("Decal")
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head
	-- Arms and legs hang from their joints, so they can swing. `drop` is
	-- how far below the joint the middle of the part is.
	local limbs: { Limb } = {}
	local function hang(size: Vector3, drop: number, color: Color3, joint: CFrame, swing: number)
		local p = P(m, size * s, Vector3.zero, color, PLASTIC)
		p.PivotOffset = CFrame.new(0, drop * s, 0) * FACE
		p:PivotTo(joint)
		table.insert(limbs, { part = p, joint = joint, swing = swing })
	end
	local outfit = if classic then 0 else random:NextInteger(1, 8)
	local shortSleeves = not classic and random:NextNumber() < 0.45
	local shorts = not classic and outfit ~= 4 and random:NextNumber() < 0.25
	for _, side in ipairs({ -1, 1 }) do
		local hip = FACE * CFrame.new(0, 2 * s, side * 0.5 * s)
		if outfit == 4 then
			-- A dress or skirt: bare legs under it.
			hang(Vector3.new(0.9, 2, 0.9), 1, skin, hip, side)
		elseif shorts then
			hang(Vector3.new(0.96, 2, 0.96), 1, skin, hip, side)
			hang(Vector3.new(1, 0.9, 1), 0.45, pants, hip, side)
		else
			hang(Vector3.new(1, 2, 1), 1, pants, hip, side)
		end
		if not classic then
			hang(Vector3.new(1.04, 0.36, 1.12), 1.84, shoes, hip * CFrame.new(0.06 * s, 0, 0), side)
		end
		local shoulder = FACE * CFrame.new(0, 4 * s, side * 1.5 * s)
		if shortSleeves then
			hang(Vector3.new(0.96, 2, 0.96), 1, skin, shoulder, -side)
			hang(Vector3.new(1, 0.75, 1), 0.375, shirt, shoulder, -side)
		else
			hang(Vector3.new(1, 2, 1), 1, if outfit == 2 then second else shirt, shoulder, -side)
			if not classic then
				hang(Vector3.new(0.96, 0.4, 0.96), 1.81, skin, shoulder, -side) -- hands
			end
		end
	end
	-- What makes each one different. (The front of the body is at -Z.)
	if outfit == 1 then
		-- An open jacket over another colour.
		still(Vector3.new(0.7, 2.02, 0.1), Vector3.new(0, 3, -0.5), second)
	elseif outfit == 2 then
		-- A vest: the sleeves are another colour (see the arms above).
		still(Vector3.new(0.12, 1.6, 0.06), Vector3.new(0, 3.1, -0.52), rgb(240, 240, 236))
	elseif outfit == 3 then
		-- Stripes.
		for _, y in ipairs({ 2.5, 3.1, 3.7 }) do
			still(Vector3.new(2.03, 0.26, 1.03), Vector3.new(0, y, 0), second)
		end
	elseif outfit == 4 then
		-- A dress: the skirt flares over the legs.
		still(Vector3.new(2.3, 1.2, 1.3), Vector3.new(0, 1.7, 0), shirt)
		still(Vector3.new(2.04, 0.22, 1.04), Vector3.new(0, 2.25, 0), second)
	elseif outfit == 5 then
		-- Shirt and tie, with a belt.
		still(Vector3.new(0.3, 1.3, 0.06), Vector3.new(0, 3.25, -0.52), rgb(170, 40, 44))
		still(Vector3.new(2.03, 0.2, 1.03), Vector3.new(0, 2.1, 0), rgb(30, 30, 34))
	elseif outfit == 6 then
		-- A backpack.
		still(Vector3.new(1.4, 1.5, 0.6), Vector3.new(0, 3.1, 0.8), second)
		still(Vector3.new(0.22, 2.04, 1.04), Vector3.new(-0.7, 3, 0), second)
		still(Vector3.new(0.22, 2.04, 1.04), Vector3.new(0.7, 3, 0), second)
	elseif outfit == 7 then
		-- A scarf.
		still(Vector3.new(2.1, 0.4, 1.15), Vector3.new(0, 3.85, 0), second)
		still(Vector3.new(0.45, 1.1, 0.1), Vector3.new(0.5, 3.3, -0.55), second)
	elseif outfit == 8 then
		-- A hoodie: a pocket in front, the hood down behind.
		still(Vector3.new(1.2, 0.5, 0.08), Vector3.new(0, 2.5, -0.52), second)
		still(Vector3.new(1.5, 0.6, 0.5), Vector3.new(0, 3.9, 0.7), shirt)
	end
	-- Hair or a hat (Blender pieces made for a head this size).
	if not classic then
		local k = tall * 1.1
		local lift = FACE * CFrame.new(0, (4.4 * tall + 0.65) - 5.05 * k, 0)
		local look = random:NextNumber()
		if not piece(if look < 0.45 then "pHairB" else "pHairA", m, lift, hair, k) then
			still(Vector3.new(1.34, 0.5, 1.34), Vector3.new(0, 5.05, 0.04), hair)
		end
		if look > 0.8 then
			piece("pHat", m, lift, HATS[random:NextInteger(1, #HATS)], k)
		end
	end
	m.WorldPivot = CFrame.new()
	-- Most people have an umbrella with them, held up in the right hand.
	local brolly: { BasePart } = {}
	if random:NextNumber() < 0.65 then
		local hand = CFrame.new(1.35 * s, 4.1 * s, -1.75 * s) * CFrame.Angles(math.rad(-9), 0, math.rad(10))
		local a = BROLLIES[random:NextInteger(1, #BROLLIES)]
		local b = if random:NextNumber() < 0.5 then a else rgb(240, 236, 226)
		for _, part in ipairs({ { "umbrellaA", a }, { "umbrellaB", b }, { "umbrellaPole", rgb(52, 44, 42) } }) do
			local p = piece(part[1] :: string, m, hand, part[2] :: Color3, s)
			if p then
				p.Transparency = 1
				table.insert(brolly, p)
			end
		end
	end
	return m, limbs, brolly
end

-- A straight lane along one axis, at `fixed` on the other, going up or down.
local function straight(alongV: boolean, fixed: number, sign: number, car: boolean): Lane
	local low = -WALK - ROAD - REACH
	local high = (if alongV then D else W) + WALK + ROAD + REACH
	local size = if alongV then D else W
	local function sOf(a: number): number
		return if sign > 0 then a - low else high - a
	end
	local inset = if car then 10.5 else 1
	local stops = if sign > 0
		then { sOf(-WALK - ROAD - inset), sOf(size + WALK - inset) }
		else { sOf(size + WALK + ROAD + inset), sOf(-WALK + inset) }
	return {
		len = high - low,
		axis = if alongV then "v" else "u",
		stops = stops,
		ents = {},
		car = car,
		at = function(s: number)
			local a = if sign > 0 then low + s else high - s
			if alongV then
				return fixed, a, 0, sign
			end
			return a, fixed, sign, 0
		end,
	}
end

-- Round the hotel on its own sidewalk, `r` out from the walls.
local function ring(r: number, sign: number): Lane
	local sides = { W + 2 * r, D + 2 * r, W + 2 * r, D + 2 * r }
	local len = 2 * (W + D + 4 * r)
	return {
		len = len,
		axis = nil,
		stops = {},
		ents = {},
		car = false,
		at = function(s: number)
			local t = if sign > 0 then s else len - s
			if t < sides[1] then
				return -r + t, -r, sign, 0
			end
			t -= sides[1]
			if t < sides[2] then
				return W + r, -r + t, 0, sign
			end
			t -= sides[2]
			if t < sides[3] then
				return W + r - t, D + r, -sign, 0
			end
			t -= sides[3]
			return -r, D + r - t, 0, -sign
		end,
	}
end

local function fill(lane: Lane, count: number, make: (i: number) -> Ent)
	for i = 1, count do
		local e = make(i)
		e.s = ((i - 1 + random:NextNumber(0, 0.6)) / count) * lane.len
		table.insert(lane.ents, e)
	end
	table.sort(lane.ents, function(a, b)
		return a.s < b.s
	end)
	table.insert(lanes, lane)
end

local function buildTraffic(parent: Instance)
	local moving = Instance.new("Folder")
	moving.Name = "Moving"
	moving.Parent = parent
	local function car(taxi: boolean): Ent
		local roll = random:NextNumber()
		local kind = if taxi then "taxi" elseif roll < 0.12 then "bus" elseif roll < 0.3 then "van" elseif roll < 0.45 then "taxi" else "sedan"
		local color = if kind == "taxi" then CAB elseif kind == "bus" then rgb(60, 110, 170) else PAINTS[random:NextInteger(1, #PAINTS)]
		local m, head, beam, tail, hubs = carModel(kind, color)
		m.Parent = moving
		return { limbs = hubs, s = 0, v = 0, vmax = random:NextNumber(19, 25), half = if kind == "bus" then 13 elseif kind == "van" then 7.5 else 6.5, off = 0, side = 0, model = m, phase = 0, taxi = taxi, hold = 0, skip = false, aside = false, head = head, beam = beam, tail = tail }
	end
	local function person(): Ent
		local m, limbs, brolly = personModel()
		if #brolly > 0 then
			table.insert(brollies, brolly)
		end
		m.Parent = moving
		return { limbs = limbs, s = 0, v = 0, vmax = random:NextNumber(4.5, 7.5), half = 0.8, off = random:NextNumber(-2.6, 2.6), side = 0, model = m, phase = random:NextNumber(0, 6), hold = 0, skip = false, aside = false, brolly = if #brolly > 0 then brolly else nil }
	end
	for _, road in ipairs(roads()) do
		local alongV = road[1] :: boolean
		local lo, hi = road[2] :: number, road[3] :: number
		-- Keep right: going up the axis, the right-hand lane is the low one
		-- on a v road and the high one on a u road.
		local upLane = if alongV then lo + 11 else hi - 11
		local downLane = if alongV then hi - 11 else lo + 11
		local first = alongV and lo < 0 -- the street the front doors open on
		fill(straight(alongV, upLane, 1, true), 5, function()
			return car(false)
		end)
		fill(straight(alongV, downLane, -1, true), 5, function(i)
			return car(first and i == 1)
		end)
		-- People on the sidewalk across the street, both ways.
		local across = if lo < 0 then lo - FAR_WALK / 2 else hi + FAR_WALK / 2
		for _, sign in ipairs({ 1, -1 }) do
			fill(straight(alongV, across, sign, false), 5, person)
		end
	end
	fill(ring(13, 1), 10, person)
	fill(ring(19, -1), 10, person)
end

----------------------------------------------------------------------------

local function build()
	local f = Instance.new("Folder")
	f.Name = "City"
	folder = f
	buildGround(f)
	task.wait()
	buildBlocks()
	task.wait()
	-- Lamps on both curbs, trees across the street, a signal on every corner.
	local curb, far = WALK - 3, WALK + ROAD + 3
	for _, side in ipairs({ -1, 1 }) do
		for a = -10, W + 10, 30 do
			local v = if side < 0 then -curb else D + curb
			lamp(a, v, 0, side)
			lamp(a + 15, if side < 0 then -far else D + far, 0, -side)
			-- between the lamps on the hotel's curb, looking at the hotel
			if a + 15 < W + 10 then
				bench(a + 15, v, 0, -side)
				bin(a + 9.5, v)
				if (a + 10) % 60 == 0 then
					mailbox(a + 21, v, 0, -side)
				end
			end
			tree(a, if side < 0 then -far - 4 else D + far + 4)
		end
		for a = -10, D + 10, 30 do
			local u = if side < 0 then -curb else W + curb
			lamp(u, a, side, 0)
			lamp(if side < 0 then -far else W + far, a + 15, -side, 0)
			if a + 15 < D + 10 then
				bench(u, a + 15, -side, 0)
				bin(u, a + 9.5)
				if (a + 10) % 60 == 0 then
					mailbox(u, a + 21, -side, 0)
				end
			end
			tree(if side < 0 then -far - 4 else W + far + 4, a)
		end
	end
	for _, su in ipairs({ -1, 1 }) do
		for _, sv in ipairs({ -1, 1 }) do
			local cu = if su < 0 then -WALK - ROAD / 2 else W + WALK + ROAD / 2
			local cv = if sv < 0 then -WALK - ROAD / 2 else D + WALK + ROAD / 2
			local h = ROAD / 2 + 2
			signal(cu - h, cv - h, "v")
			signal(cu + h, cv + h, "v")
			signal(cu + h, cv - h, "u")
			signal(cu - h, cv + h, "u")
		end
	end
	steam(-WALK - 12, D * 0.3)
	steam(W * 0.6, -WALK - 22)
	steam(-WALK - 24, -WALK - 14)
	steam(W + WALK + 14, D * 0.7)
	hydrant(-WALK + 2, D * 0.75)
	hydrant(W * 0.3, -WALK + 2)
	hydrant(-WALK - ROAD - 2, D * 0.2)
	hydrant(W * 0.8, D + WALK - 2)
	cart(-WALK - ROAD - 5, D * 0.55)
	cart(W * 0.45, -WALK - ROAD - 5, 0, 1)
	shelter(W + far + 2.5, slot(D * 0.3), -1, 0)
	shelter(slot(W * 0.7), D + far + 2.5, 0, -1)
	kiosk(-far - 4, slot(D * 0.55 + 18), 1, 0)
	kiosk(slot(W * 0.45 + 18), -far - 4, 0, 1)
	subway(slot(W * 0.15), -far + 0.3, 0, 1)
	subway(W + far - 0.3, slot(D * 0.75), -1, 0)
	stack(-WALK - ROAD / 2, D * 0.62)
	stack(W * 0.82, -WALK - ROAD / 2)
	clutter(-far - 1.5, slot(D * 0.15), 0, 1, "bike")
	clutter(-far - 1.5, slot(D * 0.15) + 3.6, 0, 1, "bike")
	clutter(-far - 1.5, slot(D * 0.4) + 1, 1, 0, "bags")
	clutter(-far - 1.5, slot(D * 0.95), 1, 0, "news")
	clutter(slot(W * 0.7), -far - 1.5, 0, 1, "news")
	clutter(slot(W * 0.9), -far - 1.5, 0, 1, "bags")
	clutter(slot(W * 0.3) + 2, -far - 1.5, 1, 0, "bike")
	clutter(W + far + 1.5, slot(D * 0.1), -1, 0, "bags")
	clutter(slot(W * 0.2), D + far + 1.5, 0, -1, "news")
	mists()
	for _, spot in ipairs({ { 0.1, 5 }, { 0.36, 3.4 }, { 0.62, 4.4 }, { 0.88, 3 } }) do
		local a, wide = spot[1], spot[2]
		puddle(-WALK - 4.5, D * a, wide, 1.6)
		puddle(W * a, -WALK - 4.5, wide, 1.6)
		puddle(W + WALK + 4.5, D * (1 - a), wide, -1.6)
		puddle(W * (1 - a), D + WALK + 4.5, wide, -1.6)
	end
	task.wait()
	buildTraffic(f)
end

----------------------------------------------------------------------------
-- Running it
----------------------------------------------------------------------------

local function lightFor(axis: string, t: number): string
	local half = GREEN + YELLOW + ALL_RED
	local x = t % (2 * half)
	if axis == "u" then
		x = (x + half) % (2 * half)
	end
	return if x < GREEN then "g" elseif x < GREEN + YELLOW then "y" else "r"
end

local LAMP_ON = { r = rgb(255, 60, 50), y = rgb(255, 200, 50), g = rgb(70, 240, 120) }
local LAMP_ORDER = { "r", "y", "g" }

local function paintSignals()
	for _, sig in ipairs(signals) do
		local state = lightState[sig.axis]
		for i, lampPart in ipairs(sig.lamps) do
			local on = LAMP_ORDER[i] == state
			lampPart.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			lampPart.Color = if on then LAMP_ON[state] else rgb(30, 32, 36)
		end
	end
end

local function setNight(on: boolean)
	night = on
	for _, n in ipairs(nightParts) do
		if n.on > 0.5 then
			n.part.Transparency = if on then n.on else 1 -- pools of light
		elseif n.on > 0 then
			n.part.Color = if on then rgb(255, 214, 150) else rgb(120, 150, 170)
		else
			n.part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	for _, lane in ipairs(lanes) do
		for _, e in ipairs(lane.ents) do
			if e.head and e.beam and e.tail then
				e.head.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
				e.tail.Material = e.head.Material
				e.beam.Transparency = if on then 0.9 else 1
			end
		end
	end
	-- Windows change a few at a time, like people coming home.
	task.spawn(function()
		for _, w in ipairs(litParts) do
			if night ~= on or not folder then
				return
			end
			w.on = on
			w.part.Transparency = if on then 0 else 1
			task.wait(0.04)
		end
		for i, w in ipairs(windows) do
			if night ~= on or not folder then
				return
			end
			w.frame.BackgroundColor3 = if not on then WINDOW_DAY elseif w.lit then w.lit else WINDOW_DARK
			if i % 60 == 0 then
				task.wait(0.05)
			end
		end
	end)
end

local function daylight(): number
	return math.clamp((math.cos((Lighting.ClockTime - 12) / 24 * 2 * math.pi) + 0.25) / 1.1, 0, 1)
end

-- The colour far away, where the streets run out.
function City.haze(): Color3
	local day, now = daylight(), Weather.now()
	local sunny = rgb(18, 20, 42):Lerp(rgb(150, 190, 226), day)
	-- Dawn and dusk warm the edge of town.
	local low = math.max(0, 1 - math.abs(Lighting.ClockTime - 18) / 1.7) + math.max(0, 1 - math.abs(Lighting.ClockTime - 6) / 1.7)
	sunny = sunny:Lerp(rgb(236, 142, 104), low * 0.7)
	local grey = rgb(34, 36, 48):Lerp(rgb(158, 166, 176), day)
	return sunny:Lerp(grey, math.max(now.cloud * 0.8, now.fog)):Lerp(rgb(20, 22, 30), now.storm * 0.35)
end

local function moveLane(lane: Lane, dt: number, t: number)
	local ents = lane.ents
	local n = #ents
	local state = if lane.axis then lightState[lane.axis] else "g"
	local wrapped = false
	for i, e in ipairs(ents) do
		local limit = math.huge
		if n > 1 then
			local ahead = ents[i % n + 1]
			if not ahead.aside then
				limit = (ahead.s - e.s) % lane.len - ahead.half - e.half - (if lane.car then 4 else 1.2)
			end
		end
		if state ~= "g" then
			for _, stop in ipairs(lane.stops) do
				local d = stop - e.s - e.half
				-- (on yellow, a car too close to stop keeps going)
				if d > -1.5 and d < 90 and (state == "r" or not lane.car or d > e.v * 0.9) then
					limit = math.min(limit, d)
				end
			end
		end
		local sideWant = 0
		if e.taxi then
			-- The cab pulls in at the hotel's front doors on most laps.
			local stopS = lane.len - (D * 0.46 + WALK + ROAD + REACH) - e.half
			local d = stopS - e.s
			if e.hold > 0 then
				e.hold -= dt
				limit = 0
				sideWant = 8
				if e.hold <= 0 then
					e.skip = true
				end
			elseif not e.skip and d > 0 and d < 70 then
				limit = math.min(limit, d)
				sideWant = if d < 30 then 8 else 0
				if d < 1 and e.v < 0.5 then
					e.hold = random:NextNumber(5, 8)
				end
			end
			e.aside = e.side > 5
		end
		if not lane.car and e.limbs then
			-- People have their own minds: now and then one steps aside to
			-- wave at somebody, check a phone or look up at the buildings.
			if e.hold > 0 then
				e.hold -= dt
				limit = 0
				sideWant = 1.5
				if e.hold <= 0 then
					e.act = nil
					e.next = t + random:NextNumber(18, 55)
				end
			elseif not e.next then
				e.next = t + random:NextNumber(4, 50)
			elseif t > e.next and e.v > 1 then
				local clear = true
				for _, stop in ipairs(lane.stops) do
					if math.abs(stop - e.s) < 34 then
						clear = false -- never in the middle of a crossing
					end
				end
				if clear then
					e.hold = random:NextNumber(2.5, 5.5)
					e.act = random:NextInteger(1, 3)
				else
					e.next = t + 6
				end
			end
			e.aside = e.side > 0.8
		end
		e.side += (sideWant - e.side) * math.min(1, dt * 2.5)
		local want = math.clamp(limit * 1.4, 0, e.vmax)
		local step = want - e.v
		e.v += math.clamp(step, -(if lane.car then 60 else 30) * dt, (if lane.car then 12 else 20) * dt)
		e.s += e.v * dt
		if lane.car then
			e.phase = (e.phase + e.v * dt) % 1000 -- how far the wheels have rolled
		end
		if e.s >= lane.len then
			e.s -= lane.len
			wrapped = true
			if e.taxi then
				e.skip = random:NextNumber() < 0.3 -- some laps it has no fare
			end
		end
		local u, v, du, dv = lane.at(e.s)
		local side = e.off + e.side
		u += -dv * side
		v += du * side
		if math.abs(u - W / 2) < SEEN + W / 2 and math.abs(v - D / 2) < SEEN + D / 2 then
			-- (a car rides on soft springs: it bobs a little as it goes)
			local y = if lane.car then -0.2 + math.sin(e.phase * 0.55) * 0.05 * math.min(1, e.v / 10) elseif e.limbs then 0.4 + (if e.v > 1 then math.abs(math.cos(t * (5 + e.vmax * 0.7) + e.phase)) * 0.14 else 0) else 0.4 + (if e.v > 1 then math.abs(math.sin(t * 9 + e.phase)) * 0.22 else 0)
			local pos = at(u, y, v)
			local root = CFrame.lookAt(pos, pos + Vector3.new(du, 0, dv))
			local stood = e.act ~= nil and e.v < 0.6
			if e.limbs and not lane.car then
				if stood and e.act == 3 then
					-- Looking around, head back a little.
					root *= CFrame.Angles(0.07, math.sin(t * 1.1 + e.phase) * 0.8, 0)
				elseif e.v < 0.4 then
					-- Waiting: shifts from foot to foot.
					root *= CFrame.Angles(0, math.sin(t * 0.6 + e.phase) * 0.16, math.sin(t * 0.9 + e.phase) * 0.025)
				else
					-- Walking: leans into it, shoulders rolling.
					root *= CFrame.Angles(-0.05 * math.min(1, e.v / 6), 0, math.sin(t * (5 + e.vmax * 0.7) + e.phase) * 0.03)
				end
			end
			e.model:PivotTo(root)
			if e.limbs and lane.car then
				for _, hub in ipairs(e.limbs) do
					hub.part:PivotTo(root * hub.joint * CFrame.Angles(0, 0, -e.phase * hub.swing))
				end
			elseif e.limbs then
				-- Walking: legs and arms swing opposite ways, faster when hurrying.
				local stride = math.sin(t * (5 + e.vmax * 0.7) + e.phase) * 0.62 * math.min(1, e.v / 3)
				for _, limb in ipairs(e.limbs) do
					local angle = stride * limb.swing
					local arm = limb.joint.Position.Y > 3.2 and limb.joint.Position.X > 0
					if limb.joint.Position.Y > 3.2 and limb.joint.Position.X > 0 and e.brolly and e.brolly[1].Transparency < 1 then
						angle = 1.5 -- the hand with the umbrella
					elseif stood and arm and e.act == 1 then
						angle = 2.7 + math.sin(t * 9) * 0.3 -- a big wave
					elseif stood and arm and e.act == 2 then
						angle = 1.25 + math.sin(t * 1.3) * 0.05 -- holding a phone up
					end
					limb.part:PivotTo(root * limb.joint * CFrame.Angles(0, 0, angle))
				end
			end
			if e.tail and night ~= nil then
				-- Brake lights.
				e.tail.Color = if want < e.v - 0.5 or e.v < 0.5 then rgb(255, 40, 40) else rgb(150, 26, 26)
			end
		end
	end
	if wrapped then
		table.sort(ents, function(a, b)
			return a.s < b.s
		end)
	end
end

local clock = 0
local slow = 0
RunService.Heartbeat:Connect(function(dt)
	local f = folder
	if not shownFor or not f or f.Parent == nil then
		return
	end
	dt = math.min(dt, 0.1)
	clock += dt
	local u, v = lightFor("u", clock), lightFor("v", clock)
	if u ~= lightState.u or v ~= lightState.v then
		lightState.u, lightState.v = u, v
		paintSignals()
	end
	for _, lane in ipairs(lanes) do
		moveLane(lane, dt, clock)
	end
	-- Tall things between the camera and the lobby are put away.
	local camera = Workspace.CurrentCamera
	if camera then
		local look = camera.CFrame.LookVector
		for _, b in pairs(buckets) do
			-- (the corners level with the lobby never cover it, so they stay)
			local toward = -(b.bu * look.X + b.bv * look.Z)
			local show = toward < 0.12
			if show ~= b.shown then
				b.shown = show
				b.folder.Parent = if show then f else nil
			end
		end
	end
	slow -= dt
	if slow <= 0 then
		slow = 1
		local day = daylight()
		local now = Weather.now()
		local cover, wet = Falling.ground(1)
		-- (the street lights also come on when it gets that dark)
		local dark = day < 0.3 or (day < 0.7 and now.storm > 0.5)
		if dark ~= night then
			setNight(dark)
		end
		local haze = City.haze()
		local key = string.format("%.2f %.2f %.2f %.2f %.2f %.2f", day * 1.5, now.cloud, now.fog, cover, wet, now.storm)
		if key ~= shade then
			shade = key
			local dim = 0.42 * (1 - day) + 0.12 * now.cloud * day + 0.12 * now.storm
			local deep = rgb(14, 18, 44):Lerp(rgb(30, 34, 42), now.cloud * 0.6)
			local white = rgb(236, 242, 250)
			for _, item in ipairs(tinted) do
				local c = item.color:Lerp(Color3.new(0, 0, 0), item.wet * wet)
				c = c:Lerp(white, item.snow * cover):Lerp(deep, dim)
				item.part.Color = c:Lerp(haze, item.far * (0.16 + 0.12 * now.cloud + 0.6 * now.fog))
			end
			for _, cap in ipairs(caps) do
				cap.Transparency = 1 - math.min(1, cover * 1.5)
			end
			-- Glass shows the sky, and goes dark with it.
			local glass = rgb(30, 34, 52):Lerp(rgb(84, 106, 124):Lerp(haze, 0.3), day)
			for _, p in ipairs(panes) do
				p.Color = glass
			end
			for _, m in ipairs(mist) do
				m.part.Color = haze
				m.part.Transparency = 1 - m.full * math.max(0, now.fog - 0.12) / 0.88
			end
			for _, p in ipairs(puddles) do
				p.Color = haze:Lerp(rgb(44, 48, 58), 0.7)
				p.Transparency = 1 - 0.62 * wet * (1 - cover)
			end
		end
		-- Umbrellas go up one by one as the rain starts, and down after it.
		local want = if now.rain > 0.15 then 1 else 0
		local changed = 0
		for _, brolly in ipairs(brollies) do
			local up = brolly[1].Transparency < 1
			if up ~= (want == 1) and changed < 4 then
				changed += 1
				for _, p in ipairs(brolly) do
					p.Transparency = 1 - want
				end
			end
		end
		if night then
			-- Now and then somebody switches a light on or off.
			local w = windows[random:NextInteger(1, math.max(1, #windows))]
			if w then
				w.lit = if w.lit then nil else WINDOW_LIT[random:NextInteger(1, #WINDOW_LIT)]
				w.frame.BackgroundColor3 = w.lit or WINDOW_DARK
			end
		end
	end
end)

local function reset()
	if folder then
		folder:Destroy()
	end
	folder = nil
	lanes, buckets, tinted, windows, nightParts, signals = {}, {}, {}, {}, {}, {}
	panes, litParts, brollies = {}, {}, {}
	caps, puddles, mist = {}, {}, {}
	night, shade = nil, ""
	leaves = nil
	random = Random.new(7)
end

local function layer(name: string, id: string): Sound
	local s = sounds[name]
	if not s then
		s = Instance.new("Sound")
		s.Name = name
		s.SoundId = id
		s.Looped = true
		s.Volume = 0
		local eq = Instance.new("EqualizerSoundEffect")
		eq.Name = "Muffle"
		eq.Parent = s
		s.Parent = SoundService
		sounds[name] = s
	end
	return s
end

-- How loud each layer is now. Indoors the street comes through the glass,
-- muffled. Outdoors it is clear, people fade as you go up and the wind grows.
local function mix(t: number)
	local up = math.clamp((height - 24) / 90, 0, 1)
	local levels = {
		Street = if gallery then 0.07 elseif outdoors then 0.2 - 0.08 * up else 0.1,
		People = if gallery then 0 elseif outdoors then 0.14 * (1 - up) else 0,
		-- The breeze comes and goes.
		Wind = if gallery then 0 elseif outdoors then (0.07 + 0.09 * up) * (0.65 + 0.35 * math.sin(t * 0.23) * math.sin(t * 0.071 + 1)) else 0,
	}
	for name, s in pairs(sounds) do
		local want = if muted or not shownFor then 0 else levels[name] or 0
		s.Volume += (want - s.Volume) * 0.1
		local eq = s:FindFirstChild("Muffle") :: EqualizerSoundEffect?
		if eq then
			eq.HighGain = if outdoors and not gallery then -4 else -28
			eq.MidGain = if outdoors and not gallery then 0 else -10
			eq.LowGain = 0
		end
		if want > 0 and not s.IsPlaying then
			s:Play()
		elseif want == 0 and s.Volume < 0.005 and s.IsPlaying then
			s:Stop()
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.1)
		mix(os.clock())
		-- Leaves and dust ride the breeze across a balcony.
		local l = leaves
		if l then
			local gust = 0.6 + 0.4 * math.sin(os.clock() * 0.23) * math.sin(os.clock() * 0.071 + 1)
			for _, e in ipairs(l:GetChildren()) do
				if e:IsA("ParticleEmitter") then
					e.Rate = (e:GetAttribute("Rate") or 2) * (0.4 + gust)
					e.Acceleration = Vector3.new(-3 - 5 * gust, -0.6, 2 + 3 * gust)
				end
			end
		end
	end
end)

local function buildLeaves()
	local p = P(folder :: Folder, Vector3.new(4, 14, roomD + 40), roomAt + Vector3.new(roomW + 26, 10, roomD / 2 - 14), rgb(255, 255, 255))
	p.Transparency = 1
	leaves = p
	for i, look in ipairs({ { rgb(206, 130, 50), 2.5, 0.45 }, { rgb(120, 160, 80), 1.5, 0.4 }, { rgb(236, 236, 240), 5, 0.12 } }) do
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(look[1] :: Color3)
		e:SetAttribute("Rate", look[2])
		e.Rate = look[2] :: number
		e.Lifetime = NumberRange.new(7, 10)
		e.Speed = NumberRange.new(6, 10)
		e.EmissionDirection = Enum.NormalId.Left
		e.SpreadAngle = Vector2.new(12, 12)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-120, 120)
		e.Size = NumberSequence.new(look[3] :: number)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, if i == 3 then 0.5 else 0.1), NumberSequenceKeypoint.new(0.85, if i == 3 then 0.5 else 0.1), NumberSequenceKeypoint.new(1, 1) })
		e.LightEmission = 0
		e.LightInfluence = 1
		e.Parent = p
	end
end

-- Is the city out (so there is no black sheet behind the room)?
function City.shown(): boolean
	return shownFor ~= nil
end

-- Show the city round this room, or put it away with nil. The lobby stands
-- on the street. A balcony (`up` studs above the street) hangs off the
-- hotel's tower.
function City.show(grid: any?, up: number?)
	shownFor = grid
	wantUp = up or 0
	if not grid then
		if folder then
			folder.Parent = nil
		end
		Falling.set("city", nil)
		return
	end
	layer("Street", STREET_SOUND)
	layer("People", PEOPLE_SOUND)
	layer("Wind", WIND_SOUND)
	local at0 = World3D.originOf(grid)
	local key = string.format("%s|%d|%d|%d", tostring(at0), grid.width, grid.depth, wantUp)
	if key == builtKey and folder then
		folder.Parent = Workspace
		sky()
		return
	end
	if busy then
		return -- the loop below sees the new room when it is done
	end
	busy = true
	task.spawn(function()
		while shownFor do
			local g = shownFor
			local o = World3D.originOf(g)
			local k = string.format("%s|%d|%d|%d", tostring(o), g.width, g.depth, wantUp)
			if k == builtKey and folder then
				folder.Parent = Workspace
				sky()
				break
			end
			reset()
			roomAt = o
			roomW, roomD = g.width * World3D.TILE, g.depth * World3D.TILE
			gallery = g.style == "hall"
			outdoors = g.style == "balcony" or gallery
			height = if outdoors then math.clamp(wantUp + 22, 46, 140) else 0
			if outdoors then
				origin = o + Vector3.new(-TOWER, -height, -SIDE)
				W, D = TOWER + roomW + 4, roomD + 2 * SIDE
			else
				origin = o
				W, D = roomW, roomD
			end
			build()
			if outdoors and not gallery then
				buildLeaves()
			end
			builtKey = k
		end
		busy = false
	end)
end

-- Sound off or on, with the hotel's music.
function City.setMuted(on: boolean)
	muted = on
	Falling.setMuted(on)
end

return City
