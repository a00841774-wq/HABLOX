-- Pixel pictures for the edit drawer's buttons. Each one is 32 x 32 and is
-- drawn here from simple shapes, then shaded (light from the top, shadow
-- underneath) and given a dark outline, so no images need uploading.

local Glyphs = {}

local SIZE = 32
local OUTLINE = Color3.fromRGB(34, 24, 28)

local COLORS: { [string]: Color3 } = {
	w = Color3.fromRGB(240, 232, 216), -- cream
	k = Color3.fromRGB(140, 132, 146), -- grey
	d = Color3.fromRGB(96, 88, 104), -- dark grey
	y = Color3.fromRGB(255, 196, 60),
	g = Color3.fromRGB(84, 204, 142),
	t = Color3.fromRGB(52, 168, 160), -- teal
	r = Color3.fromRGB(236, 92, 80),
	b = Color3.fromRGB(92, 164, 246),
	p = Color3.fromRGB(246, 108, 196),
	o = Color3.fromRGB(186, 120, 68), -- wood
	n = Color3.fromRGB(122, 76, 44), -- dark wood
	v = Color3.fromRGB(176, 104, 236), -- violet (Habloxs)
	s = Color3.fromRGB(206, 212, 224), -- silver
	x = Color3.fromRGB(58, 48, 62), -- shadow (things still to come)
}

type Canvas = { [number]: string } -- [y * SIZE + x] = colour letter

local function set(c: Canvas, x: number, y: number, color: string)
	x, y = math.floor(x + 0.5), math.floor(y + 0.5)
	if x >= 1 and y >= 1 and x < SIZE - 1 and y < SIZE - 1 then
		c[y * SIZE + x] = color
	end
end

-- A filled box, corner to corner.
local function R(c: Canvas, x0: number, y0: number, x1: number, y1: number, color: string)
	for y = y0, y1 do
		for x = x0, x1 do
			set(c, x, y, color)
		end
	end
end

-- A filled circle.
local function D(c: Canvas, cx: number, cy: number, radius: number, color: string)
	for y = math.floor(cy - radius), math.ceil(cy + radius) do
		for x = math.floor(cx - radius), math.ceil(cx + radius) do
			if (x - cx) ^ 2 + (y - cy) ^ 2 <= radius * radius + 0.5 then
				set(c, x, y, color)
			end
		end
	end
end

-- A filled shape from its corners: { x1, y1, x2, y2, ... }.
local function P(c: Canvas, points: { number }, color: string)
	local n = #points // 2
	for y = 0, SIZE - 1 do
		local hits = {}
		for i = 1, n do
			local j = i % n + 1
			local ax, ay, bx, by = points[i * 2 - 1], points[i * 2], points[j * 2 - 1], points[j * 2]
			if (ay <= y and by > y) or (by <= y and ay > y) then
				table.insert(hits, ax + (y - ay) / (by - ay) * (bx - ax))
			end
		end
		table.sort(hits)
		for i = 1, #hits - 1, 2 do
			for x = math.ceil(hits[i] - 0.5), math.floor(hits[i + 1] + 0.5) do
				set(c, x, y, color)
			end
		end
	end
end

-- A line, `thick` pixels wide.
local function L(c: Canvas, x0: number, y0: number, x1: number, y1: number, color: string, thick: number?)
	local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
	for i = 0, steps do
		local x, y = x0 + (x1 - x0) * i / steps, y0 + (y1 - y0) * i / steps
		for t = 0, (thick or 1) - 1 do
			set(c, x + t, y, color)
		end
	end
end

-- A flat floor tile seen from the game's camera, with a side.
local function tile(c: Canvas, cy: number, top: string)
	P(c, { 4, cy, 16, cy + 6, 16, cy + 9, 4, cy + 3 }, "k")
	P(c, { 16, cy + 6, 28, cy, 28, cy + 3, 16, cy + 9 }, "d")
	P(c, { 16, cy - 6, 28, cy, 16, cy + 6, 4, cy }, top)
end

-- The corner of a room: two walls, the floor, and the trim on top.
local function room(c: Canvas, walls: string, floor: string, trim: string?)
	P(c, { 4, 9, 16, 4, 16, 18, 4, 23 }, walls)
	P(c, { 16, 4, 28, 9, 28, 23, 16, 18 }, if walls == "w" then "k" else "d")
	P(c, { 4, 23, 16, 18, 28, 23, 16, 28 }, floor)
	if trim then
		P(c, { 4, 6, 16, 1, 16, 5, 4, 10 }, trim)
		P(c, { 16, 1, 28, 6, 28, 10, 16, 5 }, trim)
	end
