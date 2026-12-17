--!strict
-- Placeholder pixel avatars, drawn by hand as text.
--
-- Letters are colour slots, so every player can get different colours
-- from the same drawing (like a classic "figure string"):
--   k outline   s skin   S skin shadow   e eyes   m mouth
--   h hair      H hair shadow
--   c shirt     C shirt shadow
--   p pants     P pants shadow
--   o shoes     . see-through
--
-- A figure is { skin, hair, shirt, pants } = indexes into the colour lists below.

local IsoRaster = require(script.Parent.IsoRaster)

local AvatarArt = {}

AvatarArt.SKIN = { 0xffdcbf, 0xf1c08f, 0xd39a6a, 0xa86b45, 0x75472b }
AvatarArt.HAIR = { 0x4a2c17, 0xf2c94c, 0xd8632a, 0x1f1b24, 0xb65fd6, 0x4fa3e0, 0xeeeeee }
AvatarArt.SHIRT = { 0xe74c3c, 0x3498db, 0x2ecc71, 0xf1c40f, 0x9b59b6, 0xff8fb1, 0xf5f5f5, 0x1abc9c }
AvatarArt.PANTS = { 0x2c3e50, 0x3d4f66, 0x6d4c41, 0x1e3a5f, 0x555555, 0x8e44ad }

local OUTLINE = 0x1d1424
local SHOES = 0x2a2230
local MOUTH = 0xa8423f

local HEAD_FRONT = {
	".....kkkkkk.....",
	"...kkhhhhhhkk...",
	"..khhhhhhhhhhk..",
	".khhhhhhhhhhhhk.",
	".khhhhhhhhhhhHk.",
	".khhssssssssshk.",
	".khsssssssssssk.",
	".khsssesssesssk.",
	".kssssesssesssk.",
	".ksssssssssssSk.",
	"..ksssssmmsssk..",
	"..kSsssssssssk..",
	"....kkkkkkkk....",
	"......kSSk......",
}

local HEAD_BACK = {
	".....kkkkkk.....",
	"...kkhhhhhhkk...",
	"..khhhhhhhhhhk..",
	".khhhhhhhhhhhhk.",
	".khhhhhhhhhhhHk.",
	".khhhhhhhhhhhHk.",
	".khhhhhhhhhhhHk.",
	".khhhhhhhhhhhHk.",
	".khhhhhhhhhhhHk.",
	".khhhhhhhhhhhHk.",
	"..khhhhhhhhhHk..",
	"..kshhhhhhhhsk..",
	"....kkkkkkkk....",
	"......kSSk......",
}

local TORSO = {
	"....kkcccckk....",
	"..kkcccccccckk..",
	".kcckccccccCkcck",
	".kcckccccccCkcck",
	".kcckccccccCkcck",
	".ksskccccccCkssk",
	".kkkkppppppPkkk.",
}

local LEGS = {
	stand = {
		"....kppppppPk...",
		"....kpppkpppk...",
		"....kpppkpppk...",
		"....kpppkpppk...",
		"....koookoook...",
		"....kkkkkkkkk...",
	},
	walk1 = {
		"....kppppppPk...",
		"...kpppkkpppk...",
		"...kppk..kppk...",
		"..kpppk...kppk..",
		"..koook...kook..",
		"..kkkkk...kkkk..",
	},
	sit = {
		"....kppppppPk...",
		"...kppppppppPk..",
		"...koookkoook...",
		"...kkkkkkkkkk...",
	},
}

-- walk2 is walk1 mirrored.
do
	local mirrored = {}
	for i, row in ipairs(LEGS.walk1) do
		mirrored[i] = string.reverse(row)
	end
	LEGS.walk2 = mirrored
end

local function paletteFor(figure: { number }): { [string]: number }
	local skin = AvatarArt.SKIN[figure[1]] or AvatarArt.SKIN[1]
	local hair = AvatarArt.HAIR[figure[2]] or AvatarArt.HAIR[1]
	local shirt = AvatarArt.SHIRT[figure[3]] or AvatarArt.SHIRT[1]
	local pants = AvatarArt.PANTS[figure[4]] or AvatarArt.PANTS[1]
	return {
		k = OUTLINE,
		e = OUTLINE,
		m = MOUTH,
		o = SHOES,
		s = skin,
		S = IsoRaster.shade(skin, 0.82),
		h = hair,
		H = IsoRaster.shade(hair, 0.75),
		c = shirt,
		C = IsoRaster.shade(shirt, 0.78),
		p = pants,
		P = IsoRaster.shade(pants, 0.75),
	}
end

local function toGrid(rows: { string }, palette: { [string]: number }, mirror: boolean): IsoRaster.PixelGrid
	local width = #rows[1]
	local pixels: { [number]: { [number]: number } } = {}
	for r, line in ipairs(rows) do
		assert(#line == width, "avatar art rows must all be the same width")
		local out = {}
		for c = 1, width do
			local ch = string.sub(line, c, c)
			local col = if mirror then width - c + 1 else c
			out[col] = palette[ch]
		end
		pixels[r] = out
	end
	-- Origin = the middle of the feet, so it lines up with a tile centre.
	return { width = width, height = #rows, ox = width / 2, oy = #rows - 1, pixels = pixels }
end

-- Every pose name the game uses.
AvatarArt.POSES = { "stand", "walk1", "walk2", "sit" }

-- dir: 0 = facing down-right, 1 = down-left, 2 = up-left, 3 = up-right.
function AvatarArt.build(figure: { number }, pose: string, dir: number): IsoRaster.PixelGrid
	local back = dir == 2 or dir == 3
	local mirror = dir == 1 or dir == 2
	local rows = {}
	for _, row in ipairs(if back then HEAD_BACK else HEAD_FRONT) do
		table.insert(rows, row)
	end
	for _, row in ipairs(TORSO) do
		table.insert(rows, row)
	end
	for _, row in ipairs(LEGS[pose] or LEGS.stand) do
		table.insert(rows, row)
	end
	return toGrid(rows, paletteFor(figure), mirror)
end

-- Just the head, for chat bubbles.
function AvatarArt.head(figure: { number }): IsoRaster.PixelGrid
	local rows = table.move(HEAD_FRONT, 1, 13, 1, {})
	return toGrid(rows, paletteFor(figure), false)
end

-- A random-looking but stable outfit for a player.
function AvatarArt.figureFor(userId: number): { number }
	local rng = Random.new(math.abs(userId) + 7)
	return {
		rng:NextInteger(1, #AvatarArt.SKIN),
		rng:NextInteger(1, #AvatarArt.HAIR),
		rng:NextInteger(1, #AvatarArt.SHIRT),
		rng:NextInteger(1, #AvatarArt.PANTS),
	}
end

return AvatarArt
