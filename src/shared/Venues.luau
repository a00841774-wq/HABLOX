--!strict
-- The hotel's public floors: places anyone can ride the elevator to. Each one
-- is a room ("venue:dance") with its own walls, furniture, staff and music.
-- The server builds them (server/Venues); the elevator lists them in order.

local Layouts = require(script.Parent.Layouts)

local Venues = {}

-- One wall tile is made of Blender parts: { mesh, colour, material, light? }.
-- `extras` are parts for every so many tiles, or only for the tiles in `on`
-- ("x" and "z" are the two back walls): wall lamps, pictures.
export type WallKit = { { any } }
export type Style = {
	height: number, -- of the walls
	fill: number, -- the plain wall around a doorway
	trim: number, -- the low front walls, and the line on top of them
	line: number,
	lineGlows: boolean?,
	tile: WallKit,
	overDoor: WallKit, -- parts that also run over the elevator
	extras: { { every: number?, from: number?, on: { [string]: { number } }?, kit: WallKit } }?,
	floorKit: ((x: number, y: number, h: number) -> (WallKit?, number))?, -- shapes on a tile, and their turn
	floor: (x: number, y: number, h: number) -> (number, string), -- colour and material
	sign: { side: string, at: number, y: number, kit: WallKit }?, -- at = its middle, in tiles
}
export type Venue = {
	key: string,
	id: string,
	layout: Layouts.Layout,
	furniture: { { any } }, -- { type, x, y, rot, state? }
	vibe: { mood: string, song: string, fx: { [string]: boolean } },
	votes: { string }?, -- the kinds of songs people can vote for
}

Venues.STYLES = {
	dance = {
		height = 14,
		fill = 0x1d1730,
		trim = 0x2a2048,
		line = 0xff4fa8,
		lineGlows = true,
		tile = {
			{ "vwDanceBack", 0x1d1730, "SmoothPlastic" },
			{ "vwDancePads", 0x6a36a0, "Fabric" },
			{ "vwDanceStuds", 0x372a62, "SmoothPlastic" },
			{ "vwDanceNeon", 0xff4fa8, "Neon" },
			{ "vwDanceNeonTop", 0x46dcff, "Neon" },
		},
		overDoor = { { "vwDanceNeonTop", 0x46dcff, "Neon" } },
		floor = function(x, y, h)
			if h > 0 then
				return if (x + y) % 2 == 0 then 0x2b2540 else 0x262038, "SmoothPlastic"
			end
			return if (x + y) % 2 == 0 then 0x3a3358 else 0x332c4e, "SmoothPlastic"
		end,
		sign = { side = "x", at = 9, y = 9.6, kit = {
			{ "vsignDanceText", 0xff6ab8, "Neon" },
			{ "vsignDanceFrame", 0x46dcff, "Neon" },
		} },
	},
	juice = {
		height = 14,
		fill = 0x1f5a50,
		trim = 0x6a3f26,
		line = 0xe0b042,
		tile = {
			{ "vwJuiceBack", 0x22665a, "SmoothPlastic" },
			{ "vwJuiceWood", 0x7a4a2c, "Wood" },
			{ "vwJuiceBrass", 0xe0b042, "SmoothPlastic" },
		},
		overDoor = {},
		extras = { { every = 3, from = 0, kit = {
			{ "vsconceBrass", 0xe0b042, "SmoothPlastic" },
			{ "vsconceGlobe", 0xffe2ae, "Neon", 13 },
		} } },
		floor = function(x, y, h)
			if h > 0 then
				return if (x + y) % 2 == 0 then 0x8a5632 else 0x7e4d2c, "WoodPlanks"
			end
			return if (x + y) % 2 == 0 then 0xeadcc0 else 0x2f7a6c, "SmoothPlastic"
		end,
		sign = { side = "x", at = 7, y = 10.4, kit = {
			{ "vsignJuiceText", 0xffc06a, "Neon" },
			{ "vsignJuiceGlass", 0x8fe8ff, "Neon" },
			{ "vsignJuiceFruit", 0xff9a3a, "Neon" },
		} },
	},
	arcade = {
		height = 14,
		fill = 0x232a66,
		trim = 0x3a2a78,
		line = 0x46dcff,
		lineGlows = true,
		tile = {
			{ "vwArcBack", 0x232a66, "SmoothPlastic" },
			{ "vwArcPanel", 0x4a3698, "SmoothPlastic" },
			{ "vwArcStepA", 0xff4fa8, "SmoothPlastic" },
			{ "vwArcStepB", 0xffd23a, "Neon" },
			{ "vwArcLine", 0x46dcff, "Neon" },
		},
		overDoor = { { "vwArcLine", 0x46dcff, "Neon" } },
		extras = {
			{ on = { x = { 7 }, z = { 0, 13 } }, kit = { { "vwArcCat", 0x46dcff, "Neon", 10 } } },
			{ on = { x = { 11 }, z = { 2, 11 } }, kit = { { "vwArcStar", 0xffd23a, "Neon" } } },
		},
		floor = function()
			return 0x40387e, "Fabric"
		end,
		floorKit = function(x, y)
			local mix = (x * 7 + y * 13 + x * y) % 5
			local kit: WallKit = if mix == 0 then { { "vfArcA", 0xff4fa8, "SmoothPlastic" }, { "vfArcB", 0x46dcff, "SmoothPlastic" } }
				elseif mix == 1 then { { "vfArcC", 0xffd23a, "SmoothPlastic" } }
				elseif mix == 2 then { { "vfArcB", 0xffd23a, "SmoothPlastic" }, { "vfArcC", 0xff4fa8, "SmoothPlastic" } }
				elseif mix == 3 then { { "vfArcA", 0x46dcff, "SmoothPlastic" } }
				else { { "vfArcC", 0x46dcff, "SmoothPlastic" }, { "vfArcA", 0xffd23a, "SmoothPlastic" } }
			return kit, (x * 3 + y * 5) % 4
		end,
		sign = { side = "z", at = 8, y = 11.4, kit = {
			{ "vsignArcadeText", 0xff6ab8, "Neon" },
			{ "vsignArcadeFrame", 0xffd23a, "Neon" },
		} },
	},
} :: { [string]: Style }

