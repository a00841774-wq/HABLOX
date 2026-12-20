--!strict
-- Critters: creatures that hatch from eggs and follow you round the hotel.
--
-- Three eggs are paid with Monies, and every chance is shown before anybody
-- buys (Critters.odds). Nothing is ever lost: one you already have makes that
-- critter grow. Three breeds never come out of an egg. They are passes
-- (shared/Robux): you see exactly which one you get, and it is full grown.
--
-- The creatures are made in Blender (tools/blender/critters.py), each part
-- where it sits on the finished animal, so `joints` only says where the moving
-- parts turn.

local Critters = {}

export type Part = { any } -- { mesh name after "cr" .. Mesh, colour, material, flag }
export type Kind = {
	id: string, mesh: string, name: string, tier: string, move: string, effect: string, trick: string, line: string,
	pass: string?, light: number, joints: { [string]: Vector3 }, parts: { Part },
}

local INK, WHITE, PINK = 0x2a2030, 0xffffff, 0xff9ab0
local function v(x: number, y: number, z: number?): Vector3
	return Vector3.new(x, y, z or 0)
end

-- light = the main colour of its effect. Materials: P plastic, N neon, G glass.
Critters.LIST = {
	{
		id = "pillow", mesh = "Pillow", name = "Pillowpup", tier = "common", move = "hop", effect = "feathers", trick = "flip", light = 0xffffff,
		line = "Slept on by kings. Barks in its sleep.",
		joints = { Head = v(0, 1.7), Tail = v(-0.8, 0.95) },
		parts = { { "BodyA", 0xf6efe0 }, { "BodyB", 0x4a86d8 }, { "HeadEar", 0x4a86d8 }, { "HeadNose", INK }, { "HeadPink", PINK }, { "Tail", 0x4a86d8 }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x4a86d8 }, { "FootB", 0x4a86d8 } },
	},
	{
		id = "toast", mesh = "Toast", name = "Toastoad", tier = "common", move = "hop", effect = "steam", trick = "flip", light = 0xfff4e0,
		line = "Pops up when you least expect it. Smells great.",
		joints = { Head = v(0, 1.4) },
		parts = { { "BodyCrust", 0xa8602c }, { "BodyBread", 0xf4cf8c }, { "HeadGreen", 0x58b84c }, { "HeadWhite", WHITE }, { "HeadMouth", 0x7a3c20 }, { "HeadButter", 0xffe05a }, { "HeadPink", 0xf08a60 }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x58b84c }, { "FootB", 0x58b84c } },
	},
	{
		id = "mop", mesh = "Mop", name = "Mopling", tier = "common", move = "walk", effect = "bubbles", trick = "spin", light = 0xc8f0ff,
		line = "Cleans the lobby just by walking through it.",
		joints = { Head = v(0, 2.2) },
		parts = { { "BodyA", 0xece4d0 }, { "HeadBucket", 0xe04a4a }, { "HeadMetal", 0xc8d0dc }, { "HeadFace", 0xf0c49a }, { "HeadMouth", INK }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x3a6ab0 }, { "FootB", 0x3a6ab0 } },
	},
	{
		id = "cactus", mesh = "Cactus", name = "Cactabby", tier = "uncommon", move = "hop", effect = "petals", trick = "spin", light = 0xff8ac0,
		line = "Loves hugs. Nobody else does.",
		joints = {},
		parts = { { "BodyGreen", 0x4cae5c }, { "BodyRib", 0x2f8a48 }, { "BodyPot", 0xd8703c }, { "BodySpine", 0xfff6dc }, { "BodyPink", 0xff7ab4 }, { "BodyGold", 0xffe070 }, { "BodyEye", INK }, { "BodyShine", WHITE } },
	},
	{
		id = "jelly", mesh = "Jelly", name = "Wobblet", tier = "uncommon", move = "hop", effect = "bubbles", trick = "bounce", light = 0xffb0e0,
		line = "Wobbles when it laughs. Laughs all day.",
		joints = { Head = v(0, 2.4) },
		parts = { { "BodyA", 0xff5aa8, "G" }, { "BodyPlate", 0xf4f0ff }, { "HeadCream", 0xfffaf0 }, { "HeadCherry", 0xe0203c }, { "HeadStem", 0x5a9a3c }, { "BodyMouth", 0x6a1440 }, { "BodyEye", INK }, { "BodyShine", WHITE } },
	},
	{
		id = "bell", mesh = "Bell", name = "Dingaling", tier = "uncommon", move = "walk", effect = "rings", trick = "flip", light = 0xffe070,
		line = "The reception bell got tired of waiting.",
		joints = { Head = v(0, 2.5), WingL = v(0.2, 1.3, 1.4), WingR = v(0.2, 1.3, -1.4) },
		parts = { { "BodyGold", 0xf0b83c }, { "BodyWood", 0x7a4428 }, { "HeadRed", 0xc82c3c }, { "HeadGold", 0xffd860 }, { "WingL", WHITE }, { "WingR", WHITE }, { "BodyMouth", 0x5a3010 }, { "BodyEye", INK }, { "BodyShine", WHITE }, { "FootA", 0xc82c3c }, { "FootB", 0xc82c3c } },
	},
	{
		id = "fox", mesh = "Fox", name = "Embertail", tier = "rare", move = "walk", effect = "fire", trick = "spin", light = 0xff8a30,
		line = "Keeps your lounge warm. Please mind the curtains.",
		joints = { Head = v(0.4, 1.6), Tail = v(-0.9, 1.05) },
		parts = { { "BodyFur", 0xf07028 }, { "BodyCream", 0xfff0d8 }, { "HeadFur", 0xf07028 }, { "HeadCream", 0xfff0d8 }, { "HeadDark", INK }, { "TailFire", 0xf0501c }, { "TailHot", 0xffc030, "N" }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x5a2c1c }, { "FootB", 0x5a2c1c } },
	},
	{
		id = "owl", mesh = "Owl", name = "Frosthoot", tier = "rare", move = "fly", effect = "snow", trick = "flip", light = 0xbfe8ff,
		line = "Brings the first snow, and a lot of opinions.",
		joints = { WingL = v(0, 2.2, 1.1), WingR = v(0, 2.2, -1.1) },
		parts = { { "BodyA", 0x5a9ae0 }, { "BodyWhite", 0xf2faff }, { "BodyIce", 0x9ae8ff, "N" }, { "BodyBeak", 0xffb030 }, { "WingL", 0x3a74c4 }, { "WingR", 0x3a74c4 }, { "BodyEye", INK }, { "BodyShine", WHITE } },
	},
	{
		id = "boom", mesh = "Boom", name = "Boomboom", tier = "epic", move = "walk", effect = "beat", trick = "bounce", light = 0x50f0ff,
		line = "Has only one volume.",
		joints = { Head = v(0.1, 2.4), WingL = v(0.1, 2.05, 1.05), WingR = v(0.1, 2.05, -1.05) },
		parts = { { "BodyFur", 0x4a3a8a }, { "BodyRim", 0xc8d0e0 }, { "BodyGlow", 0x40e0ff, "N" }, { "BodyCone", 0x1c1830 }, { "HeadFur", 0x4a3a8a }, { "HeadFace", 0xc8a8e8 }, { "HeadDark", INK }, { "HeadPhones", 0xff4a8a }, { "WingL", 0x5c4aa8 }, { "WingR", 0x5c4aa8 }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x3a2c70 }, { "FootB", 0x3a2c70 } },
	},
	{
		id = "axo", mesh = "Axo", name = "Galaxolotl", tier = "epic", move = "fly", effect = "space", trick = "flip", light = 0xc890ff,
		line = "Swims between the stars, and sometimes the lamps.",
		joints = { Tail = v(-1, 1.5), Extra = v(0, 2.1) },
		parts = { { "BodyA", 0x6a48d0 }, { "BodyBelly", 0xc8a8ff }, { "TailA", 0x6a48d0 }, { "TailFin", 0xff6ac8 }, { "BodyGill", 0xff6ac8 }, { "BodyStar", 0xfff4a0, "N" }, { "BodyMouth", INK }, { "ExtraPlanet", 0xffb040 }, { "ExtraRing", 0x70f0ff, "N" }, { "BodyEye", INK }, { "BodyShine", WHITE } },
	},
	{
		id = "ram", mesh = "Ram", name = "Thunderam", tier = "legendary", move = "walk", effect = "storm", trick = "bounce", light = 0xfff070,
		line = "Counts itself to sleep. One. Thunder.",
		joints = { Head = v(0.5, 2.1), Tail = v(-1.2, 1.7) },
		parts = { { "BodyCloud", 0x6a7aa8 }, { "BodyDark", 0x2c2c48 }, { "HeadDark", 0x2c2c48 }, { "HeadCloud", 0x8a9ac8 }, { "HeadHorn", 0xffc840 }, { "BodyBolt", 0xffe840, "N" }, { "Tail", 0x8a9ac8 }, { "HeadMouth", 0xffc840 }, { "HeadEye", 0xffe840, "N" }, { "HeadShine", WHITE }, { "FootA", 0xffc840 }, { "FootB", 0xffc840 } },
	},
	{
		id = "sun", mesh = "Sun", name = "Sunflare", tier = "mythic", move = "fly", effect = "blaze", trick = "flip", light = 0xffa030,
		line = "The morning itself, and it chose you.",
		joints = { Head = v(0.2, 2.5), Tail = v(-0.5, 1.4), WingL = v(-0.1, 2, 0.7), WingR = v(-0.1, 2, -0.7) },
		parts = { { "BodyA", 0xe83a20 }, { "BodyChest", 0xffc040 }, { "HeadA", 0xe83a20 }, { "HeadFlame", 0xff9a20, "N" }, { "HeadBeak", 0xffd050 }, { "WingLHot", 0xf04a18 }, { "WingLCore", 0xffb828, "N" }, { "WingRHot", 0xf04a18 }, { "WingRCore", 0xffb828, "N" }, { "TailHot", 0xf04a18 }, { "TailCore", 0xffb828, "N" }, { "HeadGem", 0x60f0ff, "N" }, { "HeadEye", INK }, { "HeadShine", WHITE } },
	},
	-- Never in an egg: each is a pass.
	{
		id = "disco", mesh = "Disco", name = "Discodile", tier = "exotic", move = "walk", effect = "disco", trick = "spin", pass = "pet_disco", light = 0xff70e0,
		line = "Swallowed a disco ball. No regrets.",
		joints = { Head = v(0.1, 2.3), Tail = v(-0.6, 0.9), Extra = v(0.2, 4.35) },
		parts = { { "BodyGreen", 0x2cc070 }, { "BodyBall", 0xe8ecff }, { "HeadGreen", 0x2cc070 }, { "HeadJaw", 0xf4e8a0 }, { "HeadTooth", WHITE }, { "HeadShades", 0xff3ca0 }, { "HeadSpike", 0x8a4af0 }, { "TailGreen", 0x2cc070 }, { "ExtraBall", 0xf0f4ff }, { "FootA", 0x1c9054 }, { "FootB", 0x1c9054 } },
	},
	{
		id = "cloud", mesh = "Cloud", name = "Cloudicorn", tier = "exotic", move = "walk", effect = "rainbow", trick = "bounce", pass = "pet_cloud", light = 0xffc0f0,
		line = "Leaves a rainbow wherever it goes.",
		joints = { Head = v(0.4, 1.9), Tail = v(-1.2, 1.7) },
		parts = { { "BodyWhite", 0xf8fbff }, { "HeadWhite", 0xf8fbff }, { "HeadGold", 0xffcc40 }, { "HeadManeR", 0xff6a8a }, { "HeadManeY", 0xffd050 }, { "HeadManeB", 0x58c8ff }, { "HeadManeV", 0xb07aff }, { "TailManeR", 0xff6a8a }, { "TailManeY", 0xffd050 }, { "TailManeB", 0x58c8ff }, { "TailManeV", 0xb07aff }, { "HeadPink", 0xff8ab0 }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0xffcc40 }, { "FootB", 0xffcc40 } },
	},
	{
		id = "drake", mesh = "Drake", name = "Royal Drake", tier = "exotic", move = "fly", effect = "royal", trick = "flip", pass = "pet_drake", light = 0xffd050,
		line = "Owns the hotel, or so it says.",
		joints = { Head = v(0.1, 2.3), Tail = v(-0.6, 0.8), WingL = v(-0.6, 2, 0.5), WingR = v(-0.6, 2, -0.5) },
		parts = { { "BodyA", 0x6a34c0 }, { "BodyGold", 0xffd870 }, { "HeadA", 0x6a34c0 }, { "HeadGold", 0xffc030 }, { "HeadGem", 0xff3060, "N" }, { "HeadDark", INK }, { "BodyCape", 0xd02048 }, { "BodyTrim", 0xfff6ec }, { "WingLA", 0x6a34c0 }, { "WingLGold", 0xff9a30 }, { "WingRA", 0x6a34c0 }, { "WingRGold", 0xff9a30 }, { "TailA", 0x6a34c0 }, { "TailGold", 0xffc030 }, { "HeadEye", INK }, { "HeadShine", WHITE }, { "FootA", 0x4c2494 }, { "FootB", 0x4c2494 } },
	},
} :: { Kind }

