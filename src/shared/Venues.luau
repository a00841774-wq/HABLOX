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
	outdoors: boolean?, -- low walls all round, and the city beyond them (client/Skyline)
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
			{ "vsignStageText", 0xff6ab8, "Neon" },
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
	garden = {
		height = 14,
		fill = 0xbfe6f2,
		trim = 0xb9785a,
		line = 0xf7f3e8,
		tile = {
			{ "vwGarBack", 0xc4ecfa, "SmoothPlastic" },
			{ "vwGarBase", 0xc98a63, "SmoothPlastic" },
			{ "vwGarFrame", 0xfaf6ec, "SmoothPlastic" },
			{ "vwGarGlass", 0xd9f5ff, "SmoothPlastic" },
		},
		overDoor = {},
		extras = { { every = 3, from = 1, kit = { { "vwGarIvy", 0x5aa653, "SmoothPlastic" } } } },
		floor = function(x, y)
			return if (x + y) % 2 == 0 then 0x86c866 else 0x7dc05e, "SmoothPlastic"
		end,
		floorKit = function(x, y)
			-- a path from the elevator, and a ring of stones round the tree
			local path = y == 2 or ((x == 7 or x == 8) and (y == 3 or y == 4)) or (x >= 6 and x <= 9 and y >= 5 and y <= 8)
			if path then
				return { { "vfPaving", 0xe6d8bc, "SmoothPlastic" } }, (x * 3 + y) % 4
			end
			local mix = (x * 5 + y * 11 + x * y) % 4
			local kit: WallKit? = if mix == 0 then { { "vfGrass", 0x5aa64a, "SmoothPlastic" }, { "vfDaisy", 0xffffff, "SmoothPlastic" } } elseif mix == 2 then { { "vfGrass", 0x5aa64a, "SmoothPlastic" } } else nil
			return kit, (x + y * 3) % 4
		end,
		sign = { side = "z", at = 7.5, y = 11.2, kit = {
			{ "vsignGardenBoard", 0x1f5238, "SmoothPlastic" },
			{ "vsignGardenText", 0xfff0c8, "SmoothPlastic" },
		} },
	},
	gallery = {
		height = 14,
		fill = 0x8c4452,
		trim = 0x6a3f26,
		line = 0xe0b042,
		tile = {
			{ "vwGalBack", 0x8c4452, "SmoothPlastic" },
			{ "vwGalPanel", 0xf4ead8, "SmoothPlastic" },
			{ "vwGalRail", 0xe0b042, "SmoothPlastic" },
		},
		overDoor = { { "vwGalRail", 0xe0b042, "SmoothPlastic" } },
		floor = function(x, y)
			return if (x + y) % 2 == 0 then 0xb57c4a else 0xa66f40, "WoodPlanks"
		end,
		sign = { side = "x", at = 7, y = 8, kit = { { "vsignGalleryText", 0xffdf9a, "Neon" } } },
	},
	cinema = {
		height = 14,
		fill = 0x4a1826,
		trim = 0x4a1826,
		line = 0xe0b042,
		tile = {
			{ "vwCinBack", 0x4a1826, "SmoothPlastic" },
			{ "vwCinDrape", 0xb02a3c, "Fabric" },
			{ "vwCinGold", 0xe0b042, "SmoothPlastic" },
		},
		overDoor = {},
		extras = { { on = { x = { 1, 3, 11 }, z = { 1, 14 } }, kit = {
			{ "cLampGold", 0xe0b042, "SmoothPlastic" },
			{ "cLampGlow", 0xffe2ae, "Neon", 12 },
		} } },
		floor = function(x, y, h)
			local aisle = x == 7 or x == 8
			return if aisle then 0xb03044 elseif (x + y) % 2 == 0 then 0x4a2c4a else 0x432843, "Fabric"
		end,
		sign = { side = "x", at = 8, y = 10.2, kit = {
			{ "vsignCinemaBoard", 0x2a1420, "SmoothPlastic" },
			{ "vsignCinemaText", 0xffb43a, "Neon" },
			{ "vsignCinemaBulbs", 0xfff2c2, "Neon" },
		} },
	},
	roof = {
		height = 3,
		outdoors = true,
		fill = 0x8a4a3a,
		trim = 0x8a4a3a,
		line = 0xffd98a,
		lineGlows = true,
		tile = {
			{ "vwRoofBrick", 0xa85a44, "SmoothPlastic" },
			{ "vwRoofCap", 0xe0d4be, "SmoothPlastic" },
			{ "vwRoofLight", 0xffd98a, "Neon" },
		},
		overDoor = { { "rHut", 0x9c5440, "SmoothPlastic" }, { "rHutRoof", 0x4a4c5a, "SmoothPlastic" } },
		floor = function(x, y)
			return if y % 2 == 0 then 0x9a6a44 else 0x8f613d, "WoodPlanks"
		end,
		sign = { side = "z", at = 4.5, y = 1.45, kit = { { "vsignRoofText", 0xff8ab0, "Neon" } } },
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
	{ "poprec", 1, 6, 0 },
	{ "vseat", 0, 9, 0 },
	{ "poprec", 1, 10, 0 },
	-- the band's things in the corner, and star sofas to watch from
	{ "popcase", 0, 0, 1 },
	{ "popguit", 0, 4, 0 },
	{ "popsofa", 4, 13, 3 },
	{ "popsofa", 9, 13, 3 },
}
for x = 4, 10, 2 do
	for y = 4, 10, 2 do
		table.insert(dance, { "dancefloor", x, y, 0 })
	end