-- A flat floor of "0", with a raised block ("1").
local function map(w: number, d: number, x0: number, x1: number, y1: number): { string }
	local rows = {}
	for y = 0, d - 1 do
		local row = ""
		for x = 0, w - 1 do
			row ..= if x >= x0 and x <= x1 and y <= y1 then "1" else "0"
		end
		table.insert(rows, row)
	end
	return rows
end

local dance = {
	{ "vstage", 4, 0, 1 },
	{ "vdj", 7, 1, 1 },
	{ "vbooth", 6, 2, 1 },
	{ "vspeaker", 3, 1, 1 },
	{ "vspeaker", 12, 1, 1 },
	{ "jukebox", 14, 0, 1, 1 },
	{ "vending", 15, 0, 1 },
	-- booths to rest in, along the wall
	{ "vseat", 0, 5, 0 },
	{ "vtable", 1, 6, 0 },
	{ "vseat", 0, 9, 0 },
	{ "vtable", 1, 10, 0 },
}
for x = 4, 10, 2 do
	for y = 4, 10, 2 do
		table.insert(dance, { "dancefloor", x, y, 0 })
	end
end
for _, y in ipairs({ 4, 7, 10 }) do
	table.insert(dance, { "vtable", 14, y, 0 })
	table.insert(dance, { "glowcube", 13, y, 0 })
	table.insert(dance, { "glowcube", 15, y, 0 })
end