Critters.KIND = {} :: { [string]: Kind }
for _, kind in ipairs(Critters.LIST) do
	Critters.KIND[kind.id] = kind
end

----------------------------------------------------------------------------
-- Eggs
----------------------------------------------------------------------------

-- chance: out of 100, for each rarity (shared equally by its breeds).
export type Egg = { id: string, name: string, price: number, shell: number, deco: number, mesh: string, glow: string?, chance: { [string]: number } }
Critters.EGGS = {
	{ id = "cosy", name = "Cosy Egg", price = 600, shell = 0xf4e4cc, deco = 0xe0605a, mesh = "EggCosy", chance = { common = 75, uncommon = 21, rare = 4 } },
	{ id = "wild", name = "Wild Egg", price = 2500, shell = 0x7acc6a, deco = 0xfff0a0, mesh = "EggWild", chance = { uncommon = 60, rare = 32, epic = 7, legendary = 1 } },
	{ id = "star", name = "Star Egg", price = 9000, shell = 0x3a2c78, deco = 0xffe060, mesh = "EggStar", glow = "N", chance = { rare = 58, epic = 33, legendary = 7.5, mythic = 1.5 } },
} :: { Egg }
Critters.EGG = {} :: { [string]: Egg }
for _, egg in ipairs(Critters.EGGS) do
	Critters.EGG[egg.id] = egg