end
for _, y in ipairs({ 4, 7, 10 }) do
	table.insert(dance, { "poprec", 14, y, 0 })
	table.insert(dance, { "glowcube", 13, y, 0 })
	table.insert(dance, { "popdrum", 15, y, 2 })
end

local garden: { { any } } = {
	-- along the glass
	{ "gbed", 2, 0, 1 },
	{ "ghedge", 4, 0, 1 },
	{ "gbed", 9, 0, 1 },
	{ "gserver", 14, 1, 1 },
	{ "gcart", 11, 1, 1 },
	{ "fernstand", 0, 4, 0 },
	{ "gswing", 0, 5, 0 },
	{ "fernstand", 0, 8, 0 },
	{ "gswing", 0, 9, 0 },
	{ "gbed", 0, 12, 0 },
	-- the blossom tree, and the pond
	{ "gtree", 7, 6, 0 },
	{ "gpond", 12, 9, 0 },
	{ "birdbath", 11, 12, 0 },
	{ "cottagebench", 10, 4, 1 },
	{ "cottagewell", 5, 9, 0 },
	{ "cottagebarrow", 5, 3, 1 },
	{ "cottagebird", 1, 13, 0 },
	{ "cottagebird", 15, 5, 2 },
	-- hedges on the sunny sides
	{ "ghedge", 15, 3, 0 },
	{ "gbed", 15, 6, 0 },
	{ "ghedge", 15, 10, 0 },
	{ "ghedge", 2, 13, 1 },
	{ "gbed", 5, 13, 1 },
	{ "ghedge", 8, 13, 1 },
	{ "gbed", 12, 13, 1 },
}
for _, at in ipairs({ { 3, 5 }, { 3, 10 }, { 8, 11 }, { 12, 6 } }) do
	table.insert(garden, { "cottagetable", at[1], at[2], 0 })
	table.insert(garden, { "cottagechair", at[1] - 1, at[2], 0 })
	table.insert(garden, { "cottagechair", at[1] + 1, at[2], 2 })
end

local cinema: { { any } } = {
	{ "cscreen", 4, 0, 1 },
	{ "cposter", 0, 4, 0 },
	{ "cpostercat", 0, 5, 0 },
	{ "csnackman", 15, 2, 2 },
	{ "csnack", 14, 2, 2 },
	{ "cprojector", 7, 13, 3 },
	-- tickets by the door, and a film set on the other side of the screen
	{ "movrug", 1, 1, 0 },
	{ "movbooth", 1, 0, 1, 1 },
	{ "movrope", 1, 3, 1 },
	{ "movlight", 12, 0, 1, 1 },
	{ "movclap", 13, 0, 1 },
	{ "movcam", 14, 1, 2 },
	{ "movstar", 15, 0, 1 },
	{ "movcandy", 14, 5, 2 },
	-- loveseats right in front
	{ "movsofa", 3, 4, 3 },
	{ "movsofa", 5, 4, 3 },
	{ "movsofa", 9, 4, 3 },
	{ "movsofa", 11, 4, 3 },
}
for _, y in ipairs({ 6, 8, 10, 12 }) do
	for _, x in ipairs({ 2, 3, 4, 5, 6, 9, 10, 11, 12, 13 }) do
		table.insert(cinema, { "cseat", x, y, 3 })
	end