end

local DRAW: { [string]: (Canvas) -> () } = {
	-- The pages of the Hotel Passport (client/Passport).
	pass_dance = function(c)
		L(c, 15, 2, 15, 7, "k", 2)
		D(c, 16, 17, 10, "s")
		for i = 0, 3 do
			L(c, 7, 11 + i * 4, 25, 11 + i * 4, "k")
			L(c, 9 + i * 5, 8, 9 + i * 5, 26, "k")
		end
		R(c, 10, 12, 13, 14, "p")
		R(c, 15, 16, 18, 18, "w")
		R(c, 20, 20, 22, 22, "b")
	end,
	pass_juice = function(c)
		L(c, 19, 2, 15, 12, "r", 2)
		P(c, { 7, 9, 25, 9, 22, 28, 10, 28 }, "w")
		P(c, { 8, 14, 24, 14, 22, 27, 10, 27 }, "g")
		D(c, 24, 9, 4, "y")
	end,
	pass_arcade = function(c)
		R(c, 5, 20, 26, 28, "v")
		R(c, 14, 10, 16, 20, "k")
		D(c, 15, 7, 5, "r")
		D(c, 22, 23, 2, "y")
		D(c, 9, 23, 1, "g")
	end,
	pass_garden = function(c)
		L(c, 15, 16, 15, 29, "g", 2)
		P(c, { 16, 25, 24, 20, 23, 26 }, "g")
		for i = 0, 5 do
			local a = i * math.pi / 3
			D(c, 16 + math.cos(a) * 6, 11 + math.sin(a) * 6, 3, "p")
		end
		D(c, 16, 11, 3, "y")
	end,
	pass_gallery = function(c)
		R(c, 3, 5, 28, 26, "y")
		R(c, 6, 8, 25, 23, "b")
		P(c, { 6, 23, 13, 13, 19, 23 }, "g")
		P(c, { 14, 23, 20, 16, 25, 23 }, "t")
		D(c, 21, 11, 2, "w")
	end,
	pass_cinema = function(c)
		P(c, { 6, 13, 26, 13, 23, 29, 9, 29 }, "r")
		P(c, { 11, 13, 14, 13, 14, 29, 12, 29 }, "w")
		P(c, { 18, 13, 21, 13, 20, 29, 18, 29 }, "w")
		for i = 0, 4 do
			D(c, 7 + i * 4.5, 10 - (i % 2) * 3, 3, "w")
		end
		D(c, 16, 5, 3, "y")
	end,
	pass_roof = function(c)
		D(c, 20, 10, 7, "y")
		R(c, 3, 15, 10, 29, "v")
		R(c, 11, 20, 20, 29, "b")
		R(c, 21, 17, 28, 29, "v")
		for i = 0, 2 do
			R(c, 5, 17 + i * 4, 6, 18 + i * 4, "y")
			R(c, 23, 19 + i * 3, 24, 20 + i * 3, "y")
		end
		R(c, 14, 23, 16, 25, "y")
	end,
	furniture = function(c)
		R(c, 6, 8, 25, 18, "t")
		R(c, 8, 17, 23, 22, "g")
		R(c, 3, 13, 7, 24, "t")
		R(c, 24, 13, 28, 24, "t")
		L(c, 15, 17, 15, 22, "t", 2)
		R(c, 6, 25, 8, 27, "o")
		R(c, 23, 25, 25, 27, "o")
	end,
	floor = function(c)
		tile(c, 15, "w")
		L(c, 10, 12, 22, 18, "k")
		L(c, 22, 12, 10, 18, "k")
	end,
	look = function(c)
		R(c, 4, 4, 22, 11, "p")
		R(c, 23, 7, 27, 8, "k")
		R(c, 26, 7, 27, 16, "k")
		R(c, 15, 15, 27, 16, "k")
		R(c, 14, 17, 17, 28, "o")
	end,
	vibe = function(c)
		P(c, { 11, 6, 26, 3, 26, 9, 11, 12 }, "y")
		R(c, 11, 8, 13, 23, "y")
		R(c, 24, 6, 26, 20, "y")
		D(c, 9, 23, 4, "y")
		D(c, 22, 21, 4, "y")
	end,
	mood = function(c) -- a glowing bulb
		D(c, 16, 12, 8, "y")
		D(c, 13, 9, 2, "w")
		R(c, 12, 19, 20, 22, "o")
		R(c, 13, 23, 19, 25, "k")
		R(c, 15, 26, 17, 27, "k")
		R(c, 15, 0, 16, 2, "y")
		R(c, 3, 11, 5, 12, "y")
		R(c, 27, 11, 29, 12, "y")
	end,
	all = function(c)
		R(c, 4, 4, 13, 13, "y")
		R(c, 18, 4, 27, 13, "g")
		R(c, 4, 18, 13, 27, "b")
		R(c, 18, 18, 27, 27, "p")
	end,
	seats = function(c)
		R(c, 8, 3, 11, 19, "o")
		R(c, 12, 5, 13, 14, "r")
		R(c, 8, 16, 24, 20, "r")
		R(c, 8, 21, 10, 28, "o")
		R(c, 22, 21, 24, 28, "o")
	end,
	tables = function(c)
		R(c, 3, 9, 28, 13, "o")
		R(c, 5, 14, 8, 27, "o")
		R(c, 23, 14, 26, 27, "o")
		R(c, 9, 14, 22, 15, "d")
	end,
	decor = function(c)
		R(c, 15, 12, 16, 20, "o")
		D(c, 16, 9, 6, "g")
		D(c, 9, 13, 4, "g")
		D(c, 23, 13, 4, "g")
		D(c, 14, 7, 1.5, "w")
		P(c, { 9, 19, 23, 19, 21, 28, 11, 28 }, "o")
		R(c, 8, 18, 24, 20, "o")
	end,
	lights = function(c)
		P(c, { 11, 3, 21, 3, 26, 14, 6, 14 }, "y")
		L(c, 13, 5, 10, 12, "w", 2)
		R(c, 15, 15, 16, 25, "k")
		R(c, 9, 26, 22, 28, "k")
	end,
	party = function(c)
		R(c, 15, 1, 16, 6, "k")
		D(c, 16, 17, 10, "b")
		R(c, 10, 11, 12, 13, "w")
		R(c, 16, 9, 18, 11, "w")
		R(c, 21, 13, 23, 15, "w")
		R(c, 12, 17, 14, 19, "w")
		R(c, 18, 18, 20, 20, "w")
		R(c, 14, 23, 16, 25, "w")
		R(c, 22, 20, 23, 21, "w")
	end,
	fun = function(c)
		local points = {}
		for i = 0, 9 do
			local a = math.rad(-90 + i * 36)
			local radius = if i % 2 == 0 then 14 else 6
			table.insert(points, 16 + math.cos(a) * radius)
			table.insert(points, 17 + math.sin(a) * radius)
		end
		P(c, points, "y")
		L(c, 14, 10, 12, 14, "w")
	end,
	add = function(c)
		tile(c, 21, "w")
		R(c, 14, 2, 17, 13, "g")
		R(c, 10, 6, 21, 9, "g")
	end,
	remove = function(c)
		tile(c, 21, "w")
		R(c, 9, 6, 22, 9, "r")
	end,
	sunken = function(c)
		R(c, 3, 15, 10, 27, "w")
		R(c, 21, 15, 28, 27, "w")
		R(c, 11, 22, 20, 27, "k")
		R(c, 14, 2, 17, 11, "b")
		P(c, { 9, 10, 22, 10, 16, 18, 15, 18 }, "b")
	end,
	normal = function(c)
		tile(c, 15, "w")
	end,
	raised = function(c)
		R(c, 3, 23, 28, 27, "k")
		R(c, 9, 15, 22, 22, "w")
		P(c, { 15, 2, 16, 2, 22, 9, 9, 9 }, "y")
		R(c, 14, 9, 17, 12, "y")
	end,
	wall = function(c)
		room(c, "y", "d", nil)
	end,
	floorOnly = function(c)
		room(c, "k", "y", nil)
	end,
	trim = function(c)
		room(c, "k", "d", "y")
	end,
	fog = function(c)
		D(c, 10, 14, 6, "w")
		D(c, 18, 11, 7, "w")
		D(c, 24, 16, 4, "w")
		R(c, 8, 15, 25, 20, "w")
		R(c, 5, 24, 19, 25, "k")
		R(c, 12, 27, 27, 28, "k")
	end,
	lasers = function(c)
		L(c, 3, 28, 26, 3, "p", 2)
		L(c, 3, 5, 27, 25, "g", 2)
		L(c, 14, 29, 19, 2, "b", 2)
		D(c, 16, 15, 2, "w")
	end,
	confetti = function(c)
		R(c, 4, 4, 7, 6, "p")
		R(c, 19, 3, 21, 7, "y")
		R(c, 11, 9, 14, 11, "b")
		R(c, 24, 12, 27, 14, "g")
		R(c, 5, 15, 7, 19, "y")
		R(c, 15, 17, 18, 19, "p")
		R(c, 22, 20, 24, 24, "b")
		R(c, 8, 24, 11, 26, "g")
		R(c, 16, 25, 18, 27, "r")
		R(c, 26, 26, 28, 28, "y")
	end,
}
DRAW.pointer = function(c)
	-- A fat arrow pointing down.
	R(c, 11, 3, 20, 15, "y")
	P(c, { 4, 15, 27, 15, 15.5, 28 }, "y")