end
Critters.TIERS = { "common", "uncommon", "rare", "epic", "legendary", "mythic" }

-- Special coats. chance: out of 100, for anything that hatches.
export type Coat = { id: string, name: string, chance: number, color: number }
Critters.COATS = {
	{ id = "shiny", name = "Shiny", chance = 3, color = 0x8af0ff },
	{ id = "gold", name = "Golden", chance = 0.8, color = 0xffcc40 },
	{ id = "rainbow", name = "Rainbow", chance = 0.2, color = 0xff7ad0 },
} :: { Coat }
Critters.COAT = {} :: { [string]: Coat }
for _, coat in ipairs(Critters.COATS) do
	Critters.COAT[coat.id] = coat
end

-- What can come out, with the chance of each (out of 100), rarest last.
function Critters.odds(eggId: string): { { kind: Kind, chance: number } }
	local egg = Critters.EGG[eggId]
	local list = {}
	for _, tier in ipairs(Critters.TIERS) do
		local chance = egg.chance[tier]
		if chance then
			local group = {}
			for _, kind in ipairs(Critters.LIST) do
				if kind.tier == tier and not kind.pass then
					table.insert(group, kind)
				end
			end
			for _, kind in ipairs(group) do
				table.insert(list, { kind = kind, chance = chance / #group })
			end
		end
	end
	return list
end

-- roll, coatRoll: two numbers from 0 up to 1.
function Critters.hatch(eggId: string, roll: number, coatRoll: number): (string, string?)
	local list = Critters.odds(eggId)
	local left, chosen = roll * 100, list[#list].kind.id
	for _, entry in ipairs(list) do
		if left < entry.chance then
			chosen = entry.kind.id
			break
		end
		left -= entry.chance
	end
	left = coatRoll * 100
	for _, coat in ipairs(Critters.COATS) do
		if left < coat.chance then
			return chosen, coat.id
		end
		left -= coat.chance
	end
	return chosen, nil
end

----------------------------------------------------------------------------
-- Growing up, codes and followers
----------------------------------------------------------------------------

-- How many you need to have hatched: baby, junior, grown.
Critters.GROW = { 1, 3, 8 }
Critters.SCALE = { 0.62, 0.8, 1 }
Critters.STAGES = { "Baby", "Junior", "Grown" }
function Critters.stage(count: number): number
	local stage = 1
	for i, need in ipairs(Critters.GROW) do
		if count >= need then
			stage = i
		end
	end
	return stage
end

-- "fox" or "fox~gold"
function Critters.code(id: string, coat: string?): string
	return if coat then id .. "~" .. coat else id
end
function Critters.parse(code: any): (Kind?, string?)
	if type(code) ~= "string" then
		return nil, nil
	end
	local id, coat = string.match(code, "^(%a+)~?(%a*)$")
	local kind = if id then Critters.KIND[id] else nil
	if not kind or (coat ~= "" and not Critters.COAT[coat :: string]) then
		return nil, nil
	end
	return kind, if coat ~= "" then coat else nil
end
function Critters.title(code: string): string
	local kind, coat = Critters.parse(code)
	return if not kind then "" elseif coat then Critters.COAT[coat].name .. " " .. kind.name else kind.name
end

-- How many can walk with you: without the Pet Plus pass, and with it.
Critters.FOLLOW = { 1, 4 }

-- Only what is right stays; counts are whole numbers.
function Critters.clean(data: any): { [string]: number }
	local out = {}
	if type(data) == "table" then
		for code, n in pairs(data) do
			local kind = Critters.parse(code)
			if kind and not kind.pass and type(n) == "number" and n == n and n >= 1 then
				out[code] = math.min(math.floor(n), 9999)
			end
		end
	end
	return out
end

return Critters