end
-- Each row of seats stands one step higher than the one in front.
local tiers: { string } = {}
for y = 0, 13 do
	table.insert(tiers, string.rep(tostring(math.clamp((y - 5) // 2, 0, 3)), 16))
end

Venues.LIST = {
	{
		key = "dance",
		id = "venue:dance",
		layout = {
			name = "Dance stage",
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
			style = "juice",
		},
		furniture = {
			{ "vshelf", 3, 0, 1 },
			{ "vserver", 3, 1, 1 },
			{ "vcounter", 3, 2, 1 },
			{ "velvetstool", 3, 3, 3 },
			{ "velvetstool", 4, 3, 3 },
			{ "velvetstool", 5, 3, 3 },
			{ "velvetstool", 6, 3, 3 },
			{ "velvetstool", 7, 3, 3 },
			{ "vgrand", 11, 0, 0 },
			{ "vpianist", 13, 0, 2 },
			{ "velvetpalm", 9, 0, 0 },
			-- booths for three
			{ "vseatwarm", 0, 4, 0 },
			{ "vtable", 1, 5, 0 },
			{ "vseatwarm", 0, 8, 0 },
			{ "vtable", 1, 9, 0 },
			-- sofas face to face on the golden rugs
			{ "velvetrug", 4, 6, 0 },
			{ "velvetrug", 6, 6, 0 },
			{ "velvetrug", 4, 8, 0 },
			{ "velvetrug", 6, 8, 0 },
			{ "velvetsofa", 5, 5, 1 },
			{ "velvetcoffee", 5, 7, 1 },
			{ "velvetsofa", 5, 9, 3 },
			{ "velvetchair", 7, 7, 2 },
			{ "velvetlamp", 4, 5, 0 },
			-- little tables by the piano
			{ "velvettable", 11, 5, 0 },
			{ "velvetchair", 10, 5, 0 },
			{ "velvetchair", 12, 5, 2 },
			{ "velvettable", 11, 8, 0 },
			{ "velvetchair", 10, 8, 0 },
			{ "velvetchair", 12, 8, 2 },
			{ "velvetjuke", 0, 7, 0, 1 },
			{ "velvetcart", 9, 11, 0 },
			{ "velvetpalm", 0, 11, 0 },
			{ "velvetpalm", 13, 10, 0 },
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
			{ "playtable", 12, 4, 0 },
			{ "playstool", 12, 3, 0 },
			{ "playstool", 12, 5, 0 },
			{ "playrug", 11, 8, 0 },
			{ "playbag", 13, 8, 2 },
			{ "playbag", 13, 9, 2 },
			{ "playbench", 11, 7, 1 },
			{ "playtoken", 1, 0, 1 },
			-- more to play
			{ "playclaw", 7, 0, 1 },
			{ "playhoop", 11, 0, 1 },
			{ "playhockey", 7, 10, 1 },
			{ "playracer", 2, 11, 3 },
			{ "playracer", 4, 11, 3 },
		},
		vibe = { mood = "arcade", song = "mix:retro", fx = {} },
	},
	{
		key = "garden",
		id = "venue:garden",
		layout = {
			name = "Garden cafe",
			heightmap = map(16, 14, 99, 99, 0),
			door = { x = 0, y = 2 },
			doors = { { x = 0, y = 2, wall = "x", to = 0, kind = "lift" } },
			style = "garden",
		},
		furniture = garden,
		vibe = { mood = "garden", song = "mix:chill", fx = {} },
	},
	{
		key = "gallery",
		id = "venue:gallery",
		layout = {
			name = "Gallery",
			heightmap = map(14, 12, 99, 99, 0),
			door = { x = 0, y = 1 },
			doors = { { x = 0, y = 1, wall = "x", to = 0, kind = "lift" } },
			style = "gallery",
		},
		-- (the pictures are hung in this order: first place first)
		furniture = {
			{ "gframe", 5, 0, 1 },
			{ "gframe", 8, 0, 1 },
			{ "gframe", 2, 0, 1 },
			{ "gframe", 11, 0, 1 },
			{ "gframe", 0, 3, 0 },
			{ "gframe", 0, 9, 0 },
			-- the star of the show, behind its ropes
			{ "museumdino", 6, 5, 0 },
			{ "museumrope", 8, 5, 0 },
			{ "museumrope", 8, 6, 0 },
			{ "museumrope", 6, 7, 1 },
			{ "museumrope", 7, 7, 1 },
			-- benches that look at the pictures
			{ "museumbench", 5, 2, 3 },
			{ "museumbench", 8, 2, 3 },
			{ "museumbench", 2, 3, 2 },
			{ "museumbench", 2, 8, 2 },
			{ "museumrug", 10, 8, 0 },
			-- the small treasures
			{ "museumknight", 0, 6, 0 },
			{ "museumcase", 11, 5, 0 },
			{ "museumvase", 3, 11, 3 },
			{ "museumbust", 9, 11, 3 },
			{ "museummeteor", 13, 6, 2, 1 },
			{ "museumglobe", 4, 6, 0 },
			{ "gcat", 6, 11, 0 },
			{ "gknot", 13, 9, 0 },
			{ "gguide", 12, 2, 1 },
			{ "palm", 13, 0, 0 },
			{ "palm", 0, 11, 0 },
			{ "palm", 13, 11, 0 },
		},
		vibe = { mood = "gallery", song = "mix:classical", fx = {} },
	},
	{
		key = "cinema",
		id = "venue:cinema",
		layout = {
			name = "Cinema",
			heightmap = tiers,
			door = { x = 0, y = 2 },
			doors = { { x = 0, y = 2, wall = "x", to = 0, kind = "lift" } },
			style = "cinema",
		},
		furniture = cinema,
		vibe = { mood = "cinema", song = "mix:classical", fx = {} },
	},
	{
		key = "roof",
		id = "venue:roof",
		layout = {
			name = "Rooftop",
			heightmap = map(16, 14, 99, 99, 0),
			door = { x = 0, y = 2 },
			doors = { { x = 0, y = 2, wall = "x", to = 0, kind = "lift" } },
			style = "roof",
		},
		furniture = {
			{ "gserver", 14, 1, 1 },
			{ "gcart", 11, 1, 1 },
			{ "rgrass", 7, 0, 1 },
			{ "rgrass", 9, 0, 1 },
			{ "rhotel", 0, 5, 0 },
			{ "rgrass", 0, 7, 0 },
			{ "rgrass", 0, 9, 0 },
			-- round the fire
			{ "rbigrug", 6, 5, 0 },
			{ "rfire", 7, 6, 0 },
			{ "terracesofa", 7, 4, 1 },
			{ "terracesofa", 7, 9, 3 },
			{ "terracesofa", 5, 6, 0 },
			{ "terracesofa", 10, 6, 2 },
			{ "terracelantern", 5, 4, 0, 1 },
			{ "terracelantern", 10, 9, 0, 1 },
			{ "terracepouf", 10, 4, 0 },
			{ "terracepouf", 5, 9, 0 },
			-- long chairs with a view
			{ "rlounger", 13, 4, 0 },
			{ "rlounger", 13, 6, 0 },
			{ "rscope", 15, 8, 0 },
			{ "rlounger", 13, 10, 0 },
			{ "terracecoffee", 13, 5, 0 },
			-- a quiet corner with flowers
			{ "terracescreen", 0, 11, 0 },
			{ "terracehammock", 2, 11, 0 },
			{ "terracetree", 0, 4, 0 },
			{ "terracetree", 15, 12, 0 },
			-- lights on a string
			{ "rstring", 2, 13, 1 },
			{ "rstring", 4, 13, 1 },
			{ "rstring", 6, 13, 1 },
			{ "rstring", 8, 13, 1 },
			{ "rstring", 10, 13, 1 },
			{ "rgrass", 13, 13, 1 },
			{ "terracetable", 11, 11, 0 },
			{ "terracechair", 10, 11, 0 },
			{ "terracechair", 12, 11, 2 },
			{ "terracetable", 8, 11, 0 },
			{ "terracechair", 7, 11, 0 },
			{ "terracechair", 9, 11, 2 },
			{ "terraceparasol", 13, 8, 0 },
		},
		vibe = { mood = "rooftop", song = "mix:cafe", fx = {} },
	},
} :: { Venue }

local byId: { [string]: Venue } = {}
for _, venue in ipairs(Venues.LIST) do
	byId[venue.id] = venue
end

function Venues.get(id: any): Venue?
	return if type(id) == "string" then byId[id] else nil
end

-- Drinks and snacks. kit = Blender parts around the middle of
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
local function tub(paper: number, corn: number)
	return { { "dTubPaper", paper, "SmoothPlastic" }, { "dTubStripes", 0xfff8ec, "SmoothPlastic" }, { "dTubCorn", corn, "SmoothPlastic" } }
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
	{ id = "peach", kit = fizz(0xffb27a, 0xffd2a8, 0xff8a5a) },
	{ id = "mint", kit = fizz(0x8fe0b0, 0xc8f4d8, 0xa6d94a) },
	{ id = "mango", kit = shake(0xffb63a) },
	{ id = "tea", kit = mug(0x8fb8e0, 0xb86a34) },
	{ id = "popcorn", kit = tub(0xe03a4a, 0xffefb8), food = true },
	{ id = "caramel", kit = tub(0x8a5232, 0xe0a04a), food = true },
	{ id = "party", kit = tub(0x46b8dc, 0xff9ac0), food = true },
} :: { { id: string, kit: { { any } }, food: boolean? } }
-- Who serves what: by counter, the person behind it and the menu.
Venues.SERVE = {
	vcounter = { staff = "vserver", menu = { "strawberry", "chocolate", "rainbow", "lemon", "berry", "cocoa", "coffee" } },
	gcart = { staff = "gserver", menu = { "peach", "mint", "mango", "tea", "lemon", "strawberry", "coffee" } },
	csnack = { staff = "csnackman", menu = { "popcorn", "caramel", "party", "cola", "rainbow" } },
} :: { [string]: { staff: string, menu: { string } } }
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