end
DRAW.undo = function(c)
	-- An arrow curling back to the left.
	for a = -80, 170, 4 do
		local r = math.rad(a)
		R(c, 17 + math.cos(r) * 9 - 1, 17 - math.sin(r) * 9 - 1, 17 + math.cos(r) * 9 + 1, 17 - math.sin(r) * 9 + 1, "y")
	end
	P(c, { 2, 14, 13, 11, 10, 22 }, "y")
end
DRAW.layouts = function(c)
	-- Three little room plans, one behind the other.
	R(c, 11, 4, 27, 16, "n")
	R(c, 7, 8, 23, 20, "o")
	R(c, 3, 12, 19, 26, "w")
	R(c, 5, 14, 9, 18, "t")
	R(c, 12, 20, 17, 24, "p")
	R(c, 12, 14, 14, 16, "y")
end
DRAW.redo = function(c)
	-- The same arrow, curling forward to the right.
	for a = 10, 260, 4 do
		local r = math.rad(a)
		R(c, 14 + math.cos(r) * 9 - 1, 17 - math.sin(r) * 9 - 1, 14 + math.cos(r) * 9 + 1, 17 - math.sin(r) * 9 + 1, "y")
	end
	P(c, { 29, 14, 18, 11, 21, 22 }, "y")
