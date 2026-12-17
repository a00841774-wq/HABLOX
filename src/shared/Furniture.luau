--!strict
-- Furniture definitions.
--
-- Each piece is drawn from simple boxes (placeholder art). A box is
--   { u0, v0, z0, u1, v1, z1, color }
-- where u/v are positions on the floor in tiles (0..footprint) and z is the
-- height in art pixels. Boxes are given for rotation 0 (the piece faces +x,
-- which is down-right on screen); other rotations are computed.
--
-- To swap in real pixel art later, give a definition an `image` entry
-- (see Art.luau and the README); the boxes are then only used as a fallback.

export type Box = { number } -- { u0, v0, z0, u1, v1, z1, color }

export type Def = {
	id: string,
	name: string,
	footprint: { w: number, d: number },
	rotations: { number }, -- which rotations (0-3) are allowed
	walkable: boolean, -- can avatars stand on / walk through it
	seat: boolean, -- avatars sit when they stop on it
	seatHeight: number, -- art pixels above the floor when sitting
	toggle: boolean, -- "Use" switches state between 0 and 1
	boxes: (state: number) -> { Box },
}

local Furniture = {}

local WOOD = 0xb5733a
local WOOD_DARK = 0x8a5328
local RED = 0xd2463c
local CREAM = 0xf1e3c4
local TEAL = 0x2fa39a
local GREEN = 0x4caf50
local GREEN_DARK = 0x2e7d32
local POT = 0xc0643a
local METAL = 0x5d6470

local function legs(u0: number, v0: number, u1: number, v1: number, h: number, t: number, color: number): { Box }
	return {
		{ u0, v0, 0, u0 + t, v0 + t, h, color },
		{ u1 - t, v0, 0, u1, v0 + t, h, color },
		{ u0, v1 - t, 0, u0 + t, v1, h, color },
		{ u1 - t, v1 - t, 0, u1, v1, h, color },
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
	name = "Red Chair",
	footprint = { w = 1, d = 1 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 9,
	toggle = false,
	boxes = function()
		return concat(legs(0.22, 0.22, 0.78, 0.78, 7, 0.1, WOOD_DARK), {
			{ 0.2, 0.2, 7, 0.8, 0.8, 10, RED },
			{ 0.2, 0.2, 10, 0.32, 0.8, 26, RED },
		})
	end,
})

add({
	id = "sofa",
	name = "Teal Sofa",
	footprint = { w = 1, d = 2 },
	rotations = { 0, 1, 2, 3 },
	walkable = true,
	seat = true,
	seatHeight = 10,
	toggle = false,
	boxes = function()
		return {
			{ 0.1, 0.05, 0, 0.9, 1.95, 10, TEAL },
			{ 0.1, 0.05, 10, 0.36, 1.95, 25, TEAL },
			{ 0.36, 0.05, 10, 0.9, 0.24, 16, TEAL },
			{ 0.36, 1.76, 10, 0.9, 1.95, 16, TEAL },
		}
	end,
})

add({
	id = "table",
	name = "Wood Table",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return concat(legs(0.15, 0.15, 0.85, 0.85, 14, 0.1, WOOD_DARK), {
			{ 0.08, 0.08, 14, 0.92, 0.92, 18, WOOD },
		})
	end,
})

add({
	id = "lamp",
	name = "Floor Lamp",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = true,
	boxes = function(state: number)
		local shade = if state == 1 then 0xffe066 else CREAM
		return {
			{ 0.3, 0.3, 0, 0.7, 0.7, 3, METAL },
			{ 0.46, 0.46, 3, 0.54, 0.54, 34, METAL },
			{ 0.25, 0.25, 34, 0.75, 0.75, 46, shade },
		}
	end,
})

add({
	id = "plant",
	name = "Potted Plant",
	footprint = { w = 1, d = 1 },
	rotations = { 0 },
	walkable = false,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.28, 0.28, 0, 0.72, 0.72, 10, POT },
			{ 0.2, 0.2, 10, 0.8, 0.8, 24, GREEN_DARK },
			{ 0.3, 0.3, 24, 0.7, 0.7, 32, GREEN },
		}
	end,
})

add({
	id = "rug",
	name = "Round Rug",
	footprint = { w = 2, d = 2 },
	rotations = { 0 },
	walkable = true,
	seat = false,
	seatHeight = 0,
	toggle = false,
	boxes = function()
		return {
			{ 0.1, 0.1, 0, 1.9, 1.9, 1, 0x7e57c2 },
			{ 0.4, 0.4, 1, 1.6, 1.6, 1, 0xb39ddb },
		}
	end,
})

-- Width and depth (in tiles) of a piece at a rotation.
function Furniture.footprint(def: Def, rot: number): (number, number)
	if rot % 2 == 1 then
		return def.footprint.d, def.footprint.w
	end
	return def.footprint.w, def.footprint.d
end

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
