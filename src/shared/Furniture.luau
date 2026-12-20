--!strict
-- Furniture definitions.
--
-- Each piece is built from simple blocks. A block is
--   { u0, v0, z0, u1, v1, z1, color, material?, shape? }
-- where u/v are positions on the floor in tiles (0..footprint) and z is the
-- height in art pixels (1 art pixel = 0.2 studs in 3D). Blocks are given for
-- rotation 0 (the piece faces +x); other rotations are computed.
--   material: a Roblox material name ("Wood", "Fabric", "Neon", ...)
--   shape:    "cyl" (upright cylinder) or "ball"; default is a box

export type Box = { any } -- { u0, v0, z0, u1, v1, z1, color, material?, shape? }

export type Def = {
	special: string?, -- "door": opens a new room instead of standing in this one
	earn: number?, -- only comes from reaching this Hotel Level, never from the shop or a crate
	id: string,
	name: string,
	footprint: { w: number, d: number },
	rotations: { number }, -- which rotations (0-3) are allowed
	walkable: boolean, -- can avatars stand on / walk through it
	seat: boolean, -- avatars sit when they stop on it
	seatHeight: number, -- art pixels above the floor when sitting
	seatOut: boolean?, -- a round sofa: everybody looks away from its middle
	seatForward: number?, -- studs in front of the tile's middle, clear of the back cushion
	toggle: boolean, -- "Use" switches state between 0 and 1
	use: string?, -- what the Use button does: "sit", "toggle", "roll", "teleport", "vend"
	mesh: string?, -- another piece's Blender model, if not its own
	scale: Vector3?, -- stretches that model
	texture: string?, -- paints it with another picture (a name in Assets)
	hotel: boolean?, -- part of the hotel: players can't place it
	category: string?, -- which shelf of the edit drawer it is on
	top: number?, -- art pixels up to a flat top that other pieces can stand on (tables, rugs)
	step: number?, -- art pixels someone standing on it is lifted
	states: number?, -- how many looks "Use" steps through (2 when it only switches on and off)
	dance: boolean?, -- its glowing blocks change colour with the music
	bob: number?, -- blocks that start this many art pixels up (or higher) float and bob
	twinkle: boolean?, -- its glowing blocks twinkle
	clear: boolean?, -- its glass is see-through
	tint: number?, -- which part of its kit players can recolour (Furniture.TINTS)
	kit: { { any } }?, -- its Blender parts: { mesh, colour, material, "bob" | "twinkle" | "clear"?, phase?, reach? }
	useLabel: string?, -- text on the Use button
	boxes: (state: number) -> { Box },
}

local Furniture = {}

local WOOD = 0xb5733a
local WOOD_DARK = 0x7a4a24
local RED = 0xd2463c
local RED_DARK = 0x9e2f2a
local CREAM = 0xf1e3c4
local TEAL = 0x3fb8ad
local TEAL_DARK = 0x2a8a82
local YELLOW = 0xf4c542
local GREEN = 0x4caf50
local GREEN_LIGHT = 0x7ccf5a
local GREEN_DARK = 0x2e7d32
local POT = 0xc0643a
local POT_DARK = 0x9c4c2a
local SOIL = 0x4a3222
local METAL = 0x5d6470
local PURPLE = 0x7e57c2
local LILAC = 0xb39ddb
local PURPLE_DARK = 0x5e3fa3
local WHITE = 0xf7f7f2
local CYAN = 0x45e0ff
local GOLD = 0xe0b042
local PINK = 0xff5fa2
local DARK = 0x2a2230

local function legs(u0: number, v0: number, u1: number, v1: number, h: number, t: number, color: number, material: string?): { Box }
	return {
		{ u0, v0, 0, u0 + t, v0 + t, h, color, material },
		{ u1 - t, v0, 0, u1, v0 + t, h, color, material },
		{ u0, v1 - t, 0, u0 + t, v1, h, color, material },
		{ u1 - t, v1 - t, 0, u1, v1, h, color, material },
	}
end

local function concat(...: { Box }): { Box }
	local out = {}
	for _, list in ipairs({ ... }) do
		for _, b in ipairs(list) do
			table.insert(out, b)
		end
	end
	return out
end

Furniture.defs = {} :: { [string]: Def }
Furniture.order = {} :: { string } -- order shown in the furniture bar

local function add(def: Def)
	Furniture.defs[def.id] = def
	table.insert(Furniture.order, def.id)
end

add({
	id = "chair",
	category = "seats",
	name = "Red Chair",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 13,
	seatForward = 0.3,
	toggle = false,
	use = "sit",
	boxes = function()
		return concat(legs(0.2, 0.2, 0.8, 0.8, 8, 0.08, WOOD_DARK, "Wood"), {
			{ 0.18, 0.18, 8, 0.82, 0.82, 10, WOOD, "Wood" },
			{ 0.24, 0.22, 10, 0.8, 0.78, 12.5, RED, "Fabric" },
			{ 0.18, 0.18, 10, 0.28, 0.27, 31, WOOD, "Wood" },
			{ 0.18, 0.73, 10, 0.28, 0.82, 31, WOOD, "Wood" },
			{ 0.18, 0.18, 28, 0.28, 0.82, 31, WOOD, "Wood" },
			{ 0.2, 0.27, 14, 0.27, 0.73, 26, RED, "Fabric" },
		})
	end,
})

add({
	id = "sofa",
	category = "seats",
	name = "Teal Sofa",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 13,
	seatForward = 0.75,
	toggle = false,
	use = "sit",
	boxes = function()
		return concat(legs(0.12, 0.08, 0.88, 1.92, 2, 0.08, WOOD_DARK, "Wood"), {
			{ 0.08, 0.04, 2, 0.92, 1.96, 9, TEAL_DARK, "Fabric" },
			{ 0.3, 0.14, 9, 0.9, 0.98, 12.5, TEAL, "Fabric" },
			{ 0.3, 1.02, 9, 0.9, 1.86, 12.5, TEAL, "Fabric" },
			{ 0.08, 0.04, 9, 0.28, 1.96, 27, TEAL_DARK, "Fabric" },
			{ 0.28, 0.16, 12, 0.38, 0.96, 25, TEAL, "Fabric" },
			{ 0.28, 1.04, 12, 0.38, 1.84, 25, TEAL, "Fabric" },
			{ 0.08, 0.04, 9, 0.92, 0.14, 18, TEAL_DARK, "Fabric" },
			{ 0.08, 1.86, 9, 0.92, 1.96, 18, TEAL_DARK, "Fabric" },
			{ 0.36, 0.2, 12.5, 0.46, 0.46, 20, YELLOW, "Fabric" },
		})
	end,
})

add({
	id = "table",
	category = "tables",
	top = 18,
	name = "Wood Table",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return concat(legs(0.14, 0.14, 0.86, 0.86, 15, 0.09, WOOD_DARK, "Wood"), {
			{ 0.06, 0.06, 15, 0.94, 0.94, 18, WOOD, "WoodPlanks" },
		})
	end,
})

add({
	id = "lamp",
	category = "lights",
	name = "Floor Lamp",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	boxes = function(state: number)
		-- When it's on, the shade itself glows (and lights the room).
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 2, METAL, "Metal", "cyl" },
			{ 0.47, 0.47, 2, 0.53, 0.53, 36, METAL, "Metal", "cyl" },
			{ 0.22, 0.22, 34, 0.78, 0.78, 47, if state == 1 then 0xffd58a else CREAM, if state == 1 then "Neon" else "Fabric", "cyl" },
			{ 0.4, 0.4, 47, 0.6, 0.6, 48, GOLD, "Metal", "cyl" },
		}
	end,
})

add({
	id = "plant",
	category = "decor",
	name = "Potted Plant",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 9, POT, "SmoothPlastic", "cyl" },
			{ 0.27, 0.27, 8, 0.73, 0.73, 10.5, POT_DARK, "SmoothPlastic", "cyl" },
			{ 0.32, 0.32, 10, 0.68, 0.68, 10.8, SOIL, "Ground", "cyl" },
			{ 0.47, 0.47, 10, 0.53, 0.53, 18, GREEN_DARK, "Wood" },
			{ 0.22, 0.22, 15, 0.78, 0.78, 31, GREEN, "Grass", "ball" },
			{ 0.36, 0.18, 24, 0.78, 0.6, 35, GREEN_LIGHT, "Grass", "ball" },
			{ 0.18, 0.4, 22, 0.6, 0.82, 33, GREEN_DARK, "Grass", "ball" },
		}
	end,
})

add({
	id = "rug",
	category = "decor",
	top = 1.3,
	name = "Round Rug",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = true,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.1, 0.1, 0, 1.9, 1.9, 0.6, PURPLE, "Fabric", "cyl" },
			{ 0.35, 0.35, 0.6, 1.65, 1.65, 1, LILAC, "Fabric", "cyl" },
			{ 0.75, 0.75, 1, 1.25, 1.25, 1.3, PURPLE_DARK, "Fabric", "cyl" },
		}
	end,
})

add({
	id = "dice",
	category = "fun",
	name = "Lucky Dice",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "roll",
	useLabel = "Roll",
	-- state 0 = rolling (blank), 1-6 = the number on top.
	boxes = function(state: number)
		local list: { Box } = {
			{ 0.25, 0.25, 0, 0.75, 0.75, 10, WOOD, "Wood", "cyl" },
			{ 0.35, 0.35, 10, 0.65, 0.65, 16, WHITE, "SmoothPlastic" },
		}
		-- Dots on the top face, on a 3x3 grid.
		local spots = ({
			[1] = { { 2, 2 } },
			[2] = { { 1, 1 }, { 3, 3 } },
			[3] = { { 1, 1 }, { 2, 2 }, { 3, 3 } },
			[4] = { { 1, 1 }, { 1, 3 }, { 3, 1 }, { 3, 3 } },
			[5] = { { 1, 1 }, { 1, 3 }, { 2, 2 }, { 3, 1 }, { 3, 3 } },
			[6] = { { 1, 1 }, { 1, 2 }, { 1, 3 }, { 3, 1 }, { 3, 2 }, { 3, 3 } },
		})[state] or {}
		for _, spot in ipairs(spots) do
			local u = 0.35 + spot[1] * 0.075
			local v = 0.35 + spot[2] * 0.075
			table.insert(list, { u - 0.022, v - 0.022, 16, u + 0.022, v + 0.022, 16.4, if state == 1 then RED else DARK, "SmoothPlastic" })
		end
		return list
	end,
})

add({
	id = "teleporter",
	category = "fun",
	step = 2,
	name = "Teleport Booth",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = true,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "teleport",
	useLabel = "Teleport",
	-- state 1 = beaming someone (a shimmering column of light).
	boxes = function(state: number)
		local list = concat(legs(0.06, 0.06, 0.94, 0.94, 42, 0.1, METAL, "Metal"), {
			{ 0.06, 0.06, 0, 0.94, 0.94, 1.5, METAL, "DiamondPlate" },
			{ 0.18, 0.18, 1.5, 0.82, 0.82, 2, CYAN, "Neon", "cyl" },
			{ 0.06, 0.06, 42, 0.94, 0.94, 45, METAL, "Metal" },
			{ 0.2, 0.2, 40, 0.8, 0.8, 42, CYAN, "Neon" },
		})
		if state == 1 then
			table.insert(list, { 0.2, 0.2, 2, 0.8, 0.8, 40, CYAN, "ForceField", "cyl" })
		end
		return list
	end,
})

add({
	id = "jukebox",
	category = "party",
	name = "Jukebox",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	boxes = function(state: number)
		return {
			{ 0.15, 0.15, 0, 0.82, 0.85, 30, RED_DARK, "Wood" },
			{ 0.15, 0.15, 30, 0.82, 0.85, 36, GOLD, "Metal" },
			{ 0.82, 0.25, 6, 0.86, 0.75, 26, if state == 1 then PINK else DARK, if state == 1 then "Neon" else "Glass" },
			{ 0.82, 0.2, 27, 0.86, 0.8, 29, if state == 1 then CYAN else GOLD, if state == 1 then "Neon" else "Metal" },
		}
	end,
})

add({
	id = "vending",
	category = "fun",
	name = "Drink Machine",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "vend",
	useLabel = "Get drink",
	boxes = function()
		return {
			{ 0.12, 0.1, 0, 0.86, 0.9, 46, 0x2f6fd6, "SmoothPlastic" },
			{ 0.86, 0.2, 16, 0.9, 0.8, 40, 0xbfe6ff, "Glass" },
			{ 0.86, 0.3, 4, 0.9, 0.7, 10, DARK, "Metal" },
			{ 0.86, 0.15, 41, 0.9, 0.85, 45, YELLOW, "Neon" },
		}
	end,
})

-- These three are drawn from Blender models; the blocks below are their
-- icons in the furniture bar (and a stand-in if the models are missing).
add({
	id = "fireplace",
	category = "lights",
	name = "Stone Fireplace",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	boxes = function(state: number)
		return {
			{ 0.1, 0.1, 0, 0.88, 1.9, 2, 0x7a7268, "Slate" },
			{ 0.1, 0.12, 2, 0.6, 0.55, 29, 0x9c9485, "Slate" },
			{ 0.1, 1.45, 2, 0.6, 1.88, 29, 0x9c9485, "Slate" },
			{ 0.1, 0.55, 2, 0.2, 1.45, 24, DARK, "Slate" },
			{ 0.1, 0.55, 23, 0.6, 1.45, 29, 0x8d8578, "Slate" },
			{ 0.25, 0.65, 3, 0.5, 1.35, 7, WOOD_DARK, "Wood" },
			{ 0.3, 0.75, 7, 0.45, 1.25, if state == 1 then 16 else 8, if state == 1 then 0xff9a3c else WOOD_DARK, if state == 1 then "Neon" else "Wood" },
			{ 0.1, 0.05, 29, 0.74, 1.95, 32, WOOD_DARK, "Wood" },
			{ 0.1, 0.37, 32, 0.44, 1.63, 58, 0x9c9485, "Slate" },
		}
	end,
})

add({
	id = "bookshelf",
	category = "decor",
	name = "Bookshelf",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		local list: { Box } = {
			{ 0.1, 0.08, 0, 0.2, 1.92, 43, WOOD_DARK, "Wood" },
			{ 0.2, 0.08, 0, 0.55, 0.16, 43, WOOD, "Wood" },
			{ 0.2, 1.84, 0, 0.55, 1.92, 43, WOOD, "Wood" },
			{ 0.2, 0.16, 0, 0.55, 1.84, 12, WOOD, "Wood" },
			{ 0.1, 0.04, 43, 0.6, 1.96, 45, WOOD_DARK, "Wood" },
		}
		local colors = { RED, TEAL, YELLOW, CREAM, GREEN_DARK, PURPLE }
		for row = 0, 2 do
			table.insert(list, { 0.2, 0.16, 21 + row * 10, 0.55, 1.84, 22 + row * 10, WOOD, "Wood" })
			for i = 0, 5 do
				local v = 0.2 + i * 0.27
				table.insert(list, { 0.22, v, 12 + row * 10, 0.46, v + 0.25, 19 + row * 10 + (i * 5 + row) % 3, colors[(i + row * 2) % 6 + 1], "SmoothPlastic" })
			end
		end
		return list
	end,
})

add({
	id = "logbasket",
	category = "decor",
	name = "Log Basket",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.18, 0.18, 0, 0.82, 0.82, 9, 0xc8955a, "Fabric", "cyl" },
			{ 0.26, 0.28, 9, 0.46, 0.72, 12, WOOD_DARK, "Wood" },
			{ 0.52, 0.28, 9, 0.72, 0.72, 12, WOOD_DARK, "Wood" },
			{ 0.4, 0.28, 12, 0.6, 0.72, 15, WOOD, "Wood" },
		}
	end,
})

-- More pieces for players' rooms, all from simple chunky blocks.
local NAVY = 0x2c3350
local BLACK = 0x17151c
local GREY = 0x8a8f98

-- (There is no bed: rooms are lounges for having people over, not bedrooms.)

add({
	id = "beanbag",
	name = "Beanbag",
	category = "seats",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 6,
	seatForward = 0.2,
	toggle = false,
	use = "sit",
	boxes = function()
		return {
			{ 0.12, 0.12, 0, 0.88, 0.88, 6, 0xf28c38, "Fabric", "cyl" },
			{ 0.1, 0.16, 4, 0.5, 0.84, 15, 0xe07a2c, "Fabric", "ball" },
		}
	end,
})

-- Not a normal piece: put it on any edge of your room and a new, empty room
-- is made behind it (the server sells it; see actions.addRoom).
add({
	id = "door",
	name = "Door to a new room",
	category = "decor",
	special = "door",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = true,
	toggle = false,
	boxes = function()
		return {
			{ 0, 0.05, 0, 0.14, 0.95, 30, WOOD, "Wood" },
			{ 0.02, 0.15, 0, 0.16, 0.85, 27, WOOD_DARK, "Wood" },
			{ 0.14, 0.7, 13, 0.2, 0.78, 15, GOLD, "Metal" },
		}
	end,
})

add({
	id = "stool",
	name = "Counter Stool",
	category = "seats",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 15,
	seatForward = 0,
	toggle = false,
	use = "sit",
	boxes = function()
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 1.5, METAL, "Metal", "cyl" },
			{ 0.45, 0.45, 1.5, 0.55, 0.55, 12, METAL, "Metal", "cyl" },
			{ 0.26, 0.26, 12, 0.74, 0.74, 15, RED, "Fabric", "cyl" },
		}
	end,
})

add({
	id = "bar",
	name = "Juice Counter",
	category = "tables",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	top = 21,
	boxes = function()
		return {
			{ 0.2, 0.02, 0, 0.8, 1.98, 19, NAVY, "Wood" },
			{ 0.78, 0.1, 3, 0.83, 1.9, 5, PINK, "Neon" },
			{ 0.12, 0, 19, 0.9, 2, 21, WOOD, "WoodPlanks" },
		}
	end,
})

add({
	id = "sidetable",
	name = "Side Table",
	category = "tables",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	top = 12,
	boxes = function()
		return {
			{ 0.44, 0.44, 0, 0.56, 0.56, 10.5, WOOD_DARK, "Wood", "cyl" },
			{ 0.3, 0.3, 0, 0.7, 0.7, 1, WOOD_DARK, "Wood", "cyl" },
			{ 0.2, 0.2, 10.5, 0.8, 0.8, 12, WOOD, "Wood", "cyl" },
		}
	end,
})

add({
	id = "flowers",
	name = "Flower Vase",
	category = "decor",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.4, 0.4, 0, 0.6, 0.6, 6, 0x6fa8dc, "Glass", "cyl" },
			{ 0.36, 0.36, 6, 0.6, 0.6, 11, PINK, "Fabric", "ball" },
			{ 0.48, 0.44, 7, 0.68, 0.64, 11.5, YELLOW, "Fabric", "ball" },
			{ 0.4, 0.5, 8, 0.58, 0.68, 12.5, RED, "Fabric", "ball" },
		}
	end,
})

add({
	id = "tv",
	name = "Big TV",
	category = "fun",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	boxes = function(state: number)
		return {
			{ 0.2, 0.2, 0, 0.75, 1.8, 8, WOOD_DARK, "Wood" },
			{ 0.4, 0.9, 8, 0.5, 1.1, 10, BLACK, "Metal" },
			{ 0.38, 0.12, 10, 0.5, 1.88, 30, BLACK, "SmoothPlastic" },
			{ 0.5, 0.18, 11.5, 0.53, 1.82, 28.5, if state == 1 then 0x6ec6ff else 0x23262e, if state == 1 then "Neon" else "Glass" },
		}
	end,
})

add({
	id = "glowtube",
	name = "Glow Tube",
	category = "lights",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	states = 6, -- off, then five colours
	useLabel = "Colour",
	boxes = function(state: number)
		local colors = { PINK, CYAN, YELLOW, 0x9b6bff, 0x6dff8a }
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 2, BLACK, "Metal", "cyl" },
			{ 0.42, 0.42, 2, 0.58, 0.58, 40, if state == 0 then GREY else colors[state], if state == 0 then "Glass" else "Neon", "cyl" },
			{ 0.38, 0.38, 40, 0.62, 0.62, 42, BLACK, "Metal", "cyl" },
		}
	end,
})

add({
	id = "dancefloor",
	name = "Dance Floor",
	category = "party",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = true,
	seat = false,
	seatHeight = 0,
	toggle = false,
	top = 1.5,
	dance = true,
	boxes = function()
		return {
			{ 0, 0, 0, 2, 2, 0.7, BLACK, "Metal" },
			{ 0.05, 0.05, 0.7, 0.97, 0.97, 1.5, PINK, "Neon" },
			{ 1.03, 0.05, 0.7, 1.95, 0.97, 1.5, CYAN, "Neon" },
			{ 0.05, 1.03, 0.7, 0.97, 1.95, 1.5, YELLOW, "Neon" },
			{ 1.03, 1.03, 0.7, 1.95, 1.95, 1.5, 0x9b6bff, "Neon" },
		}
	end,
})

add({
	id = "speaker",
	name = "Speaker",
	category = "party",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	top = 26,
	boxes = function()
		return {
			{ 0.14, 0.14, 0, 0.84, 0.86, 26, BLACK, "Wood" },
			{ 0.84, 0.28, 3, 0.88, 0.72, 13, 0x3c3f46, "Fabric", "cyl" },
			{ 0.84, 0.36, 15.5, 0.88, 0.64, 22.5, 0x3c3f46, "Fabric", "cyl" },
			{ 0.84, 0.44, 6.5, 0.9, 0.56, 9.5, GREY, "Metal", "cyl" },
		}
	end,
})

add({
	id = "djdeck",
	name = "DJ Deck",
	category = "party",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	boxes = function(state: number)
		local on = state == 1
		return {
			{ 0.2, 0.04, 0, 0.82, 1.96, 17, NAVY, "Wood" },
			{ 0.8, 0.1, 2, 0.85, 1.9, 15, if on then 0x9b6bff else 0x3c3f46, if on then "Neon" else "SmoothPlastic" },
			{ 0.14, 0, 17, 0.88, 2, 19, BLACK, "Metal" },
			{ 0.26, 0.14, 19, 0.74, 0.62, 19.8, 0x23262e, "SmoothPlastic", "cyl" },
			{ 0.26, 1.38, 19, 0.74, 1.86, 19.8, 0x23262e, "SmoothPlastic", "cyl" },
			{ 0.44, 0.32, 19.8, 0.56, 0.44, 20.2, if on then CYAN else GREY, if on then "Neon" else "Metal", "cyl" },
			{ 0.44, 1.56, 19.8, 0.56, 1.68, 20.2, if on then PINK else GREY, if on then "Neon" else "Metal", "cyl" },
			{ 0.36, 0.8, 19, 0.7, 1.2, 20.5, GREY, "Metal" },
		}
	end,
})

add({
	id = "balloons",
	name = "Balloons",
	category = "party",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.42, 0.42, 0, 0.58, 0.58, 2.5, METAL, "Metal", "cyl" },
			{ 0.49, 0.49, 2.5, 0.51, 0.51, 24, WHITE, "SmoothPlastic" },
			{ 0.3, 0.3, 24, 0.62, 0.62, 36, RED, "SmoothPlastic", "ball" },
			{ 0.48, 0.24, 30, 0.8, 0.56, 42, YELLOW, "SmoothPlastic", "ball" },
			{ 0.2, 0.46, 32, 0.52, 0.78, 44, 0x6ec6ff, "SmoothPlastic", "ball" },
		}
	end,
})

add({
	id = "punch",
	name = "Punch Bowl",
	category = "party",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.4, 0.4, 0, 0.6, 0.6, 1.5, 0xbfe6ff, "Glass", "cyl" },
			{ 0.26, 0.26, 1.5, 0.74, 0.74, 7, 0xbfe6ff, "Glass", "cyl" },
			{ 0.3, 0.3, 5.5, 0.7, 0.7, 7.2, 0xff5f7a, "SmoothPlastic", "cyl" },
			{ 0.72, 0.6, 0, 0.84, 0.72, 3.5, RED, "SmoothPlastic", "cyl" },
			{ 0.66, 0.2, 0, 0.78, 0.32, 3.5, RED, "SmoothPlastic", "cyl" },
		}
	end,
})

-- The shelves of the edit drawer, in order.
-- The door comes first on the shelf: it is how a suite gets more rooms.
-- Showpieces: the rarest things a room can have.
add({
	id = "arcade",
	category = "fun",
	name = "Arcade Machine",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	useLabel = "Play",
	boxes = function(state: number)
		local screen = if state == 1 then PINK else CYAN
		return {
			{ 0.14, 0.12, 0, 0.86, 0.88, 22, PURPLE_DARK, "SmoothPlastic" },
			{ 0.14, 0.12, 22, 0.7, 0.88, 42, PURPLE, "SmoothPlastic" },
			{ 0.7, 0.12, 22, 0.96, 0.88, 25, DARK, "Metal" },
			{ 0.78, 0.3, 25, 0.84, 0.36, 29, RED, "Neon", "cyl" },
			{ 0.8, 0.52, 25, 0.88, 0.6, 26.5, YELLOW, "Neon", "cyl" },
			{ 0.8, 0.66, 25, 0.88, 0.74, 26.5, CYAN, "Neon", "cyl" },
			{ 0.7, 0.2, 27, 0.73, 0.8, 40, screen, "Neon" },
			{ 0.14, 0.12, 42, 0.8, 0.88, 50, PURPLE_DARK, "SmoothPlastic" },
			{ 0.8, 0.18, 43, 0.83, 0.82, 49, YELLOW, "Neon" },
			{ 0.12, 0.1, 0, 0.88, 0.14, 50, GOLD, "Metal" },
			{ 0.12, 0.86, 0, 0.88, 0.9, 50, GOLD, "Metal" },
		}
	end,
})

add({
	id = "throne",
	category = "seats",
	name = "Royal Throne",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 15,
	seatForward = 0.3,
	toggle = false,
	use = "sit",
	boxes = function()
		return {
			{ 0.1, 0.1, 0, 0.9, 0.9, 3, GOLD, "Metal" },
			{ 0.16, 0.16, 3, 0.84, 0.84, 11, 0x8e1c2c, "Fabric" },
			{ 0.26, 0.2, 11, 0.84, 0.8, 14.5, RED, "Fabric" },
			{ 0.14, 0.14, 11, 0.28, 0.86, 44, GOLD, "Metal" },
			{ 0.26, 0.24, 16, 0.3, 0.76, 40, RED, "Fabric" },
			{ 0.28, 0.1, 11, 0.8, 0.2, 22, GOLD, "Metal" },
			{ 0.28, 0.8, 11, 0.8, 0.9, 22, GOLD, "Metal" },
			{ 0.72, 0.09, 22, 0.82, 0.21, 25, CYAN, "Neon", "ball" },
			{ 0.72, 0.79, 22, 0.82, 0.91, 25, CYAN, "Neon", "ball" },
			{ 0.14, 0.14, 44, 0.28, 0.26, 52, GOLD, "Metal" },
			{ 0.14, 0.44, 44, 0.28, 0.56, 56, GOLD, "Metal" },
			{ 0.14, 0.74, 44, 0.28, 0.86, 52, GOLD, "Metal" },
			{ 0.16, 0.45, 56, 0.26, 0.55, 60, PINK, "Neon", "ball" },
		}
	end,
})

-- A present the hotel leaves in the lobby now and then (never in a bag).
add({
	id = "giftbox",
	category = "fun",
	name = "Hotel Gift",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "gift",
	useLabel = "Open",
	boxes = function()
		return {
			{ 0.18, 0.18, 0, 0.82, 0.82, 9, RED, "SmoothPlastic" },
			{ 0.14, 0.14, 9, 0.86, 0.86, 12, RED_DARK, "SmoothPlastic" },
			{ 0.43, 0.14, 0, 0.57, 0.86, 12.4, 0xf2c14e, "SmoothPlastic" },
			{ 0.14, 0.43, 0, 0.86, 0.57, 12.4, 0xf2c14e, "SmoothPlastic" },
			{ 0.3, 0.42, 12.4, 0.5, 0.58, 15.5, 0xf2c14e, "SmoothPlastic" },
			{ 0.5, 0.42, 12.4, 0.7, 0.58, 15.5, 0xf2c14e, "SmoothPlastic" },
			{ 0.36, 0.36, 12, 0.64, 0.64, 13.5, 0xffe9a8, "Neon" },
		}
	end,
})

-- Three in a row, for two (or one against the hotel). The pieces on the
-- board are its state: nine cells, each 0 (empty), 1 (red) or 2 (blue),
-- written as one number in base 3.
add({
	id = "gametable",
	category = "fun",
	name = "Game Table",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "play",
	useLabel = "Play",
	boxes = function(state: number)
		local list: { Box } = {
			{ 0.7, 0.7, 0, 1.3, 1.3, 2, WOOD_DARK, "Wood", "cyl" },
			{ 0.88, 0.88, 2, 1.12, 1.12, 12, WOOD_DARK, "Wood", "cyl" },
			{ 0.2, 0.2, 12, 1.8, 1.8, 15, WOOD, "Wood" },
			{ 0.32, 0.32, 15, 1.68, 1.68, 15.6, CREAM, "SmoothPlastic" },
			-- the lines of the board
			{ 0.76, 0.32, 15.6, 0.8, 1.68, 16, DARK, "SmoothPlastic" },
			{ 1.2, 0.32, 15.6, 1.24, 1.68, 16, DARK, "SmoothPlastic" },
			{ 0.32, 0.76, 15.6, 1.68, 0.8, 16, DARK, "SmoothPlastic" },
			{ 0.32, 1.2, 15.6, 1.68, 1.24, 16, DARK, "SmoothPlastic" },
		}
		for cell = 0, 8 do
			local piece = state // 3 ^ cell % 3
			local u, v = 0.34 + (cell % 3) * 0.44, 0.34 + (cell // 3) * 0.44
			if piece == 1 then
				table.insert(list, { u + 0.08, v + 0.08, 16, u + 0.34, v + 0.34, 21, RED, "SmoothPlastic" })
			elseif piece == 2 then
				table.insert(list, { u + 0.06, v + 0.06, 16, u + 0.36, v + 0.36, 20, 0x3f8cff, "SmoothPlastic", "cyl" })
			end
		end
		return list
	end,
})

-- Rewards: these only come from reaching a Hotel Level (shared/Levels).
add({
	id = "welcomemat",
	earn = 2,
	category = "decor",
	top = 0.8,
	name = "Welcome Mat",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1 },
	walkable = true,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.08, 0.16, 0, 0.92, 0.84, 0.5, WOOD_DARK, "Fabric" },
			{ 0.14, 0.22, 0.5, 0.86, 0.78, 0.8, RED, "Fabric" },
			{ 0.3, 0.38, 0.8, 0.7, 0.62, 0.9, GOLD, "Fabric" },
		}
	end,
})

local function trophy(id: string, level: number, name: string, metal: number, base: number, gem: number?)
	add({
		id = id,
		earn = level,
		category = "decor",
		name = name,
		footprint = { w = 1, d = 1 },
		rotations = { 0, 1, 2, 3 },
		walkable = false,
		seat = false,
		seatHeight = 0,
		toggle = false,
		boxes = function()
			local boxes: { Box } = {
				{ 0.24, 0.24, 0, 0.76, 0.76, 4, base, "Wood" },
				{ 0.3, 0.3, 4, 0.7, 0.7, 6, DARK, "SmoothPlastic" },
				{ 0.44, 0.44, 6, 0.56, 0.56, 13, metal, "Metal", "cyl" },
				{ 0.28, 0.28, 13, 0.72, 0.72, 15, metal, "Metal", "cyl" },
				{ 0.26, 0.26, 15, 0.74, 0.74, 26, metal, "Metal", "cyl" },
				{ 0.46, 0.12, 17, 0.54, 0.28, 24, metal, "Metal" },
				{ 0.46, 0.72, 17, 0.54, 0.88, 24, metal, "Metal" },
			}
			if gem then
				table.insert(boxes, { 0.4, 0.4, 26, 0.6, 0.6, 31, gem, "Neon", "ball" })
			end
			return boxes
		end,
	})
end
trophy("trophy1", 4, "Bronze Trophy", 0xb8743a, WOOD_DARK)

add({
	id = "luggage",
	earn = 7,
	category = "decor",
	name = "Luggage Cart",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.12, 0.14, 2, 0.88, 0.86, 4, RED_DARK, "Fabric" },
			{ 0.16, 0.2, 0, 0.26, 0.3, 2, DARK, "SmoothPlastic", "cyl" },
			{ 0.74, 0.2, 0, 0.84, 0.3, 2, DARK, "SmoothPlastic", "cyl" },
			{ 0.16, 0.7, 0, 0.26, 0.8, 2, DARK, "SmoothPlastic", "cyl" },
			{ 0.74, 0.7, 0, 0.84, 0.8, 2, DARK, "SmoothPlastic", "cyl" },
			{ 0.12, 0.14, 4, 0.18, 0.2, 40, GOLD, "Metal" },
			{ 0.12, 0.8, 4, 0.18, 0.86, 40, GOLD, "Metal" },
			{ 0.82, 0.14, 4, 0.88, 0.2, 40, GOLD, "Metal" },
			{ 0.82, 0.8, 4, 0.88, 0.86, 40, GOLD, "Metal" },
			{ 0.12, 0.14, 40, 0.88, 0.86, 42, GOLD, "Metal" },
			{ 0.2, 0.2, 4, 0.8, 0.56, 14, WOOD, "Fabric" },
			{ 0.26, 0.6, 4, 0.76, 0.8, 12, TEAL, "Fabric" },
			{ 0.28, 0.24, 14, 0.72, 0.52, 21, PURPLE, "Fabric" },
		}
	end,
})

trophy("trophy2", 10, "Silver Trophy", 0xc9d0da, DARK)

add({
	id = "hotelsign",
	earn = 14,
	category = "lights",
	name = "Neon Hotel Sign",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	use = "toggle",
	states = 2,
	boxes = function(state: number)
		local glow = if state == 1 then CYAN else PINK
		return {
			{ 0.3, 0.2, 0, 0.7, 1.8, 2, DARK, "Metal" },
			{ 0.44, 0.3, 2, 0.56, 0.42, 16, METAL, "Metal" },
			{ 0.44, 1.58, 2, 0.56, 1.7, 16, METAL, "Metal" },
			{ 0.4, 0.1, 16, 0.6, 1.9, 36, DARK, "SmoothPlastic" },
			{ 0.6, 0.2, 20, 0.63, 0.32, 32, glow, "Neon" },
			{ 0.6, 0.44, 20, 0.63, 0.56, 32, glow, "Neon" },
			{ 0.6, 0.32, 25, 0.63, 0.44, 27, glow, "Neon" },
			{ 0.6, 0.7, 20, 0.63, 1.0, 32, YELLOW, "Neon", "cyl" },
			{ 0.6, 1.14, 30, 0.63, 1.5, 32, glow, "Neon" },
			{ 0.6, 1.26, 20, 0.63, 1.38, 30, glow, "Neon" },
			{ 0.6, 1.64, 20, 0.63, 1.76, 32, glow, "Neon" },
			{ 0.6, 1.64, 20, 0.63, 1.86, 22, glow, "Neon" },
		}
	end,
})

trophy("trophy3", 18, "Gold Trophy", GOLD, 0x8e1c2c, CYAN)

add({
	id = "fountain",
	earn = 24,
	category = "decor",
	name = "Lobby Fountain",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.1, 0.1, 0, 1.9, 1.9, 5, 0xd9cfc0, "Marble", "cyl" },
			{ 0.22, 0.22, 5, 1.78, 1.78, 6, 0x7fd8e6, "Glass", "cyl" },
			{ 0.82, 0.82, 5, 1.18, 1.18, 16, 0xd9cfc0, "Marble", "cyl" },
			{ 0.56, 0.56, 16, 1.44, 1.44, 19, 0xd9cfc0, "Marble", "cyl" },
			{ 0.64, 0.64, 19, 1.36, 1.36, 20, 0x7fd8e6, "Glass", "cyl" },
			{ 0.9, 0.9, 19, 1.1, 1.1, 27, 0xd9cfc0, "Marble", "cyl" },
			{ 0.88, 0.88, 27, 1.12, 1.12, 31, GOLD, "Metal", "ball" },
		}
	end,
})


----------------------------------------------------------------------------
-- The top of the catalogue: Legendary, Exotic and Mythic pieces. Each one
-- moves a little by itself, and World3D.dress gives it an aura on top.
----------------------------------------------------------------------------

local function showpiece(def: any)
	def.category = def.category or "decor"
	def.rotations = def.rotations or { 0, 1, 2, 3 }
	def.walkable = false
	def.seat = false
	def.seatHeight = 0
	def.toggle = false
	add(def)
end

-- Legendary: a golden harp whose strings shimmer.
showpiece({
	id = "harp",
	kit = {
		{ "harpGold", GOLD, "Metal" }, { "harpStrings", 0xfff3c4, "Neon", "twinkle" }, { "harpGem", CYAN, "Neon", "twinkle" },
	},
	name = "Golden Harp",
	footprint = { w = 1, d = 1 },
	twinkle = true,
	boxes = function()
		local list: { Box } = {
			{ 0.2, 0.3, 0, 0.84, 0.7, 3, GOLD, "Metal" },
			{ 0.72, 0.43, 3, 0.84, 0.57, 48, GOLD, "Metal", "cyl" },
			{ 0.2, 0.4, 3, 0.36, 0.6, 16, GOLD, "Metal" },
			{ 0.24, 0.42, 16, 0.38, 0.58, 28, GOLD, "Metal" },
			{ 0.28, 0.44, 28, 0.4, 0.56, 40, GOLD, "Metal" },
			{ 0.28, 0.44, 40, 0.84, 0.56, 45, GOLD, "Metal" },
			{ 0.7, 0.41, 48, 0.86, 0.59, 54, CYAN, "Neon", "ball" },
			{ 0.2, 0.42, 16, 0.26, 0.58, 20, 0x8e1c2c, "Fabric" },
		}
		for i = 0, 4 do
			local u = 0.42 + i * 0.06
			table.insert(list, { u, 0.49, 3, u + 0.012, 0.51, 40, 0xfff3c4, "Neon" })
		end
		return list
	end,
})

-- Legendary: a brass telescope pointed at a small star.
showpiece({
	id = "telescope",
	kit = {
		{ "teleDark", BLACK, "Metal" }, { "teleTube", NAVY, "Metal" }, { "teleGold", GOLD, "Metal" }, { "teleLens", CYAN, "Neon" }, { "teleStar", 0xfff3c4, "Neon", "bob", 0, 2 },
	},
	name = "Stargazer Telescope",
	footprint = { w = 1, d = 1 },
	bob = 44,
	boxes = function()
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 2, BLACK, "Metal", "cyl" },
			{ 0.46, 0.46, 2, 0.54, 0.54, 28, GOLD, "Metal", "cyl" },
			{ 0.42, 0.42, 28, 0.58, 0.58, 31, BLACK, "Metal" },
			{ 0.12, 0.42, 31, 0.5, 0.58, 39, NAVY, "Metal" },
			{ 0.5, 0.4, 30, 0.86, 0.6, 40, NAVY, "Metal" },
			{ 0.46, 0.39, 29.5, 0.52, 0.61, 40.5, GOLD, "Metal" },
			{ 0.82, 0.39, 29.5, 0.88, 0.61, 40.5, GOLD, "Metal" },
			{ 0.88, 0.42, 31.5, 0.9, 0.58, 38.5, CYAN, "Neon" },
			{ 0.08, 0.45, 33, 0.12, 0.55, 37, GOLD, "Metal" },
			{ 0.8, 0.44, 48, 0.92, 0.56, 54, 0xfff3c4, "Neon", "ball" },
		}
	end,
})

-- Legendary: a standing lamp hung with crystals.
showpiece({
	id = "crystallamp",
	kit = {
		{ "clampGold", GOLD, "Metal" }, { "clampGlow", 0xfff3c4, "Neon", "twinkle" }, { "clampCrystalA", 0x2fb8e6, "Neon", "twinkle" }, { "clampCrystalB", 0x8a6cf0, "Glass" },
	},
	name = "Crystal Lamp",
	category = "lights",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	twinkle = true,
	boxes = function()
		local list: { Box } = {
			{ 0.3, 0.3, 0, 0.7, 0.7, 3, GOLD, "Metal", "cyl" },
			{ 0.46, 0.46, 3, 0.54, 0.54, 46, GOLD, "Metal", "cyl" },
			{ 0.2, 0.2, 46, 0.8, 0.8, 49, GOLD, "Metal", "cyl" },
			{ 0.4, 0.4, 49, 0.6, 0.6, 55, 0xfff3c4, "Neon", "ball" },
		}
		for i = 0, 5 do
			local a = i * math.pi / 3
			local u, v = 0.5 + math.cos(a) * 0.25, 0.5 + math.sin(a) * 0.25
			local drop = if i % 2 == 0 then 34 else 38
			table.insert(list, { u - 0.045, v - 0.045, drop, u + 0.045, v + 0.045, 46, if i % 2 == 0 then 0x2fb8e6 else 0x8a6cf0, if i % 2 == 0 then "Neon" else "Glass" })
		end
		return list
	end,
})

-- Exotic: a long fish tank; the fish drift about.
showpiece({
	id = "aquarium",
	kit = {
		{ "aquaBase", NAVY, "Wood" }, { "aquaTrim", GOLD, "Metal" }, { "aquaSand", 0xf1e3c4, "Sand" }, { "aquaRock", 0x8a8f98, "Slate" }, { "aquaPlant", 0x3fa96a, "SmoothPlastic" },
		{ "aquaFishA", 0xff8a3c, "Neon", "bob", 0, 4 }, { "aquaFishB", PINK, "Neon", "bob", 1.7, 4 }, { "aquaFishC", YELLOW, "Neon", "bob", 3.1, 4 }, { "aquaFishD", CYAN, "Neon", "bob", 4.6, 4 },
		{ "aquaGlass", 0x7fd8f0, "Glass", "clear" },
	},
	name = "Grand Aquarium",
	footprint = { w = 1, d = 2 },
	clear = true,
	bob = 17,
	boxes = function()
		return {
			{ 0.16, 0.06, 0, 0.84, 1.94, 11, NAVY, "Wood" },
			{ 0.14, 0.04, 11, 0.86, 1.96, 12.5, GOLD, "Metal" },
			{ 0.22, 0.12, 12.5, 0.78, 1.88, 14, 0xf1e3c4, "Sand" },
			{ 0.3, 0.3, 14, 0.42, 0.42, 15.5, 0x8a8f98, "Slate" },
			{ 0.56, 1.4, 14, 0.7, 1.56, 16, 0x8a8f98, "Slate" },
			{ 0.2, 0.1, 12.5, 0.8, 1.9, 36, 0x7fd8f0, "Glass" },
			{ 0.14, 0.04, 36, 0.86, 1.96, 39, NAVY, "Wood" },
			{ 0.4, 0.34, 20, 0.5, 0.52, 24, 0xff8a3c, "Neon" },
			{ 0.52, 0.9, 26, 0.62, 1.06, 30, PINK, "Neon" },
			{ 0.36, 1.34, 18, 0.46, 1.52, 22, YELLOW, "Neon" },
			{ 0.56, 1.6, 28, 0.64, 1.72, 31, CYAN, "Neon" },
			{ 0.46, 0.66, 17, 0.52, 0.76, 19, 0xff8a3c, "Neon" },
		}
	end,
})

-- Exotic: a tree grown from crystal.
showpiece({
	id = "crystaltree",
	kit = {
		{ "ctreeBase", 0xe8dcc6, "Marble" }, { "ctreeTrunk", 0x5a6a9c, "Metal" }, { "ctreeCrystalA", 0x2fb8e6, "Neon", "twinkle" }, { "ctreeCrystalB", 0x8a6cf0, "Glass" },
		{ "ctreeCrystalC", 0xe85aa8, "Neon", "twinkle" }, { "ctreeCrystalD", 0x3fc79a, "Glass" },
	},
	name = "Crystal Tree",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	twinkle = true,
	boxes = function()
		local list: { Box } = {
			{ 0.26, 0.26, 0, 0.74, 0.74, 4, 0xe8dcc6, "Marble", "cyl" },
			{ 0.43, 0.43, 4, 0.57, 0.57, 30, 0x5a6a9c, "Metal", "cyl" },
			{ 0.3, 0.46, 22, 0.7, 0.54, 25, 0x5a6a9c, "Metal" },
			{ 0.46, 0.3, 28, 0.54, 0.7, 31, 0x5a6a9c, "Metal" },
		}
		local colors = { 0x2fb8e6, 0x8a6cf0, 0xe85aa8, 0x3fc79a }
		for i = 0, 7 do
			local a = i * math.pi / 4
			local r = if i % 2 == 0 then 0.28 else 0.18
			local u, v = 0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r
			local low = if i % 2 == 0 then 26 else 34
			table.insert(list, { u - 0.07, v - 0.07, low, u + 0.07, v + 0.07, low + 12, colors[i % 4 + 1], if i % 2 == 0 then "Neon" else "Glass" })
		end
		table.insert(list, { 0.41, 0.41, 40, 0.59, 0.59, 54, 0x2fb8e6, "Glass" })
		table.insert(list, { 0.45, 0.45, 54, 0.55, 0.55, 60, 0x8a6cf0, "Neon" })
		return list
	end,
})

-- Mythic: a small hot-air balloon that tugs at its rope.
showpiece({
	id = "skyballoon",
	kit = {
		{ "balloonBase", 0xd8c29a, "Fabric" }, { "balloonRope", CREAM, "Fabric" }, { "balloonBasket", WOOD, "Wood", "bob", 0, 2 }, { "balloonLines", CREAM, "Fabric", "bob", 0, 2 },
		{ "balloonGold", GOLD, "Metal", "bob", 0, 2 }, { "balloonFlame", 0xffb347, "Neon", "bob", 0, 2 }, { "balloonClothA", RED, "Fabric", "bob", 0, 2 }, { "balloonClothB", CREAM, "Fabric", "bob", 0, 2 },
	},
	name = "Sky Balloon",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	bob = 26,
	boxes = function()
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 2, GOLD, "Metal", "cyl" },
			{ 0.485, 0.485, 2, 0.515, 0.515, 26, CREAM, "Fabric" },
			{ 0.36, 0.36, 26, 0.64, 0.64, 33, WOOD, "Wood" },
			{ 0.34, 0.34, 33, 0.66, 0.66, 34.5, GOLD, "Metal" },
			{ 0.44, 0.44, 35, 0.56, 0.56, 39, 0xffb347, "Neon", "ball" },
			{ 0.38, 0.38, 34.5, 0.4, 0.4, 42, CREAM, "Fabric" },
			{ 0.6, 0.6, 34.5, 0.62, 0.62, 42, CREAM, "Fabric" },
			{ 0.38, 0.6, 34.5, 0.4, 0.62, 42, CREAM, "Fabric" },
			{ 0.6, 0.38, 34.5, 0.62, 0.4, 42, CREAM, "Fabric" },
			{ 0.14, 0.14, 40, 0.86, 0.86, 64, RED, "Fabric", "ball" },
			{ 0.12, 0.12, 50, 0.88, 0.88, 54, GOLD, "Metal", "cyl" },
			{ 0.42, 0.42, 63, 0.58, 0.58, 67, GOLD, "Metal", "ball" },
		}
	end,
})

-- Mythic: a little galaxy held above a marble stand.
showpiece({
	id = "galaxyorb",
	kit = {
		{ "orbStand", 0xe8dcc6, "Marble" }, { "orbGold", GOLD, "Metal" }, { "orbCore", 0x3a2a78, "Neon", "bob", 0, 1.5 }, { "orbArmA", 0xff8fd8, "Neon", "bob", 0, 1.5 },
		{ "orbArmB", CYAN, "Neon", "bob", 0, 1.5 }, { "orbStars", 0xfff3c4, "Neon", "twinkle" },
	},
	name = "Galaxy Orb",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	bob = 22,
	twinkle = true,
	boxes = function()
		return {
			{ 0.24, 0.24, 0, 0.76, 0.76, 4, 0xe8dcc6, "Marble", "cyl" },
			{ 0.34, 0.34, 4, 0.66, 0.66, 14, 0xe8dcc6, "Marble", "cyl" },
			{ 0.28, 0.28, 14, 0.72, 0.72, 17, GOLD, "Metal", "cyl" },
			{ 0.3, 0.3, 24, 0.7, 0.7, 38, 0x3a2a78, "Neon", "ball" },
			{ 0.4, 0.4, 27.5, 0.6, 0.6, 34.5, 0xff8fd8, "Neon", "ball" },
			{ 0.14, 0.14, 30, 0.86, 0.86, 31.2, CYAN, "Neon", "cyl" },
			{ 0.2, 0.74, 36, 0.27, 0.81, 38.5, 0xfff3c4, "Neon", "ball" },
			{ 0.76, 0.22, 25, 0.82, 0.28, 27, 0xfff3c4, "Neon", "ball" },
			{ 0.7, 0.72, 40, 0.75, 0.77, 42, 0xfff3c4, "Neon", "ball" },
		}
	end,
})

-- The prize for a full Hotel Passport (shared/Passport): each row of windows
-- is one public floor. `earn` 0 = not from a level, and never sold.
showpiece({
	id = "littlehotel",
	earn = 0,
	kit = {
		{ "lhotelBase", WOOD_DARK, "Wood" }, { "lhotelBrick", 0x8a3226, "SmoothPlastic" }, { "lhotelTrim", 0xf0e2c8, "SmoothPlastic" }, { "lhotelGold", GOLD, "Metal" },
		{ "lhotelFlag", 0x2fa39a, "Fabric" }, { "lhotelSignBack", 0x2a1c20, "SmoothPlastic" }, { "lhotelSign", 0xe09a1c, "Neon", "twinkle" }, { "lhotelDoor", 0xd8a850, "Neon" },
		{ "lhotelRow1", 0xd0307f, "Neon" }, { "lhotelRow2", 0x2fa858, "Neon" }, { "lhotelRow3", 0x6a3fd0, "Neon" }, { "lhotelRow4", 0xd89a1c, "Neon" },
		{ "lhotelRow5", 0xc9b48a, "Neon" }, { "lhotelRow6", 0xc93a2c, "Neon" }, { "lhotelRow7", 0x2a86c8, "Neon" },
	},
	name = "Little Hotel",
	footprint = { w = 1, d = 1 },
	twinkle = true,
	boxes = function()
		return { { 0.2, 0.2, 0, 0.8, 0.8, 37, 0xb04a3c, "Brick" } }
	end,
})

-- Legendary: a tall clock in night blue whose pendulum never stops.
showpiece({
	id = "starclock",
	kit = {
		{ "sclockCase", 0x1e2748, "Wood" }, { "sclockGold", GOLD, "Metal" }, { "sclockFace", 0xfff3c4, "Neon" }, { "sclockHands", 0x1a1a22, "SmoothPlastic" },
		{ "sclockGlass", 0xbfe6ff, "Glass", "clear" }, { "sclockPendulum", GOLD, "Metal", "swing" }, { "sclockStars", 0xfff3c4, "Neon", "twinkle" },
	},
	name = "Starlight Clock",
	footprint = { w = 1, d = 1 },
	twinkle = true,
	boxes = function()
		return { { 0.22, 0.24, 0, 0.78, 0.76, 44, 0x1e2748, "Wood" } }
	end,
})

-- Exotic: a small cloud that rains on its own little garden.
showpiece({
	id = "raincloud",
	kit = {
		{ "rcloudPot", 0xe8dcc6, "Marble" }, { "rcloudGrass", 0x4faa55, "Grass" }, { "rcloudFlowers", 0xff8fb8, "SmoothPlastic" }, { "rcloudCentres", 0xf4c542, "SmoothPlastic" },
		{ "rcloudBowA", 0xff5a5a, "Neon" }, { "rcloudBowB", 0xffd84a, "Neon" }, { "rcloudBowC", 0x5ab4ff, "Neon" }, { "rcloudCloud", 0xf4f7fb, "SmoothPlastic", "bob", 0, 1.6 },
	},
	name = "Pocket Rain Cloud",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1 },
	bob = 22,
	boxes = function()
		return { { 0.12, 0.12, 0, 0.88, 0.88, 5, 0xe8dcc6, "Marble", "cyl" }, { 0.2, 0.2, 23, 0.8, 0.8, 32, 0xf4f7fb, "SmoothPlastic", "ball" } }
	end,
})

-- Mythic: an egg in a nest of hot coals, with light in its cracks.
showpiece({
	id = "emberegg",
	kit = {
		{ "deggNest", 0x3a3038, "Slate" }, { "deggCoals", 0xff7a2a, "Neon", "twinkle" }, { "deggShell", 0x4a0c14, "SmoothPlastic", "bob", 0, 0.5 },
		{ "deggScales", 0xa81c2a, "Metal", "bob", 0, 0.5 }, { "deggCracks", 0xffc24a, "Neon", "bob", 0, 0.5 },
	},
	name = "Ember Egg",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	bob = 3,
	twinkle = true,
	boxes = function()
		return { { 0.14, 0.14, 0, 0.86, 0.86, 4, 0x3a3038, "Slate", "cyl" }, { 0.22, 0.22, 4, 0.78, 0.78, 20, 0x7a1420, "SmoothPlastic", "ball" } }
	end,
})

table.remove(Furniture.order, table.find(Furniture.order, "door") :: number)
table.insert(Furniture.order, 1, "door")

Furniture.CATEGORIES = { "seats", "tables", "decor", "lights", "party", "fun" }

-- How tall a piece is, in art pixels (to keep stacks under the ceiling).
local heights: { [string]: number } = {}
function Furniture.height(def: Def): number
	local h = heights[def.id]
	if not h then
		h = 0
		for _, b in ipairs(def.boxes(0)) do
			h = math.max(h, b[6])
		end
		heights[def.id] = h
	end
	return h
end

-- Width and depth (in tiles) of a piece at a rotation.
function Furniture.footprint(def: Def, rot: number): (number, number)
	if rot % 2 == 1 then
		return def.footprint.d, def.footprint.w
	end
	return def.footprint.w, def.footprint.d
end

-- Pieces that belong to the hotel itself: not in the bar, and players can't
-- place them.
local MARBLE = 0xe8dcc6
local function addHotel(def: Def)
	def.hotel = true
	Furniture.defs[def.id] = def
end

addHotel({
	id = "desk",
	name = "Reception",
	footprint = { w = 1, d = 4 },
	rotations = { 0, 1 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "talk",
	boxes = function()
		local list: { Box } = {
			{ 0.2, 0, 0, 0.85, 4, 2, 0x3a2016, "Wood" },
			{ 0.25, 0, 2, 0.8, 4, 19, 0x5c3220, "Wood" },
			{ 0.1, 0, 19, 0.95, 4, 21, MARBLE, "Marble" },
			{ 0.8, 0.1, 17.5, 0.86, 3.9, 18.5, GOLD, "Metal" },
			{ 0.8, 0.1, 2, 0.86, 3.9, 3, GOLD, "Metal" },
			-- the bell
			{ 0.55, 1.9, 21, 0.75, 2.1, 21.6, WOOD_DARK, "Wood", "cyl" },
			{ 0.57, 1.92, 21.3, 0.73, 2.08, 23, GOLD, "Metal", "ball" },
			-- the guest book
			{ 0.4, 2.7, 21, 0.75, 3.2, 21.5, RED_DARK, "Fabric" },
			{ 0.43, 2.73, 21.5, 0.72, 3.17, 21.9, CREAM, "SmoothPlastic" },
			-- a lamp with a green shade
			{ 0.4, 0.5, 21, 0.6, 0.7, 21.6, GOLD, "Metal", "cyl" },
			{ 0.48, 0.58, 21.6, 0.52, 0.62, 26, GOLD, "Metal", "cyl" },
			{ 0.35, 0.35, 26, 0.65, 0.85, 28, 0x3f8f63, "Glass" },
		}
		for i = 0, 3 do -- panels on the front
			table.insert(list, { 0.8, i + 0.2, 5, 0.84, i + 0.8, 15.5, 0x7a4428, "Wood" })
			table.insert(list, { 0.84, i + 0.4, 9, 0.87, i + 0.6, 12, GOLD, "Metal" })
		end
		return list
	end,
})

addHotel({
	id = "board",
	name = "Notice Board",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "read",
	boxes = function()
		return {
			{ 0.15, 0.15, 0, 0.35, 0.3, 36, WOOD_DARK, "Wood" },
			{ 0.15, 1.7, 0, 0.35, 1.85, 36, WOOD_DARK, "Wood" },
			{ 0.1, 0.1, 12, 0.3, 1.9, 37, WOOD, "Wood" },
			{ 0.3, 0.2, 13.5, 0.34, 1.8, 35, 0xc79a62, "Fabric" },
			{ 0.05, 0, 37, 0.45, 2, 39, WOOD_DARK, "Wood" },
			{ 0.34, 0.3, 23, 0.36, 0.75, 33, CREAM, "SmoothPlastic" },
			{ 0.34, 0.9, 25, 0.36, 1.35, 34, YELLOW, "SmoothPlastic" },
			{ 0.34, 1.45, 22, 0.36, 1.72, 30, TEAL, "SmoothPlastic" },
			{ 0.34, 0.85, 15, 0.36, 1.2, 22.5, PINK, "SmoothPlastic" },
			{ 0.34, 0.35, 15, 0.36, 0.7, 21, WHITE, "SmoothPlastic" },
			{ 0.36, 0.5, 31.5, 0.39, 0.55, 32.5, RED, "SmoothPlastic" },
			{ 0.36, 1.1, 32.5, 0.39, 1.15, 33.5, RED, "SmoothPlastic" },
		}
	end,
})

-- (Its own id: "fountain" is the one players earn at Hotel Level 24.)
addHotel({
	id = "lobbyfountain",
	name = "Wishing Fountain",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "wish",
	useLabel = "Make a wish",
	boxes = function()
		return {
			{ 0.05, 0.05, 0, 1.95, 1.95, 2, MARBLE, "Marble", "cyl" },
			{ 0.12, 0.12, 2, 1.88, 1.88, 8, 0xd8c8ac, "Marble", "cyl" },
			{ 0.06, 0.06, 8, 1.94, 1.94, 10, MARBLE, "Marble", "cyl" },
			{ 0.2, 0.2, 9, 1.8, 1.8, 10.4, 0x5cc4dc, "Glass", "cyl" },
			{ 0.85, 0.85, 10, 1.15, 1.15, 21, 0xd8c8ac, "Marble", "cyl" },
			{ 0.55, 0.55, 20, 1.45, 1.45, 22.5, MARBLE, "Marble", "cyl" },
			{ 0.62, 0.62, 22, 1.38, 1.38, 23, 0x7fd8ea, "Glass", "cyl" },
			{ 0.92, 0.92, 22.5, 1.08, 1.08, 28, MARBLE, "Marble", "cyl" },
			{ 0.86, 0.86, 28, 1.14, 1.14, 33, GOLD, "Metal", "ball" },
		}
	end,
})

-- The same pieces in the lobby's own colours and sizes.
local function variant(id: string, of: string, name: string, changes: { [string]: any })
	local def = table.clone(Furniture.defs[of])
	def.id, def.name, def.mesh = id, name, of
	for key, value in pairs(changes) do
		(def :: any)[key] = value
	end
	addHotel(def)
end
variant("sofaLeather", "sofa", "Leather Sofa", { texture = "sofaLeather" })
variant("sofaRose", "sofa", "Velvet Sofa", { texture = "sofaRose" })
variant("sofaOlive", "sofa", "Olive Sofa", { texture = "sofaOlive" })
variant("chairMustard", "chair", "Mustard Chair", { texture = "chairMustard" })
variant("chairGreen", "chair", "Green Chair", { texture = "chairGreen" })
variant("tableDark", "table", "Dark Table", { texture = "tableDark" })
variant("shelfDark", "bookshelf", "Library Shelf", { texture = "bookshelfDark", scale = Vector3.new(1.1, 1.2, 1) })
variant("palm", "plant", "Palm", { scale = Vector3.new(1.5, 1.75, 1.5) })
variant("hearth", "fireplace", "Grand Fireplace", { footprint = { w = 2, d = 3 }, scale = Vector3.new(1.5, 1.5, 1.5) })

addHotel({
	id = "coffee",
	top = 10,
	name = "Coffee Table",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return concat(legs(0.16, 0.12, 0.84, 1.88, 8, 0.1, 0x3a2016, "Wood"), {
			{ 0.2, 0.16, 2.5, 0.8, 1.84, 3.5, 0x4a2a1c, "Wood" },
			{ 0.08, 0.04, 8, 0.92, 1.96, 10, 0x6b3a24, "Wood" },
			-- magazines, a vase of blossom, two cups
			{ 0.3, 0.2, 10, 0.7, 0.55, 10.6, TEAL_DARK, "SmoothPlastic" },
			{ 0.36, 0.26, 10.6, 0.72, 0.58, 11.2, CREAM, "SmoothPlastic" },
			{ 0.42, 0.9, 10, 0.58, 1.06, 14.5, 0x7a9a4a, "Glass", "cyl" },
			{ 0.36, 0.8, 14, 0.56, 1, 18, PINK, "Fabric", "ball" },
			{ 0.48, 0.96, 15, 0.66, 1.14, 18.5, 0xf2a6c0, "Fabric", "ball" },
			{ 0.34, 1.02, 15.5, 0.5, 1.18, 18.5, 0xf2a6c0, "Fabric", "ball" },
			{ 0.22, 1.4, 10, 0.34, 1.52, 11.8, WHITE, "SmoothPlastic", "cyl" },
			{ 0.62, 1.55, 10, 0.74, 1.67, 11.8, WHITE, "SmoothPlastic", "cyl" },
		})
	end,
})

-- The tile the concierge stands on (the server adds the person).
addHotel({
	id = "concierge",
	name = "Concierge",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	use = "talk",
	boxes = function()
		return {}
	end,
})

----------------------------------------------------------------------------
-- Three lines added for the beta: Greenhouse, Neon Night and Snow Days.
-- `thing` fills in what most pieces share.
----------------------------------------------------------------------------

local function thing(id: string, name: string, category: string, w: number, d: number, boxes: (state: number) -> { Box }, more: { [string]: any }?)
	local def: any = {
		id = id,
		name = name,
		category = category,
		footprint = { w = w, d = d },
		rotations = { 0, 1, 2, 3 },
		walkable = false,
		seat = false,
		seatHeight = 0,
		toggle = false,
		boxes = boxes,
	}
	for key, value in pairs(more or {}) do
		def[key] = value
	end
	add(def)
end
local SEAT = { walkable = true, seat = true, use = "sit", seatForward = 0.2 }
local function seat(height: number): { [string]: any }
	local out = table.clone(SEAT)
	out.seatHeight = height
	return out
end
local function glow(states: number, label: string?): { [string]: any }
	return { toggle = true, use = "toggle", states = states, useLabel = label, rotations = { 0, 1 } }
end

local TERRA, TERRA_DARK = 0xc9744a, 0xa3562f
local LEAF, LEAF_LIGHT, LEAF_DARK = 0x3f9a4f, 0x7ccf6a, 0x2a6e3a
local WICKER, WICKER_DARK = 0xd9b77e, 0xb08d52
local SNOW, ICE = 0xf4f8fb, 0xa8dcf0
local PINE, PINE_DARK = 0x2f7a4a, 0x1f5a36

-- Greenhouse ---------------------------------------------------------------

thing("cactus", "Happy Cactus", "decor", 1, 1, function()
	return {
		{ 0.28, 0.28, 0, 0.72, 0.72, 7, TERRA, nil, "cyl" },
		{ 0.25, 0.25, 7, 0.75, 0.75, 9, TERRA_DARK, nil, "cyl" },
		{ 0.38, 0.38, 9, 0.62, 0.62, 30, LEAF, nil, "cyl" },
		{ 0.38, 0.38, 28, 0.62, 0.62, 33, LEAF, nil, "ball" },
		{ 0.62, 0.44, 16, 0.8, 0.56, 19, LEAF, nil },
		{ 0.72, 0.44, 16, 0.82, 0.56, 25, LEAF, nil, "cyl" },
		{ 0.2, 0.44, 20, 0.38, 0.56, 23, LEAF, nil },
		{ 0.18, 0.44, 20, 0.28, 0.56, 28, LEAF, nil, "cyl" },
		{ 0.45, 0.45, 33, 0.55, 0.55, 35.5, PINK, nil, "ball" },
	}
end)

thing("monstera", "Big Leaf Plant", "decor", 1, 1, function()
	local out: { Box } = {
		{ 0.25, 0.25, 0, 0.75, 0.75, 10, WICKER, "Fabric", "cyl" },
		{ 0.22, 0.22, 10, 0.78, 0.78, 12, WICKER_DARK, "Fabric", "cyl" },
		{ 0.46, 0.46, 12, 0.54, 0.54, 34, LEAF_DARK, nil, "cyl" },
	}
	for i, leaf in ipairs({ { 0.1, 0.3, 26 }, { 0.5, 0.05, 30 }, { 0.55, 0.5, 34 }, { 0.15, 0.6, 38 }, { 0.32, 0.25, 42 } }) do
		table.insert(out, { leaf[1], leaf[2], leaf[3], leaf[1] + 0.4, leaf[2] + 0.38, leaf[3] + 1.6, if i % 2 == 0 then LEAF else LEAF_LIGHT, "Grass" })
	end
	return out
end)

thing("fernstand", "Fern on a Stand", "decor", 1, 1, function()
	return concat(legs(0.3, 0.3, 0.7, 0.7, 20, 0.06, WOOD_DARK, "Wood"), {
		{ 0.27, 0.27, 20, 0.73, 0.73, 22, WOOD, "Wood" },
		{ 0.34, 0.34, 22, 0.66, 0.66, 28, CREAM, nil, "cyl" },
		{ 0.16, 0.16, 27, 0.84, 0.84, 36, LEAF, "Grass", "ball" },
		{ 0.3, 0.3, 33, 0.7, 0.7, 41, LEAF_LIGHT, "Grass", "ball" },
	})
end)

thing("terrarium", "Terrarium Table", "tables", 1, 1, function()
	return concat(legs(0.14, 0.14, 0.86, 0.86, 11, 0.07, BLACK, "Metal"), {
		{ 0.12, 0.12, 11, 0.88, 0.88, 12.5, BLACK, "Metal" },
		{ 0.18, 0.18, 12.5, 0.82, 0.82, 14.5, SOIL, nil },
		{ 0.3, 0.3, 14.5, 0.5, 0.5, 18, LEAF, "Grass", "ball" },
		{ 0.52, 0.45, 14.5, 0.72, 0.65, 19.5, LEAF_LIGHT, "Grass", "ball" },
		{ 0.4, 0.58, 14.5, 0.5, 0.68, 16, 0xc8c2b8, nil, "ball" },
		{ 0.12, 0.12, 22, 0.88, 0.16, 23, BLACK, "Metal" },
		{ 0.12, 0.84, 22, 0.88, 0.88, 23, BLACK, "Metal" },
		{ 0.12, 0.12, 22, 0.16, 0.88, 23, BLACK, "Metal" },
		{ 0.84, 0.12, 22, 0.88, 0.88, 23, BLACK, "Metal" },
	}, legs(0.12, 0.12, 0.88, 0.88, 22, 0.04, BLACK, "Metal"))
end, { top = 23 })

thing("wicker", "Wicker Armchair", "seats", 1, 1, function()
	return {
		{ 0.2, 0.2, 0, 0.8, 0.8, 9, WICKER_DARK, "Fabric", "cyl" },
		{ 0.14, 0.14, 9, 0.86, 0.86, 11, WICKER, "Fabric", "cyl" },
		{ 0.24, 0.22, 11, 0.8, 0.78, 13.5, 0x9fd6b0, "Fabric" },
		{ 0.12, 0.12, 11, 0.28, 0.88, 32, WICKER, "Fabric" },
		{ 0.12, 0.12, 11, 0.8, 0.24, 21, WICKER, "Fabric" },
		{ 0.12, 0.76, 11, 0.8, 0.88, 21, WICKER, "Fabric" },
		{ 0.1, 0.1, 32, 0.3, 0.9, 33.5, WICKER_DARK, "Fabric" },
	}
end, seat(13.5))

thing("planterbench", "Planter Bench", "seats", 1, 2, function()
	return {
		{ 0.15, 0.05, 0, 0.85, 0.5, 12, WOOD_DARK, "Wood" },
		{ 0.2, 0.1, 12, 0.8, 0.45, 13, SOIL, nil },
		{ 0.25, 0.1, 13, 0.6, 0.45, 22, LEAF, "Grass", "ball" },
		{ 0.45, 0.14, 15, 0.75, 0.44, 26, LEAF_LIGHT, "Grass", "ball" },
		{ 0.35, 0.2, 22, 0.47, 0.32, 24.5, YELLOW, nil, "ball" },
		{ 0.15, 0.5, 0, 0.25, 1.95, 9, WOOD_DARK, "Wood" },
		{ 0.75, 0.5, 0, 0.85, 1.95, 9, WOOD_DARK, "Wood" },
		{ 0.12, 0.5, 9, 0.88, 1.95, 11, WOOD, "Wood" },
	}
end, { walkable = true, seat = true, use = "sit", seatHeight = 11, seatForward = 0 })

thing("birdbath", "Bird Bath", "decor", 1, 1, function()
	return {
		{ 0.3, 0.3, 0, 0.7, 0.7, 2, 0xcfc8ba, "Concrete", "cyl" },
		{ 0.42, 0.42, 2, 0.58, 0.58, 16, 0xdcd6ca, "Concrete", "cyl" },
		{ 0.15, 0.15, 16, 0.85, 0.85, 19, 0xcfc8ba, "Concrete", "cyl" },
		{ 0.2, 0.2, 18.4, 0.8, 0.8, 19.2, 0x6ec6e6, "Glass", "cyl" },
		{ 0.6, 0.3, 19, 0.74, 0.42, 21.5, 0x4a90d9, nil, "ball" },
		{ 0.69, 0.33, 20.6, 0.79, 0.41, 22.6, 0x4a90d9, nil, "ball" },
		{ 0.78, 0.35, 21.4, 0.83, 0.39, 21.9, YELLOW, nil },
	}
end, { rotations = { 0, 1, 2, 3 } })

-- Neon Night -------------------------------------------------------------

local NEONS = { PINK, CYAN, YELLOW, 0x9b6bff, 0x6dff8a }
Furniture.NEONS = NEONS -- the colours "Use" steps a neon piece through

thing("neonheart", "Neon Heart", "lights", 1, 1, function(state: number)
	local c, m = if state == 0 then 0x6a6470 else NEONS[state], if state == 0 then "Glass" else "Neon"
	return {
		{ 0.4, 0.3, 0, 0.6, 0.7, 1.5, BLACK, "Metal" },
		{ 0.47, 0.47, 1.5, 0.53, 0.53, 14, BLACK, "Metal", "cyl" },
		{ 0.44, 0.2, 22, 0.56, 0.5, 30, c, m, "ball" },
		{ 0.44, 0.5, 22, 0.56, 0.8, 30, c, m, "ball" },
		{ 0.44, 0.26, 17, 0.56, 0.74, 25, c, m },
		{ 0.44, 0.38, 13.5, 0.56, 0.62, 18, c, m },
	}
end, glow(6, "Colour"))

thing("lavalamp", "Lava Lamp", "lights", 1, 1, function(state: number)
	local c = if state == 0 then 0x8a7f96 else NEONS[state]
	return {
		{ 0.32, 0.32, 0, 0.68, 0.68, 7, 0xc9ccd4, "Metal", "cyl" },
		{ 0.36, 0.36, 7, 0.64, 0.64, 26, c, if state == 0 then "Glass" else "Neon", "cyl" },
		{ 0.4, 0.4, 26, 0.6, 0.6, 31, 0xc9ccd4, "Metal", "cyl" },
		{ 0.44, 0.44, 31, 0.56, 0.56, 33, 0xc9ccd4, "Metal", "ball" },
	}
end, { toggle = true, use = "toggle", states = 6, useLabel = "Colour", rotations = { 0 } })

thing("glowcube", "Glow Cube Seat", "seats", 1, 1, function()
	local c = CYAN
	return {
		{ 0.16, 0.16, 0, 0.84, 0.84, 1, BLACK, "Metal" },
		{ 0.18, 0.18, 1, 0.82, 0.82, 12, c, "Neon" },
		{ 0.16, 0.16, 12, 0.84, 0.84, 13, WHITE, "Glass" },
	}
end, { walkable = true, seat = true, use = "sit", seatHeight = 13, seatForward = 0, rotations = { 0 } })

thing("neonpalm", "Neon Palm", "lights", 1, 1, function(state: number)
	local on = state == 1
	local trunk, leaf = if on then 0xffb347 else 0x7a6a58, if on then 0x6dff8a else 0x5f7a64
	local m = if on then "Neon" else "Glass"
	local out: { Box } = {
		{ 0.3, 0.3, 0, 0.7, 0.7, 2, BLACK, "Metal", "cyl" },
		{ 0.45, 0.45, 2, 0.55, 0.55, 34, trunk, m, "cyl" },
	}
	for _, f in ipairs({ { 0.05, 0.44, 0.5, 0.56 }, { 0.5, 0.44, 0.95, 0.56 }, { 0.44, 0.05, 0.56, 0.5 }, { 0.44, 0.5, 0.56, 0.95 } }) do
		table.insert(out, { f[1], f[2], 33, f[3], f[4], 35.5, leaf, m })
	end
	for _, f in ipairs({ { 0.02, 0.44, 0.14, 0.56 }, { 0.86, 0.44, 0.98, 0.56 }, { 0.44, 0.02, 0.56, 0.14 }, { 0.44, 0.86, 0.56, 0.98 } }) do
		table.insert(out, { f[1], f[2], 28, f[3], f[4], 34, leaf, m })
	end
	return out
end, { toggle = true, use = "toggle", rotations = { 0 } })

thing("neonsign", "OPEN Sign", "lights", 1, 2, function(state: number)
	local c, m = if state == 0 then 0x6a6470 else NEONS[state], if state == 0 then "Glass" else "Neon"
	local out: { Box } = {
		{ 0.35, 0.1, 0, 0.65, 0.3, 1.5, BLACK, "Metal" },
		{ 0.35, 1.7, 0, 0.65, 1.9, 1.5, BLACK, "Metal" },
		{ 0.47, 0.17, 1.5, 0.53, 0.23, 30, BLACK, "Metal", "cyl" },
		{ 0.47, 1.77, 1.5, 0.53, 1.83, 30, BLACK, "Metal", "cyl" },
		{ 0.46, 0.12, 18, 0.54, 1.88, 32, DARK, nil },
		{ 0.44, 0.1, 17, 0.56, 1.9, 18, c, m },
		{ 0.44, 0.1, 32, 0.56, 1.9, 33, c, m },
	}
	-- Four chunky letters made of little bars: O P E N.
	local function bar(v0: number, v1: number, z0: number, z1: number)
		table.insert(out, { 0.54, 2 - v1, z0, 0.58, 2 - v0, z1, c, m }) -- (read from the front)
	end
	bar(0.22, 0.52, 20, 21.5) bar(0.22, 0.52, 28.5, 30) bar(0.22, 0.28, 20, 30) bar(0.46, 0.52, 20, 30) -- O
	bar(0.62, 0.68, 20, 30) bar(0.62, 0.9, 28.5, 30) bar(0.62, 0.9, 24.5, 26) bar(0.84, 0.9, 24.5, 30) -- P
	bar(1.0, 1.06, 20, 30) bar(1.0, 1.28, 20, 21.5) bar(1.0, 1.24, 24.3, 25.8) bar(1.0, 1.28, 28.5, 30) -- E
	bar(1.38, 1.44, 20, 30) bar(1.62, 1.68, 20, 30) bar(1.44, 1.52, 25.5, 28.5) bar(1.52, 1.62, 21.5, 25.5) -- N
	return out
end, glow(6, "Colour"))

-- Snow Days ---------------------------------------------------------------

thing("snowman", "Snowman", "decor", 1, 1, function()
	return {
		{ 0.18, 0.18, 0, 0.82, 0.82, 13, SNOW, nil, "ball" },
		{ 0.26, 0.26, 10, 0.74, 0.74, 20, SNOW, nil, "ball" },
		{ 0.33, 0.33, 18, 0.67, 0.67, 25.5, SNOW, nil, "ball" },
		{ 0.26, 0.26, 17.5, 0.74, 0.74, 19.5, RED, "Fabric", "cyl" },
		{ 0.6, 0.6, 12, 0.72, 0.72, 19, RED, "Fabric" },
		{ 0.3, 0.3, 25, 0.7, 0.7, 26, BLACK, nil, "cyl" },
		{ 0.38, 0.38, 26, 0.62, 0.62, 31, BLACK, nil, "cyl" },
		{ 0.64, 0.46, 21, 0.82, 0.54, 22.4, 0xf08a3c, nil },
		{ 0.64, 0.4, 22.8, 0.69, 0.45, 23.8, BLACK, nil },
		{ 0.64, 0.55, 22.8, 0.69, 0.6, 23.8, BLACK, nil },
		{ 0.72, 0.47, 14, 0.77, 0.53, 15, BLACK, nil },
		{ 0.78, 0.47, 9, 0.83, 0.53, 10, BLACK, nil },
	}
end)

thing("pinetree", "Twinkle Pine", "lights", 1, 1, function(state: number)
	local out: { Box } = {
		{ 0.34, 0.34, 0, 0.66, 0.66, 5, RED_DARK, nil, "cyl" },
		{ 0.45, 0.45, 5, 0.55, 0.55, 10, WOOD_DARK, "Wood", "cyl" },
	}
	for i, tier in ipairs({ { 0.08, 9, 19 }, { 0.16, 17, 27 }, { 0.24, 25, 34 }, { 0.32, 32, 40 } }) do
		table.insert(out, { tier[1], tier[1], tier[2], 1 - tier[1], 1 - tier[1], tier[3], if i % 2 == 0 then PINE else PINE_DARK, "Grass", "cyl" })
	end
	table.insert(out, { 0.43, 0.43, 39.5, 0.57, 0.57, 43.5, YELLOW, if state == 1 then "Neon" else nil, "ball" })
	local bulbs = { RED, YELLOW, CYAN, PINK, 0x6dff8a }
	for i, b in ipairs({ { 0.06, 0.4, 14 }, { 0.5, 0.05, 12 }, { 0.86, 0.55, 15 }, { 0.3, 0.88, 13 }, { 0.14, 0.2, 22 }, { 0.76, 0.2, 21 }, { 0.78, 0.74, 23 }, { 0.2, 0.74, 24 }, { 0.24, 0.5, 30 }, { 0.66, 0.34, 29 }, { 0.6, 0.68, 31 } }) do
		table.insert(out, { b[1], b[2], b[3], b[1] + 0.08, b[2] + 0.08, b[3] + 1.6, bulbs[i % 5 + 1], if state == 1 then "Neon" else nil, "ball" })
	end
	return out
end, { toggle = true, use = "toggle", rotations = { 0 } })

thing("giftpile", "Pile of Gifts", "decor", 1, 1, function()
	return {
		{ 0.1, 0.12, 0, 0.6, 0.62, 9, RED, nil },
		{ 0.31, 0.11, 0, 0.39, 0.63, 9.2, GOLD, nil },
		{ 0.09, 0.33, 0, 0.61, 0.41, 9.2, GOLD, nil },
		{ 0.5, 0.5, 0, 0.9, 0.9, 7, TEAL, nil },
		{ 0.66, 0.49, 0, 0.74, 0.91, 7.2, WHITE, nil },
		{ 0.2, 0.25, 9, 0.5, 0.55, 15, PURPLE, nil },
		{ 0.32, 0.24, 9, 0.38, 0.56, 15.2, YELLOW, nil },
		{ 0.29, 0.34, 15, 0.41, 0.46, 17, YELLOW, nil, "ball" },
	}
end)

thing("sled", "Wooden Sled", "seats", 1, 2, function()
	return {
		{ 0.22, 0.1, 0, 0.28, 1.9, 1.2, 0xb0b6c2, "Metal" },
		{ 0.72, 0.1, 0, 0.78, 1.9, 1.2, 0xb0b6c2, "Metal" },
		{ 0.22, 0.3, 1.2, 0.28, 0.36, 6, RED_DARK, "Wood" },
		{ 0.72, 0.3, 1.2, 0.78, 0.36, 6, RED_DARK, "Wood" },
		{ 0.22, 1.5, 1.2, 0.28, 1.56, 6, RED_DARK, "Wood" },
		{ 0.72, 1.5, 1.2, 0.78, 1.56, 6, RED_DARK, "Wood" },
		{ 0.18, 0.2, 6, 0.38, 1.7, 7.5, WOOD, "Wood" },
		{ 0.4, 0.2, 6, 0.6, 1.7, 7.5, RED, "Wood" },
		{ 0.62, 0.2, 6, 0.82, 1.7, 7.5, WOOD, "Wood" },
		{ 0.18, 1.7, 6, 0.82, 1.82, 12, WOOD_DARK, "Wood" },
	}
end, { walkable = true, seat = true, use = "sit", seatHeight = 7.5, seatForward = 0, rotations = { 0, 1, 2, 3 } })

thing("cocoa", "Hot Cocoa Cart", "tables", 1, 2, function()
	return {
		{ 0.2, 0.1, 0, 0.8, 1.9, 2, WOOD_DARK, "Wood" },
		{ 0.15, 0.05, 2, 0.85, 1.95, 16, RED, "Wood" },
		{ 0.12, 0.02, 16, 0.88, 1.98, 17.5, CREAM, "Wood" },
		{ 0.2, 0.1, 17.5, 0.26, 0.16, 36, WOOD_DARK, "Wood" },
		{ 0.2, 1.84, 17.5, 0.26, 1.9, 36, WOOD_DARK, "Wood" },
		{ 0.74, 0.1, 17.5, 0.8, 0.16, 36, WOOD_DARK, "Wood" },
		{ 0.74, 1.84, 17.5, 0.8, 1.9, 36, WOOD_DARK, "Wood" },
		{ 0.08, 0, 36, 0.92, 0.5, 38, RED, "Fabric" },
		{ 0.08, 0.5, 36, 0.92, 1.0, 38, WHITE, "Fabric" },
		{ 0.08, 1.0, 36, 0.92, 1.5, 38, RED, "Fabric" },
		{ 0.08, 1.5, 36, 0.92, 2.0, 38, WHITE, "Fabric" },
		{ 0.35, 0.3, 17.5, 0.65, 0.6, 25, 0xb0b6c2, "Metal", "cyl" },
		{ 0.42, 0.37, 25, 0.58, 0.53, 26.5, BLACK, nil, "ball" },
		{ 0.3, 0.95, 17.5, 0.44, 1.09, 20.5, WHITE, nil, "cyl" },
		{ 0.5, 1.2, 17.5, 0.64, 1.34, 20.5, WHITE, nil, "cyl" },
		{ 0.32, 1.5, 17.5, 0.46, 1.64, 20.5, WHITE, nil, "cyl" },
		{ 0.32, 0.97, 20.3, 0.42, 1.07, 20.8, 0x6b3f22, nil, "cyl" },
		{ 0.52, 1.22, 20.3, 0.62, 1.32, 20.8, 0x6b3f22, nil, "cyl" },
	}
end)

thing("icelantern", "Ice Lantern", "lights", 1, 1, function(state: number)
	return {
		{ 0.25, 0.25, 0, 0.75, 0.75, 10, ICE, "Glass" },
		{ 0.38, 0.38, 2, 0.62, 0.62, 8, if state == 1 then 0xffd58a else 0xd8e6ee, if state == 1 then "Neon" else "Glass", "ball" },
		{ 0.22, 0.22, 10, 0.78, 0.78, 11.5, SNOW, nil },
	}
end, { toggle = true, use = "toggle", rotations = { 0 } })

-- Cafe Corner ---------------------------------------------------------------

local STEEL, CHALK, COFFEE = 0xb0b6c2, 0x2c3430, 0x6b3f22

thing("espresso", "Espresso Bar", "tables", 1, 1, function()
	return {
		{ 0.12, 0.1, 0, 0.88, 0.9, 16, WOOD_DARK, "Wood" },
		{ 0.08, 0.06, 16, 0.92, 0.94, 17.5, CREAM, "Marble" },
		-- the machine, facing the front
		{ 0.2, 0.25, 17.5, 0.62, 0.75, 27, STEEL, "Metal" },
		{ 0.18, 0.23, 27, 0.64, 0.77, 28.5, RED, nil },
		{ 0.62, 0.32, 23.5, 0.72, 0.68, 26, BLACK, "Metal" },
		{ 0.64, 0.38, 21.5, 0.7, 0.44, 23.5, STEEL, "Metal", "cyl" },
		{ 0.64, 0.56, 21.5, 0.7, 0.62, 23.5, STEEL, "Metal", "cyl" },
		{ 0.62, 0.3, 17.5, 0.8, 0.7, 18.3, BLACK, "Metal" },
		{ 0.62, 0.36, 18.3, 0.72, 0.46, 20.3, WHITE, nil, "cyl" },
		{ 0.62, 0.54, 18.3, 0.72, 0.64, 20.3, WHITE, nil, "cyl" },
		-- cups warming on top
		{ 0.26, 0.32, 28.5, 0.36, 0.42, 30.5, WHITE, nil, "cyl" },
		{ 0.4, 0.34, 28.5, 0.5, 0.44, 30.5, WHITE, nil, "cyl" },
		{ 0.3, 0.52, 28.5, 0.4, 0.62, 30.5, WHITE, nil, "cyl" },
		{ 0.21, 0.66, 24, 0.23, 0.72, 25.5, 0xffd58a, "Neon" },
	}
end)

thing("pastry", "Pastry Case", "tables", 1, 2, function()
	return {
		{ 0.15, 0.08, 0, 0.85, 1.92, 14, 0xe8d7b8, "Wood" },
		{ 0.12, 0.05, 14, 0.88, 1.95, 15.5, WOOD_DARK, "Wood" },
		{ 0.17, 0.1, 15.5, 0.83, 1.9, 15.9, CREAM, nil },
		-- brass posts and a rail round the top; open above, so the cakes show
		{ 0.13, 0.06, 15.5, 0.18, 0.11, 25, GOLD, "Metal" },
		{ 0.13, 1.89, 15.5, 0.18, 1.94, 25, GOLD, "Metal" },
		{ 0.82, 0.06, 15.5, 0.87, 0.11, 25, GOLD, "Metal" },
		{ 0.82, 1.89, 15.5, 0.87, 1.94, 25, GOLD, "Metal" },
		{ 0.13, 0.06, 25, 0.87, 0.1, 26, GOLD, "Metal" },
		{ 0.13, 1.9, 25, 0.87, 1.94, 26, GOLD, "Metal" },
		{ 0.13, 0.06, 25, 0.17, 1.94, 26, GOLD, "Metal" },
		{ 0.83, 0.06, 25, 0.87, 1.94, 26, GOLD, "Metal" },
		-- back row: doughnuts, a cherry pie, a loaf
		{ 0.24, 0.2, 15.9, 0.46, 0.42, 17.9, PINK, nil, "cyl" },
		{ 0.24, 0.5, 15.9, 0.46, 0.72, 17.9, COFFEE, nil, "cyl" },
		{ 0.2, 0.86, 15.9, 0.5, 1.16, 17.5, 0xe0a45a, nil, "cyl" },
		{ 0.25, 0.91, 17.5, 0.45, 1.11, 18.1, RED, nil, "cyl" },
		{ 0.22, 1.32, 15.9, 0.48, 1.76, 19, 0xc98a4a, nil },
		-- front row: cupcakes
		{ 0.56, 0.26, 15.9, 0.74, 0.44, 17.9, WHITE, nil, "cyl" },
		{ 0.57, 0.27, 17.7, 0.73, 0.43, 19.8, PINK, nil, "ball" },
		{ 0.56, 0.66, 15.9, 0.74, 0.84, 17.9, WHITE, nil, "cyl" },
		{ 0.57, 0.67, 17.7, 0.73, 0.83, 19.8, 0x9fd6f0, nil, "ball" },
		{ 0.56, 1.06, 15.9, 0.74, 1.24, 17.9, WHITE, nil, "cyl" },
		{ 0.57, 1.07, 17.7, 0.73, 1.23, 19.8, YELLOW, nil, "ball" },
		{ 0.56, 1.46, 15.9, 0.74, 1.64, 17.9, WHITE, nil, "cyl" },
		{ 0.57, 1.47, 17.7, 0.73, 1.63, 19.8, 0xb98cf0, nil, "ball" },
	}
end, { rotations = { 0, 1, 2, 3 } })

thing("bistrotable", "Bistro Table", "tables", 1, 1, function()
	return {
		{ 0.3, 0.3, 0, 0.7, 0.7, 1.2, BLACK, "Metal", "cyl" },
		{ 0.46, 0.46, 1.2, 0.54, 0.54, 15, BLACK, "Metal", "cyl" },
		{ 0.12, 0.12, 15, 0.88, 0.88, 16.5, 0xfaf4e8, nil, "cyl" },
		{ 0.1, 0.1, 14.4, 0.9, 0.9, 15, GOLD, "Metal", "cyl" },
	}
end, { top = 16.5, rotations = { 0 } })

thing("bistrochair", "Bistro Chair", "seats", 1, 1, function()
	return {
		{ 0.26, 0.26, 0, 0.31, 0.31, 9.5, BLACK, "Metal" },
		{ 0.26, 0.69, 0, 0.31, 0.74, 9.5, BLACK, "Metal" },
		{ 0.69, 0.26, 0, 0.74, 0.31, 9.5, BLACK, "Metal" },
		{ 0.69, 0.69, 0, 0.74, 0.74, 9.5, BLACK, "Metal" },
		{ 0.22, 0.22, 9.5, 0.78, 0.78, 11, RED, "Fabric", "cyl" },
		{ 0.22, 0.27, 11, 0.27, 0.32, 24, BLACK, "Metal" },
		{ 0.22, 0.68, 11, 0.27, 0.73, 24, BLACK, "Metal" },
		{ 0.21, 0.24, 24, 0.28, 0.76, 26.5, BLACK, "Metal" },
		{ 0.22, 0.44, 15, 0.27, 0.56, 24, GOLD, "Metal" },
	}
end, seat(11))

thing("menuboard", "Menu Board", "decor", 1, 1, function()
	return {
		{ 0.36, 0.14, 0, 0.42, 0.2, 30, WOOD, "Wood" },
		{ 0.36, 0.8, 0, 0.42, 0.86, 30, WOOD, "Wood" },
		{ 0.58, 0.14, 0, 0.64, 0.2, 27, WOOD, "Wood" },
		{ 0.58, 0.8, 0, 0.64, 0.86, 27, WOOD, "Wood" },
		{ 0.36, 0.14, 30, 0.5, 0.86, 31.5, WOOD_DARK, "Wood" },
		{ 0.42, 0.2, 6, 0.46, 0.8, 30, CHALK, nil },
		-- chalk: a heading, three lines, a little cup
		{ 0.46, 0.34, 25.5, 0.47, 0.66, 27.5, 0xffe9a8, nil },
		{ 0.46, 0.28, 21.5, 0.47, 0.62, 22.5, WHITE, nil },
		{ 0.46, 0.28, 18.5, 0.47, 0.7, 19.5, WHITE, nil },
		{ 0.46, 0.28, 15.5, 0.47, 0.56, 16.5, WHITE, nil },
		{ 0.46, 0.5, 9, 0.47, 0.66, 12.5, PINK, nil },
		{ 0.46, 0.66, 10, 0.47, 0.71, 11.5, PINK, nil },
	}
end)

thing("teatrolley", "Tea Trolley", "tables", 1, 1, function()
	return {
		{ 0.2, 0.18, 0, 0.3, 0.28, 3, BLACK, nil, "cyl" },
		{ 0.2, 0.72, 0, 0.3, 0.82, 3, BLACK, nil, "cyl" },
		{ 0.7, 0.18, 0, 0.8, 0.28, 3, BLACK, nil, "cyl" },
		{ 0.7, 0.72, 0, 0.8, 0.82, 3, BLACK, nil, "cyl" },
		{ 0.22, 0.2, 3, 0.27, 0.25, 22, GOLD, "Metal" },
		{ 0.22, 0.75, 3, 0.27, 0.8, 22, GOLD, "Metal" },
		{ 0.73, 0.2, 3, 0.78, 0.25, 22, GOLD, "Metal" },
		{ 0.73, 0.75, 3, 0.78, 0.8, 22, GOLD, "Metal" },
		{ 0.18, 0.16, 6, 0.82, 0.84, 7.5, WOOD, "Wood" },
		{ 0.18, 0.16, 17, 0.82, 0.84, 18.5, WOOD, "Wood" },
		{ 0.16, 0.14, 22, 0.24, 0.86, 23, GOLD, "Metal" },
		-- a teapot, two cups, and biscuits below
		{ 0.34, 0.3, 18.5, 0.58, 0.54, 23.5, 0x7fc8c0, nil, "ball" },
		{ 0.42, 0.38, 23.3, 0.5, 0.46, 24.5, GOLD, "Metal", "ball" },
		{ 0.56, 0.39, 20.5, 0.66, 0.45, 21.7, 0x7fc8c0, nil },
		{ 0.6, 0.58, 18.5, 0.72, 0.7, 20.5, WHITE, nil, "cyl" },
		{ 0.38, 0.62, 18.5, 0.5, 0.74, 20.5, WHITE, nil, "cyl" },
		{ 0.34, 0.3, 7.5, 0.66, 0.62, 8.3, WHITE, nil, "cyl" },
		{ 0.4, 0.36, 8.3, 0.52, 0.48, 9.3, 0xd9a45a, nil, "cyl" },
		{ 0.5, 0.46, 8.3, 0.62, 0.58, 9.3, 0xd9a45a, nil, "cyl" },
	}
end)

-- Game Night ----------------------------------------------------------------

local FELT, FELT_DARK = 0x3f9a5a, 0x2f7a46

thing("foosball", "Foosball Table", "fun", 1, 2, function()
	local boxes: { Box } = {
		{ 0.18, 0.12, 0, 0.26, 0.2, 13, WOOD_DARK, "Wood" },
		{ 0.18, 1.8, 0, 0.26, 1.88, 13, WOOD_DARK, "Wood" },
		{ 0.74, 0.12, 0, 0.82, 0.2, 13, WOOD_DARK, "Wood" },
		{ 0.74, 1.8, 0, 0.82, 1.88, 13, WOOD_DARK, "Wood" },
		{ 0.14, 0.08, 13, 0.86, 1.92, 19, WOOD, "Wood" },
		{ 0.2, 0.14, 19, 0.8, 1.86, 19.4, FELT, nil },
		{ 0.14, 0.08, 19, 0.2, 1.92, 21.5, WOOD_DARK, "Wood" },
		{ 0.8, 0.08, 19, 0.86, 1.92, 21.5, WOOD_DARK, "Wood" },
		{ 0.14, 0.08, 19, 0.86, 0.14, 21.5, WOOD_DARK, "Wood" },
		{ 0.14, 1.86, 19, 0.86, 1.92, 21.5, WOOD_DARK, "Wood" },
		{ 0.47, 0.96, 19.4, 0.53, 1.04, 20.2, WHITE, nil, "ball" },
	}
	-- four rods across the table, red and blue players in turn
	for i, v in ipairs({ 0.36, 0.78, 1.22, 1.64 }) do
		local color = if i % 2 == 1 then RED else 0x4a90d9
		table.insert(boxes, { 0.04, v - 0.015, 21.7, 0.96, v + 0.015, 22.3, STEEL, "Metal" })
		table.insert(boxes, { 0.0, v - 0.04, 21.2, 0.06, v + 0.04, 22.8, BLACK, nil })
		table.insert(boxes, { 0.94, v - 0.04, 21.2, 1.0, v + 0.04, 22.8, BLACK, nil })
		for _, u in ipairs({ 0.3, 0.5, 0.7 }) do
			table.insert(boxes, { u - 0.035, v - 0.03, 19.6, u + 0.035, v + 0.03, 23.2, color, nil })
		end
	end
	return boxes
end, { rotations = { 0, 1 } })

thing("popcorn", "Popcorn Machine", "party", 1, 1, function(state: number)
	return {
		{ 0.24, 0.16, 0, 0.36, 0.28, 4, BLACK, nil, "cyl" },
		{ 0.24, 0.72, 0, 0.36, 0.84, 4, BLACK, nil, "cyl" },
		{ 0.66, 0.44, 0, 0.72, 0.56, 4, WOOD_DARK, "Wood" },
		{ 0.16, 0.14, 4, 0.84, 0.86, 16, RED, nil },
		{ 0.84, 0.3, 8, 0.86, 0.7, 13, 0xffe9a8, nil },
		{ 0.14, 0.12, 16, 0.86, 0.88, 17.5, GOLD, "Metal" },
		-- the glass box: corner posts, popcorn heaped inside
		{ 0.16, 0.14, 17.5, 0.2, 0.18, 31, GOLD, "Metal" },
		{ 0.16, 0.82, 17.5, 0.2, 0.86, 31, GOLD, "Metal" },
		{ 0.8, 0.14, 17.5, 0.84, 0.18, 31, GOLD, "Metal" },
		{ 0.8, 0.82, 17.5, 0.84, 0.86, 31, GOLD, "Metal" },
		{ 0.22, 0.2, 17.5, 0.78, 0.8, 21, 0xfff0b8, nil },
		{ 0.28, 0.26, 20, 0.6, 0.58, 24.5, 0xfff6d2, nil, "ball" },
		{ 0.44, 0.42, 20, 0.74, 0.72, 24, 0xffe9a8, nil, "ball" },
		{ 0.3, 0.5, 20, 0.54, 0.74, 23.5, 0xfff0b8, nil, "ball" },
		{ 0.42, 0.42, 27, 0.58, 0.58, 30, STEEL, "Metal", "cyl" },
		{ 0.46, 0.46, 25.6, 0.54, 0.54, 27, if state == 1 then 0xffd58a else 0x8a8470, if state == 1 then "Neon" else nil, "ball" },
		{ 0.12, 0.1, 31, 0.88, 0.9, 33, RED, nil },
		{ 0.2, 0.18, 33, 0.8, 0.82, 34.5, WHITE, nil },
		{ 0.3, 0.28, 34.5, 0.7, 0.72, 36, RED, nil },
	}
end, { toggle = true, use = "toggle", useLabel = "Pop" })

thing("pinball", "Pinball Table", "fun", 1, 2, function(state: number)
	local on = state == 1
	return {
		{ 0.18, 0.1, 0, 0.26, 0.18, 12, STEEL, "Metal" },
		{ 0.74, 0.1, 0, 0.82, 0.18, 12, STEEL, "Metal" },
		{ 0.18, 1.78, 0, 0.26, 1.86, 15, STEEL, "Metal" },
		{ 0.74, 1.78, 0, 0.82, 1.86, 15, STEEL, "Metal" },
		-- the cabinet rises towards the back, in three steps
		{ 0.14, 0.06, 12, 0.86, 0.66, 17, NAVY, nil },
		{ 0.14, 0.66, 12, 0.86, 1.2, 18.5, NAVY, nil },
		{ 0.14, 1.2, 12, 0.86, 1.62, 20, NAVY, nil },
		{ 0.2, 0.12, 17, 0.8, 0.66, 17.4, 0x38c8b8, nil },
		{ 0.2, 0.66, 18.5, 0.8, 1.2, 18.9, 0x38c8b8, nil },
		{ 0.2, 1.2, 20, 0.8, 1.58, 20.4, 0x38c8b8, nil },
		-- bumpers and flippers
		{ 0.3, 0.84, 18.9, 0.42, 0.96, 20.6, if on then PINK else 0xb06a8a, if on then "Neon" else nil, "cyl" },
		{ 0.58, 0.9, 18.9, 0.7, 1.02, 20.6, if on then YELLOW else 0xb0a06a, if on then "Neon" else nil, "cyl" },
		{ 0.44, 1.28, 20.4, 0.56, 1.4, 22.1, if on then CYAN else 0x6a9aa8, if on then "Neon" else nil, "cyl" },
		{ 0.3, 0.24, 17.4, 0.46, 0.3, 18.2, RED, nil },
		{ 0.54, 0.24, 17.4, 0.7, 0.3, 18.2, RED, nil },
		{ 0.47, 0.46, 17.4, 0.53, 0.52, 18.4, STEEL, "Metal", "ball" },
		-- the lit back box
		{ 0.12, 1.62, 12, 0.88, 1.92, 38, PURPLE_DARK, nil },
		{ 0.18, 1.6, 23, 0.82, 1.62, 36, if on then PINK else 0x3a2c4a, if on then "Neon" else "Glass" },
		{ 0.1, 1.6, 38, 0.9, 1.94, 39.5, GOLD, "Metal" },
	}
end, { toggle = true, use = "toggle", useLabel = "Play" })

thing("gameshelf", "Board Game Shelf", "decor", 1, 1, function()
	local boxes: { Box } = {
		{ 0.1, 0.12, 0, 0.5, 0.17, 36, WOOD_DARK, "Wood" },
		{ 0.1, 0.83, 0, 0.5, 0.88, 36, WOOD_DARK, "Wood" },
		{ 0.1, 0.12, 0, 0.14, 0.88, 36, WOOD_DARK, "Wood" },
		{ 0.1, 0.12, 36, 0.52, 0.88, 37.5, WOOD, "Wood" },
	}
	-- three shelves of game boxes, each a different colour and size
	local colors = { RED, 0x4a90d9, YELLOW, 0x3f9a5a, PURPLE, 0xf08a3c, TEAL, PINK, CREAM }
	local n = 0
	for shelf = 0, 2 do
		local z = shelf * 12
		table.insert(boxes, { 0.12, 0.15, z, 0.5, 0.85, z + 1.5, WOOD, "Wood" })
		local top = z + 1.5
		for stack = 1, 3 do
			n += 1
			local h = 2 + (n * 7) % 3 * 0.6
			local inset = (n * 5) % 3 * 0.03
			table.insert(boxes, { 0.16, 0.2 + inset, top, 0.48, 0.8 - inset, top + h, colors[(n - 1) % #colors + 1], nil })
			top += h
		end
	end
	-- a trophy cup and a die on top
	table.insert(boxes, { 0.24, 0.26, 37.5, 0.36, 0.38, 41, GOLD, "Metal", "cyl" })
	table.insert(boxes, { 0.26, 0.56, 37.5, 0.4, 0.7, 40.3, WHITE, nil })
	return boxes
end)

thing("snacktable", "Snack Table", "tables", 1, 2, function()
	return concat(legs(0.16, 0.12, 0.84, 1.88, 13, 0.1, WOOD_DARK, "Wood"), {
		{ 0.1, 0.06, 13, 0.9, 1.94, 14.5, WOOD, "Wood" },
		{ 0.1, 0.06, 14.5, 0.9, 1.94, 14.9, 0xd94a4a, "Fabric" },
		{ 0.1, 0.5, 14.9, 0.9, 0.66, 15, WHITE, "Fabric" },
		{ 0.1, 1.34, 14.9, 0.9, 1.5, 15, WHITE, "Fabric" },
		-- a bowl of crisps, a pizza, cups, a bowl of sweets
		{ 0.3, 0.14, 14.9, 0.7, 0.46, 17.2, 0x4a90d9, nil, "cyl" },
		{ 0.34, 0.16, 17, 0.66, 0.44, 18.6, 0xffd86a, nil, "ball" },
		{ 0.22, 0.72, 14.9, 0.78, 1.28, 15.7, 0xe0b070, nil, "cyl" },
		{ 0.27, 0.77, 15.7, 0.73, 1.23, 16.1, 0xf2c84a, nil, "cyl" },
		{ 0.36, 0.86, 16.1, 0.46, 0.96, 16.4, RED, nil, "cyl" },
		{ 0.54, 1.0, 16.1, 0.64, 1.1, 16.4, RED, nil, "cyl" },
		{ 0.4, 1.08, 16.1, 0.5, 1.18, 16.4, RED, nil, "cyl" },
		{ 0.24, 1.56, 14.9, 0.36, 1.68, 18.4, RED, nil, "cyl" },
		{ 0.42, 1.62, 14.9, 0.54, 1.74, 18.4, RED, nil, "cyl" },
		{ 0.6, 1.54, 14.9, 0.84, 1.78, 16.4, PINK, nil, "cyl" },
		{ 0.64, 1.58, 16.2, 0.8, 1.74, 17.4, 0xb98cf0, nil, "ball" },
	})
end, { rotations = { 0, 1 } })

thing("puzzlerug", "Puzzle Rug", "decor", 2, 2, function()
	return {
		{ 0.08, 0.08, 0, 1.0, 1.0, 0.8, RED, "Fabric" },
		{ 1.0, 0.08, 0, 1.92, 1.0, 0.8, 0x4a90d9, "Fabric" },
		{ 0.08, 1.0, 0, 1.0, 1.92, 0.8, YELLOW, "Fabric" },
		{ 1.0, 1.0, 0, 1.92, 1.92, 0.8, 0x3f9a5a, "Fabric" },
		-- the knobs that lock the pieces together
		{ 0.9, 0.44, 0, 1.12, 0.66, 0.85, RED, "Fabric", "cyl" },
		{ 1.36, 0.9, 0, 1.58, 1.12, 0.85, 0x3f9a5a, "Fabric", "cyl" },
		{ 0.88, 1.36, 0, 1.1, 1.58, 0.85, 0x3f9a5a, "Fabric", "cyl" },
		{ 0.44, 0.88, 0, 0.66, 1.1, 0.85, RED, "Fabric", "cyl" },
	}
end, { walkable = true, top = 0.85, rotations = { 0 } })

-- Library Nook --------------------------------------------------------------

local LEATHER, LEATHER_DARK, BRASS = 0x7a3b2a, 0x5a2a1e, 0xd9a441

thing("readingchair", "Reading Chair", "seats", 1, 1, function()
	return {
		{ 0.2, 0.2, 0, 0.28, 0.28, 4, WOOD_DARK, "Wood" },
		{ 0.2, 0.72, 0, 0.28, 0.8, 4, WOOD_DARK, "Wood" },
		{ 0.72, 0.2, 0, 0.8, 0.28, 4, WOOD_DARK, "Wood" },
		{ 0.72, 0.72, 0, 0.8, 0.8, 4, WOOD_DARK, "Wood" },
		{ 0.14, 0.12, 4, 0.86, 0.88, 10, LEATHER, "Fabric" },
		{ 0.3, 0.24, 10, 0.84, 0.76, 12.5, LEATHER_DARK, "Fabric" },
		-- a tall winged back
		{ 0.12, 0.12, 10, 0.3, 0.88, 34, LEATHER, "Fabric" },
		{ 0.3, 0.1, 22, 0.44, 0.2, 34, LEATHER, "Fabric" },
		{ 0.3, 0.8, 22, 0.44, 0.9, 34, LEATHER, "Fabric" },
		{ 0.3, 0.1, 10, 0.82, 0.24, 19, LEATHER, "Fabric" },
		{ 0.3, 0.76, 10, 0.82, 0.9, 19, LEATHER, "Fabric" },
		{ 0.29, 0.34, 18, 0.31, 0.4, 20, BRASS, "Metal", "ball" },
		{ 0.29, 0.6, 18, 0.31, 0.66, 20, BRASS, "Metal", "ball" },
		{ 0.29, 0.34, 26, 0.31, 0.4, 28, BRASS, "Metal", "ball" },
		{ 0.29, 0.6, 26, 0.31, 0.66, 28, BRASS, "Metal", "ball" },
	}
end, seat(12.5))

thing("globe", "Old Globe", "decor", 1, 1, function()
	return {
		{ 0.3, 0.3, 0, 0.7, 0.7, 1.5, WOOD_DARK, "Wood", "cyl" },
		{ 0.46, 0.46, 1.5, 0.54, 0.54, 14, WOOD_DARK, "Wood", "cyl" },
		{ 0.34, 0.34, 14, 0.66, 0.66, 15.5, BRASS, "Metal", "cyl" },
		{ 0.24, 0.24, 15, 0.76, 0.76, 31, 0x4a8fc0, nil, "ball" },
		-- the lands
		{ 0.34, 0.25, 22, 0.58, 0.45, 29, 0x6aa84f, nil, "ball" },
		{ 0.5, 0.56, 20, 0.73, 0.74, 26.5, 0x6aa84f, nil, "ball" },
		{ 0.27, 0.5, 24, 0.45, 0.68, 29.5, 0x6aa84f, nil, "ball" },
		{ 0.47, 0.47, 31, 0.53, 0.53, 32.5, BRASS, "Metal", "ball" },
	}
end)

thing("bankerlamp", "Green Desk Lamp", "lights", 1, 1, function(state: number)
	return {
		{ 0.34, 0.3, 0, 0.66, 0.7, 1.5, BRASS, "Metal" },
		{ 0.47, 0.47, 1.5, 0.53, 0.53, 9, BRASS, "Metal", "cyl" },
		{ 0.34, 0.2, 9, 0.66, 0.8, 13, 0x2f8a55, if state == 1 then "Neon" else "Glass" },
		{ 0.4, 0.26, 8.2, 0.6, 0.74, 9, if state == 1 then 0xfff0b8 else 0xd8d2bc, if state == 1 then "Neon" else nil },
		{ 0.48, 0.6, 4, 0.52, 0.64, 7, BRASS, "Metal" },
	}
end, { toggle = true, use = "toggle" })

thing("writingdesk", "Writing Desk", "tables", 1, 2, function()
	return concat(legs(0.16, 0.12, 0.84, 1.88, 14, 0.09, WOOD_DARK, "Wood"), {
		{ 0.12, 0.08, 11, 0.88, 1.92, 14, WOOD_DARK, "Wood" },
		{ 0.1, 0.06, 14, 0.9, 1.94, 15.5, WOOD, "Wood" },
		{ 0.24, 0.3, 15.5, 0.8, 1.7, 15.8, 0x2f6a4a, "Fabric" },
		-- drawers at the front, with brass knobs
		{ 0.88, 0.2, 11.5, 0.89, 0.9, 13.5, WOOD, "Wood" },
		{ 0.88, 1.1, 11.5, 0.89, 1.8, 13.5, WOOD, "Wood" },
		{ 0.89, 0.52, 12, 0.91, 0.58, 13, BRASS, "Metal", "ball" },
		{ 0.89, 1.42, 12, 0.91, 1.48, 13, BRASS, "Metal", "ball" },
		-- a letter, an inkwell and a quill
		{ 0.4, 0.8, 15.8, 0.72, 1.2, 16, CREAM, nil },
		{ 0.3, 1.4, 15.8, 0.4, 1.5, 17.6, NAVY, nil, "cyl" },
		{ 0.34, 1.44, 17.6, 0.36, 1.46, 21.5, WHITE, nil },
		{ 0.32, 1.42, 19.5, 0.38, 1.48, 22, WHITE, nil, "ball" },
	})
end, { top = 15.8 })

thing("bookstack", "Stack of Books", "decor", 1, 1, function()
	return {
		{ 0.24, 0.2, 0, 0.76, 0.8, 3, RED, nil },
		{ 0.26, 0.22, 0.4, 0.77, 0.78, 2.6, CREAM, nil },
		{ 0.28, 0.26, 3, 0.74, 0.76, 5.6, NAVY, nil },
		{ 0.3, 0.28, 3.4, 0.75, 0.74, 5.2, CREAM, nil },
		{ 0.22, 0.3, 5.6, 0.7, 0.84, 8.4, 0x2f8a55, nil },
		{ 0.24, 0.32, 6, 0.71, 0.82, 8, CREAM, nil },
		{ 0.32, 0.34, 8.4, 0.68, 0.74, 10.6, YELLOW, nil },
		-- a cup of tea on top
		{ 0.42, 0.46, 10.6, 0.58, 0.62, 13, WHITE, nil, "cyl" },
		{ 0.44, 0.48, 12.6, 0.56, 0.6, 13.1, 0xa8683a, nil, "cyl" },
	}
end)

thing("ladder", "Ladder Shelf", "decor", 1, 1, function()
	local boxes: { Box } = {
		{ 0.1, 0.12, 0, 0.16, 0.18, 40, WOOD_DARK, "Wood" },
		{ 0.1, 0.82, 0, 0.16, 0.88, 40, WOOD_DARK, "Wood" },
		{ 0.56, 0.12, 0, 0.62, 0.18, 12, WOOD_DARK, "Wood" },
		{ 0.56, 0.82, 0, 0.62, 0.88, 12, WOOD_DARK, "Wood" },
	}
	-- shelves that get shallower towards the top, each with its own things
	local depth = { 0.62, 0.5, 0.4, 0.3 }
	local colors = { RED, NAVY, 0x2f8a55, YELLOW, PURPLE, TEAL }
	for i, d in ipairs(depth) do
		local z = 2 + (i - 1) * 10
		table.insert(boxes, { 0.1, 0.12, z, d, 0.88, z + 1.2, WOOD, "Wood" })
		local v = 0.2
		for b = 1, 5 - i do
			local h = 5 + ((i * 3 + b * 5) % 3)
			table.insert(boxes, { 0.14, v, z + 1.2, d - 0.06, v + 0.1, z + 1.2 + h, colors[(i * 2 + b * 5) % #colors + 1], nil })
			v += 0.115
		end
	end
	table.insert(boxes, { 0.16, 0.6, 33.2, 0.28, 0.76, 37, TERRA, nil, "cyl" })
	table.insert(boxes, { 0.13, 0.57, 36.5, 0.31, 0.79, 41, LEAF, "Grass", "ball" })
	return boxes
end)

-- Music Room ----------------------------------------------------------------

thing("piano", "Upright Piano", "fun", 1, 2, function()
	local boxes: { Box } = {
		{ 0.12, 0.06, 0, 0.5, 1.94, 30, BLACK, nil },
		{ 0.1, 0.04, 30, 0.52, 1.96, 31.5, BLACK, nil },
		{ 0.5, 0.06, 12, 0.8, 1.94, 15, BLACK, nil },
		{ 0.5, 0.06, 0, 0.58, 0.14, 12, BLACK, nil },
		{ 0.5, 1.86, 0, 0.58, 1.94, 12, BLACK, nil },
		{ 0.52, 0.12, 15, 0.78, 1.88, 15.6, WHITE, nil },
		-- the music desk with a sheet, and brass pedals
		{ 0.5, 0.6, 19, 0.53, 1.4, 26, 0x2a2a2e, nil },
		{ 0.53, 0.74, 19.5, 0.54, 1.26, 25.5, CREAM, nil },
		{ 0.5, 0.86, 0, 0.6, 0.92, 1, BRASS, "Metal" },
		{ 0.5, 1.08, 0, 0.6, 1.14, 1, BRASS, "Metal" },
		{ 0.5, 0.3, 27.5, 0.51, 0.7, 28.5, GOLD, "Metal" },
	}
	-- black keys in their twos and threes
	local v = 0.2
	for i = 1, 17 do
		if i % 7 ~= 3 and i % 7 ~= 0 then
			table.insert(boxes, { 0.52, v, 15.6, 0.68, v + 0.05, 16.3, BLACK, nil })
		end
		v += 0.097
	end
	return boxes
end)

thing("pianostool", "Piano Stool", "seats", 1, 1, function()
	return {
		{ 0.26, 0.26, 0, 0.32, 0.32, 9, BLACK, nil },
		{ 0.26, 0.68, 0, 0.32, 0.74, 9, BLACK, nil },
		{ 0.68, 0.26, 0, 0.74, 0.32, 9, BLACK, nil },
		{ 0.68, 0.68, 0, 0.74, 0.74, 9, BLACK, nil },
		{ 0.22, 0.18, 9, 0.78, 0.82, 10.5, BLACK, nil },
		{ 0.24, 0.2, 10.5, 0.76, 0.8, 12.5, RED_DARK, "Fabric" },
	}
end, seat(12.5))

thing("drumkit", "Drum Kit", "fun", 2, 2, function()
	return {
		{ 0.3, 0.3, 0, 1.7, 1.7, 0.5, RED_DARK, "Fabric", "cyl" },
		-- bass drum, lying on its side facing the front
		{ 0.86, 0.64, 0.5, 1.4, 1.36, 15, RED, nil, "ball" },
		{ 1.0, 0.72, 2.2, 1.46, 1.28, 13.3, CREAM, nil, "ball" },
		-- snare and floor tom
		{ 0.62, 0.36, 0.5, 0.68, 0.42, 11, STEEL, "Metal", "cyl" },
		{ 0.44, 0.18, 11, 0.86, 0.6, 14.5, RED, nil, "cyl" },
		{ 0.42, 0.16, 14.5, 0.88, 0.62, 15.1, CREAM, nil, "cyl" },
		{ 0.4, 1.32, 0.5, 0.92, 1.84, 12, RED, nil, "cyl" },
		{ 0.38, 1.3, 12, 0.94, 1.86, 12.6, CREAM, nil, "cyl" },
		-- two toms on top of the bass drum
		{ 0.96, 0.56, 15.5, 1.32, 0.92, 20, RED, nil, "cyl" },
		{ 0.94, 0.54, 20, 1.34, 0.94, 20.6, CREAM, nil, "cyl" },
		{ 0.96, 1.08, 15.5, 1.32, 1.44, 20, RED, nil, "cyl" },
		{ 0.94, 1.06, 20, 1.34, 1.46, 20.6, CREAM, nil, "cyl" },
		-- cymbals on stands
		{ 1.3, 0.22, 0.5, 1.35, 0.27, 24, STEEL, "Metal", "cyl" },
		{ 1.12, 0.04, 24, 1.53, 0.45, 24.6, BRASS, "Metal", "cyl" },
		{ 1.3, 1.73, 0.5, 1.35, 1.78, 26, STEEL, "Metal", "cyl" },
		{ 1.1, 1.53, 26, 1.55, 1.98, 26.6, BRASS, "Metal", "cyl" },
		-- the drummer's stool
		{ 0.2, 0.92, 0.5, 0.26, 0.98, 9, STEEL, "Metal", "cyl" },
		{ 0.06, 0.78, 9, 0.4, 1.12, 11, BLACK, "Fabric", "cyl" },
	}
end)

thing("guitarstand", "Guitar on a Stand", "decor", 1, 1, function()
	return {
		{ 0.3, 0.3, 0, 0.36, 0.7, 1, BLACK, "Metal" },
		{ 0.3, 0.47, 0, 0.36, 0.53, 14, BLACK, "Metal" },
		{ 0.36, 0.3, 0, 0.7, 0.36, 1, BLACK, "Metal" },
		{ 0.36, 0.64, 0, 0.7, 0.7, 1, BLACK, "Metal" },
		-- the body, the neck and the head
		{ 0.38, 0.24, 2, 0.5, 0.76, 13, 0xd9883a, "Wood", "cyl" },
		{ 0.38, 0.3, 11, 0.5, 0.7, 19, 0xd9883a, "Wood", "cyl" },
		{ 0.5, 0.42, 8, 0.51, 0.58, 13, BLACK, nil, "cyl" },
		{ 0.41, 0.46, 19, 0.47, 0.54, 33, WOOD_DARK, "Wood" },
		{ 0.4, 0.44, 33, 0.48, 0.56, 37, WOOD_DARK, "Wood" },
		{ 0.47, 0.49, 5, 0.475, 0.51, 33, CREAM, nil },
		{ 0.42, 0.41, 34, 0.46, 0.44, 35, STEEL, "Metal" },
		{ 0.42, 0.56, 34, 0.46, 0.59, 35, STEEL, "Metal" },
	}
end)

thing("recordplayer", "Record Player", "party", 1, 1, function(state: number)
	return {
		{ 0.2, 0.2, 0, 0.26, 0.26, 10, WOOD_DARK, "Wood" },
		{ 0.2, 0.74, 0, 0.26, 0.8, 10, WOOD_DARK, "Wood" },
		{ 0.74, 0.2, 0, 0.8, 0.26, 10, WOOD_DARK, "Wood" },
		{ 0.74, 0.74, 0, 0.8, 0.8, 10, WOOD_DARK, "Wood" },
		{ 0.16, 0.16, 10, 0.84, 0.84, 15, 0x3fa8a0, nil },
		{ 0.84, 0.22, 11, 0.85, 0.78, 14, 0xd9c7a0, "Fabric" },
		-- the record, its label, the arm, a little light
		{ 0.24, 0.22, 15, 0.7, 0.68, 15.6, BLACK, nil, "cyl" },
		{ 0.4, 0.38, 15.6, 0.54, 0.52, 15.8, if state == 1 then RED else YELLOW, nil, "cyl" },
		{ 0.72, 0.66, 15, 0.8, 0.74, 17, STEEL, "Metal", "cyl" },
		{ 0.56, 0.5, 16.4, 0.78, 0.72, 17, STEEL, "Metal" },
		{ 0.72, 0.24, 15, 0.78, 0.3, 15.6, if state == 1 then 0x7cf08a else 0x5a6a5a, if state == 1 then "Neon" else nil, "ball" },
		-- records leaning underneath
		{ 0.3, 0.28, 0, 0.34, 0.72, 8, RED, nil },
		{ 0.36, 0.28, 0, 0.4, 0.72, 8, NAVY, nil },
		{ 0.42, 0.28, 0, 0.46, 0.72, 8, YELLOW, nil },
		{ 0.48, 0.28, 0, 0.52, 0.72, 8, 0x2f8a55, nil },
	}
end, { toggle = true, use = "toggle", useLabel = "Spin" })

thing("musicstand", "Music Stand", "decor", 1, 1, function()
	return {
		{ 0.34, 0.34, 0, 0.66, 0.66, 1, BLACK, "Metal", "cyl" },
		{ 0.47, 0.47, 1, 0.53, 0.53, 22, BLACK, "Metal", "cyl" },
		{ 0.5, 0.2, 21, 0.54, 0.8, 30, BLACK, "Metal" },
		{ 0.54, 0.2, 21, 0.6, 0.8, 22, BLACK, "Metal" },
		{ 0.54, 0.24, 22, 0.55, 0.49, 29.5, CREAM, nil },
		{ 0.54, 0.51, 22, 0.55, 0.76, 29.5, CREAM, nil },
		{ 0.55, 0.28, 27, 0.555, 0.46, 27.5, BLACK, nil },
		{ 0.55, 0.28, 25, 0.555, 0.46, 25.5, BLACK, nil },
		{ 0.55, 0.54, 27, 0.555, 0.72, 27.5, BLACK, nil },
		{ 0.55, 0.54, 25, 0.555, 0.72, 25.5, BLACK, nil },
	}
end)

-- Modern ------------------------------------------------------------------
-- The first of the furniture styles. Every piece is a Blender model cut into
-- plain parts (tools/blender/style_sets.py) that are painted here; the one
-- block below each piece only tells the game how big it is.

local WALNUT, STEEL, LINEN, MUSTARD, CHALK, BRASS, DEEPTEAL = 0x8a5a3c, 0x2e3138, 0xe4ddd0, 0xe0a83a, 0xf4f1ea, 0xd9a441, 0x3e8e8a
local function size(u0: number, v0: number, u1: number, v1: number, tall: number): () -> { Box }
	return function()
		return { { u0, v0, 0, u1, v1, tall, LINEN, "Fabric" } }
	end
end
-- `tint` = which part of the kit players can recolour (0 = none).
local function styled(id: string, name: string, category: string, w: number, d: number, tall: number, tint: number, kit: { { any } }, more: { [string]: any }?)
	local extra = table.clone(more or {})
	extra.kit = kit
	extra.tint = if tint > 0 then tint else nil
	thing(id, name, category, w, d, size(0.1, 0.1, w - 0.1, d - 0.1, tall), extra)
end
local function sofaSeat(height: number, forward: number): { [string]: any }
	local out = seat(height)
	out.seatForward = forward
	return out
end

styled("modernsofa", "Modern Sofa", "seats", 1, 2, 25, 3, {
	{ "modernSofaBase", WALNUT, "Wood" }, { "modernSofaLegs", STEEL, "Metal" }, { "modernSofaFabric", LINEN, "Fabric" }, { "modernSofaPillow", MUSTARD, "Fabric" },
}, sofaSeat(13, 0.6))
styled("modernarmchair", "Modern Armchair", "seats", 1, 1, 26, 2, {
	{ "modernArmchairLegs", WALNUT, "Wood" }, { "modernArmchairFabric", DEEPTEAL, "Fabric" }, { "modernArmchairPillow", LINEN, "Fabric" },
}, sofaSeat(13, 0.55))
styled("modernchair", "Modern Chair", "seats", 1, 1, 28, 2, {
	{ "modernChairLegs", WALNUT, "Wood" }, { "modernChairShell", MUSTARD, "Fabric" },
}, sofaSeat(13, 0.3))
styled("moderntable", "Modern Dining Table", "tables", 1, 2, 22, 1, {
	{ "modernTableTop", WALNUT, "Wood" }, { "modernTableLegs", STEEL, "Metal" },
}, { top = 22 })
styled("moderncoffee", "Modern Coffee Table", "tables", 1, 1, 11, 1, {
	{ "modernCoffeeTop", WALNUT, "Wood" }, { "modernCoffeeLegs", STEEL, "Metal" }, { "modernCoffeeDecor", CHALK, "SmoothPlastic" },
})
styled("modernlamp", "Arc Lamp", "lights", 1, 1, 44, 3, {
	{ "modernLampBase", CHALK, "Marble" }, { "modernLampArm", BRASS, "Metal" }, { "modernLampShade", STEEL, "Metal" }, { "modernLampGlow", 0xffe9b0, "Neon" },
})
styled("modernshelf", "Open Shelf", "decor", 1, 2, 54, 3, {
	{ "modernShelfFrame", STEEL, "Metal" }, { "modernShelfBoards", WALNUT, "Wood" }, { "modernShelfBooksA", MUSTARD, "SmoothPlastic" },
	{ "modernShelfBooksB", DEEPTEAL, "SmoothPlastic" }, { "modernShelfDecor", CHALK, "SmoothPlastic" }, { "modernShelfLeaf", LEAF, "SmoothPlastic" },
}, { rotations = { 0, 1, 2, 3 } })
styled("modernrug", "Modern Rug", "decor", 2, 2, 1, 1, {
	{ "modernRugBase", LINEN, "Fabric" }, { "modernRugLinesA", STEEL, "Fabric" }, { "modernRugLinesB", MUSTARD, "Fabric" },
}, { walkable = true, top = 1 })
styled("modernplant", "Fiddle Leaf Plant", "decor", 1, 1, 44, 2, {
	{ "modernPlantStand", WALNUT, "Wood" }, { "modernPlantPot", CHALK, "SmoothPlastic" }, { "modernPlantLeaf", LEAF, "SmoothPlastic" },
})
styled("modernsideboard", "Modern Sideboard", "tables", 1, 2, 19, 2, {
	{ "modernSideboardBody", WALNUT, "Wood" }, { "modernSideboardDoors", CHALK, "SmoothPlastic" }, { "modernSideboardMetal", BRASS, "Metal" },
}, { top = 19 })
styled("modernmirror", "Arch Mirror", "decor", 1, 1, 36, 1, {
	{ "modernMirrorFrame", BRASS, "Metal" }, { "modernMirrorGlass", 0xbfe3ee, "Glass" },
})

-- Scandinavian -------------------------------------------------------------
-- Light birch, white and pale grey, splayed round legs, spindle backs.

local BIRCH, FOG, WOOL, DUSTY, BASKET = 0xd9b88a, 0xb9bec4, 0xefe6d6, 0x8fb3c4, 0xc9a36a

styled("scandisofa", "Nordic Sofa", "seats", 1, 2, 25, 2, {
	{ "scandiSofaWood", BIRCH, "Wood" }, { "scandiSofaFabric", FOG, "Fabric" }, { "scandiSofaThrow", WOOL, "Fabric" },
}, sofaSeat(13, 0.6))
styled("scandichair", "Spindle Chair", "seats", 1, 1, 28, 2, {
	{ "scandiChairWood", BIRCH, "Wood" }, { "scandiChairPad", WOOL, "Fabric" },
}, sofaSeat(13, 0.3))
styled("scandistool", "Fleece Stool", "seats", 1, 1, 15, 2, {
	{ "scandiStoolWood", BIRCH, "Wood" }, { "scandiStoolFleece", CHALK, "Fabric" },
}, sofaSeat(14, 0))
styled("scandibench", "Hallway Bench", "seats", 1, 2, 17, 2, {
	{ "scandiBenchWood", BIRCH, "Wood" }, { "scandiBenchPad", FOG, "Fabric" }, { "scandiBenchBasket", BASKET, "Fabric" },
}, sofaSeat(14, 0.1))
styled("scanditable", "Round Dining Table", "tables", 1, 1, 22, 1, {
	{ "scandiTableTop", CHALK, "SmoothPlastic" }, { "scandiTableLegs", BIRCH, "Wood" }, { "scandiTableDecor", DUSTY, "SmoothPlastic" }, { "scandiTableLeaf", LEAF, "SmoothPlastic" },
})
styled("scandilamp", "Tripod Lamp", "lights", 1, 1, 46, 0, {
	{ "scandiLampLegs", BIRCH, "Wood" }, { "scandiLampShade", 0xf3e6c4, "Neon" },
})
styled("scandishelf", "Ladder Shelf", "decor", 1, 1, 48, 2, {
	{ "scandiShelfWood", BIRCH, "Wood" }, { "scandiShelfDecor", CHALK, "SmoothPlastic" }, { "scandiShelfLeaf", LEAF, "SmoothPlastic" },
})
styled("scandirug", "Round Wool Rug", "decor", 2, 2, 1, 1, {
	{ "scandiRugBase", WOOL, "Fabric" }, { "scandiRugRing", DUSTY, "Fabric" },
}, { walkable = true, top = 1 })
styled("scandiplant", "Basket Plant", "decor", 1, 1, 26, 1, {
	{ "scandiPlantBasket", BASKET, "Fabric" }, { "scandiPlantLeaf", LEAF, "SmoothPlastic" },
})
styled("scandidresser", "Nordic Dresser", "tables", 1, 2, 23, 1, {
	{ "scandiDresserBody", CHALK, "SmoothPlastic" }, { "scandiDresserWood", BIRCH, "Wood" },
}, { top = 23 })

-- Mid-Century Modern --------------------------------------------------------
-- Warm teak lifted on splayed peg legs with brass caps; kidney and shell
-- shapes; mustard, burnt orange and teal.

local TEAK, OCHRE, BURNT, ATOMIC, CAPS, SHELL, TWEED = 0x9a5b2e, 0xd4a12a, 0xd0652b, 0x2f7f7e, 0xc9a24a, 0xefe6d2, 0x3b3a38

styled("mcmsofa", "Lounge Sofa", "seats", 1, 2, 23, 3, {
	{ "mcmSofaWood", TEAK, "Wood" }, { "mcmSofaMetal", CAPS, "Metal" }, { "mcmSofaFabric", OCHRE, "Fabric" }, { "mcmSofaButtons", ATOMIC, "Fabric" },
}, sofaSeat(14, 0.6))
styled("mcmarmchair", "Open-Arm Lounger", "seats", 1, 1, 25, 3, {
	{ "mcmArmchairWood", TEAK, "Wood" }, { "mcmArmchairMetal", CAPS, "Metal" }, { "mcmArmchairFabric", ATOMIC, "Fabric" },
}, sofaSeat(13, 0.55))
styled("mcmchair", "Shell Chair", "seats", 1, 1, 27, 1, {
	{ "mcmChairShell", BURNT, "SmoothPlastic" }, { "mcmChairLegs", TEAK, "Wood" },
}, sofaSeat(14, 0.3))
styled("mcmpod", "Pod Chair", "seats", 1, 1, 26, 2, {
	{ "mcmPodShell", SHELL, "SmoothPlastic" }, { "mcmPodFabric", BURNT, "Fabric" }, { "mcmPodBase", CAPS, "Metal" },
}, sofaSeat(14, 0.4))
styled("mcmtable", "Pedestal Table", "tables", 1, 1, 22, 1, {
	{ "mcmTableTop", SHELL, "SmoothPlastic" }, { "mcmTableFoot", SHELL, "SmoothPlastic" }, { "mcmTableDecor", BURNT, "SmoothPlastic" },
})
styled("mcmcoffee", "Kidney Table", "tables", 1, 1, 10, 0, {
	{ "mcmCoffeeTop", TEAK, "Wood" }, { "mcmCoffeeLegs", TWEED, "Metal" },
})
styled("mcmlamp", "Twin Cone Lamp", "lights", 1, 1, 38, 2, {
	{ "mcmLampStem", CAPS, "Metal" }, { "mcmLampShadeA", ATOMIC, "SmoothPlastic" }, { "mcmLampShadeB", BURNT, "SmoothPlastic" }, { "mcmLampGlow", 0xffe9b0, "Neon" },
})
styled("mcmcredenza", "Record Credenza", "tables", 1, 2, 23, 2, {
	{ "mcmCredenzaWood", TEAK, "Wood" }, { "mcmCredenzaDoorA", OCHRE, "SmoothPlastic" }, { "mcmCredenzaDoorB", ATOMIC, "SmoothPlastic" },
	{ "mcmCredenzaDark", TWEED, "SmoothPlastic" }, { "mcmCredenzaMetal", CAPS, "Metal" },
}, { top = 23 })
styled("mcmrug", "Atomic Rug", "decor", 2, 2, 1, 1, {
	{ "mcmRugBase", SHELL, "Fabric" }, { "mcmRugShapesA", BURNT, "Fabric" }, { "mcmRugShapesB", ATOMIC, "Fabric" },
}, { walkable = true, top = 1 })
styled("mcmplant", "Snake Plant", "decor", 1, 1, 32, 2, {
	{ "mcmPlantWood", TEAK, "Wood" }, { "mcmPlantPot", SHELL, "SmoothPlastic" }, { "mcmPlantLeaf", LEAF, "SmoothPlastic" },
})
styled("mcmcart", "Boomerang Cart", "decor", 1, 1, 24, 0, {
	{ "mcmCartWood", TEAK, "Wood" }, { "mcmCartMetal", CAPS, "Metal" }, { "mcmCartGlass", 0xbfe3ee, "Glass" }, { "mcmCartFruit", BURNT, "SmoothPlastic" },
})

-- Japandi --------------------------------------------------------------------
-- The lowest line: oak boxes on dark plinths, oat linen, charcoal, paper
-- lanterns and slatted wood. Nothing shines.

local OAK, SMOKED, OAT, MUSHROOM, SUMI, CLAY, SAGE, RICE = 0xc29a6b, 0x5e4433, 0xdcd2c0, 0xa89a8a, 0x2b2926, 0xb57a5a, 0x8c9479, 0xefeae0

styled("japandisofa", "Low Oak Sofa", "seats", 1, 2, 19, 3, {
	{ "japandiSofaFrame", OAK, "Wood" }, { "japandiSofaFeet", SUMI, "Wood" }, { "japandiSofaFabric", OAT, "Fabric" }, { "japandiSofaBolster", CLAY, "Fabric" },
}, sofaSeat(9, 0.6))
styled("japandichair", "Woven Chair", "seats", 1, 1, 25, 2, {
	{ "japandiChairFrame", OAK, "Wood" }, { "japandiChairSeat", MUSHROOM, "Fabric" },
}, sofaSeat(13, 0.3))
styled("japandicushion", "Floor Cushion", "seats", 1, 1, 6, 2, {
	{ "japandiCushionBase", OAK, "Wood" }, { "japandiCushionFabric", SAGE, "Fabric" },
}, sofaSeat(6, 0))
styled("japanditea", "Tea Table", "tables", 1, 1, 8, 2, {
	{ "japandiTeaFrame", OAK, "Wood" }, { "japandiTeaTop", SUMI, "Slate" }, { "japandiTeaSet", RICE, "SmoothPlastic" },
})
styled("japanditable", "Slab Dining Table", "tables", 1, 2, 20, 1, {
	{ "japandiTableFrame", OAK, "Wood" }, { "japandiTableDecor", SUMI, "SmoothPlastic" },
}, { top = 20 })
styled("japandilamp", "Paper Lantern", "lights", 1, 1, 33, 0, {
	{ "japandiLampFrame", SMOKED, "Wood" }, { "japandiLampPaper", 0xf6ead0, "Neon" },
})
styled("japandishelf", "Low Slat Shelf", "decor", 1, 2, 23, 1, {
	{ "japandiShelfFrame", OAK, "Wood" }, { "japandiShelfCeramic", RICE, "SmoothPlastic" }, { "japandiShelfDark", SUMI, "SmoothPlastic" },
})
styled("japandirug", "Oat Rug", "decor", 2, 2, 1, 1, {
	{ "japandiRugBase", OAT, "Fabric" }, { "japandiRugLine", SUMI, "Fabric" },
}, { walkable = true, top = 1 })
styled("japandibonsai", "Bonsai", "decor", 1, 1, 24, 1, {
	{ "japandiBonsaiBowl", CLAY, "SmoothPlastic" }, { "japandiBonsaiTrunk", SMOKED, "Wood" }, { "japandiBonsaiLeaf", SAGE, "SmoothPlastic" },
})
styled("japandisideboard", "Slat Sideboard", "tables", 1, 2, 18, 2, {
	{ "japandiSideboardFrame", OAK, "Wood" }, { "japandiSideboardSlats", SMOKED, "Wood" }, { "japandiSideboardDark", SUMI, "SmoothPlastic" }, { "japandiSideboardCeramic", RICE, "SmoothPlastic" },
}, { top = 18 })
styled("japandiscreen", "Paper Screen", "decor", 1, 2, 33, 1, {
	{ "japandiScreenFrame", SMOKED, "Wood" }, { "japandiScreenPaper", RICE, "SmoothPlastic" },
})

-- Industrial -----------------------------------------------------------------
-- Black pipe frames with fat joints, plank tops, cart wheels, worn leather.

local BLACKSTEEL, GUNMETAL, PINE, WEATHERED, COGNAC, CANVAS, BRICKRED, COPPER, CONCRETE = 0x2a2a2c, 0x55585c, 0x8a6342, 0x5a4535, 0x8e4a24, 0x8f8a80, 0x9c4a32, 0xb87333, 0xb5b2ac

styled("indussofa", "Loft Leather Sofa", "seats", 1, 2, 24, 2, {
	{ "indusSofaMetal", BLACKSTEEL, "Metal" }, { "indusSofaLeather", COGNAC, "Leather" }, { "indusSofaThrow", CANVAS, "Fabric" },
}, sofaSeat(13, 0.6))
styled("indusarmchair", "Frame Armchair", "seats", 1, 1, 24, 2, {
	{ "indusArmchairMetal", BLACKSTEEL, "Metal" }, { "indusArmchairLeather", COGNAC, "Leather" },
}, sofaSeat(12, 0.5))
styled("induschair", "Factory Chair", "seats", 1, 1, 26, 1, {
	{ "indusChairMetal", GUNMETAL, "Metal" }, { "indusChairSeat", PINE, "Wood" },
}, sofaSeat(13, 0.3))
styled("industable", "Trestle Table", "tables", 1, 2, 21, 0, {
	{ "indusTableWood", PINE, "WoodPlanks" }, { "indusTableMetal", BLACKSTEEL, "Metal" },
}, { top = 21 })
styled("induscart", "Foundry Cart Table", "tables", 1, 1, 10, 0, {
	{ "indusCartWood", PINE, "WoodPlanks" }, { "indusCartMetal", BLACKSTEEL, "Metal" }, { "indusCartWheels", GUNMETAL, "Metal" },
})
styled("induslamp", "Cage Lamp", "lights", 1, 1, 44, 0, {
	{ "indusLampMetal", BLACKSTEEL, "Metal" }, { "indusLampBulb", 0xffd98a, "Neon" },
})
styled("indusshelf", "Pipe Shelf", "decor", 1, 2, 50, 4, {
	{ "indusShelfMetal", BLACKSTEEL, "Metal" }, { "indusShelfWood", PINE, "WoodPlanks" }, { "indusShelfStuff", WEATHERED, "Wood" }, { "indusShelfAccent", COPPER, "Metal" },
})
styled("indusrug", "Faded Rug", "decor", 2, 2, 1, 1, {
	{ "indusRugBase", BRICKRED, "Fabric" }, { "indusRugPattern", 0x2f3a4c, "Fabric" }, { "indusRugWorn", CANVAS, "Fabric" },
}, { walkable = true, top = 1 })
styled("indusplant", "Bucket Plant", "decor", 1, 1, 26, 1, {
	{ "indusPlantBucket", CONCRETE, "Metal" }, { "indusPlantLeaf", LEAF, "SmoothPlastic" },
})
styled("induslocker", "Locker Bank", "decor", 1, 1, 43, 2, {
	{ "indusLockerBody", GUNMETAL, "Metal" }, { "indusLockerDoors", 0x5e7a74, "Metal" }, { "indusLockerDark", BLACKSTEEL, "Metal" },
})
styled("induschest", "Drawer Chest", "tables", 1, 2, 20, 2, {
	{ "indusChestMetal", BLACKSTEEL, "Metal" }, { "indusChestDrawers", GUNMETAL, "Metal" }, { "indusChestWood", PINE, "WoodPlanks" }, { "indusChestAccent", COPPER, "Metal" },
}, { top = 20 })

-- Bauhaus --------------------------------------------------------------------
-- One bent chrome tube does the structure; flat red, yellow and blue blocks.

local CHROME, BAUBLACK, STUDIO, SIGNALRED, PRIMYELLOW, PRIMBLUE = 0xc9ced3, 0x1e1e1f, 0xf2f0ea, 0xc8281e, 0xf2c230, 0x1f4e9c

styled("bausofa", "Tube Frame Sofa", "seats", 1, 2, 22, 2, {
	{ "bauSofaMetal", CHROME, "Metal" }, { "bauSofaLeather", BAUBLACK, "Leather" }, { "bauSofaAccent", SIGNALRED, "Fabric" },
}, sofaSeat(10, 0.6))
styled("bauarmchair", "Sling Armchair", "seats", 1, 1, 23, 2, {
	{ "bauArmchairMetal", CHROME, "Metal" }, { "bauArmchairSling", BAUBLACK, "Leather" },
}, sofaSeat(7, 0.4))
styled("bauchair", "Cantilever Chair", "seats", 1, 1, 26, 2, {
	{ "bauChairMetal", CHROME, "Metal" }, { "bauChairSling", BAUBLACK, "Leather" },
}, sofaSeat(13, 0.3))
styled("baustool", "Loop Stool", "seats", 1, 1, 11, 2, {
	{ "bauStoolMetal", CHROME, "Metal" }, { "bauStoolPad", PRIMYELLOW, "Leather" },
}, sofaSeat(11, 0))
styled("bautable", "Workshop Table", "tables", 1, 2, 20, 2, {
	{ "bauTableMetal", CHROME, "Metal" }, { "bauTableTop", STUDIO, "SmoothPlastic" }, { "bauTableDecor", PRIMBLUE, "SmoothPlastic" },
}, { top = 20 })
styled("baucoffee", "Glass Disc Table", "tables", 1, 1, 9, 0, {
	{ "bauCoffeeMetal", CHROME, "Metal" }, { "bauCoffeeGlass", 0xbfd9da, "Glass", "clear" },
})
styled("baulamp", "Dome Lamp", "lights", 1, 1, 37, 0, {
	{ "bauLampMetal", CHROME, "Metal" }, { "bauLampShade", 0xfff6e0, "Neon" },
})
styled("baushelf", "Grid Shelf", "decor", 1, 2, 38, 2, {
	{ "bauShelfMetal", BAUBLACK, "Metal" }, { "bauShelfWhite", STUDIO, "SmoothPlastic" }, { "bauShelfRed", SIGNALRED, "SmoothPlastic" },
	{ "bauShelfYellow", PRIMYELLOW, "SmoothPlastic" }, { "bauShelfBlue", PRIMBLUE, "SmoothPlastic" },
})
styled("baurug", "Shapes Rug", "decor", 2, 2, 1, 1, {
	{ "bauRugBase", STUDIO, "Fabric" }, { "bauRugRed", SIGNALRED, "Fabric" }, { "bauRugYellow", PRIMYELLOW, "Fabric" },
	{ "bauRugBlue", PRIMBLUE, "Fabric" }, { "bauRugLine", BAUBLACK, "Fabric" },
}, { walkable = true, top = 1 })
styled("bauplant", "Blade Plant", "decor", 1, 1, 26, 1, {
	{ "bauPlantPot", STUDIO, "SmoothPlastic" }, { "bauPlantLeaf", 0x3f7f4a, "SmoothPlastic" },
})
styled("baucabinet", "Colour Block Cabinet", "tables", 1, 2, 20, 1, {
	{ "bauCabinetBody", STUDIO, "SmoothPlastic" }, { "bauCabinetMetal", CHROME, "Metal" }, { "bauCabinetWhite", 0xe4e1d8, "SmoothPlastic" },
	{ "bauCabinetRed", SIGNALRED, "SmoothPlastic" }, { "bauCabinetYellow", PRIMYELLOW, "SmoothPlastic" }, { "bauCabinetBlue", PRIMBLUE, "SmoothPlastic" },
}, { top = 20 })

-- Art Deco -------------------------------------------------------------------
-- Heavy bodies on plinths with one brass band, stepped tops, sunbursts.

local LACQUER, EBONY, DECOBRASS, EMERALD, CHAMPAGNE, BURGUNDY, MARBLE, SMOKEMIRROR, PEACOCK = 0x141414, 0x3b2418, 0xd8b04c, 0x1f5e4b, 0xe8dcc2, 0x6e1f2e, 0xece8e1, 0x9fa5a8, 0x1c6e7a

styled("decosofa", "Fluted Velvet Sofa", "seats", 1, 2, 21, 1, {
	{ "decoSofaVelvet", EMERALD, "Fabric" }, { "decoSofaPlinth", LACQUER, "SmoothPlastic" }, { "decoSofaBrass", DECOBRASS, "SmoothPlastic" }, { "decoSofaCushion", CHAMPAGNE, "Fabric" },
}, sofaSeat(10, 0.6))
styled("decotub", "Tub Chair", "seats", 1, 1, 20, 1, {
	{ "decoTubVelvet", BURGUNDY, "Fabric" }, { "decoTubPlinth", LACQUER, "SmoothPlastic" }, { "decoTubBrass", DECOBRASS, "SmoothPlastic" },
}, sofaSeat(10, 0.3))
styled("decochair", "Fan Chair", "seats", 1, 1, 26, 2, {
	{ "decoChairFrame", LACQUER, "SmoothPlastic" }, { "decoChairVelvet", PEACOCK, "Fabric" }, { "decoChairBrass", DECOBRASS, "SmoothPlastic" },
}, sofaSeat(14, 0.3))
styled("decotable", "Pedestal Table", "tables", 1, 2, 20, 0, {
	{ "decoTableLacquer", LACQUER, "SmoothPlastic" }, { "decoTableBrass", DECOBRASS, "SmoothPlastic" },
}, { top = 20 })
styled("decocoffee", "Marble Step Table", "tables", 1, 1, 9, 1, {
	{ "decoCoffeeStone", MARBLE, "Marble" }, { "decoCoffeeBase", LACQUER, "SmoothPlastic" }, { "decoCoffeeBrass", DECOBRASS, "SmoothPlastic" },
}, { top = 9 })
styled("decolamp", "Tiered Lamp", "lights", 1, 1, 37, 0, {
	{ "decoLampBase", LACQUER, "SmoothPlastic" }, { "decoLampBrass", DECOBRASS, "SmoothPlastic" }, { "decoLampShade", 0xfff1d0, "Neon" },
})
styled("decoshelf", "Skyline Bookcase", "decor", 1, 1, 44, 4, {
	{ "decoShelfLacquer", LACQUER, "SmoothPlastic" }, { "decoShelfWood", EBONY, "Wood" }, { "decoShelfBrass", DECOBRASS, "SmoothPlastic" }, { "decoShelfBooks", BURGUNDY, "SmoothPlastic" },
})
styled("decorug", "Sunburst Rug", "decor", 2, 2, 1, 1, {
	{ "decoRugBase", LACQUER, "Fabric" }, { "decoRugCream", CHAMPAGNE, "Fabric" }, { "decoRugGold", DECOBRASS, "Fabric" },
}, { walkable = true, top = 1 })
styled("decopalm", "Urn Palm", "decor", 1, 1, 30, 1, {
	{ "decoPalmUrn", LACQUER, "SmoothPlastic" }, { "decoPalmBrass", DECOBRASS, "SmoothPlastic" }, { "decoPalmLeaf", 0x3c7a46, "SmoothPlastic" },
})
styled("decocabinet", "Sunrise Cabinet", "tables", 1, 2, 29, 0, {
	{ "decoCabinetLacquer", LACQUER, "SmoothPlastic" }, { "decoCabinetWood", 0x7a4a2a, "Wood" }, { "decoCabinetBrass", DECOBRASS, "SmoothPlastic" }, { "decoCabinetMirror", SMOKEMIRROR, "Metal" },
})
styled("decovanity", "Fan Console", "decor", 1, 1, 27, 0, {
	{ "decoVanityLacquer", LACQUER, "SmoothPlastic" }, { "decoVanityStone", MARBLE, "Marble" }, { "decoVanityMirror", SMOKEMIRROR, "Metal" }, { "decoVanityBrass", DECOBRASS, "SmoothPlastic" },
})

-- Traditional ----------------------------------------------------------------
-- Dark polished wood, rolled arms, a camel back, turned and curved legs.

do
	local MAHOGANY, CHERRYWOOD, DAMASK, WARMCREAM, FOREST, DEEPNAVY, OLDBRASS, GOLDEN, CREAMSTONE = 0x5a2e1b, 0x8b4a2b, 0x6b1e2a, 0xede3cc, 0x2f4a34, 0x1f2e4a, 0xb8964e, 0xc9a23a, 0xe6ddcb

	styled("tradsofa", "Camelback Sofa", "seats", 1, 2, 21, 1, {
		{ "tradSofaFabric", DAMASK, "Fabric" }, { "tradSofaPillow", WARMCREAM, "Fabric" }, { "tradSofaWood", MAHOGANY, "Wood" },
	}, sofaSeat(10, 0.6))
	styled("tradwing", "Wingback Chair", "seats", 1, 1, 26, 1, {
		{ "tradWingFabric", FOREST, "Fabric" }, { "tradWingCushion", WARMCREAM, "Fabric" }, { "tradWingWood", MAHOGANY, "Wood" },
	}, sofaSeat(11, 0.4))
	styled("tradchair", "Splat Back Chair", "seats", 1, 1, 28, 2, {
		{ "tradChairWood", MAHOGANY, "Wood" }, { "tradChairFabric", GOLDEN, "Fabric" },
	}, sofaSeat(14, 0.3))
	styled("tradtable", "Turned Leg Table", "tables", 1, 2, 20, 0, {
		{ "tradTableWood", MAHOGANY, "Wood" }, { "tradTableBrass", OLDBRASS, "SmoothPlastic" }, { "tradTableLinen", WARMCREAM, "Fabric" },
	}, { top = 20 })
	styled("tradcoffee", "Two Tier Table", "tables", 1, 1, 9, 2, {
		{ "tradCoffeeWood", MAHOGANY, "Wood" }, { "tradCoffeeBooks", DEEPNAVY, "SmoothPlastic" }, { "tradCoffeeChina", WARMCREAM, "SmoothPlastic" },
	})
	styled("tradlamp", "Brass Column Lamp", "lights", 1, 1, 35, 0, {
		{ "tradLampWood", MAHOGANY, "Wood" }, { "tradLampBrass", OLDBRASS, "SmoothPlastic" }, { "tradLampShade", 0xfff0cf, "Neon" },
	})
	styled("tradcase", "Cornice Bookcase", "decor", 1, 1, 41, 3, {
		{ "tradCaseWood", MAHOGANY, "Wood" }, { "tradCasePanel", CHERRYWOOD, "Wood" }, { "tradCaseBooks", FOREST, "SmoothPlastic" }, { "tradCaseBrass", OLDBRASS, "SmoothPlastic" },
	})
	styled("tradrug", "Medallion Rug", "decor", 2, 2, 1, 1, {
		{ "tradRugBase", 0x8a2a2a, "Fabric" }, { "tradRugNavy", DEEPNAVY, "Fabric" }, { "tradRugCream", WARMCREAM, "Fabric" }, { "tradRugGold", GOLDEN, "Fabric" },
	}, { walkable = true, top = 1 })
	styled("tradfern", "Urn Fern", "decor", 1, 1, 26, 3, {
		{ "tradFernStand", MAHOGANY, "Wood" }, { "tradFernUrn", 0xf4f1ea, "SmoothPlastic" }, { "tradFernBlue", 0x2e4f8a, "SmoothPlastic" }, { "tradFernLeaf", 0x4c8a46, "SmoothPlastic" },
	})
	styled("tradboard", "Marble Top Sideboard", "tables", 1, 2, 19, 0, {
		{ "tradBoardWood", MAHOGANY, "Wood" }, { "tradBoardPanel", CHERRYWOOD, "Wood" }, { "tradBoardBrass", OLDBRASS, "SmoothPlastic" }, { "tradBoardStone", CREAMSTONE, "Marble" },
	})
	styled("tradclock", "Tall Case Clock", "decor", 1, 1, 42, 0, {
		{ "tradClockWood", MAHOGANY, "Wood" }, { "tradClockPanel", CHERRYWOOD, "Wood" }, { "tradClockFace", WARMCREAM, "SmoothPlastic" }, { "tradClockBrass", OLDBRASS, "SmoothPlastic" },
	})
end

-- Contemporary ---------------------------------------------------------------
-- Soft rounded masses near the floor; boucle beside travertine, oak and brass.

do
	local BOUCLE, GREIGE, SATINOAK, TRAVERTINE, BRUSHBRASS, BRUSHSTEEL, SOFTBLACK, TERRACOTTA, SOFTSAGE = 0xeee9e1, 0xbfb6a8, 0xb48a60, 0xd9c7a8, 0xc4a868, 0x9da2a6, 0x262626, 0xc2603f, 0x9aaa8f

	styled("contempsofa", "Pebble Curve Sofa", "seats", 1, 2, 17, 1, {
		{ "contempSofaFabric", BOUCLE, "Fabric" }, { "contempSofaPlinth", SOFTBLACK, "SmoothPlastic" }, { "contempSofaPillow", TERRACOTTA, "Fabric" },
	}, sofaSeat(9, 0.4))
	styled("contemptub", "Ribbed Tub Chair", "seats", 1, 1, 19, 2, {
		{ "contempTubFabric", GREIGE, "Fabric" }, { "contempTubRibs", TERRACOTTA, "Fabric" }, { "contempTubMetal", BRUSHBRASS, "SmoothPlastic" },
	}, sofaSeat(10, 0.3))
	styled("contempchair", "Shell Chair", "seats", 1, 1, 24, 1, {
		{ "contempChairFabric", SOFTSAGE, "Fabric" }, { "contempChairMetal", BRUSHSTEEL, "Metal" },
	}, sofaSeat(14, 0.3))
	styled("contemptable", "Oval Stone Table", "tables", 1, 2, 20, 2, {
		{ "contempTableStone", TRAVERTINE, "Sandstone" }, { "contempTableWood", SATINOAK, "Wood" }, { "contempTableAccent", SOFTBLACK, "SmoothPlastic" },
	}, { top = 20 })
	styled("contempcoffee", "Nesting Rounds", "tables", 1, 1, 9, 1, {
		{ "contempCoffeeStone", TRAVERTINE, "Sandstone" }, { "contempCoffeeMetal", BRUSHBRASS, "SmoothPlastic" },
	})
	styled("contempside", "Slab and Sphere Table", "tables", 1, 1, 12, 2, {
		{ "contempSideStone", TRAVERTINE, "Sandstone" }, { "contempSideMetal", BRUSHBRASS, "SmoothPlastic" }, { "contempSideAccent", TERRACOTTA, "SmoothPlastic" },
	})
	styled("contemplamp", "Globe Sculpture Lamp", "lights", 1, 1, 35, 0, {
		{ "contempLampStone", TRAVERTINE, "Sandstone" }, { "contempLampMetal", BRUSHBRASS, "SmoothPlastic" }, { "contempLampGlow", 0xfff3d6, "Neon" },
	})
	styled("contempshelf", "Arch Shelf", "decor", 1, 1, 40, 1, {
		{ "contempShelfFrame", GREIGE, "SmoothPlastic" }, { "contempShelfWood", SATINOAK, "Wood" }, { "contempShelfStone", TRAVERTINE, "Sandstone" }, { "contempShelfAccent", TERRACOTTA, "SmoothPlastic" },
	})
	styled("contemprug", "Pebble Rug", "decor", 2, 2, 1, 1, {
		{ "contempRugBase", BOUCLE, "Fabric" }, { "contempRugTone", GREIGE, "Fabric" }, { "contempRugAccent", TERRACOTTA, "Fabric" },
	}, { walkable = true, top = 1 })
	styled("contempplant", "Paddle Leaf Plant", "decor", 1, 1, 27, 1, {
		{ "contempPlantPot", SOFTBLACK, "SmoothPlastic" }, { "contempPlantLeaf", 0x4a8a4e, "SmoothPlastic" },
	})
	styled("contempboard", "Fluted Sideboard", "tables", 1, 2, 18, 1, {
		{ "contempBoardWood", SATINOAK, "Wood" }, { "contempBoardMetal", BRUSHBRASS, "SmoothPlastic" }, { "contempBoardStone", TRAVERTINE, "Sandstone" }, { "contempBoardAccent", TERRACOTTA, "SmoothPlastic" },
	}, { top = 18 })
end

-- Minimalist -----------------------------------------------------------------
-- Pure blocks and thin slabs that float on a dark shadow gap. One colour each.

do
	local GALLERY, IVORY, BLEACHED, CHARCOALOAK, HONED, RECESS, MUTEDOCHRE, DEEPMOSS = 0xf2f0eb, 0xe6e0d4, 0xd6c3a3, 0x4a3f37, 0xa9a59e, 0x1c1c1c, 0xb88a4a, 0x4f5b45

	styled("minisofa", "Block Sofa", "seats", 1, 2, 16, 1, {
		{ "miniSofaBody", GALLERY, "SmoothPlastic" }, { "miniSofaFabric", IVORY, "Fabric" }, { "miniSofaShadow", RECESS, "SmoothPlastic" },
	}, sofaSeat(9, 0.6))
	styled("minicube", "Cube Armchair", "seats", 1, 1, 17, 1, {
		{ "miniCubeBody", BLEACHED, "Wood" }, { "miniCubeFabric", IVORY, "Fabric" }, { "miniCubeShadow", RECESS, "SmoothPlastic" },
	}, sofaSeat(10, 0.4))
	styled("minichair", "Slab Chair", "seats", 1, 1, 25, 1, {
		{ "miniChairBody", CHARCOALOAK, "Wood" },
	}, sofaSeat(12, 0.3))
	styled("minitable", "Slab Table", "tables", 1, 2, 20, 1, {
		{ "miniTableBody", BLEACHED, "Wood" }, { "miniTableStone", HONED, "Concrete" },
	}, { top = 20 })
	styled("minicoffee", "Block Table", "tables", 1, 1, 7, 1, {
		{ "miniCoffeeBody", GALLERY, "SmoothPlastic" }, { "miniCoffeeShadow", RECESS, "SmoothPlastic" },
	}, { top = 7 })
	styled("minilamp", "Light Column", "lights", 1, 1, 31, 1, {
		{ "miniLampBody", CHARCOALOAK, "Wood" }, { "miniLampGlow", 0xfff4dc, "Neon" },
	})
	styled("minibench", "Monolith Bench", "seats", 1, 2, 10, 1, {
		{ "miniBenchBody", HONED, "Concrete" }, { "miniBenchShadow", RECESS, "SmoothPlastic" },
	}, sofaSeat(10, 0))
	styled("miniconsole", "Folded Console", "tables", 1, 1, 21, 2, {
		{ "miniConsoleBody", GALLERY, "SmoothPlastic" }, { "miniConsoleInner", MUTEDOCHRE, "SmoothPlastic" }, { "miniConsoleStone", HONED, "Concrete" },
	})
	styled("minirug", "Plain Rug", "decor", 2, 2, 1, 1, {
		{ "miniRugBase", IVORY, "Fabric" },
	}, { walkable = true, top = 1 })
	styled("miniplant", "Single Branch", "decor", 1, 1, 31, 1, {
		{ "miniPlantPot", HONED, "Concrete" }, { "miniPlantShadow", RECESS, "SmoothPlastic" }, { "miniPlantLeaf", DEEPMOSS, "SmoothPlastic" },
	})
	styled("miniboard", "Reveal Line Sideboard", "tables", 1, 2, 15, 1, {
		{ "miniBoardBody", GALLERY, "SmoothPlastic" }, { "miniBoardShadow", RECESS, "SmoothPlastic" }, { "miniBoardAccent", MUTEDOCHRE, "SmoothPlastic" },
	}, { top = 15 })
end

-- Space Station (tools/blender/space_set.py): a friendly future in orange and white.
do
	local HULL, SAFETY, NIGHT, SILVER, SCREEN = 0xf0ece4, 0xe8702a, 0x2a2c3c, 0xb0b4c0, 0x4ab8dc
	styled("spacepod", "Star Pod", "seats", 1, 1, 28, 4, {
		{ "spacepodFoot", SILVER, "SmoothPlastic" }, { "spacepodShell", HULL, "SmoothPlastic" }, { "spacepodRim", SAFETY, "SmoothPlastic" }, { "spacepodCushion", DEEPTEAL, "Fabric" },
	}, sofaSeat(14, 0.35))
	styled("spacerocket", "Rocket Lamp", "lights", 1, 1, 38, 4, {
		{ "spacerocketPad", NIGHT, "SmoothPlastic" }, { "spacerocketFlame", 0xe8962a, "Neon", "on" }, { "spacerocketBody", HULL, "SmoothPlastic" },
		{ "spacerocketRed", 0xc93a30, "SmoothPlastic" }, { "spacerocketFrame", SILVER, "SmoothPlastic" }, { "spacerocketWindow", SCREEN, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("spacetable", "Planet Table", "tables", 1, 1, 21, 2, {
		{ "spacetableFoot", NIGHT, "SmoothPlastic" }, { "spacetablePlanet", 0xdb9a48, "SmoothPlastic" }, { "spacetableBands", 0xb86a30, "SmoothPlastic" },
		{ "spacetableRing", 0xf2dcae, "SmoothPlastic" }, { "spacetableTop", 0xcfe6f0, "Glass" },
	}, { top = 21 })
	styled("spacebot", "Robot Buddy", "fun", 1, 1, 30, 5, {
		{ "spacebotBody", HULL, "SmoothPlastic" }, { "spacebotHead", HULL, "SmoothPlastic" }, { "spacebotDark", NIGHT, "SmoothPlastic" }, { "spacebotEyes", SCREEN, "Neon" },
		{ "spacebotOrange", SAFETY, "SmoothPlastic" }, { "spacebotPanel", SILVER, "SmoothPlastic" }, { "spacebotHeart", 0xd83a44, "SmoothPlastic" },
	})
	styled("spacesuit", "Astronaut Suit", "decor", 1, 1, 34, 3, {
		{ "spacesuitStand", NIGHT, "SmoothPlastic" }, { "spacesuitCloth", HULL, "Fabric" }, { "spacesuitOrange", SAFETY, "SmoothPlastic" }, { "spacesuitPack", SILVER, "SmoothPlastic" },
		{ "spacesuitVisor", 0xd89a2c, "Glass" }, { "spacesuitLights", SCREEN, "Neon", "twinkle" },
	})
	styled("spaceflag", "Moon Flag", "decor", 1, 1, 29, 4, {
		{ "spaceflagMoon", 0xb4b4c0, "Concrete" }, { "spaceflagCraters", 0x8c8c9c, "Concrete" }, { "spaceflagPole", SILVER, "SmoothPlastic" }, { "spaceflagCloth", 0x2c356e, "Fabric" },
		{ "spaceflagStar", 0xffd24a, "SmoothPlastic" },
	})
	styled("spacerug", "Orbit Rug", "decor", 2, 2, 1, 1, {
		{ "spacerugBase", 0x232a52, "Fabric" }, { "spacerugOrbits", 0x9aa4dc, "Fabric" }, { "spacerugSun", 0xffc23a, "Fabric" }, { "spacerugWarm", SAFETY, "Fabric" }, { "spacerugCool", DEEPTEAL, "Fabric" },
	}, { walkable = true, top = 1 })
end

-- Rooftop Terrace (tools/blender/more_sets.py): teak, thick cushions and lantern light.
do
	local TEAK, CANVAS, SEA, CLAY, IRON, FLAME = 0xb98a5a, 0xf0e8da, 0x2f7f8a, 0xd9784a, 0x2a2a30, 0xe89a30
	styled("terracesofa", "Terrace Sofa", "seats", 1, 2, 24, 2, {
		{ "terraceSofaWood", TEAK, "Wood" }, { "terraceSofaFabric", CANVAS, "Fabric" }, { "terraceSofaPillow", SEA, "Fabric" }, { "terraceSofaThrow", CLAY, "Fabric" },
	}, sofaSeat(11, 0.5))
	styled("terracearmchair", "Terrace Armchair", "seats", 1, 1, 24, 2, {
		{ "terraceArmchairWood", TEAK, "Wood" }, { "terraceArmchairFabric", CANVAS, "Fabric" }, { "terraceArmchairPillow", CLAY, "Fabric" },
	}, sofaSeat(11, 0.5))
	styled("terracecoffee", "Candle Table", "tables", 1, 1, 14, 3, {
		{ "terraceCoffeeWood", TEAK, "Wood" }, { "terraceCoffeeTray", IRON, "SmoothPlastic" }, { "terraceCoffeeCandles", CANVAS, "SmoothPlastic" }, { "terraceCoffeeFlames", FLAME, "Neon", "twinkle" },
	})
	styled("terracetable", "Garden Table", "tables", 1, 1, 25, 1, {
		{ "terraceTableMetal", SEA, "SmoothPlastic" }, { "terraceTableGlass", 0xcfe6f0, "Glass", "clear" }, { "terraceTableGlow", FLAME, "Neon", "twinkle" },
	})
	styled("terracechair", "Folding Chair", "seats", 1, 1, 25, 1, {
		{ "terraceChairMetal", SEA, "SmoothPlastic" }, { "terraceChairSlats", TEAK, "Wood" },
	}, sofaSeat(12, 0.3))
	styled("terraceparasol", "Big Parasol", "decor", 1, 1, 47, 3, {
		{ "terraceParasolPole", TEAK, "Wood" }, { "terraceParasolA", CANVAS, "Fabric" }, { "terraceParasolB", CLAY, "Fabric" },
	})
	styled("terracelantern", "Three Lanterns", "lights", 1, 1, 17, 1, {
		{ "terraceLanternFrame", IRON, "SmoothPlastic" }, { "terraceLanternCandle", CANVAS, "SmoothPlastic" }, { "terraceLanternFlame", FLAME, "Neon", "on twinkle" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("terracetree", "Olive Tree", "decor", 1, 1, 36, 1, {
		{ "terraceTreePot", TEAK, "Wood" }, { "terraceTreeSoil", 0x4a3222, "SmoothPlastic" }, { "terraceTreeTrunk", 0x7a6248, "Wood" }, { "terraceTreeLeaf", 0x6f9a52, "SmoothPlastic", "sway" },
	})
	styled("terracescreen", "Flower Trellis", "decor", 1, 2, 38, 3, {
		{ "terraceScreenWood", TEAK, "Wood" }, { "terraceScreenVine", 0x4f8a4a, "SmoothPlastic" }, { "terraceScreenFlower", 0xe86aa0, "SmoothPlastic" },
	})
	styled("terracerug", "Striped Rug", "decor", 2, 2, 1, 2, {
		{ "terraceRugBase", CANVAS, "Fabric" }, { "terraceRugStripes", SEA, "Fabric" },
	}, { walkable = true, top = 1 })
	styled("terracepouf", "Woven Pouf", "seats", 1, 1, 13, 2, {
		{ "terracePoufWeave", 0xd9b77e, "Fabric" }, { "terracePoufCushion", CLAY, "Fabric" },
	}, sofaSeat(12, 0.1))
	styled("terracehammock", "Hammock", "seats", 1, 2, 22, 3, {
		{ "terraceHammockStand", TEAK, "Wood" }, { "terraceHammockRope", CANVAS, "Fabric" }, { "terraceHammockClothA", SEA, "Fabric" }, { "terraceHammockClothB", CANVAS, "Fabric" },
	}, sofaSeat(8, 0.1))
end

-- Architecture (tools/blender/more_sets.py): pieces that shape a room.
do
	local STONE, WHITE, GOLD, OAK, BRICK, IRON, FLAME = 0xf0e8da, 0xfffaf0, 0xd9b25a, 0x8a5232, 0xb0553c, 0x2a2a30, 0xe89a30
	local THROUGH = { walkable = true } -- you walk through it
	styled("archcolumn", "Marble Column", "decor", 1, 1, 46, 1, { { "archcolumnRibs", STONE, "SmoothPlastic" }, { "archcolumnGroove", 0xb8a890, "SmoothPlastic" }, { "archcolumnTrim", WHITE, "SmoothPlastic" } })
	styled("archruin", "Old Column", "decor", 1, 1, 22, 0, { { "archruinRibs", 0xe4dccb, "SmoothPlastic" }, { "archruinGroove", 0xa89a82, "SmoothPlastic" }, { "archruinBase", 0xcfc4ae, "SmoothPlastic" }, { "archruinIvy", 0x4f8a4a, "SmoothPlastic" } })
	styled("archway", "White Archway", "decor", 1, 2, 48, 1, { { "archwayWall", 0xf0d9c0, "SmoothPlastic" }, { "archwayTrim", WHITE, "SmoothPlastic" } }, THROUGH)
	styled("archbrick", "Brick Archway", "decor", 1, 2, 46, 2, {
		{ "archbrickMortar", 0xd8ccb8, "SmoothPlastic" }, { "archbrickBricks", BRICK, "SmoothPlastic" }, { "archbrickIron", IRON, "SmoothPlastic" }, { "archbrickGlow", FLAME, "Neon" },
	}, THROUGH)
	styled("archflower", "Flower Arch", "decor", 1, 2, 43, 3, {
		{ "archflowerFrame", WHITE, "SmoothPlastic" }, { "archflowerLeaf", 0x5a9a4f, "SmoothPlastic" }, { "archflowerPink", 0xf07aa8, "SmoothPlastic" }, { "archflowerWhite", 0xfff4f0, "SmoothPlastic" },
	}, THROUGH)
	styled("archhalf", "Half Wall", "decor", 1, 2, 19, 1, { { "archhalfWall", 0x3f7a78, "SmoothPlastic" }, { "archhalfCap", WHITE, "SmoothPlastic" } }, { top = 19.5 })
	styled("archrail", "Stone Railing", "decor", 1, 2, 22, 1, { { "archrailStone", STONE, "SmoothPlastic" }, { "archrailBalls", GOLD, "Metal" } })
	styled("archglass", "Glass Wall", "decor", 1, 2, 43, 1, { { "archglassFrame", IRON, "SmoothPlastic" }, { "archglassPane", 0xbfe3ee, "Glass", "clear" } })
	styled("archwindow", "Sunset Window", "decor", 1, 2, 48, 1, {
		{ "archwindowWall", 0xe8d4b8, "SmoothPlastic" }, { "archwindowTrim", WHITE, "SmoothPlastic" }, { "archwindowSky", 0xff9a5e, "SmoothPlastic" },
		{ "archwindowPot", BRICK, "SmoothPlastic" }, { "archwindowLeaf", 0x4f8a4a, "SmoothPlastic" },
	})
	styled("archstain", "Stained Glass", "decor", 1, 2, 48, 1, {
		{ "archstainStone", 0xb8b2a8, "SmoothPlastic" }, { "archstainSun", 0xd9a830, "Neon" }, { "archstainRayA", 0xc85030, "Neon" }, { "archstainRayB", 0xd88040, "Neon" },
		{ "archstainWaveA", 0x2468a8, "Neon" }, { "archstainWaveB", 0x3a98a8, "Neon" },
	})
	styled("archfire", "Grand Fireplace", "decor", 1, 2, 48, 1, {
		{ "archfireStone", 0xe2d6c2, "SmoothPlastic" }, { "archfirePanels", 0xfffaf0, "SmoothPlastic" }, { "archfireDark", IRON, "SmoothPlastic" }, { "archfireLogs", OAK, "Wood" },
		{ "archfireFlameA", 0xe8702a, "Neon", "on twinkle" }, { "archfireFlameB", 0xe8b040, "Neon", "on twinkle" },
		{ "archfireFrame", GOLD, "Metal" }, { "archfirePicture", 0x9ad0e8, "SmoothPlastic" }, { "archfireHills", 0x5a9a5a, "SmoothPlastic" }, { "archfireCandle", WHITE, "SmoothPlastic" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("archstair", "Winding Stair", "decor", 2, 2, 60, 1, { { "archstairSteps", OAK, "Wood" }, { "archstairIron", IRON, "SmoothPlastic" } })
	styled("archstage", "Round Stage", "decor", 2, 2, 6, 1, {
		{ "archstageBody", 0x7a3040, "SmoothPlastic" }, { "archstageTop", 0xb98a5a, "Wood" }, { "archstageLights", 0xe8b860, "Neon", "twinkle" },
	}, { walkable = true, top = 6.4 })
	styled("archniche", "Statue Niche", "decor", 1, 1, 41, 1, {
		{ "archnicheWall", 0xd9c4a4, "SmoothPlastic" }, { "archnicheTrim", WHITE, "SmoothPlastic" }, { "archnicheBack", 0x8a6a5a, "SmoothPlastic" }, { "archnicheBust", WHITE, "SmoothPlastic" },
	})
end

-- Velvet Lounge (tools/blender/more_sets.py): channelled velvet, brass and dark marble.
do
	local EMERALD, FOREST, BRASS, MARBLE, ROSE, BLUSH = 0x2f8a66, 0x1f6b4f, 0xd9b25a, 0x2c2c38, 0xc97860, 0xe09a80
	styled("velvetsofa", "Velvet Shell Sofa", "seats", 1, 2, 27, 2, {
		{ "velvetsofaSeat", BLUSH, "Fabric" }, { "velvetsofaBack", ROSE, "Fabric" }, { "velvetsofaBrass", BRASS, "SmoothPlastic" }, { "velvetsofaPillow", EMERALD, "Fabric" },
	}, sofaSeat(12, 0.5))
	styled("velvetchair", "Velvet Shell Chair", "seats", 1, 1, 22, 2, {
		{ "velvetchairSeat", BLUSH, "Fabric" }, { "velvetchairBack", ROSE, "Fabric" }, { "velvetchairBrass", BRASS, "SmoothPlastic" },
	}, sofaSeat(12, 0.3))
	styled("velvetstool", "Counter Stool", "seats", 1, 1, 23, 1, { { "velvetstoolSeat", EMERALD, "Fabric" }, { "velvetstoolBrass", BRASS, "SmoothPlastic" } }, sofaSeat(17, 0.2))
	styled("velvettable", "Marble Lamp Table", "tables", 1, 1, 25, 1, {
		{ "velvettableTop", MARBLE, "SmoothPlastic" }, { "velvettableBrass", BRASS, "SmoothPlastic" }, { "velvettableLamp", 0xe8b870, "Neon" },
	})
	styled("velvetcoffee", "Marble Coffee Table", "tables", 1, 2, 17, 1, {
		{ "velvetcoffeeTop", MARBLE, "SmoothPlastic" }, { "velvetcoffeeBrass", BRASS, "SmoothPlastic" }, { "velvetcoffeeGlass", 0xff9a40, "SmoothPlastic" }, { "velvetcoffeeFlower", 0xf0a0b0, "SmoothPlastic" },
	})
	styled("velvetlamp", "Fringe Lamp", "lights", 1, 1, 43, 2, {
		{ "velvetlampBrass", BRASS, "SmoothPlastic" }, { "velvetlampShade", ROSE, "Fabric" }, { "velvetlampFringe", 0xf0d090, "Fabric" }, { "velvetlampGlow", 0xe8c080, "Neon" },
	})
	styled("velvetrug", "Golden Fan Rug", "decor", 2, 2, 1, 1, { { "velvetrugBase", 0x17503c, "Fabric" }, { "velvetrugGold", BRASS, "SmoothPlastic" } }, { walkable = true, top = 1 })
	styled("velvetscreen", "Golden Fan Screen", "decor", 1, 2, 36, 2, { { "velvetscreenFrame", BRASS, "SmoothPlastic" }, { "velvetscreenCloth", FOREST, "Fabric" }, { "velvetscreenFan", 0xf0d080, "SmoothPlastic" } })
	styled("velvetcart", "Juice Cart", "tables", 1, 1, 24, 2, {
		{ "velvetcartBrass", BRASS, "SmoothPlastic" }, { "velvetcartShelf", MARBLE, "SmoothPlastic" }, { "velvetcartOrange", 0xff9a30, "SmoothPlastic" }, { "velvetcartBerry", 0xc03a70, "SmoothPlastic" }, { "velvetcartFruit", 0xf0c030, "SmoothPlastic" },
	})
	styled("velvetpalm", "Parlour Palm", "decor", 1, 1, 33, 1, { { "velvetpalmPot", BRASS, "SmoothPlastic" }, { "velvetpalmStem", 0x5a7a3a, "SmoothPlastic" }, { "velvetpalmLeaf", 0x3f8a4f, "SmoothPlastic", "sway" } })
	styled("velvetjuke", "Jukebox", "party", 1, 1, 28, 1, {
		{ "velvetjukeBody", 0x8a3a2a, "Wood" }, { "velvetjukeTube", 0xe89a30, "Neon", "on twinkle" }, { "velvetjukeGold", BRASS, "SmoothPlastic" }, { "velvetjukeGlass", 0xffe8b8, "SmoothPlastic" }, { "velvetjukeDisc", MARBLE, "SmoothPlastic" }, { "velvetjukeLabel", 0xe04a4a, "SmoothPlastic" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
end

-- Game Room (tools/blender/more_sets.py): buttons, pixels and bright plastic.
do
	local INK, GRAPE, AQUA, SUN, RED, LIME, PAPER, SKY = 0x2a2440, 0x6a3fc0, 0x2fc0c8, 0xffc83a, 0xf0405a, 0x50d060, 0xf4f0ff, 0x3a8af0
	local P = "SmoothPlastic"
	styled("playstool", "Button Stool", "seats", 1, 1, 15, 2, { { "playstoolBase", INK, P }, { "playstoolButton", RED, P }, { "playstoolRing", 0xd8a020, "Neon" } }, sofaSeat(14, 0.1))
	styled("playbag", "Bean Bag", "seats", 1, 1, 21, 1, { { "playbagBody", 0xff8a3a, "Fabric" }, { "playbagPatch", PAPER, "Fabric" } }, sofaSeat(10, 0.5))
	styled("playbench", "Controller Bench", "seats", 1, 2, 12, 1, {
		{ "playbenchBody", PAPER, P }, { "playbenchDark", INK, P }, { "playbenchRed", RED, P }, { "playbenchBlue", SKY, P }, { "playbenchYellow", SUN, P }, { "playbenchGreen", LIME, P },
	}, sofaSeat(12, 0.1))
	styled("playtable", "Snake Table", "tables", 1, 1, 18, 2, { { "playtableFrame", INK, P }, { "playtableGlow", 0x28a8b0, "Neon" }, { "playtableSnake", 0x38b048, "Neon" }, { "playtableFood", 0xd03048, "Neon" } }, { top = 18.8 })
	styled("playclaw", "Claw Machine", "fun", 1, 1, 43, 1, {
		{ "playclawBody", 0xf05a9a, P }, { "playclawTrim", SUN, P }, { "playclawSign", 0xfff0f6, "Neon", "twinkle" }, { "playclawStick", RED, P }, { "playclawGlass", 0xcfeeff, "Glass", "clear" },
		{ "playclawArm", 0xb8b8c8, P }, { "playclawToyA", 0x6ac0f0, P }, { "playclawToyB", 0xffa83a, P }, { "playclawToyC", LIME, P },
	})
	styled("playhockey", "Air Hockey", "fun", 1, 2, 18, 1, {
		{ "playhockeyBody", GRAPE, P }, { "playhockeyTop", PAPER, P }, { "playhockeyRail", AQUA, P }, { "playhockeyLines", RED, P }, { "playhockeyRed", RED, P }, { "playhockeyBlue", SKY, P },
	})
	styled("playhoop", "Hoop Machine", "fun", 1, 1, 46, 1, {
		{ "playhoopFrame", 0x3f5fb8, P }, { "playhoopBoard", PAPER, P }, { "playhoopRed", RED, P }, { "playhoopScore", RED, P }, { "playhoopNet", 0xffffff, P }, { "playhoopBall", 0xf08030, P },
	})
	styled("playlamp", "Pixel Star Lamp", "lights", 1, 1, 27, 1, { { "playlampStar", 0xd8a020, "Neon", "on" }, { "playlampBase", GRAPE, P }, { "playlampShine", 0xfff6c8, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("playtoken", "Token Machine", "fun", 1, 1, 37, 1, {
		{ "playtokenBody", 0x2f7fd0, P }, { "playtokenPanel", INK, P }, { "playtokenGold", SUN, P }, { "playtokenStamp", 0x8a5a10, P }, { "playtokenGlow", 0xe8c860, "Neon", "twinkle" },
	})
	styled("playracer", "Race Seat", "seats", 1, 1, 27, 2, {
		{ "playracerShell", INK, P }, { "playracerSeat", RED, P }, { "playracerStripe", PAPER, P }, { "playracerScreen", 0x3890c8, "Neon" }, { "playracerRoad", 0x3a3a4a, P }, { "playracerWheel", SUN, P },
	}, sofaSeat(9, -0.1))
	styled("playrug", "Pixel Heart Rug", "decor", 2, 2, 1, 3, { { "playrugBase", INK, "Fabric" }, { "playrugLine", 0xff70b0, "Fabric" }, { "playrugFill", 0xb03070, "Fabric" } }, { walkable = true, top = 1 })
	styled("playshelf", "Game Shelf", "decor", 1, 2, 38, 1, { { "playshelfFrame", GRAPE, P }, { "playshelfA", RED, P }, { "playshelfB", AQUA, P }, { "playshelfC", SUN, P }, { "playshelfCup", 0xf0c040, P } })
end

-- Cottage (tools/blender/more_sets.py): flowers, ruffles and painted wood.
do
	local P = "SmoothPlastic"
	local MILK, SAGE, PINK, BUTTER, OAK, LEAF, IRON, BRASS = 0xfffaf0, 0x8fb89a, 0xf0a0b8, 0xffd060, 0xb98a5a, 0x5a9a4f, 0x3a3a44, 0xd9b25a
	styled("cottagesofa", "Daisy Sofa", "seats", 1, 2, 25, 1, { { "cottagesofaBody", SAGE, "Fabric" }, { "cottagesofaSkirt", 0x6f9a7c, "Fabric" }, { "cottagesofaPetal", MILK, P }, { "cottagesofaHeart", BUTTER, P } }, sofaSeat(13, 0.6))
	styled("cottagechair", "Heart Chair", "seats", 1, 1, 28, 2, { { "cottagechairWood", MILK, P }, { "cottagechairCushion", PINK, "Fabric" }, { "cottagechairHeart", 0xe0607a, P } }, sofaSeat(14, 0.3))
	styled("cottagetable", "Tea Table", "tables", 1, 1, 22, 1, {
		{ "cottagetableCloth", 0xf6c8d4, "Fabric" }, { "cottagetableLace", MILK, P }, { "cottagetableLeg", OAK, "Wood" }, { "cottagetableTea", 0x7ab0d0, P }, { "cottagetableCake", 0xd88a9a, P },
	})
	styled("cottagebench", "Garden Bench", "seats", 1, 2, 26, 2, { { "cottagebenchWood", MILK, P }, { "cottagebenchPillow", SAGE, "Fabric" }, { "cottagebenchFlower", MILK, P } }, sofaSeat(11, 0.4))
	styled("cottagehutch", "Plate Dresser", "decor", 1, 2, 41, 1, {
		{ "cottagehutchWood", SAGE, P }, { "cottagehutchTop", 0xe8c890, "Wood" }, { "cottagehutchKnob", BRASS, P }, { "cottagehutchPlate", MILK, P }, { "cottagehutchBlue", 0x4a80c0, P }, { "cottagehutchFlower", PINK, P },
	})
	styled("cottagelamp", "Tulip Lamp", "lights", 1, 1, 40, 3, {
		{ "cottagelampStem", LEAF, P }, { "cottagelampPot", 0xc87850, P }, { "cottagelampPetals", PINK, P }, { "cottagelampGlow", 0xe8b868, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("cottagerug", "Daisy Rug", "decor", 2, 2, 1, 3, { { "cottagerugPetal", MILK, "Fabric" }, { "cottagerugLine", 0xd8cdb8, "Fabric" }, { "cottagerugHeart", BUTTER, "Fabric" } }, { walkable = true, top = 1 })
	styled("cottagebarrow", "Flower Barrow", "decor", 1, 1, 19, 1, {
		{ "cottagebarrowWood", OAK, "Wood" }, { "cottagebarrowWheel", IRON, P }, { "cottagebarrowLeaf", LEAF, P }, { "cottagebarrowPink", PINK, P }, { "cottagebarrowYellow", BUTTER, P }, { "cottagebarrowBlue", 0x7a90e0, P },
	})
	styled("cottagestove", "Kettle Stove", "decor", 1, 1, 44, 1, {
		{ "cottagestoveIron", IRON, P }, { "cottagestoveDoor", BRASS, P }, { "cottagestoveFire", 0xe8702a, "Neon", "on twinkle" }, { "cottagestoveKettle", 0xd04a3a, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("cottagebird", "Birdhouse", "decor", 1, 1, 37, 2, { { "cottagebirdWood", MILK, P }, { "cottagebirdRoof", 0xd0604a, P }, { "cottagebirdHole", IRON, P }, { "cottagebirdBird", 0x5aa0e0, P }, { "cottagebirdBeak", 0xf0a030, P } })
	styled("cottagewell", "Wishing Well", "decor", 2, 2, 45, 6, {
		{ "cottagewellStone", 0xb8b0a4, P }, { "cottagewellMortar", 0x8a8278, P }, { "cottagewellWater", 0x4ab0d8, P }, { "cottagewellWood", OAK, "Wood" }, { "cottagewellRope", 0xe0cfa0, P }, { "cottagewellRoof", 0xb0553c, P }, { "cottagewellVine", LEAF, P },
	})
end

-- Tropical (tools/blender/more_sets.py): bamboo, big leaves and the sea.
do
	local P = "SmoothPlastic"
	local CANE, WHITE, LEAF, CORAL, SEA, SUN, BROWN = 0xd9b060, 0xfffaf0, 0x3f9a5a, 0xf0705a, 0x3ab0c8, 0xffc83a, 0x8a5232
	styled("tikisofa", "Bamboo Sofa", "seats", 1, 2, 23, 2, { { "tikisofaCane", CANE, P }, { "tikisofaCushion", WHITE, "Fabric" }, { "tikisofaLeaf", LEAF, P } }, sofaSeat(12, 0.6))
	styled("tikichair", "Peacock Chair", "seats", 1, 1, 33, 3, { { "tikichairRattan", CANE, P }, { "tikichairWeave", 0xe8c890, P }, { "tikichairCushion", CORAL, "Fabric" } }, sofaSeat(13, 0.4))
	styled("tikistool", "Drum Stool", "seats", 1, 1, 14, 1, { { "tikistoolWood", BROWN, P }, { "tikistoolSkin", 0xf0dcb8, P }, { "tikistoolRope", WHITE, P } }, sofaSeat(14, 0))
	styled("tikitable", "Surfboard Table", "tables", 1, 2, 16, 1, {
		{ "tikitableBoard", SEA, P }, { "tikitableStripe", WHITE, P }, { "tikitableLegs", CANE, P }, { "tikitableCoconut", BROWN, P }, { "tikitableMilk", WHITE, P }, { "tikitableFlower", CORAL, P },
	})
	styled("tikihut", "Juice Hut", "decor", 1, 2, 47, 3, {
		{ "tikihutCane", CANE, P }, { "tikihutTop", BROWN, P }, { "tikihutThatch", 0xd8b870, P }, { "tikihutRidge", 0xa87a3a, P }, { "tikihutFruit", 0xf0a030, P }, { "tikihutLeaf", LEAF, P },
	})
	styled("tikitorch", "Island Torch", "lights", 1, 1, 41, 1, {
		{ "tikitorchCane", CANE, P }, { "tikitorchBand", BROWN, P }, { "tikitorchFlameA", 0xe8602a, "Neon", "on twinkle" }, { "tikitorchFlameB", 0xe8a030, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("tikisurf", "Surfboard Rack", "decor", 1, 1, 43, 2, {
		{ "tikisurfStand", CANE, P }, { "tikisurfA", SUN, P }, { "tikisurfAStripe", CORAL, P }, { "tikisurfB", SEA, P }, { "tikisurfBFlower", WHITE, P },
	})
	styled("tikipalm", "Coconut Palm", "decor", 1, 1, 48, 2, {
		{ "tikipalmTrunk", 0xa87a4a, P }, { "tikipalmPot", 0xd8c8a8, P }, { "tikipalmSand", 0xf0dca8, P }, { "tikipalmLeaf", LEAF, P }, { "tikipalmNut", 0x6a4028, P },
	})
	styled("tikiparrot", "Parrot Perch", "decor", 1, 1, 30, 2, {
		{ "tikiparrotStand", CANE, P }, { "tikiparrotBody", 0xe83a3a, P }, { "tikiparrotWing", 0x2f7fe0, P }, { "tikiparrotTail", SUN, P }, { "tikiparrotFace", WHITE, P }, { "tikiparrotBeak", 0x2a2a30, P },
	})
	styled("tikiclam", "Pearl Clam", "decor", 1, 1, 17, 1, { { "tikiclamShell", 0xf6c8d0, P }, { "tikiclamBed", 0xd870a0, P }, { "tikiclamPearl", WHITE, P } })
	styled("tikirug", "Big Leaf Rug", "decor", 2, 2, 1, 1, { { "tikirugLeaf", LEAF, "Fabric" }, { "tikirugVein", 0x9ad88a, "Fabric" } }, { walkable = true, top = 1 })
	styled("tikicanoe", "Canoe Shelf", "decor", 1, 1, 45, 1, {
		{ "tikicanoeHull", CORAL, P }, { "tikicanoeShelf", CANE, P }, { "tikicanoeA", SEA, P }, { "tikicanoeB", SUN, P }, { "tikicanoeLeaf", LEAF, P },
	})
end

-- Museum (tools/blender/more_sets.py): treasures with a little card, and a bench to look from.
do
	local P = "SmoothPlastic"
	local BRASS, STONE, WOOD, RED = 0xe0b04a, 0xd8d0c4, 0x6a3a24, 0xb02a3a
	styled("museumdino", "T-Rex Bones", "decor", 2, 2, 41, 1, {
		{ "museumdinoBone", 0xf4e6c8, P }, { "museumdinoTooth", 0xffffff, P }, { "museumdinoEye", 0x3a2a24, P }, { "museumdinoPlinth", WOOD, "Wood" }, { "museumdinoBrass", BRASS, P },
	})
	styled("museumbench", "Museum Bench", "seats", 1, 2, 13, 2, { { "museumbenchWood", WOOD, "Wood" }, { "museumbenchLeather", RED, P }, { "museumbenchButton", BRASS, P } }, sofaSeat(12, 0.2))
	styled("museumrope", "Velvet Rope", "decor", 1, 1, 18, 2, { { "museumropeBrass", BRASS, P }, { "museumropeRope", RED, P } })
	styled("museumcase", "Crown Case", "decor", 1, 1, 29, 3, {
		{ "museumcaseWood", WOOD, "Wood" }, { "museumcaseBrass", BRASS, P }, { "museumcasePillow", RED, "Fabric" }, { "museumcaseCrown", 0xffc83a, P }, { "museumcaseGem", 0x3ac0e0, P, "twinkle" }, { "museumcaseGlass", 0xd8f0ff, "Glass", "clear" },
	})
	styled("museumknight", "Knight's Armour", "decor", 1, 1, 37, 4, {
		{ "museumknightSteel", 0xa8b4c4, P }, { "museumknightDark", 0x2a2a34, P }, { "museumknightBase", WOOD, "Wood" }, { "museumknightPlume", RED, P }, { "museumknightSword", 0xe0e6f0, P }, { "museumknightGold", BRASS, P },
	})
	styled("museumglobe", "Big Globe", "decor", 1, 1, 26, 2, { { "museumglobeSea", 0x3a8ad0, P }, { "museumglobeLand", 0x7ac05a, P }, { "museumglobeWood", WOOD, "Wood" }, { "museumglobeBrass", BRASS, P } })
	styled("museumvase", "Ancient Vase", "decor", 1, 1, 31, 1, { { "museumvaseClay", 0xd87840, P }, { "museumvaseBlack", 0x2a2226, P }, { "museumvaseStone", STONE, P } })
	styled("museumbust", "Music Lover", "decor", 1, 1, 31, 3, { { "museumbustStone", STONE, P }, { "museumbustMarble", 0xf6f2ea, P }, { "museumbustPhones", 0xf05a8a, P }, { "museumbustShine", 0x40e0e0, P } })
	styled("museumeasel", "Painter's Easel", "decor", 1, 1, 35, 4, {
		{ "museumeaselWood", 0xb98a5a, "Wood" }, { "museumeaselCanvas", 0xfff8ea, P }, { "museumeaselSky", 0x7ac8f0, P }, { "museumeaselHill", 0x5aa860, P }, { "museumeaselSun", 0xffc83a, P },
	})
	styled("museummeteor", "Warm Meteor", "lights", 1, 1, 25, 1, { { "museummeteorRock", 0x5a4a5a, P }, { "museummeteorGlow", 0xe8702a, "Neon", "on twinkle" }, { "museummeteorStand", STONE, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("museumrug", "Star Carpet", "decor", 2, 2, 1, 1, { { "museumrugRed", RED, "Fabric" }, { "museumrugGold", BRASS, "Fabric" }, { "museumrugFringe", 0xf6e8c8, "Fabric" } }, { walkable = true, top = 1 })
	styled("museumlamp", "Picture Lamp", "lights", 1, 1, 37, 2, { { "museumlampBrass", BRASS, P }, { "museumlampShade", 0x2f6a4f, P }, { "museumlampBulb", 0xe8c070, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
end

-- Diner (tools/blender/more_sets.py): red vinyl, chrome edges, milkshakes and neon.
do
	local P = "SmoothPlastic"
	local RED, CHROME, WHITE, MINT, PINK, CREAM, GOLD = 0xd8303a, 0x9aa8b8, 0xfff8ee, 0x58c8b0, 0xf28ab0, 0xfff0d0, 0xffc83a
	styled("dinerbooth", "Diner Booth", "seats", 1, 2, 27, 1, { { "dinerboothRed", RED, P }, { "dinerboothWhite", WHITE, P }, { "dinerboothChrome", CHROME, P } }, sofaSeat(12, 0.4))
	styled("dinerstool", "Counter Stool", "seats", 1, 1, 16, 2, { { "dinerstoolChrome", CHROME, P }, { "dinerstoolRed", RED, P } }, sofaSeat(16, 0))
	styled("dinertable", "Lunch Table", "tables", 1, 2, 21, 1, {
		{ "dinertableTop", MINT, P }, { "dinertableChrome", CHROME, P }, { "dinertablePlate", WHITE, P }, { "dinertableBun", 0xe09a4a, P }, { "dinertableMeat", 0x7a4028, P }, { "dinertableLettuce", 0x7ac04a, P }, { "dinertableRed", RED, P },
	})
	styled("dinercounter", "Diner Counter", "tables", 1, 2, 30, 1, {
		{ "dinercounterRed", RED, P }, { "dinercounterChrome", CHROME, P }, { "dinercounterTop", WHITE, P }, { "dinercounterCake", PINK, P }, { "dinercounterCherry", RED, P }, { "dinercounterDome", 0xd8f0ff, "Glass", "clear" },
	})
	styled("dinerfountain", "Soda Fountain", "decor", 1, 1, 32, 1, { { "dinerfountainRed", MINT, P }, { "dinerfountainChrome", CHROME, P }, { "dinerfountainWhite", WHITE, P }, { "dinerfountainTaps", RED, P } })
	styled("dinershake", "Giant Milkshake", "decor", 1, 1, 41, 2, {
		{ "dinershakeGlass", 0xd8f0ff, "Glass", "clear" }, { "dinershakeMilk", PINK, P }, { "dinershakeCream", WHITE, P }, { "dinershakeCherry", RED, P }, { "dinershakeStraw", MINT, P }, { "dinershakeSprinkle", GOLD, P },
	})
	styled("dinergum", "Gumball Machine", "decor", 1, 1, 33, 1, {
		{ "dinergumRed", RED, P }, { "dinergumChrome", CHROME, P }, { "dinergumGlass", 0xd8f0ff, "Glass", "clear" }, { "dinergumA", GOLD, P }, { "dinergumB", 0x3a9ae0, P }, { "dinergumC", PINK, P }, { "dinergumD", 0x6ac86a, P },
	})
	styled("dinersign", "Eat Here Sign", "lights", 1, 1, 46, 1, {
		{ "dinersignRed", RED, P }, { "dinersignYellow", GOLD, P }, { "dinersignLetters", 0xe8c8a0, "Neon", "on" }, { "dinersignBulbs", 0xe8b860, "Neon", "on twinkle" }, { "dinersignPole", CHROME, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("dinerfridge", "Soda Fridge", "decor", 1, 1, 38, 1, {
		{ "dinerfridgeRed", RED, P }, { "dinerfridgeChrome", CHROME, P }, { "dinerfridgeLight", 0xc8d8dc, "Neon" }, { "dinerfridgeSodaA", 0xf08a2a, P }, { "dinerfridgeSodaB", 0x4ab86a, P }, { "dinerfridgeSodaC", 0x9a4ac0, P },
	})
	styled("dinercar", "Tail Fin Sofa", "seats", 1, 2, 26, 1, {
		{ "dinercarPaint", 0xf08aa8, P }, { "dinercarSeat", CREAM, P }, { "dinercarChrome", CHROME, P }, { "dinercarTyre", 0x2a2a30, P }, { "dinercarLight", RED, P },
	}, sofaSeat(12, 0.6))
	styled("dinerrug", "Checkerboard Rug", "decor", 2, 2, 1, 1, { { "dinerrugRed", RED, "Fabric" }, { "dinerrugWhite", WHITE, "Fabric" }, { "dinerrugBlack", 0x2a2a34, "Fabric" } }, { walkable = true, top = 1 })
	styled("dinerfries", "Giant French Fries", "decor", 1, 1, 29, 1, { { "dinerfriesBox", RED, P }, { "dinerfriesStripe", WHITE, P }, { "dinerfriesGlow", 0xf6c040, P } })
end

-- Moroccan (tools/blender/more_sets.py): carved wood, brass lanterns, jewel cushions and star tiles.
do
	local P = "SmoothPlastic"
	local WOOD, BRASS, TEAL, RUBY, SAND, SAFFRON, COBALT, WHITE, PLUM = 0x7a4428, 0xd8a03a, 0x1f8f8c, 0xb8304a, 0xe8b888, 0xf0a030, 0x2a5fc0, 0xfff4e0, 0x7a3a8a
	styled("marosofa", "Courtyard Sofa", "seats", 1, 2, 23, 3, {
		{ "marosofaBase", WOOD, "Wood" }, { "marosofaGold", BRASS, P }, { "marosofaSeat", TEAL, "Fabric" }, { "marosofaBack", RUBY, "Fabric" }, { "marosofaPillowA", SAFFRON, "Fabric" }, { "marosofaPillowB", PLUM, "Fabric" },
	}, sofaSeat(12, 0.6))
	styled("marochair", "Keyhole Chair", "seats", 1, 1, 37, 2, { { "marochairWood", WOOD, "Wood" }, { "marochairCushion", TEAL, "Fabric" }, { "marochairGold", BRASS, P } }, sofaSeat(14, 0.4))
	styled("maropouf", "Leather Pouf", "seats", 1, 1, 10, 1, { { "maropoufLeather", 0xc8703a, P }, { "maropoufStitch", WHITE, P } }, sofaSeat(10, 0))
	styled("marotea", "Mint Tea Table", "tables", 1, 1, 17, 2, {
		{ "maroteaWood", WOOD, "Wood" }, { "maroteaBrass", BRASS, P }, { "maroteaStar", TEAL, P }, { "maroteaGlass", 0x7ac05a, P },
	})
	styled("marolamp", "Lantern Hoop", "lights", 1, 1, 41, 1, {
		{ "marolampBrass", BRASS, P }, { "marolampGlowA", 0xd86a2a, "Neon", "on" }, { "marolampGlowB", 0xc89a3a, "Neon", "on twinkle" }, { "marolampGlowC", 0x2aa8a0, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("maroarch", "Keyhole Arch", "decor", 1, 2, 51, 1, { { "maroarchWall", SAND, P }, { "maroarchTrim", WHITE, P }, { "maroarchTileA", TEAL, P }, { "maroarchTileB", SAFFRON, P } }, { walkable = true })
	styled("maroscreen", "Carved Star Screen", "decor", 1, 2, 39, 1, { { "maroscreenWood", WOOD, "Wood" }, { "maroscreenPanel", TEAL, P }, { "maroscreenGold", BRASS, P } })
	styled("marofount", "Courtyard Fountain", "decor", 2, 2, 23, 3, {
		{ "marofountWall", WHITE, P }, { "marofountRim", SAND, P }, { "marofountTileA", COBALT, P }, { "marofountWater", 0x5ac8e0, P }, { "marofountPetal", 0xf05a7a, P, "bob" },
	})
	styled("maroroll", "Basket of Rugs", "decor", 1, 1, 28, 1, {
		{ "marorollBasket", 0xd8a868, P }, { "marorollA", RUBY, "Fabric" }, { "marorollB", TEAL, "Fabric" }, { "marorollC", SAFFRON, "Fabric" }, { "marorollStripe", WHITE, "Fabric" },
	})
	styled("marocamel", "Dressed Up Camel", "decor", 1, 1, 30, 2, { { "marocamelBody", 0xd89a5a, P }, { "marocamelSaddle", RUBY, "Fabric" }, { "marocamelGold", SAFFRON, P }, { "marocamelFace", 0x2a1c18, P } })
	styled("marorug", "Star Rug", "decor", 2, 2, 1, 1, { { "marorugBase", RUBY, "Fabric" }, { "marorugStar", 0x1a6a78, "Fabric" }, { "marorugGold", SAFFRON, "Fabric" } }, { walkable = true, top = 1 })
	styled("marotree", "Orange Tree", "decor", 1, 1, 39, 1, {
		{ "marotreePot", COBALT, P }, { "marotreeTile", WHITE, P }, { "marotreeTrunk", 0x8a5c3a, P }, { "marotreeLeaf", 0x3f8f4a, P }, { "marotreeFruit", 0xf08a2a, P },
	})
end

-- Castle (tools/blender/more_sets.py): toy-castle stone, red banners, gold and a baby dragon.
do
	local P = "SmoothPlastic"
	local STONE, PALE, RED, GOLD, WOOD, IRON, BLUE = 0x5f6880, 0x8a93ac, 0xc02a3a, 0xe8b03a, 0x7a4a2c, 0x34343e, 0x3a6ad0
	styled("castlethrone", "Royal Throne", "seats", 1, 1, 38, 2, { { "castlethroneStone", PALE, P }, { "castlethroneCloth", RED, "Fabric" }, { "castlethroneGold", GOLD, P }, { "castlethroneGem", 0x3ac0e0, P, "twinkle" } }, sofaSeat(12, 0.5))
	styled("castlebench", "Great Hall Bench", "seats", 1, 2, 25, 3, { { "castlebenchWood", WOOD, "Wood" }, { "castlebenchFur", 0xe8dcc8, "Fabric" }, { "castlebenchPillow", RED, "Fabric" } }, sofaSeat(13, 0.4))
	styled("castletable", "Round Table", "tables", 2, 2, 21, 2, { { "castletableWood", WOOD, "Wood" }, { "castletableRed", RED, P }, { "castletableGold", GOLD, P } })
	styled("castlewall", "Castle Wall", "decor", 1, 2, 38, 3, { { "castlewallStone", STONE, P }, { "castlewallLight", PALE, P }, { "castlewallBanner", RED, "Fabric" }, { "castlewallGold", GOLD, P } })
	styled("castletower", "Little Tower", "lights", 1, 1, 53, 3, {
		{ "castletowerStone", STONE, P }, { "castletowerLight", PALE, P }, { "castletowerRoof", BLUE, P }, { "castletowerGlow", 0xe0a040, "Neon", "on" }, { "castletowerFlag", RED, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("castletorch", "Iron Fire Bowl", "lights", 1, 1, 37, 1, { { "castletorchIron", IRON, P }, { "castletorchFlameA", 0xe8602a, "Neon", "on twinkle" }, { "castletorchFlameB", 0xe89020, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("castlechest", "Treasure Chest", "decor", 1, 1, 22, 1, { { "castlechestWood", WOOD, "Wood" }, { "castlechestIron", IRON, P }, { "castlechestGold", 0xffc83a, P }, { "castlechestGem", 0x3ac0e0, P, "twinkle" }, { "castlechestRuby", 0xe83a5a, P } })
	styled("castledragon", "Baby Dragon", "decor", 1, 1, 27, 1, {
		{ "castledragonBody", 0x4ab87a, P }, { "castledragonBelly", 0xf6e0a0, P }, { "castledragonWing", 0x2a8a6a, P }, { "castledragonEye", 0x22202a, P }, { "castledragonShine", 0xffffff, P }, { "castledragonGold", 0xffc83a, P },
	})
	styled("castleshield", "Shield and Swords", "decor", 1, 1, 35, 2, { { "castleshieldGold", GOLD, P }, { "castleshieldRed", BLUE, P }, { "castleshieldSteel", 0xd0d8e4, P }, { "castleshieldWood", WOOD, "Wood" } })
	styled("castlerug", "Royal Carpet", "decor", 2, 2, 1, 1, { { "castlerugRed", RED, "Fabric" }, { "castlerugGold", GOLD, "Fabric" } }, { walkable = true, top = 1 })
	styled("castlesword", "Sword in the Stone", "decor", 1, 1, 34, 1, {
		{ "castleswordRock", STONE, P }, { "castleswordMoss", 0x5aa050, P }, { "castleswordSteel", 0xd0d8e4, P }, { "castleswordGold", GOLD, P }, { "castleswordGlow", 0x3ab0d8, "Neon", "twinkle" },
	})
end

-- Japanese Garden (tools/blender/more_sets.py): red lacquer, mossy stone, still water and blossom.
do
	local P = "SmoothPlastic"
	local RED, DARK, STONE, MOSS, WATER, GOLD, WHITE, CANE, WOOD, PINK = 0xd0382c, 0x2e2a36, 0x7a8094, 0x5f9a4a, 0x4ab0cc, 0xe8b03a, 0xfff8ee, 0x9ab050, 0x8a5634, 0xf28ab4
	styled("zenbench", "Tea House Bench", "seats", 1, 2, 42, 2, { { "zenbenchWood", WOOD, "Wood" }, { "zenbenchCloth", RED, "Fabric" }, { "zenbenchWhite", WHITE, P }, { "zenbenchSweet", PINK, P }, { "zenbenchPillow", 0x3a4a8a, "Fabric" } }, sofaSeat(11, 0.3))
	styled("zencushion", "Plum Cushion", "seats", 1, 1, 4, 1, { { "zencushionCloth", 0x4a4a9a, "Fabric" }, { "zencushionDot", PINK, "Fabric" } }, sofaSeat(4, 0))
	styled("zengate", "Red Garden Gate", "decor", 1, 2, 46, 1, { { "zengateRed", RED, P }, { "zengateDark", DARK, P }, { "zengateRope", 0xf0dca8, P } }, { walkable = true })
	styled("zenbridge", "Little Red Bridge", "decor", 1, 2, 22, 2, {
		{ "zenbridgeDeck", WOOD, P }, { "zenbridgeRed", RED, P }, { "zenbridgeGold", GOLD, P }, { "zenbridgeWater", WATER, P }, { "zenbridgeStone", STONE, P },
	})
	styled("zenkoi", "Koi Pond", "decor", 2, 2, 12, 2, {
		{ "zenkoiStone", STONE, P }, { "zenkoiWater", 0x2a8aa8, P }, { "zenkoiWhite", WHITE, P }, { "zenkoiOrange", 0xf07a2a, P }, { "zenkoiRed", RED, P }, { "zenkoiPad", MOSS, P }, { "zenkoiLotus", PINK, P },
	})
	styled("zenlantern", "Stone Lantern", "lights", 1, 1, 32, 1, { { "zenlanternStone", STONE, P }, { "zenlanternMoss", MOSS, P }, { "zenlanternGlow", 0xe0a040, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("zenblossom", "Cherry Blossom", "decor", 1, 1, 41, 4, {
		{ "zenblossomTrunk", 0x6a4434, P }, { "zenblossomBed", MOSS, P }, { "zenblossomStone", STONE, P }, { "zenblossomPink", 0xf080ac, P }, { "zenblossomPale", 0xffc8dc, P },
	})
	styled("zenspout", "Bamboo Fountain", "decor", 1, 1, 24, 1, { { "zenspoutCane", CANE, P }, { "zenspoutPin", WOOD, P }, { "zenspoutStone", STONE, P }, { "zenspoutWater", WATER, P }, { "zenspoutLeaf", 0x4a9a4a, P } })
	styled("zensand", "Sand Garden", "decor", 1, 2, 8, 1, { { "zensandFrame", WOOD, "Wood" }, { "zensandSand", 0xf2e4c8, P }, { "zensandLine", 0xd0bc98, P }, { "zensandStone", STONE, P }, { "zensandMoss", MOSS, P } })
	styled("zendrum", "Festival Drum", "decor", 1, 1, 27, 1, { { "zendrumWood", 0xa04a28, P }, { "zendrumSkin", 0xf6e8cc, P }, { "zendrumStud", DARK, P }, { "zendrumRed", RED, P }, { "zendrumStick", 0xe0b878, P } })
	styled("zencat", "Lucky Cat", "decor", 1, 1, 27, 1, { { "zencatWhite", WHITE, P }, { "zencatRed", RED, P }, { "zencatGold", GOLD, P }, { "zencatFace", DARK, P } })
	styled("zenmat", "Straw Mats", "decor", 2, 2, 1, 1, { { "zenmatStraw", 0xd2c882, "Fabric" }, { "zenmatEdge", 0x2f5a44, "Fabric" }, { "zenmatGold", GOLD, "Fabric" } }, { walkable = true, top = 1 })
end

-- Nautical (tools/blender/more_sets.py): the seaside, with rope, brass, a lighthouse and gulls.
do
	local P = "SmoothPlastic"
	local NAVY, RED, WHITE, WOOD, BRASS, ROPE, SEA, IRON = 0x2a4a8a, 0xd83a3a, 0xfffaf0, 0xa0643a, 0xe0a83a, 0xe0c088, 0x3aa0c8, 0x3a4252
	styled("seaboat", "Rowing Boat Sofa", "seats", 1, 2, 24, 1, { { "seaboatWhite", WHITE, P }, { "seaboatBlue", NAVY, P }, { "seaboatWood", WOOD, "Wood" }, { "seaboatCushion", RED, "Fabric" }, { "seaboatRope", ROPE, P } }, sofaSeat(12, 0.3))
	styled("seachair", "Captain's Chair", "seats", 1, 1, 23, 2, { { "seachairWood", WOOD, "Wood" }, { "seachairCushion", NAVY, "Fabric" }, { "seachairAnchor", BRASS, P } }, sofaSeat(13, 0.3))
	styled("seabarrel", "Barrel Stool", "seats", 1, 1, 14, 1, { { "seabarrelWood", WOOD, "Wood" }, { "seabarrelIron", IRON, P }, { "seabarrelCushion", RED, "Fabric" } }, sofaSeat(14, 0))
	styled("seatable", "Treasure Map Table", "tables", 1, 2, 16, 1, { { "seatableWood", WOOD, "Wood" }, { "seatableBrass", BRASS, P }, { "seatableMap", 0xf6e6c0, P }, { "seatableInk", 0x8ab070, P }, { "seatableRed", RED, P } })
	styled("sealight", "Lighthouse Lamp", "lights", 1, 1, 41, 1, {
		{ "sealightWhite", WHITE, P }, { "sealightRed", RED, P }, { "sealightRock", 0x7a8094, P }, { "sealightIron", IRON, P }, { "sealightGlow", 0xe0a840, "Neon", "on twinkle" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("seawheel", "Ship's Wheel", "decor", 1, 1, 32, 1, { { "seawheelWood", WOOD, P }, { "seawheelBrass", BRASS, P } })
	styled("seaanchor", "Old Anchor", "decor", 1, 1, 28, 1, { { "seaanchorIron", IRON, P }, { "seaanchorWood", WOOD, "Wood" }, { "seaanchorRope", ROPE, P } })
	styled("seaport", "Porthole Fish Tank", "lights", 1, 1, 27, 1, {
		{ "seaportBrass", BRASS, P }, { "seaportWood", WOOD, "Wood" }, { "seaportWater", 0x2a78b0, "Neon", "on" }, { "seaportFish", 0xf08a2a, P, "bob" }, { "seaportWeed", 0x5ac07a, P }, { "seaportGlass", 0xd8f0ff, "Glass", "clear" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("seacrate", "Harbour Crates", "decor", 1, 1, 20, 1, { { "seacrateWood", 0xb88050, "Wood" }, { "seacrateNet", ROPE, P }, { "seacrateRed", RED, P }, { "seacrateWhite", WHITE, P }, { "seacrateBand", RED, P } })
	styled("seagull", "Gull on a Post", "decor", 1, 1, 27, 1, { { "seagullPost", 0x7a5236, "Wood" }, { "seagullRope", ROPE, P }, { "seagullWhite", WHITE, P }, { "seagullGrey", 0x8a98b0, P }, { "seagullBeak", 0xf0a030, P }, { "seagullEye", 0x22202a, P } })
	styled("seabottle", "Ship in a Bottle", "decor", 1, 2, 18, 4, { { "seabottleGlass", 0xd8f0ff, "Glass", "clear" }, { "seabottleWood", WOOD, "Wood" }, { "seabottleSail", WHITE, P }, { "seabottleSea", SEA, P } })
	styled("searug", "Compass Rug", "decor", 2, 2, 1, 1, { { "searugBlue", NAVY, "Fabric" }, { "searugWhite", WHITE, "Fabric" }, { "searugRed", RED, "Fabric" } }, { walkable = true, top = 1 })
end

-- Candy (tools/blender/more_sets.py): a sweet shop you can live in.
do
	local P = "SmoothPlastic"
	local CREAM, PINK, MINT, RED, CHOC, BISCUIT, GOLD, WHITE = 0xfff0d8, 0xf58ab8, 0x7ad8c0, 0xe0364a, 0x6a3a28, 0xb8743c, 0xffc83a, 0xfffaf4
	styled("candysofa", "Ice Cream Sandwich Sofa", "seats", 1, 2, 26, 1, { { "candysofaBiscuit", CHOC, P }, { "candysofaCream", PINK, P }, { "candysofaHole", 0x3a1e16, P }, { "candysofaSprinkle", WHITE, P } }, sofaSeat(12, 0.5))
	styled("candychair", "Cupcake Chair", "seats", 1, 1, 33, 1, { { "candychairCup", MINT, P }, { "candychairCream", CREAM, P }, { "candychairCherry", RED, P }, { "candychairSprinkle", PINK, P } }, sofaSeat(13, 0.4))
	styled("candystool", "Macaron Stool", "seats", 1, 1, 12, 1, { { "candystoolShell", 0xb48ae0, P }, { "candystoolCream", CREAM, P } }, sofaSeat(12, 0))
	styled("candytable", "Doughnut Table", "tables", 1, 1, 14, 1, { { "candytableDough", 0xe0a050, P }, { "candytableIcing", PINK, P }, { "candytableSprinkle", WHITE, P } })
	styled("candylolly", "Lollipop Lamp", "lights", 1, 1, 39, 2, { { "candylollyStick", WHITE, P }, { "candylollyGlow", 0xe890b0, "Neon", "on" }, { "candylollySwirl", RED, P }, { "candylollyBow", MINT, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("candyarch", "Candy Cane Arch", "decor", 1, 2, 48, 2, { { "candyarchWhite", WHITE, P }, { "candyarchRed", RED, P }, { "candyarchSweet", MINT, P } }, { walkable = true })
	styled("candyhouse", "Gingerbread House", "lights", 1, 1, 26, 1, { { "candyhouseGinger", BISCUIT, P }, { "candyhouseIcing", WHITE, P }, { "candyhouseRed", RED, P }, { "candyhouseGreen", 0x4ab86a, P }, { "candyhouseGlow", 0xe0a040, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("candycone", "Giant Ice Cream", "decor", 1, 1, 42, 2, { { "candyconeWafer", 0xe0a050, P }, { "candyconePink", PINK, P }, { "candyconeMint", MINT, P }, { "candyconeChip", CHOC, P }, { "candyconeStand", RED, P } })
	styled("candybear", "Gummy Bear", "decor", 1, 1, 26, 1, { { "candybearGummy", 0xf04a5a, P }, { "candybearBelly", 0xff9aa0, P }, { "candybearFace", 0x3a1620, P } })
	styled("candychoco", "Chocolate Fountain", "decor", 1, 1, 25, 1, { { "candychocoChoc", CHOC, P }, { "candychocoSilver", 0xb0bccc, P }, { "candychocoBerry", RED, P }, { "candychocoLeaf", 0x4ab86a, P } })
	styled("candyrug", "Peppermint Rug", "decor", 2, 2, 1, 2, { { "candyrugWhite", WHITE, "Fabric" }, { "candyrugRed", RED, "Fabric" } }, { walkable = true, top = 1 })
end

-- Fairy Forest (tools/blender/more_sets.py): mushrooms, moss and fireflies.
do
	local P = "SmoothPlastic"
	local BARK, MOSS, RED, WHITE, LEAF, GLOW, PINK = 0x8a5c3c, 0x6aa84a, 0xe0423c, 0xfff6e6, 0x3f9a4a, 0x38b0c0, 0xf28ab8
	styled("fairysofa", "Mossy Log Sofa", "seats", 1, 2, 24, 1, { { "fairysofaBark", BARK, P }, { "fairysofaRing", 0xe0b880, P }, { "fairysofaMoss", MOSS, "Fabric" }, { "fairysofaCap", RED, P }, { "fairysofaDot", WHITE, P } }, sofaSeat(14, 0.4))
	styled("fairytulip", "Tulip Chair", "seats", 1, 1, 28, 1, { { "fairytulipPetal", PINK, P }, { "fairytulipSeat", 0xffd0e0, "Fabric" }, { "fairytulipStem", LEAF, P } }, sofaSeat(13, 0.4))
	styled("fairyswing", "Vine Swing", "seats", 1, 2, 40, 4, { { "fairyswingWood", BARK, P }, { "fairyswingVine", LEAF, P }, { "fairyswingFlower", PINK, P }, { "fairyswingPillow", WHITE, "Fabric" } }, sofaSeat(13, 0))
	styled("fairystool", "Toadstool", "seats", 1, 1, 14, 2, { { "fairystoolStem", WHITE, P }, { "fairystoolCap", RED, P }, { "fairystoolDot", WHITE, P } }, sofaSeat(14, 0))
	styled("fairytable", "Stump Tea Table", "tables", 1, 1, 17, 1, { { "fairytableBark", BARK, P }, { "fairytableTop", 0xe8c490, P }, { "fairytableRing", 0xc08a54, P }, { "fairytableCup", 0xd89a4a, P }, { "fairytableCap", RED, P } })
	styled("fairylamp", "Glowing Mushrooms", "lights", 1, 1, 28, 2, { { "fairylampStem", WHITE, P }, { "fairylampGlow", GLOW, "Neon", "on" }, { "fairylampDot", WHITE, P }, { "fairylampMoss", MOSS, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("fairyjar", "Jar of Fireflies", "lights", 1, 1, 28, 2, { { "fairyjarGlass", 0xd8f0ff, "Glass", "clear" }, { "fairyjarLid", BARK, P }, { "fairyjarFly", 0xd8c840, "Neon", "on twinkle" }, { "fairyjarFern", LEAF, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("fairyhouse", "Mushroom House", "lights", 1, 1, 29, 2, {
		{ "fairyhouseWall", WHITE, P }, { "fairyhouseRoof", RED, P }, { "fairyhouseDot", WHITE, P }, { "fairyhouseWood", BARK, P }, { "fairyhouseGlow", 0xe0a840, "Neon", "on" }, { "fairyhouseLeaf", LEAF, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("fairytree", "Wise Old Tree", "decor", 1, 1, 42, 3, { { "fairytreeBark", BARK, P }, { "fairytreeEye", 0x2a1c18, P }, { "fairytreeLeaf", 0x5aa84a, P }, { "fairytreeMoss", 0x9ac85a, P } })
	styled("fairysnail", "Garden Snail", "decor", 1, 1, 20, 2, { { "fairysnailBody", 0xe8c490, P }, { "fairysnailShell", 0xf09a4a, P }, { "fairysnailSwirl", WHITE, P }, { "fairysnailWindow", 0x3a2a24, P } })
	styled("fairyrug", "Meadow Rug", "decor", 2, 2, 1, 1, { { "fairyrugMoss", MOSS, "Fabric" }, { "fairyrugDark", 0x4f9040, "Fabric" }, { "fairyrugFlower", WHITE, "Fabric" }, { "fairyrugDot", 0xffc83a, "Fabric" } }, { walkable = true, top = 1 })
end

-- Creator Studio (tools/blender/more_sets.py): a room to make videos and music in.
do
	local P = "SmoothPlastic"
	local DARK, GREY, SILVER, VIOLET, PINK, CYAN, WHITE, GOLD = 0x2c2c3a, 0x4a4a5e, 0x9aa8b8, 0x7a5af0, 0xe04a9a, 0x2aa8c8, 0xf4f2fa, 0xf0b83a
	styled("studiodesk", "Streamer Desk", "tables", 1, 2, 29, 1, {
		{ "studiodeskBody", DARK, P }, { "studiodeskScreen", 0x3048a0, "Neon", "screen" }, { "studiodeskPicture", 0x40c070, "Neon", "screen" }, { "studiodeskGlow", VIOLET, "Neon", "hue" }, { "studiodeskKeys", WHITE, P },
	})
	styled("studiochair", "Streamer Chair", "seats", 1, 1, 31, 2, { { "studiochairShell", DARK, P }, { "studiochairColour", PINK, "Fabric" }, { "studiochairBase", GREY, P } }, sofaSeat(13, 0.4))
	styled("studiosofa", "Glow Sofa", "seats", 1, 2, 20, 2, { { "studiosofaBody", DARK, "Fabric" }, { "studiosofaCushion", VIOLET, "Fabric" }, { "studiosofaGlow", CYAN, "Neon", "hue" }, { "studiosofaPillow", PINK, "Fabric" } }, sofaSeat(11, 0.5))
	styled("studiomix", "Mixing Desk", "tables", 1, 2, 21, 1, { { "studiomixBody", 0xa86a40, "Wood" }, { "studiomixTop", DARK, P }, { "studiomixKnob", WHITE, P }, { "studiomixLine", SILVER, P }, { "studiomixGlow", 0x40c070, "Neon", "twinkle" } })
	styled("studiomic", "Studio Microphone", "decor", 1, 1, 26, 2, { { "studiomicStand", GREY, P }, { "studiomicBody", GOLD, P }, { "studiomicGrill", SILVER, P }, { "studiomicFilter", DARK, P } })
	styled("studiospeak", "Tower Speaker", "decor", 1, 1, 33, 1, { { "studiospeakBox", DARK, P }, { "studiospeakCone", GREY, P }, { "studiospeakRing", GOLD, P }, { "studiospeakCap", SILVER, P } })
	styled("studiopanel", "Sound Panels", "decor", 1, 2, 36, 2, { { "studiopanelFrame", DARK, P }, { "studiopanelA", VIOLET, "Fabric" }, { "studiopanelB", GREY, "Fabric" } })
	styled("studioring", "Ring Light", "lights", 1, 1, 38, 2, { { "studioringStand", DARK, P }, { "studioringGlow", 0xe8d8b8, "Neon", "on" }, { "studioringScreen", 0x4060c0, "Neon", "screen" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("studiocam", "Film Camera", "decor", 1, 1, 34, 1, { { "studiocamBody", GREY, P }, { "studiocamLegs", 0xa86a40, "Wood" }, { "studiocamHole", DARK, P }, { "studiocamLight", 0xe03030, "Neon", "twinkle" } })
	styled("studiosign", "On Air Sign", "lights", 1, 1, 30, 2, { { "studiosignBox", DARK, P }, { "studiosignGlow", 0xe03038, "Neon", "on" }, { "studiosignRim", SILVER, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("studiohex", "Hexagon Lights", "lights", 1, 2, 36, 2, { { "studiohexFrame", DARK, P }, { "studiohexA", VIOLET, "Neon", "on" }, { "studiohexB", CYAN, "Neon", "on" }, { "studiohexC", PINK, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("studiosynth", "Synthesizer", "decor", 1, 2, 19, 1, { { "studiosynthBody", 0xe04a5a, P }, { "studiosynthWhite", WHITE, P }, { "studiosynthBlack", DARK, P }, { "studiosynthKnob", GOLD, P }, { "studiosynthGlow", CYAN, "Neon", "screen" } })
	styled("studioshelf", "Record and Prize Shelf", "decor", 1, 2, 33, 1, {
		{ "studioshelfBody", DARK, P }, { "studioshelfRecA", PINK, P }, { "studioshelfRecB", CYAN, P }, { "studioshelfRecC", WHITE, P }, { "studioshelfGold", GOLD, P }, { "studioshelfMark", 0xe03a4a, P },
	})
	styled("studiocase", "Flight Case Table", "tables", 1, 1, 13, 1, { { "studiocaseBody", DARK, P }, { "studiocaseMetal", SILVER, P }, { "studiocaseWheel", GREY, P }, { "studiocaseEar", PINK, P } })
	styled("studiorug", "Sound Wave Rug", "decor", 2, 2, 1, 2, { { "studiorugBase", DARK, "Fabric" }, { "studiorugA", PINK, "Fabric" }, { "studiorugB", CYAN, "Fabric" } }, { walkable = true, top = 1 })
end

-- Winter Lodge (tools/blender/more_sets.py): logs, wool and snow.
do
	local P = "SmoothPlastic"
	local LOG, LOGEND, WOOL, RED, SNOW, NAVY, STONE, PINE, GOLD = 0x9a6238, 0xe6bd84, 0xf4ead8, 0xc8383c, 0xf2f8ff, 0x2f4a78, 0x8a93ac, 0x3a7a50, 0xf0b83a
	styled("lodgesofa", "Log Cabin Sofa", "seats", 1, 2, 22, 2, { { "lodgesofaLog", LOG, "Wood" }, { "lodgesofaEnd", LOGEND, P }, { "lodgesofaCushion", WOOL, "Fabric" }, { "lodgesofaPlaid", RED, "Fabric" }, { "lodgesofaStripe", NAVY, "Fabric" } }, sofaSeat(11, 0.5))
	styled("lodgechair", "Fleece Armchair", "seats", 1, 1, 26, 2, { { "lodgechairWood", LOG, "Wood" }, { "lodgechairFleece", WOOL, "Fabric" }, { "lodgechairPillow", RED, "Fabric" } }, sofaSeat(12, 0.4))
	styled("lodgestool", "Log Stool", "seats", 1, 1, 12, 3, { { "lodgestoolBark", LOG, "Wood" }, { "lodgestoolWood", LOGEND, P }, { "lodgestoolWool", WOOL, "Fabric" } }, sofaSeat(12, 0))
	styled("lodgecar", "Cable Car Seat", "seats", 1, 2, 44, 1, { { "lodgecarShell", RED, P }, { "lodgecarSeat", NAVY, "Fabric" }, { "lodgecarMetal", STONE, P }, { "lodgecarStripe", SNOW, P } }, sofaSeat(11, 0.2))
	styled("lodgesled", "Sled Table", "tables", 1, 2, 13, 1, { { "lodgesledWood", LOGEND, "Wood" }, { "lodgesledRun", RED, P }, { "lodgesledMug", NAVY, P }, { "lodgesledWhite", SNOW, P }, { "lodgesledCookie", 0xd89a50, P } })
	styled("lodgefire", "Mountain Hearth", "lights", 1, 2, 42, 2, {
		{ "lodgefireStone", 0x5f6880, P }, { "lodgefireRock", STONE, P }, { "lodgefireWood", LOG, "Wood" }, { "lodgefireDark", 0x2a2430, P }, { "lodgefireFlame", 0xe07828, "Neon", "on twinkle" }, { "lodgefireSock", RED, "Fabric" }, { "lodgefireFluff", SNOW, "Fabric" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("lodgelamp", "Log Lantern", "lights", 1, 1, 26, 1, { { "lodgelampWood", LOG, "Wood" }, { "lodgelampGlow", 0xe0a040, "Neon", "on" }, { "lodgelampSnow", SNOW, P }, { "lodgelampPine", PINE, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("lodgeski", "Ski Rack", "decor", 1, 1, 35, 2, { { "lodgeskiRack", LOG, "Wood" }, { "lodgeskiRed", RED, P }, { "lodgeskiBlue", 0x3a8ac8, P }, { "lodgeskiPole", 0x3a3f52, P } })
	styled("lodgecocoa", "Cocoa Stand", "decor", 1, 2, 36, 2, { { "lodgecocoaWood", LOG, "Wood" }, { "lodgecocoaRoof", RED, "Fabric" }, { "lodgecocoaWhite", SNOW, P }, { "lodgecocoaPot", 0xc87a48, P }, { "lodgecocoaSign", 0x2f3a44, P }, { "lodgecocoaMug", WOOL, P } })
	styled("lodgebear", "Polar Bear Buddy", "decor", 1, 1, 26, 3, { { "lodgebearFur", SNOW, P }, { "lodgebearDark", 0x2a2c3a, P }, { "lodgebearScarf", RED, "Fabric" }, { "lodgebearFish", WOOL, "Fabric" } })
	styled("lodgepeng", "Penguin Pal", "decor", 1, 1, 24, 5, { { "lodgepengDark", 0x3a4668, P }, { "lodgepengBelly", SNOW, P }, { "lodgepengBeak", 0xf0983a, P }, { "lodgepengEye", 0x1c1c28, P }, { "lodgepengHat", RED, "Fabric" }, { "lodgepengPom", SNOW, "Fabric" } })
	styled("lodgeigloo", "Igloo", "decor", 2, 2, 27, 1, { { "lodgeiglooSnow", SNOW, P }, { "lodgeiglooIce", 0x8ac4e8, P }, { "lodgeiglooDoor", 0xdcecfa, P }, { "lodgeiglooGlow", 0xd8a048, "Neon" }, { "lodgeiglooFlag", RED, P } })
	styled("lodgeglobe", "Giant Snow Globe", "decor", 1, 1, 26, 1, {
		{ "lodgeglobeBase", RED, P }, { "lodgeglobeGold", GOLD, P }, { "lodgeglobeGlass", 0xd8f0ff, "Glass", "clear" }, { "lodgeglobeSnow", SNOW, P }, { "lodgeglobeTree", PINE, P }, { "lodgeglobeFlakeA", 0xd8e4f0, "Neon", "twinkle" }, { "lodgeglobeFlakeB", 0xd8e4f0, "Neon", "twinkle bob" },
	})
	styled("lodgewood", "Firewood Stack", "decor", 1, 2, 19, 1, { { "lodgewoodBark", LOG, "Wood" }, { "lodgewoodEnd", LOGEND, P }, { "lodgewoodRing", 0xc08a54, P }, { "lodgewoodSnow", SNOW, P } })
	styled("lodgerug", "Snowflake Rug", "decor", 2, 2, 1, 1, { { "lodgerugBase", NAVY, "Fabric" }, { "lodgerugFlake", SNOW, "Fabric" } }, { walkable = true, top = 1 })
end

-- Toy Shop (tools/blender/friday_sets.py): toys as big as furniture.
do
	local P = "SmoothPlastic"
	local RED, BLUE, YELLOW, GREEN, WOOD, CREAM, DARK = 0xd83c40, 0x2f78c8, 0xf4b82c, 0x5aa848, 0xc48a52, 0xf6e7c4, 0x3a2a2c
	styled("toysofa", "Teddy Bear Sofa", "seats", 1, 2, 35, 1, { { "toysofaFur", 0xb07a48, "Fabric" }, { "toysofaLight", 0xf0d9b0, "Fabric" }, { "toysofaDark", DARK, P }, { "toysofaBow", RED, "Fabric" } }, sofaSeat(11, 0.6))
	styled("toyblock", "Alphabet Block", "seats", 1, 1, 13, 2, { { "toyblockFace", CREAM, P }, { "toyblockEdge", RED, P }, { "toyblockLetter", BLUE, P } }, sofaSeat(13, 0))
	styled("toyhorse", "Rocking Horse", "seats", 1, 1, 26, 4, { { "toyhorseRocker", RED, P }, { "toyhorseBody", 0xf3e4c8, P }, { "toyhorseMane", 0x8a5634, "Fabric" }, { "toyhorseSaddle", BLUE, "Fabric" }, { "toyhorseEye", DARK, P } }, sofaSeat(16, -0.2))
	styled("toytrain", "Train Table", "tables", 2, 2, 22, 1, {
		{ "toytrainWood", WOOD, "Wood" }, { "toytrainGrass", GREEN, P }, { "toytrainTree", 0x2f7a3c, P }, { "toytrainTrack", 0x6b4a34, P }, { "toytrainRed", RED, P, "spin" }, { "toytrainBlue", BLUE, P, "spin" }, { "toytrainYellow", YELLOW, P, "spin" }, { "toytrainWheel", DARK, P, "spin" },
	}, { toggle = true, use = "toggle", useLabel = "Run the train" })
	styled("toyring", "Ring Tower Lamp", "lights", 1, 1, 28, 1, {
		{ "toyringBase", CREAM, P }, { "toyringA", 0x1c4c88, "Neon", "on" }, { "toyringB", 0x24682f, "Neon", "on" }, { "toyringC", 0x9a6c12, "Neon", "on" }, { "toyringD", 0x9a4816, "Neon", "on" }, { "toyringE", 0x8c2026, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("toyrobot", "Wind-up Robot", "lights", 1, 1, 30, 1, { { "toyrobotBody", 0x3aa6a0, P }, { "toyrobotRed", RED, P }, { "toyrobotGrey", 0x9aa2b0, "Metal" }, { "toyrobotGlow", 0xe8b840, "Neon", "on twinkle" }, { "toyrobotKey", YELLOW, P } }, { toggle = true, use = "toggle", useLabel = "Wind up" })
	styled("toyjack", "Jack-in-the-Box", "decor", 1, 1, 33, 1, {
		{ "toyjackBox", BLUE, P }, { "toyjackTrim", YELLOW, P }, { "toyjackSpring", 0xb8bcc8, "Metal" }, { "toyjackFace", 0xf7d6b4, P, "bob", 1, 0.5 }, { "toyjackHat", RED, "Fabric", "bob", 1, 0.5 }, { "toyjackBell", YELLOW, P }, { "toyjackSmile", DARK, P, "bob", 1, 0.5 },
	})
	styled("toyhouse", "Dollhouse", "decor", 1, 2, 42, 1, { { "toyhouseWall", 0xf29cb4, P }, { "toyhouseWhite", 0xfff6ea, P }, { "toyhouseRoof", 0x4a7ab8, P }, { "toyhouseGlow", 0xe0a850, "Neon" }, { "toyhouseRed", 0xd8504c, P }, { "toyhouseBlue", 0x58a8a0, P } })
	styled("toychest", "Toy Chest", "decor", 1, 2, 25, 2, { { "toychestWood", WOOD, "Wood" }, { "toychestTrim", BLUE, P }, { "toychestStar", YELLOW, P }, { "toychestRed", RED, P }, { "toychestBlue", 0x4ab0a8, P } })
	styled("toynut", "Nutcracker", "decor", 1, 1, 38, 1, { { "toynutRed", 0xc83038, P }, { "toynutBlue", 0x28488c, P }, { "toynutBlack", 0x2a2630, P }, { "toynutFace", 0xf7d0ae, P }, { "toynutWhite", 0xfffaf0, "Fabric" }, { "toynutGold", 0xf0b030, P } })
	styled("toyduck", "Giant Rubber Duck", "decor", 1, 1, 24, 1, { { "toyduckBody", 0xffc81e, P }, { "toyduckBeak", 0xf08030, P }, { "toyduckEye", DARK, P }, { "toyduckShine", 0xffffff, P } })
	styled("toyrug", "Race Track Rug", "decor", 2, 2, 1, 1, { { "toyrugBase", 0x6cae50, "Fabric" }, { "toyrugRoad", 0x50565f, "Fabric" }, { "toyrugLine", 0xfff6e4, "Fabric" }, { "toyrugPond", 0x4a9ad0, "Fabric" } }, { walkable = true, top = 1 })
end

-- Bakery (tools/blender/friday_sets.py): fresh from the oven, and big.
do
	local P = "SmoothPlastic"
	local CRUST, DOUGH, CREAM, PINK, MINT, WOOD, RED = 0xd08a3c, 0xd8984c, 0xfaeed8, 0xf48cb0, 0x58b0a4, 0xb87c48, 0xd83c4c
	styled("baksofa", "Croissant Sofa", "seats", 1, 2, 18, 2, { { "baksofaCrust", CRUST, P }, { "baksofaSeat", 0xf3d9a4, "Fabric" }, { "baksofaJam", RED, "Fabric" } }, sofaSeat(11, 0.7))
	styled("bakcup", "Cupcake Stool", "seats", 1, 1, 13, 2, { { "bakcupCase", MINT, P }, { "bakcupCream", 0xffb4cc, P }, { "bakcupSprinkle", 0xfff4e0, P } }, sofaSeat(13, 0))
	styled("baktoast", "Toast Chair", "seats", 1, 1, 26, 3, { { "baktoastCrust", 0xb87838, P }, { "baktoastCrumb", 0xf6ddac, "Fabric" }, { "baktoastButter", 0xffd84a, P }, { "baktoastLeg", 0x8a5a34, "Wood" } }, sofaSeat(12, 0.4))
	styled("bakcookie", "Cookie Table", "tables", 1, 1, 13, 1, { { "bakcookieDough", DOUGH, P }, { "bakcookieChip", 0x5a3422, P }, { "bakcookieMilk", CREAM, P } }, { top = 13 })
	styled("bakcase", "Pastry Case", "tables", 1, 2, 26, 2, {
		{ "bakcaseWood", CREAM, P }, { "bakcaseTrim", MINT, P }, { "bakcaseGlass", 0xd0e8f0, "Glass", "clear" }, { "bakcaseGlow", 0xe0b060, "Neon", "on" }, { "bakcaseCake", DOUGH, P }, { "bakcasePink", PINK, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("bakoven", "Brick Oven", "lights", 1, 2, 42, 1, {
		{ "bakovenBrick", 0xc8694c, "Brick" }, { "bakovenStone", 0xe8d8c0, P }, { "bakovenDark", 0x2e2430, P }, { "bakovenFire", 0xe07828, "Neon", "on twinkle" }, { "bakovenBread", 0xd89a50, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("bakdonut", "Doughnut Lamp", "lights", 1, 1, 25, 2, { { "bakdonutDough", DOUGH, P }, { "bakdonutIcing", 0xc04878, "Neon", "on" }, { "bakdonutSprinkle", 0xfff4c0, P }, { "bakdonutBase", CREAM, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("bakmix", "Stand Mixer", "decor", 1, 1, 29, 3, { { "bakmixCupboard", CREAM, P }, { "bakmixTop", WOOD, "Wood" }, { "bakmixBody", 0xe05468, P }, { "bakmixSteel", 0xb8c0cc, "Metal" }, { "bakmixDough", 0xf6deac, P } })
	styled("bakcake", "Three-Tier Cake", "decor", 1, 1, 31, 2, { { "bakcakeCream", 0xfff4e4, P }, { "bakcakePink", PINK, P }, { "bakcakePlate", MINT, P }, { "bakcakeBerry", RED, P }, { "bakcakeLeaf", 0x58a048, P } })
	styled("bakrack", "Bread Rack", "decor", 1, 2, 40, 1, { { "bakrackWood", 0x9a6238, "Wood" }, { "bakrackLoaf", 0xc98844, P }, { "bakrackBaguette", 0xe4ac5c, P }, { "bakrackFlour", CREAM, P } })
	styled("bakginger", "Gingerbread Friend", "decor", 1, 1, 26, 1, { { "bakgingerBody", 0xb8703c, P }, { "bakgingerIcing", 0xfff8ec, P }, { "bakgingerCandy", RED, P } })
	styled("bakrug", "Waffle Rug", "decor", 2, 2, 1, 1, { { "bakrugBase", 0xd0903e, "Fabric" }, { "bakrugGrid", 0xe8b868, "Fabric" }, { "bakrugSyrup", 0x9a5424, "Fabric" }, { "bakrugButter", 0xffe070, "Fabric" } }, { walkable = true, top = 1 })
end

-- The winter season's free rewards (shared/Season, tools/blender/season_sets.py).
-- `earn` 0 = not from a level, and never sold.
do
	local P = "SmoothPlastic"
	local GOLD, SNOW, WOOD = 0xf0b83a, 0xf2f8ff, 0x8a5a3c
	styled("winowl", "Snowy Owl", "decor", 1, 1, 30, 0, { { "winowlStump", WOOD, "Wood" }, { "winowlBody", SNOW, P }, { "winowlWing", 0xb4c0d4, P }, { "winowlGold", GOLD, P }, { "winowlEye", 0x22202c, P } }, { earn = 0 })
	styled("winfish", "Ice Fishing Hole", "decor", 2, 2, 24, 0, {
		{ "winfishIce", 0x9ad4ee, P }, { "winfishSnow", SNOW, P }, { "winfishWater", 0x245a8c, P }, { "winfishWood", 0x9a6238, "Wood" }, { "winfishRed", 0xd0403e, P }, { "winfishFish", 0x48b0a4, P }, { "winfishLine", 0x2a2c3a, P },
	}, { earn = 0 })
	local sleigh = sofaSeat(12.5, 0.5)
	sleigh.earn = 0
	styled("winsleigh", "Grand Sleigh", "seats", 1, 2, 27, 0, { { "winsleighRed", 0xb8283a, P }, { "winsleighGold", GOLD, P }, { "winsleighCushion", 0x2f6a5c, "Fabric" }, { "winsleighFur", SNOW, "Fabric" }, { "winsleighBell", 0xffd860, P } }, sleigh)
	styled("winaurora", "Northern Lights", "lights", 1, 2, 42, 0, {
		{ "winauroraBase", 0x2c3450, P }, { "winauroraRock", 0x55628a, P }, { "winauroraSnow", SNOW, P }, { "winauroraTree", 0x2f7a5c, P },
		{ "winauroraGreen", 0x1f8a52, "Neon", "on" }, { "winauroraTeal", 0x1e5c94, "Neon", "on" }, { "winauroraViolet", 0x5c2c94, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light", earn = 0 })
	styled("wintrophy", "Winter Trophy", "decor", 1, 1, 36, 0, { { "wintrophyStone", 0x2f4a78, P }, { "wintrophyGold", GOLD, P }, { "wintrophySnow", SNOW, P }, { "wintrophyFlake", 0x8ad0f4, P, "spin" } }, { earn = 0 })
end

-- What signature rooms bring (shared/Signature, tools/blender/season_sets.py).
do
	local P, WOOD, GOLD = "SmoothPlastic", 0x9a6238, 0xf0b83a
	styled("sigplaque", "Designer Plaque", "decor", 1, 1, 30, 1, { { "sigplaqueWood", WOOD, "Wood" }, { "sigplaqueBoard", 0x2c6058, P }, { "sigplaqueGold", GOLD, P } }, { earn = 0 })
	styled("sigmodel", "Room Under Glass", "decor", 1, 1, 24, 0, {
		{ "sigmodelWood", 0x6a3c28, "Wood" }, { "sigmodelRoom", 0xe8d8c0, P }, { "sigmodelSofa", 0xd8584e, P }, { "sigmodelGold", GOLD, P }, { "sigmodelRug", 0x3f8c8c, P }, { "sigmodelGlass", 0xd4ecfa, "Glass", "clear" },
	}, { earn = 0 })
	styled("sigdesk", "Drafting Table", "tables", 1, 2, 36, 0, {
		{ "sigdeskWood", WOOD, "Wood" }, { "sigdeskPaper", 0x3c78c8, P }, { "sigdeskLine", 0xf4f8ff, P }, { "sigdeskGold", GOLD, P }, { "sigdeskGlow", 0xc89438, "Neon", "on" },
	}, { toggle = true, use = "toggle", useLabel = "Light", earn = 0 })
	styled("sigwall", "Colour Wall", "decor", 1, 2, 36, 0, {
		{ "sigwallWood", WOOD, "Wood" }, { "sigwallRed", 0xd8483e, P }, { "sigwallGold", 0xf2c040, P }, { "sigwallGreen", 0x4ca86c, P }, { "sigwallBlue", 0x4a8ae0, P },
		{ "sigwallPink", 0xf27cae, P }, { "sigwallWhite", 0xf4ecdc, P }, { "sigwallViolet", 0x8a64d0, P }, { "sigwallPot", 0xd8dce4, "Metal" },
	}, { earn = 0 })
	styled("sigkey", "Golden Hotel Key", "decor", 1, 1, 40, 0, { { "sigkeyStone", 0x3a3048, P }, { "sigkeyVelvet", 0xb02a48, "Fabric" }, { "sigkeyGold", GOLD, P }, { "sigkeyGem", 0x48c8e8, P } }, { earn = 0 })
end

-- Cloud Nine (tools/blender/friday_sets.py): a room in the sky.
do
	local P, F = "SmoothPlastic", "Fabric"
	local CLOUD, PINK, YELLOW, SKY, LILAC, MOON = 0xf2f5fc, 0xf49cc0, 0xffcc4c, 0x86bcf0, 0xa88cec, 0xf6cc64
	styled("cldsofa", "Cloud Sofa", "seats", 1, 2, 27, 2, { { "cldsofaCloud", CLOUD, P }, { "cldsofaSeat", PINK, F }, { "cldsofaStar", YELLOW, P } }, sofaSeat(12.5, 0.6))
	styled("cldmoon", "Moon Chair", "seats", 1, 1, 28, 2, { { "cldmoonMoon", MOON, P }, { "cldmoonSeat", LILAC, F }, { "cldmoonCloud", CLOUD, P } }, sofaSeat(12.5, 0.4))
	styled("cldstar", "Star Stool", "seats", 1, 1, 13, 1, { { "cldstarTop", YELLOW, F }, { "cldstarLeg", CLOUD, P } }, sofaSeat(12, 0))
	styled("cldtable", "Cloud Table", "tables", 1, 1, 12, 2, { { "cldtableCloud", CLOUD, P }, { "cldtableTop", SKY, P }, { "cldtableStar", YELLOW, P } }, { top = 12 })
	styled("cldlamp", "Moon Lamp", "lights", 1, 1, 36, 2, { { "cldlampMoon", 0xc89438, "Neon", "on" }, { "cldlampPole", SKY, P }, { "cldlampCloud", CLOUD, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("cldbow", "Rainbow Arch", "decor", 1, 2, 30, 0, { { "cldbowRed", 0xf07084, P }, { "cldbowYellow", YELLOW, P }, { "cldbowGreen", 0x68c894, P }, { "cldbowBlue", 0x6ca4f0, P }, { "cldbowCloud", CLOUD, P } })
	styled("cldsheep", "Dream Sheep", "decor", 1, 1, 17, 4, { { "cldsheepWool", CLOUD, P }, { "cldsheepFace", 0x50507a, P }, { "cldsheepEye", 0xffffff, P }, { "cldsheepPink", PINK, P } })
	styled("cldjar", "Jar of Stars", "lights", 1, 1, 21, 3, { { "cldjarGlass", 0xd4ecfa, "Glass", "clear" }, { "cldjarStar", 0xd8a030, "Neon", "on twinkle" }, { "cldjarLid", LILAC, P } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("cldcastle", "Sky Castle", "decor", 1, 2, 38, 3, { { "cldcastleCloud", CLOUD, P }, { "cldcastleWall", 0xf0d4e6, P }, { "cldcastleRoof", LILAC, P }, { "cldcastleGold", YELLOW, P }, { "cldcastleGlow", 0xe0a848, "Neon", "on" } }, { toggle = true, use = "toggle", useLabel = "Light" })
	styled("cldswing", "Cloud Swing", "seats", 1, 2, 43, 4, { { "cldswingCloud", CLOUD, P }, { "cldswingRope", YELLOW, P }, { "cldswingWood", 0xc89a6c, "Wood" }, { "cldswingSeat", SKY, F } }, sofaSeat(12.7, 0.5))
	styled("cldrug", "Cloud Rug", "decor", 2, 2, 1, 2, { { "cldrugCloud", CLOUD, F }, { "cldrugEdge", SKY, F }, { "cldrugStar", YELLOW, F } }, { walkable = true, top = 1 })
end

-- Carnival (tools/blender/friday_sets.py): stripes, gold knobs and warm bulbs.
do
	local P, F, N = "SmoothPlastic", "Fabric", "Neon"
	local RED, CREAM, GOLD, BLUE, YELLOW, PINK, BULB = 0xd8403c, 0xfbf0dc, 0xf0b83a, 0x4a98dc, 0xffd050, 0xf896c0, 0xc88030
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("carnsofa", "Striped Bench", "seats", 1, 2, 34, 1, { { "carnsofaRed", RED, P }, { "carnsofaCream", CREAM, P }, { "carnsofaGold", GOLD, P } }, sofaSeat(12.5, 0.6))
	styled("carntea", "Teacup Ride", "seats", 1, 1, 18, 2, { { "carnteaCup", CREAM, P }, { "carnteaStripe", 0x48b0a8, P }, { "carnteaSeat", RED, F }, { "carnteaGold", GOLD, P } }, sofaSeat(12.2, 0.2))
	styled("carnhorse", "Carousel Horse", "seats", 1, 1, 38, 2, { { "carnhorseBody", CREAM, P }, { "carnhorseMane", 0x6cc4d8, P }, { "carnhorseSaddle", RED, F }, { "carnhorseGold", GOLD, P }, { "carnhorseEye", 0x3c2c3c, P } }, sofaSeat(19.5, -0.4))
	styled("carnstool", "Circus Drum", "seats", 1, 1, 12, 1, { { "carnstoolRed", RED, P }, { "carnstoolGold", GOLD, P }, { "carnstoolCream", CREAM, P } }, sofaSeat(12.2, 0))
	styled("carntable", "Top Hat Table", "tables", 1, 1, 12, 2, { { "carntableHat", 0x342c44, P }, { "carntableBand", RED, F }, { "carntableStar", GOLD, P } }, { top = 12 })
	styled("carnlamp", "Star Light", "lights", 1, 1, 37, 1, { { "carnlampRed", RED, P }, { "carnlampCream", CREAM, P }, { "carnlampBulb", BULB, N, "on twinkle" } }, light)
	styled("carnbell", "Strength Tester", "decor", 1, 1, 43, 1, { { "carnbellBoard", BLUE, P }, { "carnbellRed", RED, P }, { "carnbellYellow", GOLD, P }, { "carnbellWood", 0xa8703c, "Wood" } })
	styled("carnwheel", "Ferris Wheel", "fun", 1, 2, 42, 1, { { "carnwheelFrame", RED, P }, { "carnwheelRim", CREAM, P, "turn" }, { "carnwheelBulb", BULB, N, "on twinkle turn" },
		{ "carnwheelCab1", GOLD, P, "orbit" }, { "carnwheelCab2", BLUE, P, "orbit" }, { "carnwheelCab3", GOLD, P, "orbit" }, { "carnwheelCab4", BLUE, P, "orbit" }, { "carnwheelCab5", GOLD, P, "orbit" }, { "carnwheelCab6", BLUE, P, "orbit" }, { "carnwheelCab7", GOLD, P, "orbit" }, { "carnwheelCab8", BLUE, P, "orbit" },
	}, { toggle = true, use = "toggle", useLabel = "Turn on" })
	styled("carncart", "Balloon Cart", "decor", 1, 1, 38, 1, { { "carncartWood", CREAM, P }, { "carncartGold", GOLD, P }, { "carncartString", 0xd8d0c8, P }, { "carncartRed", RED, P }, { "carncartBlue", BLUE, P }, { "carncartYellow", YELLOW, P }, { "carncartPink", PINK, P } })
	styled("carncandy", "Cotton Candy Cart", "fun", 1, 1, 35, 1, { { "carncandyRed", RED, P }, { "carncandyCream", CREAM, P }, { "carncandyGold", GOLD, P }, { "carncandyPink", PINK, F }, { "carncandyStick", 0xfff8e8, P } })
	styled("carntent", "Big Top Tent", "decor", 2, 2, 45, 1, { { "carntentRed", RED, F }, { "carntentCream", CREAM, F }, { "carntentGold", GOLD, P }, { "carntentFlag", BLUE, F }, { "carntentGlow", 0xa8602c, N, "on" } }, light)
	styled("carnrug", "Circus Ring Rug", "decor", 2, 2, 1, 1, { { "carnrugRed", RED, F }, { "carnrugCream", CREAM, F }, { "carnrugGold", GOLD, F } }, { walkable = true, top = 1 })
end

-- Wizard Tower (tools/blender/friday_sets.py): velvet, old wood and green brew.
do
	local P, F, N, W = "SmoothPlastic", "Fabric", "Neon", "Wood"
	local WOOD, PURPLE, VIOLET, GOLD, NIGHT, PAPER, GREEN = 0x84523a, 0x6444ac, 0x9468dc, 0xf0b83a, 0x2c3478, 0xf6e6c0, 0x48c878
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("wizsofa", "Starry Sofa", "seats", 1, 2, 38, 3, { { "wizsofaWood", WOOD, W }, { "wizsofaBack", NIGHT, F }, { "wizsofaSeat", VIOLET, F }, { "wizsofaGold", GOLD, P } }, sofaSeat(12.7, 0.6))
	styled("wizchair", "Wizard's Chair", "seats", 1, 1, 38, 2, { { "wizchairWood", WOOD, W }, { "wizchairVelvet", PURPLE, F }, { "wizchairGold", GOLD, P } }, sofaSeat(12.7, 0.45))
	styled("wizstool", "Spell Book Stool", "seats", 1, 1, 12, 0, { { "wizstoolRed", 0xc0444c, P }, { "wizstoolGreen", 0x3c9c78, P }, { "wizstoolPurple", PURPLE, P }, { "wizstoolPage", PAPER, P }, { "wizstoolGold", GOLD, P } }, sofaSeat(12.2, 0))
	styled("wizdesk", "Scroll Desk", "tables", 1, 2, 16, 0, { { "wizdeskWood", WOOD, W }, { "wizdeskPaper", PAPER, P }, { "wizdeskGold", GOLD, P }, { "wizdeskInk", NIGHT, P }, { "wizdeskQuill", 0xf4f4fc, P }, { "wizdeskFlame", 0xd08030, N, "on twinkle" } }, light)
	styled("wizpot", "Bubbling Cauldron", "fun", 1, 1, 24, 2, { { "wizpotIron", 0x3c3a50, P }, { "wizpotBrew", 0x2c9c58, N, "on" }, { "wizpotBubble", 0x2c9c58, N, "on bob", 0, 2 }, { "wizpotSpoon", WOOD, W } }, { toggle = true, use = "toggle", useLabel = "Brew" })
	styled("wizball", "Crystal Ball", "lights", 1, 1, 25, 3, { { "wizballBall", 0xc0b0ff, "Glass", "clear" }, { "wizballGold", GOLD, P }, { "wizballCloth", PURPLE, F }, { "wizballStar", 0x9060d8, N, "on twinkle" } }, light)
	styled("wizshelf", "Potion Shelf", "decor", 1, 2, 37, 0, { { "wizshelfWood", WOOD, W }, { "wizshelfGreen", GREEN, P }, { "wizshelfPink", 0xf070b0, P }, { "wizshelfBlue", 0x50a8f0, P }, { "wizshelfCork", 0xd0a070, P }, { "wizshelfGold", GOLD, P } })
	styled("wizowl", "Wise Owl", "decor", 1, 1, 31, 1, { { "wizowlFeather", 0x946e54, P }, { "wizowlCream", PAPER, P }, { "wizowlEye", 0x2a2030, P }, { "wizowlGold", GOLD, P }, { "wizowlWood", WOOD, W } })
	styled("wizbook", "Floating Spell Book", "decor", 1, 1, 31, 2, { { "wizbookWood", WOOD, W }, { "wizbookCover", PURPLE, P, "bob", 0, 1.5 }, { "wizbookPage", PAPER, P, "bob", 0, 1.5 }, { "wizbookGlow", 0xc89438, N, "on bob", 1.2, 2 } }, light)
	styled("wizhat", "Wizard Hat Lamp", "lights", 1, 1, 30, 1, { { "wizhatHat", PURPLE, F }, { "wizhatGold", GOLD, P }, { "wizhatGlow", 0xc88030, N, "on" } }, light)
	styled("wizorb", "Turning Planets", "fun", 1, 1, 24, 0, { { "wizorbBase", WOOD, W }, { "wizorbRing", GOLD, P }, { "wizorbSun", 0xd08828, N, "on" }, { "wizorbRed", 0xe0604c, P, "spin" }, { "wizorbBlue", 0x50a0e8, P, "spin" }, { "wizorbGold", 0x70c8a0, P, "spin" } }, { toggle = true, use = "toggle", useLabel = "Turn on" })
	styled("wizrug", "Magic Circle Rug", "decor", 2, 2, 1, 2, { { "wizrugNight", NIGHT, F }, { "wizrugPurple", PURPLE, F }, { "wizrugGold", GOLD, F } }, { walkable = true, top = 1 })
end

-- Movie Night (tools/blender/movie_set.py): the cinema floor, and a cinema at home.
do
	local P, F, N, W, M = "SmoothPlastic", "Fabric", "Neon", "Wood", "Metal"
	local RED, DARK, GOLD, CREAM, STEEL, BULB = 0xd03444, 0x34304c, 0xf0b83a, 0xfbf0dc, 0xa8b0c4, 0xc88030
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("movsofa", "Cinema Loveseat", "seats", 1, 2, 29, 1, { { "movsofaRed", RED, F }, { "movsofaDark", DARK, P }, { "movsofaGold", GOLD, P }, { "movsofaCup", CREAM, P } }, sofaSeat(12.7, 0.6))
	styled("movchair", "Director's Chair", "seats", 1, 1, 28, 2, { { "movchairWood", 0x8a5a3a, W }, { "movchairCloth", DARK, F }, { "movchairStar", GOLD, P } }, sofaSeat(13, 0.3))
	styled("movtub", "Popcorn Stool", "seats", 1, 1, 12, 1, { { "movtubRed", RED, P }, { "movtubCream", CREAM, P }, { "movtubCorn", 0xffe9a0, P } }, sofaSeat(12.4, 0))
	styled("movreel", "Film Reel Table", "tables", 1, 1, 12, 0, { { "movreelSteel", STEEL, M }, { "movreelFilm", DARK, P } }, { top = 12 })
	styled("movscreen", "Home Cinema", "fun", 1, 2, 43, 4, { { "movscreenGold", GOLD, P }, { "movscreenBoard", DARK, P }, { "movscreenPicture", 0x5080c0, N, "screen" }, { "movscreenCurtain", RED, F }, { "movscreenTrim", GOLD, P } }, { toggle = true, use = "toggle", useLabel = "Watch" })
	styled("movbooth", "Ticket Booth", "fun", 1, 2, 45, 1, { { "movboothRed", RED, P }, { "movboothGold", GOLD, P }, { "movboothCream", CREAM, P }, { "movboothStripe", RED, P }, { "movboothText", RED, P }, { "movboothBulb", BULB, N, "on twinkle" } }, light)
	styled("movcam", "Film Camera", "decor", 1, 1, 36, 0, { { "movcamDark", DARK, P }, { "movcamReel", STEEL, M }, { "movcamFilm", 0x705048, P }, { "movcamGold", GOLD, P }, { "movcamLens", 0x70b8f0, P } })
	styled("movlight", "Film Light", "lights", 1, 1, 35, 0, { { "movlightDark", DARK, P }, { "movlightFlap", STEEL, M }, { "movlightGlow", 0xd0a868, N, "on" } }, light)
	styled("movclap", "Giant Clapperboard", "decor", 1, 1, 30, 0, { { "movclapDark", DARK, P }, { "movclapWhite", CREAM, P }, { "movclapGold", GOLD, P } })
	styled("movrope", "Velvet Rope", "decor", 1, 2, 19, 2, { { "movropeGold", GOLD, P }, { "movropeRed", RED, F } })
	styled("movstar", "Golden Star Award", "decor", 1, 1, 33, 0, { { "movstarGold", GOLD, P }, { "movstarDark", DARK, P } })
	styled("movcandy", "Candy Jars", "fun", 1, 1, 24, 1, { { "movcandyRed", RED, P }, { "movcandyCream", CREAM, P }, { "movcandyGlass", 0xd4ecfa, "Glass", "clear" }, { "movcandyGold", GOLD, P }, { "movcandyPink", 0xf480b8, P }, { "movcandyBlue", 0x60b0f0, P }, { "movcandyYellow", 0xf8c840, P } })
	styled("movrug", "Red Carpet", "decor", 2, 2, 1, 1, { { "movrugRed", RED, F }, { "movrugGold", GOLD, F }, { "movrugPink", RED, F } }, { walkable = true, top = 1 })
end

-- Grand Hotel (tools/blender/grand_set.py): made for the lobby, and for rooms that want to match it.
do
	local P, F, N, W, M = "SmoothPlastic", "Fabric", "Neon", "Wood", "Metal"
	local GREEN, RED, WALNUT, MARBLE, GOLD, LEAF, CREAM, ROSE, DARK = 0x1c5e50, 0x7a2438, 0x6a3c26, 0xf2ece2, 0xe8b040, 0x3c8c48, 0xf8ecd4, 0xe86a80, 0x34303c
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("ghtsofa", "Grand Velvet Sofa", "seats", 1, 2, 28, 1, { { "ghtsofaVelvet", GREEN, F }, { "ghtsofaGold", GOLD, P }, { "ghtsofaWood", WALNUT, W }, { "ghtsofaPillow", GOLD, F } }, sofaSeat(12.7, 0.6))
	styled("ghtwing", "Wing Chair", "seats", 1, 1, 32, 1, { { "ghtwingVelvet", RED, F }, { "ghtwingGold", GOLD, P }, { "ghtwingWood", WALNUT, W } }, sofaSeat(12.7, 0.6))
	styled("ghtchair", "Hotel Cafe Chair", "seats", 1, 1, 29, 2, { { "ghtchairWood", WALNUT, W }, { "ghtchairSeat", RED, F } }, sofaSeat(12.7, 0.3))
	styled("ghtbell", "Desk Bell Stool", "seats", 1, 1, 13, 1, { { "ghtbellGold", GOLD, P }, { "ghtbellWood", WALNUT, W }, { "ghtbellSeat", RED, F } }, sofaSeat(12.7, 0))
	styled("ghttable", "Marble Cafe Table", "tables", 1, 1, 15, 0, { { "ghttableMarble", MARBLE, P }, { "ghttableIron", DARK, P }, { "ghttableGold", GOLD, P } }, { top = 15 })
	styled("ghttea", "Marble Tea Table", "tables", 1, 2, 19, 0, { { "ghtteaMarble", MARBLE, P }, { "ghtteaGold", GOLD, P }, { "ghtteaWhite", 0xffffff, P }, { "ghtteaRose", ROSE, P }, { "ghtteaLeaf", LEAF, P } })
	styled("ghtlamp", "Brass Reading Lamp", "lights", 1, 1, 41, 2, { { "ghtlampBrass", GOLD, P }, { "ghtlampShade", GREEN, F }, { "ghtlampGlow", 0xd0a868, N, "on" } }, light)
	styled("ghtclock", "Hall Clock", "decor", 1, 1, 54, 2, { { "ghtclockWood", WALNUT, W }, { "ghtclockFace", CREAM, P }, { "ghtclockGold", GOLD, P }, { "ghtclockHands", DARK, P }, { "ghtclockPendulum", GOLD, P, "swing" } })
	styled("ghtvase", "Grand Flower Vase", "decor", 1, 1, 41, 3, { { "ghtvaseMarble", MARBLE, P }, { "ghtvaseGold", GOLD, P }, { "ghtvaseLeaf", LEAF, P }, { "ghtvaseRose", ROSE, P }, { "ghtvaseCream", CREAM, P } })
	styled("ghtcafe", "Coffee Counter", "fun", 1, 2, 36, 1, { { "ghtcafeWood", GREEN, P }, { "ghtcafeMarble", MARBLE, P }, { "ghtcafeGold", GOLD, P }, { "ghtcafeDark", DARK, P }, { "ghtcafeCake", CREAM, P }, { "ghtcafeBerry", 0xd03444, P }, { "ghtcafeGlass", 0xd4ecfa, "Glass", "clear" } })
	styled("ghtumb", "Umbrella Stand", "decor", 1, 1, 27, 0, { { "ghtumbBrass", GOLD, P }, { "ghtumbRed", RED, F }, { "ghtumbGreen", GREEN, F }, { "ghtumbCream", CREAM, F }, { "ghtumbWood", WALNUT, W } })
	styled("ghthedge", "Hotel Hedge", "decor", 1, 2, 23, 3, { { "ghthedgeWood", WALNUT, W }, { "ghthedgeGold", GOLD, P }, { "ghthedgeLeaf", LEAF, P }, { "ghthedgeFlower", CREAM, P } })
	styled("ghtrug", "Round Hotel Rug", "decor", 2, 2, 1, 1, { { "ghtrugRed", RED, F }, { "ghtrugGold", GOLD, F }, { "ghtrugGreen", GREEN, F } }, { walkable = true, top = 1 })
end

-- Pop Star (tools/blender/popstar_set.py): the dance stage's seats and tables, and a dressing room at home.
do
	local P, F, N, M = "SmoothPlastic", "Fabric", "Neon", "Metal"
	local PURPLE, PINK, CYAN, GOLD, DARK, SILVER, SOFT = 0x6a34b8, 0xe04890, 0x2ca8d0, 0xf0b83a, 0x2c2444, 0xb4bccc, 0x584c78
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("popsofa", "Star Sofa", "seats", 1, 2, 30, 1, { { "popsofaVelvet", PURPLE, F }, { "popsofaStar", PINK, F }, { "popsofaGold", GOLD, P } }, sofaSeat(12.7, 0.6))
	styled("popdrum", "Drum Stool", "seats", 1, 1, 13, 1, { { "popdrumShell", PINK, P }, { "popdrumSilver", SILVER, P }, { "popdrumSeat", PURPLE, F } }, sofaSeat(12.7, 0))
	styled("poprec", "Record Table", "tables", 1, 1, 14, 3, { { "poprecDisc", DARK, P }, { "poprecGroove", SOFT, P }, { "poprecLabel", PINK, P }, { "poprecGlow", 0x1c90c0, N }, { "poprecSilver", SILVER, P } }, { top = 14 })
	styled("popcase", "Tour Case Table", "tables", 1, 2, 14, 1, { { "popcaseBody", PURPLE, P }, { "popcaseSilver", SILVER, P }, { "popcaseDark", DARK, P }, { "popcaseStar", GOLD, P } }, { top = 14 })
	styled("popmic", "Star Microphone", "decor", 1, 1, 33, 3, { { "popmicSilver", SILVER, P }, { "popmicDark", DARK, P }, { "popmicStar", PURPLE, P }, { "popmicScarf", PINK, F } })
	styled("popball", "Standing Mirror Ball", "lights", 1, 1, 30, 0, { { "popballCore", 0x8078a0, P }, { "popballPink", 0xd860a8, N, "on spin" }, { "popballBlue", 0x3c98d8, N, "on spin" }, { "popballWhite", 0xe8e8f8, P, "spin" }, { "popballStand", DARK, P } }, light)
	styled("popamp", "Speaker Tower", "fun", 1, 1, 34, 2, { { "popampBody", DARK, P }, { "popampGlow", 0xd83888, N }, { "popampCone", SOFT, P }, { "popampSilver", SILVER, P } })
	styled("popdress", "Star Dressing Table", "fun", 1, 2, 40, 1, { { "popdressWood", PURPLE, P }, { "popdressMirror", 0xb8e0f4, P }, { "popdressBulb", 0xc88030, N, "on" }, { "popdressGold", GOLD, P }, { "popdressPink", PINK, P }, { "popdressDark", DARK, P } }, light)
	styled("poprail", "Costume Rail", "decor", 1, 2, 34, 2, { { "poprailSilver", SILVER, P }, { "poprailPink", PINK, F }, { "poprailGold", GOLD, F }, { "poprailPurple", PURPLE, F }, { "poprailBlue", CYAN, F } })
	styled("popguit", "Star Guitar", "decor", 1, 1, 39, 1, { { "popguitBody", PINK, P }, { "popguitNeck", DARK, P }, { "popguitSilver", SILVER, P }, { "popguitStand", 0x6a6484, P } })
	styled("popbar", "Stage Lights", "lights", 1, 2, 38, 0, { { "popbarTruss", SILVER, P }, { "popbarDark", DARK, P }, { "popbarPink", 0xd83888, N, "on" }, { "popbarBlue", 0x1c90c0, N, "on" } }, light)
	styled("popgold", "Gold Record", "decor", 1, 1, 33, 2, { { "popgoldEasel", DARK, P }, { "popgoldFrame", PURPLE, P }, { "popgoldMat", 0xf4f0fa, P }, { "popgoldDisc", GOLD, P }, { "popgoldLabel", 0xb87820, P } })
	styled("poprug", "Star Rug", "decor", 2, 2, 1, 1, { { "poprugPurple", PURPLE, F }, { "poprugPink", PINK, F }, { "poprugGold", GOLD, F } }, { walkable = true, top = 1 })
end

-- Dino Camp (tools/blender/dino_set.py): friendly dinosaurs, eggs and bones.
do
	local P, F, N, W = "SmoothPlastic", "Fabric", "Neon", "Wood"
	local GREEN, ORANGE, CREAM, BONE, STONE, EYE, WOOD, STRAW, LEAF, TEAL = 0x5cb054, 0xf08838, 0xf4e4a0, 0xf6ecd8, 0x8c8a98, 0x2c2838, 0x8a5a38, 0xc89850, 0x3c9048, 0x58b8b0
	local light = { toggle = true, use = "toggle", useLabel = "Light" }
	styled("dinosofa", "Dino Sofa", "seats", 1, 2, 30, 1, { { "dinosofaGreen", GREEN, F }, { "dinosofaBelly", CREAM, F }, { "dinosofaSpike", ORANGE, P }, { "dinosofaEye", EYE, P } }, sofaSeat(12.7, 0.6))
	styled("dinoegg", "Egg Chair", "seats", 1, 1, 30, 2, { { "dinoeggShell", BONE, P }, { "dinoeggSeat", GREEN, F }, { "dinoeggSpot", TEAL, P }, { "dinoeggNest", STRAW, P } }, sofaSeat(12.7, 0.2))
	styled("dinorock", "Mossy Rock", "seats", 1, 1, 13, 2, { { "dinorockStone", STONE, P }, { "dinorockMoss", 0x78b848, F } }, sofaSeat(12.7, 0))
	styled("dinotrike", "Ride-on Triceratops", "seats", 1, 1, 15, 1, { { "dinotrikeBlue", 0x4c90d8, P }, { "dinotrikeFrill", 0x2c6ab0, P }, { "dinotrikeHorn", BONE, P }, { "dinotrikeEye", EYE, P }, { "dinotrikeSaddle", ORANGE, F } }, sofaSeat(12.9, 0))
	styled("dinoslab", "Stone Slab Table", "tables", 1, 2, 14, 1, { { "dinoslabStone", STONE, P }, { "dinoslabBone", BONE, P }, { "dinoslabPrint", 0x5c5a6c, P } }, { top = 14 })
	styled("dinovolc", "Volcano Lamp", "lights", 1, 1, 35, 2, { { "dinovolcRock", 0x5c4a50, P }, { "dinovolcLava", 0xd04810, N, "on" }, { "dinovolcSmoke", 0xe8e0e4, P, "bob" } }, light)
	styled("dinopalm", "Old Palm", "decor", 1, 1, 31, 2, { { "dinopalmTrunk", WOOD, W }, { "dinopalmLeaf", LEAF, P } })
	styled("dinoskull", "Dino Skull", "decor", 1, 1, 21, 0, { { "dinoskullRock", STONE, P }, { "dinoskullBone", BONE, P }, { "dinoskullDark", 0x443c4c, P } })
	styled("dinonest", "Hatching Nest", "fun", 1, 1, 19, 4, { { "dinonestStraw", STRAW, P }, { "dinonestEgg", BONE, P }, { "dinonestSpot", TEAL, P }, { "dinonestBaby", GREEN, P, "bob", 0, 0.6 }, { "dinonestFace", EYE, P, "bob", 0, 0.6 }, { "dinonestHat", BONE, P, "bob", 0, 0.6 } })
	styled("dinofence", "Bone Fence", "decor", 1, 2, 18, 2, { { "dinofenceBone", BONE, P }, { "dinofenceRope", 0xa87840, P } })
	styled("dinosign", "Dino Camp Sign", "decor", 1, 2, 35, 1, { { "dinosignWood", WOOD, W }, { "dinosignText", CREAM, P }, { "dinosignLeaf", LEAF, P }, { "dinosignHead", GREEN, P }, { "dinosignEye", EYE, P }, { "dinosignSpike", ORANGE, P } })
	styled("dinorug", "Footprint Rug", "decor", 2, 2, 1, 2, { { "dinorugSand", 0xe8d09c, F }, { "dinorugGreen", GREEN, F }, { "dinorugEdge", ORANGE, F } }, { walkable = true, top = 1 })
	styled("dinorex", "Friendly T. Rex", "fun", 1, 1, 37, 1, { { "dinorexGreen", GREEN, P }, { "dinorexHead", GREEN, P }, { "dinorexBelly", CREAM, P }, { "dinorexWhite", 0xffffff, P }, { "dinorexEye", EYE, P }, { "dinorexSpike", ORANGE, P } })
end

-- The VIP pieces (tools/blender/vip_set.py): one a month with the VIP pass,
-- never sold, never in a crate. The rope is the hotel's own.
do
	local P, F, N = "SmoothPlastic", "Fabric", "Neon"
	local VIOLET, GOLD, GEM, RED = 0x6a2fa0, 0xf0b838, 0x58c8f0, 0xc83048
	local function vip(id: string, name: string, category: string, w: number, d: number, tall: number, tint: number, kit: { { any } }, more: { [string]: any })
		more.earn = 0
		styled(id, name, category, w, d, tall, tint, kit, more)
	end
	vip("vipchair", "Crown Armchair", "seats", 1, 1, 39, 1, { { "vipchairVelvet", VIOLET, F }, { "vipchairGold", GOLD, P }, { "vipchairGem", GEM, P } }, sofaSeat(13.6, 0.6))
	vip("vipsofa", "Royal Velvet Sofa", "seats", 1, 2, 36, 1, { { "vipsofaVelvet", VIOLET, F }, { "vipsofaGold", GOLD, P }, { "vipsofaGem", GEM, P }, { "vipsofaPillow", GOLD, F } }, sofaSeat(13.6, 0.6))
	vip("viplamp", "Peacock Lamp", "lights", 1, 2, 33, 0, {
		{ "viplampGold", GOLD, P }, { "viplampBlue", 0x2458c0, P }, { "viplampGreen", 0x1f9a80, P }, { "viplampGlow", 0xd8a440, N, "on" }, { "viplampEye", 0x283070, P },
	}, { toggle = true, use = "toggle", useLabel = "Light" })
	vip("viptable", "Golden Swan Table", "tables", 1, 2, 22, 0, { { "viptableGold", GOLD, P }, { "viptableGlass", 0xc8ecf8, "Glass", "clear" }, { "viptableRed", RED, P }, { "viptableWhite", 0xffffff, P } }, {})
	vip("vipfount", "Chocolate Fountain", "fun", 1, 1, 30, 0, { { "vipfountGold", GOLD, P }, { "vipfountChoc", 0x5a2e18, P }, { "vipfountBerry", RED, P }, { "vipfountLeaf", 0x3c9048, P } }, {})
	vip("vipcrown", "Crown Display", "decor", 1, 1, 30, 2, {
		{ "vipcrownWood", 0x4a2470, P }, { "vipcrownCushion", RED, F }, { "vipcrownGold", GOLD, P }, { "vipcrownGem", GEM, P }, { "vipcrownGlass", 0xd4f0fa, "Glass", "clear" },
	}, {})
	styled("viprope", "Velvet Rope", "decor", 1, 2, 23, 0, { { "vipropeGold", GOLD, P }, { "vipropeRope", RED, F } })
	Furniture.defs.viprope.hotel = true
	table.remove(Furniture.order, table.find(Furniture.order, "viprope"))
end

-- The egg incubator in the lobby (tools/blender/critters.py); pressing it
-- opens the Critters window (client/Critters).
styled("crincu", "Critter Incubator", "decor", 1, 2, 37, 0, {
	{ "crincuWood", 0x6a3c26, "Wood" }, { "crincuGold", 0xe8b040, "SmoothPlastic" }, { "crincuStraw", 0xf0d080, "SmoothPlastic" }, { "crincuGlow", 0xe0b860, "Neon", "on" },
	{ "crincuCosy", 0xf4e4cc, "SmoothPlastic" }, { "crincuCosyDeco", 0xe0605a, "SmoothPlastic" }, { "crincuWild", 0x7acc6a, "SmoothPlastic" }, { "crincuWildDeco", 0xfff0a0, "SmoothPlastic" },
	{ "crincuStar", 0x3a2c78, "SmoothPlastic" }, { "crincuStarDeco", 0xe0b840, "Neon" },
}, { use = "eggs" })
Furniture.defs.crincu.hotel = true
table.remove(Furniture.order, table.find(Furniture.order, "crincu"))

-- Remakes ---------------------------------------------------------------------
-- The older pieces were built from plain blocks. Each one now has Blender
-- parts (tools/blender/style_sets.py); it keeps its id, size and what it does.
-- The blocks above stay only as a fallback if a model is missing.

local function remodel(id: string, tint: number, kit: { { any } })
	local def = Furniture.defs[id] :: any
	def.kit = kit
	def.tint = if tint > 0 then tint else nil
end

do
	local R_TERRA, R_LEAF, R_LEAFL, R_LEAFD, R_WICK, R_WICKD, R_SOIL = 0xc9744a, 0x3f9a4f, 0x7ccf6a, 0x2a6e3a, 0xd9b77e, 0xb08d52, 0x4a3222

	remodel("cactus", 1, {
		{ "cactusPot", R_TERRA, "SmoothPlastic" }, { "cactusBody", R_LEAF, "SmoothPlastic" }, { "cactusFlower", PINK, "SmoothPlastic" }, { "cactusFace", 0x2a2a2a, "SmoothPlastic" },
	})
	remodel("monstera", 1, {
		{ "monsteraBasket", R_WICK, "Fabric" }, { "monsteraWeave", R_WICKD, "Fabric" }, { "monsteraStem", R_LEAFD, "SmoothPlastic" }, { "monsteraLeaf", R_LEAF, "SmoothPlastic", "sway" },
	})
	remodel("fernstand", 2, {
		{ "fernstandWood", WOOD_DARK, "Wood" }, { "fernstandPot", CREAM, "SmoothPlastic" }, { "fernstandLeaf", R_LEAFL, "SmoothPlastic", "sway" },
	})
	remodel("terrarium", 1, {
		{ "terrariumFrame", BLACK, "Metal" }, { "terrariumGlass", 0xbfe3ea, "Glass", "clear" }, { "terrariumSoil", R_SOIL, "SmoothPlastic" }, { "terrariumPlant", R_LEAF, "SmoothPlastic" },
	})
	remodel("wicker", 3, {
		{ "wickerBody", R_WICK, "Fabric" }, { "wickerTrim", R_WICKD, "Fabric" }, { "wickerCushion", 0x9fd6b0, "Fabric" },
	})
	remodel("planterbench", 2, {
		{ "planterbenchWood", WOOD_DARK, "Wood" }, { "planterbenchSlats", WOOD, "Wood" }, { "planterbenchSoil", R_SOIL, "SmoothPlastic" },
		{ "planterbenchLeaf", R_LEAF, "SmoothPlastic" }, { "planterbenchFlower", YELLOW, "SmoothPlastic" },
	})
	remodel("birdbath", 1, {
		{ "birdbathStone", 0xcfc8ba, "Concrete" }, { "birdbathWater", 0x6ec6e6, "Glass", "clear" }, { "birdbathBird", 0x4a90d9, "SmoothPlastic" }, { "birdbathBeak", YELLOW, "SmoothPlastic" },
	})
	remodel("flowers", 1, {
		{ "flowersVase", 0x6fa8dc, "Glass" }, { "flowersStem", R_LEAF, "SmoothPlastic" }, { "flowersPink", PINK, "SmoothPlastic" },
		{ "flowersYellow", YELLOW, "SmoothPlastic" }, { "flowersRed", RED, "SmoothPlastic" },
	})
end

do
	local OFF, CHROME, SNOWY = 0x6a6470, 0xc9ccd4, 0xf4f8fb

	remodel("neonheart", 0, { { "neonheartStand", BLACK, "Metal" }, { "neonheartTube", OFF, "Neon", "hue" } })
	remodel("lavalamp", 0, {
		{ "lavalampMetal", CHROME, "Metal" }, { "lavalampGlass", 0x8a7f96, "Glass", "hue clear" }, { "lavalampBlobs", 0x8a7f96, "Neon", "hue bob", 0, 0.6 },
	})
	remodel("glowcube", 2, { { "glowcubeBase", BLACK, "Metal" }, { "glowcubeBody", CYAN, "Neon" }, { "glowcubeTop", 0xffffff, "Glass" } })
	remodel("neonpalm", 0, {
		{ "neonpalmBase", BLACK, "Metal" }, { "neonpalmTrunk", 0xffb347, "Neon", "on" }, { "neonpalmLeaves", 0x6dff8a, "Neon", "on" },
	})
	remodel("neonsign", 0, {
		{ "neonsignFrame", BLACK, "SmoothPlastic" }, { "neonsignBorder", OFF, "Neon", "hue" }, { "neonsignLetters", OFF, "Neon", "hue" },
	})
	remodel("snowman", 2, {
		{ "snowmanBody", SNOWY, "SmoothPlastic" }, { "snowmanScarf", RED, "Fabric" }, { "snowmanHat", BLACK, "SmoothPlastic" },
		{ "snowmanNose", 0xf08a3c, "SmoothPlastic" }, { "snowmanArms", WOOD_DARK, "Wood" },
	})
	remodel("pinetree", 1, {
		{ "pinetreePot", RED_DARK, "SmoothPlastic" }, { "pinetreeDark", 0x1f5a36, "SmoothPlastic" }, { "pinetreeLight", 0x2f7a4a, "SmoothPlastic" },
		{ "pinetreeStar", YELLOW, "Neon", "on" }, { "pinetreeBulbsWarm", RED, "Neon", "on twinkle" }, { "pinetreeBulbsCool", CYAN, "Neon", "on twinkle" },
	})
	remodel("giftpile", 1, {
		{ "giftpileRed", RED, "SmoothPlastic" }, { "giftpileTeal", TEAL, "SmoothPlastic" }, { "giftpilePurple", 0x9b6bff, "SmoothPlastic" }, { "giftpileRibbon", YELLOW, "SmoothPlastic" },
	})
	remodel("sled", 3, {
		{ "sledRunners", 0xb0b6c2, "Metal" }, { "sledWood", WOOD, "Wood" }, { "sledRed", RED, "Wood" }, { "sledRope", CREAM, "Fabric" },
	})
	remodel("cocoa", 1, {
		{ "cocoaCart", RED, "Wood" }, { "cocoaWood", WOOD_DARK, "Wood" }, { "cocoaTop", CREAM, "Wood" }, { "cocoaAwningRed", RED, "Fabric" },
		{ "cocoaAwningWhite", 0xffffff, "Fabric" }, { "cocoaUrn", 0xb0b6c2, "Metal" }, { "cocoaMugs", 0xffffff, "SmoothPlastic" }, { "cocoaDrink", 0x6b3f22, "SmoothPlastic" },
	})
	remodel("icelantern", 0, {
		{ "icelanternIce", 0xa8dcf0, "Glass", "clear" }, { "icelanternFlame", 0xffd58a, "Neon", "on" }, { "icelanternSnow", SNOWY, "SmoothPlastic" },
	})
end

do
	local STEELY, GOLDEN, WHITEY, SKY, CHALKY = 0xb0b6c2, 0xe8b84a, 0xffffff, 0x4a90d9, 0x2c3430

	remodel("espresso", 4, {
		{ "espressoCounter", WOOD_DARK, "Wood" }, { "espressoTop", CREAM, "Marble" }, { "espressoMachine", STEELY, "Metal" }, { "espressoRed", RED, "SmoothPlastic" },
		{ "espressoBlack", BLACK, "Metal" }, { "espressoCups", WHITEY, "SmoothPlastic" }, { "espressoLight", 0xffd58a, "Neon" },
	})
	remodel("pastry", 1, {
		{ "pastryBase", 0xe8d7b8, "Wood" }, { "pastryTrim", WOOD_DARK, "Wood" }, { "pastryTray", CREAM, "SmoothPlastic" }, { "pastryBrass", GOLDEN, "SmoothPlastic" },
		{ "pastryGlass", 0xcfe8f0, "Glass", "clear" }, { "pastryPink", PINK, "SmoothPlastic" }, { "pastryBrown", 0xc98a4a, "SmoothPlastic" },
		{ "pastryRed", RED, "SmoothPlastic" }, { "pastryFrost", 0x9fd6f0, "SmoothPlastic" }, { "pastryYellow", YELLOW, "SmoothPlastic" },
	})
	remodel("bistrotable", 2, { { "bistrotableBase", BLACK, "Metal" }, { "bistrotableTop", 0xfaf4e8, "Marble" }, { "bistrotableRim", GOLDEN, "SmoothPlastic" } })
	remodel("bistrochair", 2, { { "bistrochairFrame", BLACK, "Metal" }, { "bistrochairSeat", RED, "Fabric" }, { "bistrochairCurl", GOLDEN, "SmoothPlastic" } })
	remodel("menuboard", 1, {
		{ "menuboardFrame", WOOD, "Wood" }, { "menuboardSlate", CHALKY, "SmoothPlastic" }, { "menuboardChalk", WHITEY, "SmoothPlastic" }, { "menuboardCup", PINK, "SmoothPlastic" },
	})
	remodel("teatrolley", 4, {
		{ "teatrolleyWheels", BLACK, "SmoothPlastic" }, { "teatrolleyFrame", GOLDEN, "SmoothPlastic" }, { "teatrolleyShelves", WOOD, "Wood" },
		{ "teatrolleyPot", 0x7fc8c0, "SmoothPlastic" }, { "teatrolleyChina", WHITEY, "SmoothPlastic" }, { "teatrolleyBiscuits", 0xd9a45a, "SmoothPlastic" },
	})
	remodel("foosball", 2, {
		{ "foosballLegs", WOOD_DARK, "Wood" }, { "foosballBody", WOOD, "Wood" }, { "foosballFelt", 0x3f9a5a, "Fabric" }, { "foosballRods", STEELY, "Metal" },
		{ "foosballGrips", BLACK, "SmoothPlastic" }, { "foosballRed", RED, "SmoothPlastic" }, { "foosballBlue", SKY, "SmoothPlastic" }, { "foosballBall", WHITEY, "SmoothPlastic" },
	})
	remodel("popcorn", 1, {
		{ "popcornCart", RED, "SmoothPlastic" }, { "popcornTrim", GOLDEN, "SmoothPlastic" }, { "popcornWheels", BLACK, "SmoothPlastic" }, { "popcornGlass", 0xcfe8f0, "Glass", "clear" },
		{ "popcornCorn", 0xfff0b8, "SmoothPlastic" }, { "popcornWhite", WHITEY, "SmoothPlastic" }, { "popcornBulb", 0xffd58a, "Neon", "on" },
	})
	remodel("pinball", 2, {
		{ "pinballLegs", STEELY, "Metal" }, { "pinballCabinet", 0x2a3a6a, "SmoothPlastic" }, { "pinballField", 0x38c8b8, "SmoothPlastic" }, { "pinballBack", 0x4a2a6a, "SmoothPlastic" },
		{ "pinballScreen", PINK, "Neon", "screen" }, { "pinballTrim", GOLDEN, "SmoothPlastic" }, { "pinballBumperPink", PINK, "Neon", "on" },
		{ "pinballBumperCyan", CYAN, "Neon", "on" }, { "pinballFlippers", RED, "SmoothPlastic" },
	})
	remodel("gameshelf", 1, {
		{ "gameshelfWood", WOOD_DARK, "Wood" }, { "gameshelfRed", RED, "SmoothPlastic" }, { "gameshelfBlue", SKY, "SmoothPlastic" }, { "gameshelfYellow", YELLOW, "SmoothPlastic" },
		{ "gameshelfGold", GOLDEN, "SmoothPlastic" }, { "gameshelfDie", WHITEY, "SmoothPlastic" },
	})
	remodel("snacktable", 2, {
		{ "snacktableWood", WOOD_DARK, "Wood" }, { "snacktableCloth", 0xd94a4a, "Fabric" }, { "snacktableWhite", WHITEY, "Fabric" }, { "snacktableBowl", SKY, "SmoothPlastic" },
		{ "snacktableCrisps", 0xffd86a, "SmoothPlastic" }, { "snacktableCrust", 0xe0b070, "SmoothPlastic" }, { "snacktableSweets", PINK, "SmoothPlastic" }, { "snacktableCandy", 0xb98cf0, "SmoothPlastic" },
	})
	remodel("puzzlerug", 0, {
		{ "puzzlerugRed", RED, "Fabric" }, { "puzzlerugBlue", SKY, "Fabric" }, { "puzzlerugYellow", YELLOW, "Fabric" }, { "puzzlerugGreen", 0x3f9a5a, "Fabric" },
	})
end

do
	local STEELY, BRASSY, WHITEY, INK, BOOKGREEN, TAN, TAN_DARK = 0xb0b6c2, 0xd8b04c, 0xffffff, 0x2a3a6a, 0x2f8a55, 0x8a4a2a, 0x6a3820

	remodel("readingchair", 2, {
		{ "readingchairLegs", WOOD_DARK, "Wood" }, { "readingchairBody", TAN, "Fabric" }, { "readingchairCushion", TAN_DARK, "Fabric" }, { "readingchairStuds", BRASSY, "SmoothPlastic" },
	})
	remodel("globe", 3, {
		{ "globeStand", WOOD_DARK, "Wood" }, { "globeBrass", BRASSY, "SmoothPlastic" }, { "globeSea", 0x4a8fc0, "SmoothPlastic" }, { "globeLand", 0x6aa84f, "SmoothPlastic" },
	})
	remodel("bankerlamp", 2, {
		{ "bankerlampBrass", BRASSY, "SmoothPlastic" }, { "bankerlampShade", BOOKGREEN, "Glass" }, { "bankerlampGlow", 0xfff0b8, "Neon", "on" },
	})
	remodel("writingdesk", 2, {
		{ "writingdeskDark", WOOD_DARK, "Wood" }, { "writingdeskTop", WOOD, "Wood" }, { "writingdeskBlotter", 0x2f6a4a, "Fabric" },
		{ "writingdeskBrass", BRASSY, "SmoothPlastic" }, { "writingdeskPaper", CREAM, "SmoothPlastic" }, { "writingdeskInk", INK, "SmoothPlastic" },
	})
	remodel("bookstack", 1, {
		{ "bookstackRed", RED, "SmoothPlastic" }, { "bookstackNavy", INK, "SmoothPlastic" }, { "bookstackGreen", BOOKGREEN, "SmoothPlastic" }, { "bookstackYellow", YELLOW, "SmoothPlastic" },
		{ "bookstackPages", CREAM, "SmoothPlastic" }, { "bookstackCup", WHITEY, "SmoothPlastic" }, { "bookstackTea", 0xa8683a, "SmoothPlastic" },
	})
	remodel("ladder", 2, {
		{ "ladderFrame", WOOD_DARK, "Wood" }, { "ladderShelves", WOOD, "Wood" }, { "ladderBooksRed", RED, "SmoothPlastic" }, { "ladderBooksNavy", INK, "SmoothPlastic" },
		{ "ladderBooksGreen", BOOKGREEN, "SmoothPlastic" }, { "ladderPot", 0xc9744a, "SmoothPlastic" }, { "ladderLeaf", 0x3f9a4f, "SmoothPlastic", "sway" },
	})
	remodel("piano", 1, {
		{ "pianoBody", BLACK, "SmoothPlastic" }, { "pianoWhite", WHITEY, "SmoothPlastic" }, { "pianoBlack", 0x101014, "SmoothPlastic" },
		{ "pianoSheet", CREAM, "SmoothPlastic" }, { "pianoBrass", BRASSY, "SmoothPlastic" },
	})
	remodel("pianostool", 2, { { "pianostoolFrame", BLACK, "SmoothPlastic" }, { "pianostoolCushion", RED_DARK, "Fabric" } })
	remodel("drumkit", 2, {
		{ "drumkitRug", RED_DARK, "Fabric" }, { "drumkitShells", RED, "SmoothPlastic" }, { "drumkitHeads", CREAM, "SmoothPlastic" },
		{ "drumkitMetal", STEELY, "Metal" }, { "drumkitCymbals", BRASSY, "SmoothPlastic" }, { "drumkitStool", BLACK, "Fabric" },
	})
	remodel("guitarstand", 2, {
		{ "guitarstandFrame", BLACK, "Metal" }, { "guitarstandBody", 0xd9883a, "Wood" }, { "guitarstandNeck", WOOD_DARK, "Wood" }, { "guitarstandStrings", CREAM, "SmoothPlastic" },
	})
	remodel("recordplayer", 2, {
		{ "recordplayerLegs", WOOD_DARK, "Wood" }, { "recordplayerCase", 0x3fa8a0, "SmoothPlastic" }, { "recordplayerCloth", 0xd9c7a0, "Fabric" },
		{ "recordplayerDisc", BLACK, "SmoothPlastic" }, { "recordplayerLabel", YELLOW, "SmoothPlastic" }, { "recordplayerArm", STEELY, "Metal" },
		{ "recordplayerLight", 0x7cf08a, "Neon", "on" }, { "recordplayerSleevesA", RED, "SmoothPlastic" }, { "recordplayerSleevesB", YELLOW, "SmoothPlastic" },
	})
	remodel("musicstand", 0, { { "musicstandFrame", BLACK, "Metal" }, { "musicstandSheets", CREAM, "SmoothPlastic" } })
end

do
	local STEELY, GOLDEN, WHITEY, VIOLET, INKY, SKYBLUE = 0x8a8f9c, 0xe8b84a, 0xffffff, 0x9b6bff, 0x2c3350, 0x6ec6ff

	remodel("arcade", 1, {
		{ "arcadeBody", PURPLE_DARK, "SmoothPlastic" }, { "arcadeTrim", GOLDEN, "SmoothPlastic" }, { "arcadeScreen", CYAN, "Neon", "screen" },
		{ "arcadeMarquee", YELLOW, "Neon" }, { "arcadeStick", RED, "SmoothPlastic" }, { "arcadeButtons", CYAN, "Neon" }, { "arcadeDark", BLACK, "SmoothPlastic" },
	})
	remodel("balloons", 0, {
		{ "balloonsWeight", STEELY, "Metal" }, { "balloonsStrings", WHITEY, "SmoothPlastic" }, { "balloonsRed", RED, "SmoothPlastic", "bob", 0, 0.6 },
		{ "balloonsYellow", YELLOW, "SmoothPlastic", "bob", 1.9, 0.6 }, { "balloonsBlue", SKYBLUE, "SmoothPlastic", "bob", 3.8, 0.6 },
	})
	remodel("bar", 1, {
		{ "barBody", INKY, "Wood" }, { "barSlats", 0x232a44, "Wood" }, { "barNeon", PINK, "Neon" }, { "barTop", WOOD, "Wood" }, { "barRail", GOLDEN, "SmoothPlastic" },
	})
	remodel("beanbag", 1, { { "beanbagBody", 0xf28c38, "Fabric" }, { "beanbagBack", 0xe07a2c, "Fabric" } })
	remodel("dancefloor", 0, {
		{ "dancefloorFrame", BLACK, "Metal" }, { "dancefloorA", PINK, "Neon", "dance" }, { "dancefloorB", CYAN, "Neon", "dance" },
		{ "dancefloorC", YELLOW, "Neon", "dance" }, { "dancefloorD", VIOLET, "Neon", "dance" },
	})
	remodel("dice", 1, {
		{ "dicePedestal", WOOD, "Wood" }, { "diceCube", WHITEY, "SmoothPlastic" }, { "diceDots", DARK, "SmoothPlastic" },
		{ "dicePips1", RED, "SmoothPlastic", "state1" }, { "dicePips2", DARK, "SmoothPlastic", "state2" }, { "dicePips3", DARK, "SmoothPlastic", "state3" },
		{ "dicePips4", DARK, "SmoothPlastic", "state4" }, { "dicePips5", DARK, "SmoothPlastic", "state5" }, { "dicePips6", DARK, "SmoothPlastic", "state6" },
	})
	remodel("djdeck", 1, {
		{ "djdeckBody", INKY, "Wood" }, { "djdeckEq", VIOLET, "Neon", "on" }, { "djdeckTop", BLACK, "Metal" }, { "djdeckPlatters", 0x33363e, "SmoothPlastic" },
		{ "djdeckCyan", CYAN, "Neon", "on" }, { "djdeckPink", PINK, "Neon", "on" }, { "djdeckMixer", STEELY, "Metal" },
	})
	remodel("fountain", 0, {
		{ "fountainStone", 0xd9cfc0, "Marble" }, { "fountainWater", 0x7fd8e6, "Glass", "clear" }, { "fountainGold", GOLDEN, "SmoothPlastic" },
	})
	remodel("gametable", 2, {
		{ "gametableBase", WOOD_DARK, "Wood" }, { "gametableTop", WOOD, "Wood" }, { "gametableBoard", CREAM, "SmoothPlastic" }, { "gametableLines", DARK, "SmoothPlastic" },
		{ "gametableCross", RED, "SmoothPlastic", "cell", 1 }, { "gametableRing", 0x3f8cff, "SmoothPlastic", "cell", 2 },
	})
	remodel("giftbox", 0, {
		{ "giftboxBox", RED, "SmoothPlastic" }, { "giftboxLid", RED_DARK, "SmoothPlastic" }, { "giftboxRibbon", 0xf2c14e, "SmoothPlastic" }, { "giftboxGlow", 0xffe9a8, "Neon", "twinkle" },
	})
	remodel("glowtube", 0, { { "glowtubeBase", BLACK, "Metal" }, { "glowtubeTube", 0x8a8f98, "Neon", "hue" } })
	remodel("hotelsign", 0, {
		{ "hotelsignFrame", DARK, "SmoothPlastic" }, { "hotelsignPosts", STEELY, "Metal" }, { "hotelsignLetters", PINK, "Neon", "swap", CYAN },
		{ "hotelsignO", YELLOW, "Neon" }, { "hotelsignBorder", CYAN, "Neon", "swap", PINK },
	})
	remodel("jukebox", 1, {
		{ "jukeboxBody", RED_DARK, "Wood" }, { "jukeboxGold", GOLDEN, "SmoothPlastic" }, { "jukeboxGlow", PINK, "Neon", "on" },
		{ "jukeboxStrip", CYAN, "Neon", "on" }, { "jukeboxGrille", DARK, "Fabric" },
	})
	remodel("luggage", 0, {
		{ "luggageDeck", RED_DARK, "Fabric" }, { "luggageWheels", DARK, "SmoothPlastic" }, { "luggageBrass", GOLDEN, "SmoothPlastic" }, { "luggageBrown", WOOD, "Fabric" },
		{ "luggageTeal", TEAL, "Fabric" }, { "luggagePurple", PURPLE, "Fabric" }, { "luggageStraps", CREAM, "Fabric" },
	})
	remodel("punch", 0, {
		{ "punchBowl", 0xbfe6ff, "Glass", "clear" }, { "punchDrink", 0xff5f7a, "SmoothPlastic" }, { "punchFruit", 0xffb347, "SmoothPlastic" },
		{ "punchCups", RED, "SmoothPlastic" }, { "punchLadle", STEELY, "Metal" },
	})
	remodel("sidetable", 2, { { "sidetableBase", WOOD_DARK, "Wood" }, { "sidetableTop", WOOD, "Wood" } })
	remodel("speaker", 1, { { "speakerBox", BLACK, "Wood" }, { "speakerCones", 0x3c3f46, "Fabric" }, { "speakerCaps", STEELY, "Metal" } })
	remodel("stool", 2, { { "stoolMetal", STEELY, "Metal" }, { "stoolSeat", RED, "Fabric" } })
	remodel("teleporter", 0, {
		{ "teleporterFrame", STEELY, "Metal" }, { "teleporterPad", CYAN, "Neon" }, { "teleporterBeam", CYAN, "ForceField", "state1" },
	})
	remodel("throne", 3, {
		{ "throneGold", GOLDEN, "SmoothPlastic" }, { "throneSeat", 0x8e1c2c, "Fabric" }, { "throneCushion", RED, "Fabric" },
		{ "throneOrbs", CYAN, "Neon" }, { "throneGem", PINK, "Neon" },
	})
	remodel("trophy1", 0, { { "trophyBase", WOOD_DARK, "Wood" }, { "trophyPlinth", DARK, "SmoothPlastic" }, { "trophyCup", 0xb8743a, "Metal" } })
	remodel("trophy2", 0, { { "trophyBase", DARK, "Wood" }, { "trophyPlinth", BLACK, "SmoothPlastic" }, { "trophyCup", 0xc9d0da, "Metal" } })
	remodel("trophy3", 0, {
		{ "trophyBase", 0x8e1c2c, "Wood" }, { "trophyPlinth", DARK, "SmoothPlastic" }, { "trophyCup", GOLDEN, "SmoothPlastic" }, { "trophyGem", CYAN, "Neon" },
	})
	remodel("tv", 1, {
		{ "tvStand", WOOD_DARK, "Wood" }, { "tvPanel", BLACK, "SmoothPlastic" }, { "tvScreen", SKYBLUE, "Neon", "screen" }, { "tvKnobs", GOLDEN, "SmoothPlastic" },
	})
	remodel("vending", 1, {
		{ "vendingBody", 0x2f6fd6, "SmoothPlastic" }, { "vendingDark", DARK, "SmoothPlastic" }, { "vendingCansA", RED, "SmoothPlastic" }, { "vendingCansB", 0x6dff8a, "SmoothPlastic" },
		{ "vendingGlass", 0xbfe6ff, "Glass", "clear" }, { "vendingLight", YELLOW, "Neon" }, { "vendingPanel", STEELY, "Metal" },
	})
	remodel("welcomemat", 2, { { "welcomematBorder", WOOD_DARK, "Fabric" }, { "welcomematField", RED, "Fabric" }, { "welcomematEmblem", GOLDEN, "Fabric" } })
end

-- The hotel's own fixtures in the lobby.
do
	local BRASS = 0xe0b042
	remodel("desk", 0, {
		{ "hdeskBody", 0x5c3220, "Wood" }, { "hdeskPanels", 0x7a4428, "Wood" }, { "hdeskTop", 0xe8dcc6, "Marble" }, { "hdeskBrass", BRASS, "SmoothPlastic" },
		{ "hdeskShade", 0x3f8f63, "Neon" }, { "hdeskBook", 0x9e2f2a, "Fabric" }, { "hdeskPages", 0xf1e3c4, "SmoothPlastic" },
	})
	remodel("board", 0, {
		{ "hboardFrame", 0x4a2a1c, "Wood" }, { "hboardCork", 0xc79a62, "Fabric" }, { "hboardNoteCream", 0xf1e3c4, "SmoothPlastic" }, { "hboardNoteYellow", 0xf4c542, "SmoothPlastic" },
		{ "hboardNoteTeal", 0x3fb8ad, "SmoothPlastic" }, { "hboardNotePink", 0xff8fb8, "SmoothPlastic" }, { "hboardNoteWhite", 0xffffff, "SmoothPlastic" },
		{ "hboardNoteBlue", 0x8fc8ff, "SmoothPlastic" }, { "hboardPins", 0xd2463c, "SmoothPlastic" },
	})
	remodel("coffee", 0, {
		{ "hcoffeeLegs", 0x3a2016, "Wood" }, { "hcoffeeTop", 0x6b3a24, "Wood" }, { "hcoffeeBookA", 0x2e7f78, "SmoothPlastic" }, { "hcoffeeBookB", 0xf1e3c4, "SmoothPlastic" },
		{ "hcoffeeVase", 0x7a9a4a, "SmoothPlastic" }, { "hcoffeeStems", 0x3f9a4f, "SmoothPlastic" }, { "hcoffeeBlossom", 0xf2a6c0, "SmoothPlastic" },
		{ "hcoffeeCentres", 0xf4c542, "SmoothPlastic" }, { "hcoffeeCups", 0xffffff, "SmoothPlastic" },
	})
	-- The wishing fountain is the players' fountain in marble.
	remodel("lobbyfountain", 0, {
		{ "fountainStone", 0xe8dcc6, "Marble" }, { "fountainWater", 0x5cc4dc, "Glass", "clear" }, { "fountainGold", BRASS, "SmoothPlastic" },
	})
end

-- The pieces of the public floors (shared/Venues), all made in Blender.
do
	local BRASSY, WALNUT, WALNUT_DARK, MARBLY, HOT, ICE = 0xe0b042, 0x8a5632, 0x6a3f26, 0xf4ead8, 0xff4fa8, 0x46dcff
	local function venue(id: string, name: string, w: number, d: number, kit: { { any } }, more: { [string]: any }?)
		local def: any = {
			id = id,
			name = name,
			footprint = { w = w, d = d },
			rotations = { 0, 1, 2, 3 },
			walkable = false,
			seat = false,
			seatHeight = 0,
			toggle = false,
			kit = kit,
			boxes = function()
				return {}
			end,
		}
		for key, value in pairs(more or {}) do
			def[key] = value
		end
		addHotel(def)
	end

	venue("vstage", "Stage", 1, 8, {
		{ "vstageFrame", 0x9aa0b0, "Metal" }, { "vstageScreen", 0x15121f, "SmoothPlastic" }, { "vstageBorder", ICE, "Neon" },
		{ "vstageLamps", 0x22222a, "SmoothPlastic" }, { "vstageLenses", 0xfff4d8, "Neon" },
	})
	venue("vbooth", "DJ Booth", 1, 4, {
		{ "vboothBody", 0x221c38, "SmoothPlastic" }, { "vboothFacets", 0x4a3a80, "SmoothPlastic" }, { "vboothNeon", HOT, "Neon" }, { "vboothTop", 0x15151c, "SmoothPlastic" },
		{ "vboothMetal", 0xb0b4c0, "Metal" }, { "vboothRecords", 0x2a2a30, "SmoothPlastic" }, { "vboothLabels", ICE, "Neon" },
	})
	venue("vspeaker", "Speakers", 1, 1, {
		{ "vspeakerBox", 0x24242e, "SmoothPlastic" }, { "vspeakerCones", 0x55586a, "SmoothPlastic" }, { "vspeakerRings", ICE, "Neon" },
	})
	venue("vrope", "Velvet Rope", 1, 2, { { "vropePosts", BRASSY, "SmoothPlastic" }, { "vropeRope", RED_DARK, "Fabric" } })
	venue("vseat", "Velvet Booth", 1, 3, {
		{ "vseatBase", 0x2a1c3a, "SmoothPlastic" }, { "vseatCushion", 0x9a4fc4, "Fabric" }, { "vseatBack", 0x8238ac, "Fabric" }, { "vseatTrim", BRASSY, "SmoothPlastic" }, { "vseatGlow", HOT, "Neon" },
	}, { walkable = true, seat = true, seatHeight = 13, seatForward = 0.3, use = "sit" })
	venue("vseatwarm", "Mustard Booth", 1, 3, {
		{ "vseatBase", WALNUT_DARK, "Wood" }, { "vseatCushion", 0xe0a03a, "Fabric" }, { "vseatBack", 0xc8862c, "Fabric" }, { "vseatTrim", BRASSY, "SmoothPlastic" }, { "vseatGlow", 0xffd9a0, "Neon" },
	}, { walkable = true, seat = true, seatHeight = 13, seatForward = 0.3, use = "sit" })
	venue("vtable", "Lamp Table", 1, 1, {
		{ "vtableBase", BRASSY, "SmoothPlastic" }, { "vtableTop", 0x2c3350, "SmoothPlastic" }, { "vtableStand", BRASSY, "SmoothPlastic" }, { "vtableLamp", 0xffd9a0, "Neon" },
	})
	venue("vcounter", "Juice Counter", 1, 5, {
		{ "vbarBody", WALNUT_DARK, "Wood" }, { "vbarFlutes", WALNUT, "Wood" }, { "vbarTop", MARBLY, "Marble" }, { "vbarBrass", BRASSY, "SmoothPlastic" }, { "vbarKnobs", RED, "SmoothPlastic" },
		{ "vbarGlass", 0xcfeeff, "Glass", "clear" }, { "vbarCake", 0xf4b6c8, "SmoothPlastic" }, { "vbarStraws", RED, "SmoothPlastic" }, { "vbarFruit", 0xf28c38, "SmoothPlastic" }, { "vbarBowl", TEAL, "SmoothPlastic" },
	}, { use = "serve", useLabel = "Order a drink" })
	venue("vshelf", "Juice Shelves", 1, 5, {
		{ "vshelfFrame", WALNUT_DARK, "Wood" }, { "vshelfTop", MARBLY, "Marble" }, { "vshelfLight", 0xffd9a0, "Neon" }, { "vshelfJarsA", 0xf28c38, "SmoothPlastic" },
		{ "vshelfJarsB", 0xff7aa8, "SmoothPlastic" }, { "vshelfJarsC", 0xa6d94a, "SmoothPlastic" }, { "vshelfLids", BRASSY, "SmoothPlastic" },
		{ "vshelfCups", 0xe4f6ff, "SmoothPlastic" }, { "vshelfMachine", 0xb8bcc8, "Metal" },
	})
	venue("vgrand", "Grand Piano", 2, 2, {
		{ "vgrandBody", 0x24202a, "SmoothPlastic" }, { "vgrandLid", 0x2c2834, "SmoothPlastic" }, { "vgrandBrass", BRASSY, "SmoothPlastic" }, { "vgrandStrings", 0xd8c070, "SmoothPlastic" },
		{ "vgrandKeys", WHITE, "SmoothPlastic" }, { "vgrandSharps", 0x101014, "SmoothPlastic" }, { "vgrandSheet", CREAM, "SmoothPlastic" },
	})
	-- The arcade's machines (client/Arcade plays the games).
	venue("vtowercab", "Tower Machine", 1, 1, {
		{ "vcabBody", 0x2c2c48, "SmoothPlastic" }, { "vcabSides", TEAL, "SmoothPlastic" }, { "vcabScreen", 0x1c2a66, "Neon" }, { "vcabGlow", 0xffd23a, "Neon" },
		{ "vcabStick", RED, "SmoothPlastic" }, { "vcabButtons", 0xffd23a, "SmoothPlastic" }, { "vcabTower", RED, "SmoothPlastic" }, { "vcabTowerArt", 0xff7a4a, "Neon" },
	}, { use = "game", useLabel = "Play", game = "tower" })
	local mid = Vector3.new(0, 0, 2) -- two tiles of machine in the middle of three
	venue("vbeat", "Beat Machine", 1, 3, {
		{ "vbeatBody", 0x4a3698, "SmoothPlastic", nil, nil, nil, mid }, { "vbeatScreen", 0x1c2a66, "Neon", "screen", nil, nil, mid }, { "vbeatCones", 0x55586a, "SmoothPlastic", nil, nil, nil, mid },
		{ "vbeatNeon", HOT, "Neon", nil, nil, nil, mid }, { "vbeatSign", ICE, "Neon", nil, nil, nil, mid },
	}, { use = "game", useLabel = "Play", game = "beat" })
	local pad = Vector3.new(-3.2, 0, -2)
	venue("vbeatpad", "Beat Pad", 1, 1, {
		{ "vbeatPad", 0x2c2c48, "SmoothPlastic", nil, nil, nil, pad }, { "vbeatArrowsA", HOT, "Neon", nil, nil, nil, pad }, { "vbeatArrowsB", ICE, "Neon", nil, nil, nil, pad },
	}, { walkable = true, step = 2 })
	venue("vbagdash", "Bag Dash", 1, 2, {
		{ "vbagsBody", RED, "SmoothPlastic" }, { "vbagsTrim", 0xffd23a, "SmoothPlastic" }, { "vbagsHoles", 0x1a1a22, "SmoothPlastic" }, { "vbagsCasesA", TEAL, "SmoothPlastic", "bob" },
		{ "vbagsCasesB", WALNUT, "SmoothPlastic" }, { "vbagsStraps", MARBLY, "SmoothPlastic" }, { "vbagsSign", 0xfff4d8, "Neon" },
	}, { use = "game", useLabel = "Play", game = "bags" })
	venue("vprize", "Prize Counter", 1, 4, {
		{ "vprizeBody", 0x4a3698, "SmoothPlastic" }, { "vprizeGlass", 0xcfeeff, "Glass", "clear" }, { "vprizeNeon", HOT, "Neon" },
	})
	venue("vgum", "Gumball Machine", 1, 1, {
		{ "vgumBase", RED, "SmoothPlastic" }, { "vgumGlass", 0xe6f6ff, "Glass", "clear" }, { "vgumBallsA", 0xffd23a, "SmoothPlastic" }, { "vgumBallsB", ICE, "SmoothPlastic" },
		{ "vgumBallsC", HOT, "SmoothPlastic" }, { "vgumMetal", 0xb0b4c0, "Metal" },
	})
	venue("vscores", "Best Scores", 1, 3, {
		{ "vscoreFrame", TEAL, "SmoothPlastic" }, { "vscoreBulbs", 0xffe2ae, "Neon", "twinkle" }, { "vscoreGlass", 0x14142a, "SmoothPlastic" },
	})
	venue("vkeeper", "Arcade Keeper", 1, 4, {
		{ "vplushShelf", WALNUT, "Wood" }, { "vplushA", 0xff9ac0, "Fabric" }, { "vplushB", 0x7ad0ff, "Fabric" }, { "vplushC", 0xffd23a, "Fabric" }, { "vplushFaces", 0x222226, "SmoothPlastic" },
	})
	-- The garden cafe.
	local LEAFY = 0x5aa653
	venue("gtree", "Blossom Tree", 2, 2, {
		{ "gTreeBed", 0xe0d0b0, "SmoothPlastic" }, { "gTreeSoil", 0x5a3d2b, "SmoothPlastic" }, { "gTreeTrunk", 0x8a5a3a, "Wood" }, { "gTreeLeaves", 0xffa8c8, "SmoothPlastic" }, { "gTreeBloom", 0xfff0f5, "SmoothPlastic" },
	})
	venue("ghedge", "Hedge", 1, 2, { { "gHedgeBox", 0xc98450, "Wood" }, { "gHedgeLeaves", LEAFY, "SmoothPlastic" } })
	venue("gbed", "Flower Bed", 1, 2, {
		{ "gHedgeBox", 0xc98450, "Wood" }, { "gBedSoil", 0x5a3d2b, "SmoothPlastic" }, { "gBedLeaves", LEAFY, "SmoothPlastic" }, { "gBedStems", 0xffd23a, "SmoothPlastic" },
		{ "gBedBloomA", 0xff5f8a, "SmoothPlastic" }, { "gBedBloomB", 0xffffff, "SmoothPlastic" },
	})
	venue("gswing", "Garden Swing", 1, 3, {
		{ "gSwingFrame", 0xfaf6ec, "Wood" }, { "gSwingSeat", 0xb57c4a, "Wood" }, { "gSwingRopes", 0xe8d8b8, "Fabric" }, { "gSwingCushion", 0xffc84a, "Fabric" }, { "gSwingLeaves", LEAFY, "SmoothPlastic" },
	}, { walkable = true, seat = true, seatHeight = 14, seatForward = 0.3, use = "sit" })
	venue("gcart", "Garden Cart", 1, 3, {
		{ "gCartWood", 0x9c6b43, "Wood" }, { "gCartTop", 0xfaf0dc, "SmoothPlastic" }, { "gCartAwningA", 0xff6f91, "Fabric" }, { "gCartAwningB", 0xfff8ec, "Fabric" }, { "gCartWheels", 0x6b4630, "Wood" },
		{ "gCartJars", 0xffa742, "SmoothPlastic" }, { "gCartFruit", 0xffd23a, "SmoothPlastic" },
	}, { use = "serve", useLabel = "Order a drink" })
	venue("gpond", "Lily Pond", 2, 2, {
		{ "gPondStones", 0xc4beb0, "SmoothPlastic" }, { "gPondWater", 0x5cc4dc, "SmoothPlastic" }, { "gPondLily", LEAFY, "SmoothPlastic" }, { "gPondBloom", 0xffb8d2, "SmoothPlastic" },
	})
	-- The gallery. client/Gallery hangs the pictures.
	venue("gframe", "Picture Frame", 1, 2, {
		{ "gFrameBack", 0x2a2430, "SmoothPlastic" }, { "gFrameGold", BRASSY, "SmoothPlastic" }, { "gFrameLamp", 0xf0cc70, "SmoothPlastic" }, { "gFramePlaque", 0x3a2a24, "SmoothPlastic" },
	}, { walkable = true, use = "picture", useLabel = "Look" })
	venue("ground", "Round Sofa", 2, 2, {
		{ "gRoundBase", WALNUT_DARK, "Wood" }, { "gRoundSeat", TEAL, "Fabric" }, { "gRoundBack", 0x2f9a90, "Fabric" }, { "gRoundVase", MARBLY, "SmoothPlastic" }, { "gRoundPlant", LEAFY, "SmoothPlastic" },
	}, { walkable = true, seat = true, seatHeight = 12, seatForward = -0.2, seatOut = true, use = "sit" })
	venue("gcat", "Proud Cat", 1, 1, { { "gPedestal", MARBLY, "Marble" }, { "gStatueCat", BRASSY, "SmoothPlastic" } })
	venue("gknot", "Golden Knot", 1, 1, { { "gPedestal", MARBLY, "Marble" }, { "gStatueKnot", HOT, "SmoothPlastic" } })
	-- The cinema. client/Cinema runs the show.
	venue("cscreen", "Big Screen", 1, 8, {
		{ "cScreenFrame", 0x2a1420, "SmoothPlastic" }, { "cScreenCloth", 0x101018, "SmoothPlastic" }, { "cScreenCurtain", 0xc22a3c, "Fabric" }, { "cScreenFringe", BRASSY, "SmoothPlastic" },
	}, { use = "watch", useLabel = "Watch the show" })
	venue("cseat", "Cinema Seat", 1, 1, { { "cSeatBody", 0x3a2030, "SmoothPlastic" }, { "cSeatCushion", 0xd2344a, "Fabric" }, { "cSeatGold", BRASSY, "SmoothPlastic" } },
		{ walkable = true, seat = true, seatHeight = 12, seatForward = 0.3, use = "sit" })
	venue("cprojector", "Old Projector", 1, 1, {
		{ "cProjStand", WALNUT_DARK, "Wood" }, { "cProjBody", 0x5a5c6a, "SmoothPlastic" }, { "cProjReels", 0x9a9cac, "SmoothPlastic" }, { "cProjLens", 0xfff2c2, "Neon" },
	})
	local bulbs = { "cPosterBulbs", 0xffe2ae, "Neon", "twinkle" }
	venue("cposter", "Night Poster", 1, 1, {
		{ "cPosterFrame", BRASSY, "SmoothPlastic" }, { "cPosterSheet", 0x35489a, "SmoothPlastic" }, bulbs, { "cPosterMoon", 0xfff2c2, "SmoothPlastic" }, { "cPosterTown", 0x151c44, "SmoothPlastic" },
	}, { walkable = true })
	venue("cpostercat", "Cat Poster", 1, 1, {
		{ "cPosterFrame", BRASSY, "SmoothPlastic" }, { "cPosterSheet", 0xff8a5a, "SmoothPlastic" }, bulbs, { "cPosterCat", 0x2a1c28, "SmoothPlastic" },
	}, { walkable = true })
	venue("csnack", "Popcorn Stand", 1, 3, {
		{ "cSnackBody", RED, "SmoothPlastic" }, { "cSnackStripes", 0xfff8ec, "SmoothPlastic" }, { "cSnackTop", BRASSY, "SmoothPlastic" }, { "cSnackGlass", 0xe6f6ff, "Glass", "clear" },
		{ "cSnackCorn", 0xffefb8, "SmoothPlastic" }, { "cSnackSign", 0xfff8ec, "Neon" }, { "cSnackTubs", RED, "SmoothPlastic" }, { "cSnackTubCorn", 0xffefb8, "SmoothPlastic" },
	}, { use = "serve", useLabel = "Get popcorn" })
	-- The rooftop.
	venue("rbigrug", "Terrace Rug", 4, 4, { { "rbigrugBase", 0xf0e8da, "Fabric" }, { "rbigrugStripes", 0x2f7f8a, "Fabric" } }, { walkable = true, top = 1 })
	venue("rfire", "Fire Bowl", 2, 2, {
		{ "rFireBowl", 0x6a6a76, "SmoothPlastic" }, { "rFireStones", 0x2e2c34, "SmoothPlastic" }, { "rFireRed", 0xff6a2a, "Neon", "sway" }, { "rFireGold", 0xffd04a, "Neon", "sway" },
	})
	local turn, over = math.pi / 2, Vector3.new(0, 0, 4) -- (drawn lying the other way)
	venue("rlounger", "Long Chair", 2, 1, {
		{ "rLoungeWood", 0xb57c4a, "Wood", nil, nil, nil, over, turn }, { "rLoungeBack", 0xb57c4a, "Wood", nil, nil, nil, over, turn }, { "rLoungePad", 0xfaf0dc, "Fabric", nil, nil, nil, over, turn },
	}, { walkable = true, seat = true, seatHeight = 11, seatForward = 0, use = "sit" })
	venue("rstring", "String Lights", 1, 2, { { "rStringPosts", 0x3a3a48, "SmoothPlastic" }, { "rStringWire", 0x3a3a48, "SmoothPlastic" }, { "rStringBulbs", 0xffd98a, "Neon", "twinkle" } })
	venue("rscope", "Telescope", 1, 1, { { "rScopeLegs", WALNUT_DARK, "Wood" }, { "rScopeTube", 0x35589a, "SmoothPlastic" }, { "rScopeBrass", BRASSY, "SmoothPlastic" } },
		{ use = "stargaze", useLabel = "Look at the city" })
	venue("rgrass", "Tall Grass", 1, 2, { { "rPlanter", 0x4a4c5a, "SmoothPlastic" }, { "rPlanterGrass", 0x8fc46a, "SmoothPlastic", "sway" } })
	venue("rhotel", "Hotel Sign", 1, 1, { { "rSignFrame", 0x2a2a36, "SmoothPlastic" }, { "rSignText", 0xff5a7a, "Neon" }, { "rSignLine", 0xffd04a, "Neon", "twinkle" } })
	-- Where the staff stand (server/Crew adds the person).
	venue("gserver", "Garden Server", 1, 1, {}, { use = "serve", useLabel = "Order a drink" })
	venue("csnackman", "Popcorn Seller", 1, 3, {}, { use = "serve", useLabel = "Get popcorn" })
	venue("gguide", "Gallery Guide", 1, 1, {})
	venue("vdj", "DJ", 1, 2, {})
	venue("vserver", "Juice Maker", 1, 5, {}, { use = "serve", useLabel = "Order a drink" })
	venue("vpianist", "Pianist", 1, 2, {
		{ "pianostoolFrame", 0x24202a, "SmoothPlastic", nil, nil, nil, Vector3.new(0, 0, 2) }, { "pianostoolCushion", RED_DARK, "Fabric", nil, nil, nil, Vector3.new(0, 0, 2) },
	})
end

-- Small pieces can be nudged a little off the middle of their tile, so a
-- vase need not stand dead centre. Seats, game pieces and anything other
-- pieces can stand on stay put.
function Furniture.nudges(def: Def): boolean
	return def.footprint.w == 1 and def.footprint.d == 1 and not def.seat and def.top == nil and not def.hotel and def.special == nil and def.use ~= "play" and def.use ~= "teleport"
end

-- The colours a player can give the main part of a styled piece.
-- (0, or nothing, is the colour it comes in.) Keep the order: rooms save the number.
Furniture.TINTS = { 0xe4ddd0, 0x4a4e57, 0x2f4b6e, 0x3e8e8a, 0x4f7f52, 0xe0a83a, 0xc9744a, 0xe5a3ae, 0x9b86c9, 0xb9403b, 0x8a5a3c, 0xf4f1ea }

-- All tiles a piece covers when its corner is at (x, y).
function Furniture.tiles(def: Def, x: number, y: number, rot: number): { { number } }
	local w, d = Furniture.footprint(def, rot)
	local out = {}
	for dy = 0, d - 1 do
		for dx = 0, w - 1 do
			table.insert(out, { x + dx, y + dy })
		end
	end
	return out
end

-- Rotates a point by 90 degrees `rot` times inside a w x d footprint.
-- Rotation 1 turns +x into +y.
local function rotatePoint(u: number, v: number, w: number, d: number, rot: number): (number, number)
	for _ = 1, rot do
		u, v = d - v, u
		w, d = d, w
	end
	return u, v
end

-- The boxes of a piece at a rotation and state, ready to draw.
function Furniture.boxes(def: Def, rot: number, state: number): { Box }
	local out = {}
	local w, d = def.footprint.w, def.footprint.d
	for _, b in ipairs(def.boxes(state)) do
		local au, av = rotatePoint(b[1], b[2], w, d, rot)
		local bu, bv = rotatePoint(b[4], b[5], w, d, rot)
		table.insert(out, {
			math.min(au, bu),
			math.min(av, bv),
			b[3],
			math.max(au, bu),
			math.max(av, bv),
			b[6],
			b[7],
			b[8],
			b[9],
		})
	end
	return out
end

function Furniture.isAllowedRotation(def: Def, rot: number): boolean
	return table.find(def.rotations, rot) ~= nil
end

function Furniture.nextRotation(def: Def, rot: number): number
	local i = table.find(def.rotations, rot) or 0
	return def.rotations[(i % #def.rotations) + 1]
end

return Furniture