end
DRAW.phone = function(c)
	-- A handset standing up: dark body, bright screen, three little apps.
	R(c, 9, 2, 22, 29, "d")
	R(c, 11, 5, 20, 25, "b")
	R(c, 14, 3, 17, 3, "k")
	R(c, 12, 7, 14, 9, "y")
	R(c, 16, 7, 18, 9, "p")
	R(c, 12, 11, 14, 13, "g")
	R(c, 12, 21, 19, 23, "w")
	R(c, 14, 27, 17, 27, "k")
end
DRAW.disco = DRAW.party

----------------------------------------------------------------------------
-- The store: crates, and packs of Monies and Habloxs that grow with the pack
----------------------------------------------------------------------------

local function crate(c: Canvas, body: string, band: string, lock: string)
	R(c, 5, 12, 26, 27, body)
	R(c, 4, 8, 27, 12, band)
	R(c, 8, 12, 10, 27, band)
	R(c, 21, 12, 23, 27, band)
	R(c, 14, 11, 17, 17, lock)
end
DRAW.crate_wood = function(c)
	crate(c, "o", "n", "y")
end
DRAW.crate_silver = function(c)
	crate(c, "s", "k", "b")
end
DRAW.crate_gold = function(c)
	crate(c, "y", "o", "r")
end
DRAW.crate_soon = function(c)
	crate(c, "x", "d", "d")
	-- a question mark
	R(c, 13, 15, 18, 16, "k")
	R(c, 18, 16, 19, 19, "k")
	R(c, 15, 19, 18, 20, "k")
	R(c, 15, 21, 16, 22, "k")
	R(c, 15, 24, 16, 25, "k")
end

local function coin(c: Canvas, x: number, y: number, r: number)
	D(c, x, y, r, "y")
	if r >= 4 then
		R(c, x - 1, y - 2, x, y + 2, "o")
	end
end
local function gem(c: Canvas, x: number, y: number, r: number)
	P(c, { x, y - r, x + r, y - 1, x, y + r + 1, x - r, y - 1 }, "v")
	if r >= 4 then
		R(c, x - 1, y - 2, x, y - 1, "w")
	end
end
local function chest(c: Canvas, body: string, band: string, lock: string)
	R(c, 4, 4, 27, 9, band) -- the open lid, behind
	R(c, 4, 17, 27, 28, body)
	R(c, 4, 17, 27, 18, band)
	R(c, 7, 17, 9, 28, band)
	R(c, 22, 17, 24, 28, band)
	R(c, 14, 20, 17, 24, lock)