Venues.LIST = {
	{
		key = "dance",
		id = "venue:dance",
		layout = {
			name = "Dance hall",
			heightmap = map(16, 14, 3, 12, 2),
			door = { x = 0, y = 2 },
			doors = { { x = 0, y = 2, wall = "x", to = 0, kind = "lift" } },
			style = "dance",
		},
		furniture = dance,
		vibe = { mood = "dancehall", song = "groove", fx = { disco = true, fog = true } },
		votes = { "party", "disco", "pop", "latin", "retro" },
	},
	{
		key = "juice",
		id = "venue:juice",
		layout = {
			name = "Juice lounge",
			heightmap = map(14, 12, 10, 13, 2),
			door = { x = 0, y = 1 },
			doors = { { x = 0, y = 1, wall = "x", to = 0, kind = "lift" } },
			rugs = { { x = 4.3, y = 5.6, w = 4.4, d = 5, kind = "rugRed" } },
			style = "juice",
		},
		furniture = {
			{ "vshelf", 3, 0, 1 },
			{ "vserver", 3, 1, 1 },
			{ "vcounter", 3, 2, 1 },
			{ "stool", 3, 3, 3 },
			{ "stool", 4, 3, 3 },
			{ "stool", 5, 3, 3 },
			{ "stool", 6, 3, 3 },
			{ "stool", 7, 3, 3 },
			{ "vgrand", 11, 0, 0 },
			{ "vpianist", 13, 0, 2 },
			{ "palm", 9, 0, 0 },
			-- booths for three
			{ "vseatwarm", 0, 4, 0 },
			{ "vtable", 1, 5, 0 },
			{ "vseatwarm", 0, 8, 0 },
			{ "vtable", 1, 9, 0 },
			-- sofas face to face
			{ "sofaRose", 5, 6, 1 },
			{ "coffee", 5, 8, 1 },
			{ "sofaRose", 5, 10, 3 },
			-- little tables by the piano
			{ "vtable", 11, 5, 0 },
			{ "chairMustard", 10, 5, 0 },
			{ "chairMustard", 12, 5, 2 },
			{ "vtable", 11, 8, 0 },
			{ "chairMustard", 10, 8, 0 },
			{ "chairMustard", 12, 8, 2 },
		},
		vibe = { mood = "lounge", song = "mix:cafe", fx = {} },
	},
	{
		key = "arcade",
		id = "venue:arcade",
		layout = {
			name = "Arcade",
			heightmap = map(14, 12, 99, 99, 0),
			door = { x = 0, y = 1 },
			doors = { { x = 0, y = 1, wall = "x", to = 0, kind = "lift" } },
			style = "arcade",
		},
		furniture = {
			-- along the back wall
			{ "vtowercab", 2, 0, 1 },
			{ "vtowercab", 3, 0, 1 },
			{ "vbeat", 4, 0, 1 },
			{ "vbeatpad", 5, 1, 1 },
			{ "vbeat", 8, 0, 1 },
			{ "vbeatpad", 9, 1, 1 },
			{ "vtowercab", 12, 0, 1 },
			{ "vending", 13, 0, 1 },
			-- prizes, and the score board
			{ "vkeeper", 0, 3, 0 },
			{ "vprize", 1, 3, 0 },
			{ "vgum", 0, 7, 0 },
			{ "vscores", 0, 8, 0 },
			{ "vgum", 0, 11, 0 },
			-- in the middle
			{ "vbagdash", 4, 5, 0 },
			{ "vbagdash", 4, 8, 0 },
			{ "vbagdash", 8, 5, 0 },
			{ "vbagdash", 8, 8, 0 },
			-- somewhere to sit
			{ "vtable", 12, 5, 0 },
			{ "glowcube", 12, 4, 0 },
			{ "glowcube", 12, 6, 0 },
			{ "vtable", 12, 9, 0 },
			{ "glowcube", 12, 8, 0 },
			{ "glowcube", 12, 10, 0 },
		},
		vibe = { mood = "arcade", song = "mix:retro", fx = {} },
	},
} :: { Venue }

local byId: { [string]: Venue } = {}
for _, venue in ipairs(Venues.LIST) do
	byId[venue.id] = venue
end

function Venues.get(id: any): Venue?
	return if type(id) == "string" then byId[id] else nil
end

-- The drinks of the juice lounge. kit = Blender parts around the middle of
-- the glass: { mesh, colour, material, see-through? }.
local function shake(colour: number)
	return {
		{ "dShakeGlass", 0xe6f6ff, "Glass", true },
		{ "dShakeFill", colour, "SmoothPlastic" },
		{ "dShakeCream", 0xfffaf0, "SmoothPlastic" },
		{ "dShakeCherry", 0xd2203c, "SmoothPlastic" },
		{ "dShakeStraw", 0xd2463c, "SmoothPlastic" },
	}
end
local function fizz(low: number, high: number, slice: number)
	return {
		{ "dFizzGlass", 0xe6f6ff, "Glass", true },
		{ "dFizzLow", low, "SmoothPlastic" },
		{ "dFizzHigh", high, "SmoothPlastic" },
		{ "dFizzSlice", slice, "SmoothPlastic" },
	}
end
local function mug(cup: number, top: number)
	return { { "dMugCup", cup, "SmoothPlastic" }, { "dMugFoam", top, "SmoothPlastic" } }
end
Venues.DRINKS = {
	{ id = "strawberry", kit = shake(0xff8fb4) },
	{ id = "chocolate", kit = shake(0x8a5232) },
	{ id = "rainbow", kit = fizz(0xff5f8a, 0x5ad0ff, 0xffd23a) },
	{ id = "lemon", kit = fizz(0xffe36a, 0xfff2a8, 0xffd23a) },
	{ id = "berry", kit = fizz(0x7a3fb0, 0xc04a9a, 0xff8a2a) },
	{ id = "cocoa", kit = mug(0xd2463c, 0xfff4e4) },
	{ id = "coffee", kit = mug(0x3fb8ad, 0xd9b48a) },
	{ id = "cola", kit = fizz(0x6a2c20, 0x8a3c28, 0xa6d94a) }, -- from the vending machine
} :: { { id: string, kit: { { any } } } }
Venues.MENU = 7 -- how many of them the lounge serves
Venues.SIPS = 6 -- in one drink

function Venues.drink(id: any): any
	for _, drink in ipairs(Venues.DRINKS) do
		if drink.id == id then
			return drink
		end
	end
	return nil
end

return Venues