end
local function packs(prefix: string, piece: (Canvas, number, number, number) -> (), mark: string)
	-- 1: a few on the floor.
	DRAW[prefix .. "1"] = function(c)
		piece(c, 16, 14, 5)
		piece(c, 10, 22, 5)
		piece(c, 22, 22, 5)
	end
	-- 2: a tied pouch.
	DRAW[prefix .. "2"] = function(c)
		piece(c, 15, 5, 3)
		D(c, 16, 20, 9, "o")
		R(c, 12, 8, 20, 12, "o")
		R(c, 11, 11, 21, 12, "r")
		R(c, 14, 17, 18, 24, mark)
		piece(c, 5, 27, 3)
		piece(c, 27, 27, 3)
	end
	-- 3: an open wooden chest.
	DRAW[prefix .. "3"] = function(c)
		chest(c, "o", "n", "y")
		piece(c, 9, 14, 4)
		piece(c, 16, 12, 5)
		piece(c, 23, 14, 4)
	end
	-- 4: a golden chest that can't hold it all.
	DRAW[prefix .. "4"] = function(c)
		chest(c, "y", "o", "r")
		piece(c, 8, 14, 4)
		piece(c, 13, 11, 4)
		piece(c, 19, 10, 5)
		piece(c, 24, 14, 4)
		piece(c, 16, 15, 4)
		piece(c, 2, 28, 2)
		piece(c, 29, 28, 2)
		piece(c, 29, 22, 2)
	end
end
packs("pack_monies", coin, "y")
-- The winter season: a snowflake.
DRAW.snowflake = function(c)
	for k = 0, 5 do
		local a = k * math.pi / 3
		local dx, dy = math.sin(a), -math.cos(a)
		L(c, 15, 15, 15 + dx * 13, 15 + dy * 13, "b", 2)
		for _, side in ipairs({ -1, 1 }) do
			local b = a + side * math.pi / 3
			L(c, 15 + dx * 8, 15 + dy * 8, 15 + dx * 8 + math.sin(b) * 4, 15 + dy * 8 - math.cos(b) * 4, "s", 2)
		end
	end
	D(c, 15.5, 15.5, 2, "w")
end
-- Critters: a spotted egg.
DRAW.egg = function(c)
	D(c, 15.5, 19, 10, "w")
	D(c, 15.5, 14.5, 8.5, "w")
	D(c, 15.5, 10, 6, "w")
	D(c, 11, 15, 2.5, "r")
	D(c, 19, 10, 2, "b")
	D(c, 20, 20, 3, "y")
	D(c, 11, 24, 2, "g")
end
packs("pack_habloxs", gem, "v")

local function shade(color: Color3, by: number): Color3
	if by > 0 then
		return color:Lerp(Color3.new(1, 1, 1), by)
	end
	return color:Lerp(Color3.new(0, 0, 0), -by)
end

-- The picture, `px` screen pixels per dot (1 = 32 pixels across).
function Glyphs.make(name: string, px: number): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Glyph"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(SIZE * px, SIZE * px)
	holder.Active = false
	local canvas: Canvas = {}
	local draw = DRAW[name]
	if draw then
		draw(canvas)
	end
	local function at(x: number, y: number): string?
		if x < 0 or y < 0 or x >= SIZE or y >= SIZE then
			return nil
		end
		return canvas[y * SIZE + x]
	end
	-- Light on top edges, shadow on bottom and right edges, outline around.
	local function colorAt(x: number, y: number): Color3?
		local here = at(x, y)
		if here then
			local color = COLORS[here]
			if at(x, y - 1) ~= here then
				return shade(color, 0.35)
			elseif at(x, y + 1) ~= here or at(x + 1, y) ~= here then
				return shade(color, -0.25)
			end
			return color
		elseif at(x - 1, y) or at(x + 1, y) or at(x, y - 1) or at(x, y + 1) then
			return OUTLINE
		end
		return nil
	end
	for y = 0, SIZE - 1 do
		local x = 0
		while x < SIZE do
			local color = colorAt(x, y)
			local run = 1
			while x + run < SIZE and colorAt(x + run, y) == color do
				run += 1
			end
			if color then
				local dot = Instance.new("Frame")
				dot.BorderSizePixel = 0
				dot.BackgroundColor3 = color
				dot.Position = UDim2.fromOffset(x * px, y * px)
				dot.Size = UDim2.fromOffset(run * px, px)
				dot.Parent = holder
			end
			x += run
		end
	end
	return holder
end

return Glyphs
