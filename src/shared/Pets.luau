--!strict
-- The pet that lives in somebody's lounge. Everybody gets one, free. It likes
-- food, play and a pat each day, and becomes a better friend for it. When
-- nobody comes for a while it only gets sleepy: it is never sick or sad, and
-- no friendship is ever lost.

local Pets = {}

export type Coat = { fur: Color3, cream: Color3, paw: Color3, ear: Color3 }
export type Look = { kind: string, coat: number, collar: number, name: number }

local hex = Color3.fromHex

-- The kinds, in the order they are offered. `parts` names the meshes.
Pets.KINDS = { "cat", "dog", "bun" }

local function coat(fur: string, cream: string, paw: string?, ear: string?): Coat
	return { fur = hex(fur), cream = hex(cream), paw = hex(paw or cream), ear = hex(ear or fur) }
end

Pets.COATS = {
	cat = { coat("e8963c", "fff4e0"), coat("8d8f9c", "f4f2ee"), coat("f2e2c4", "fffaf0", "8a6a52"), coat("343240", "faf6f0"), coat("ffffff", "f4ece4") },
	dog = { coat("c98a4e", "fff4e0", nil, "7a4a2c"), coat("f4efe6", "ffffff", nil, "3a3038"), coat("8a5a3c", "e8c8a0", nil, "5e3a28"), coat("e8c070", "fff2d4", nil, "c8964a"), coat("46424e", "d89a5c", "d89a5c", "2c2a34") },
	bun = { coat("d8cfc4", "ffffff"), coat("8a6a50", "f6e8d8"), coat("ffffff", "fff0f0"), coat("6e7280", "e8e8ee"), coat("e6b98a", "fff4e6") },
} :: { [string]: { Coat } }

-- Collars, and the friendship level each one comes with.
Pets.COLLARS = {
	{ color = hex("d63c3c"), level = 1 },
	{ color = hex("2f6fd6"), level = 1 },
	{ color = hex("ff7ab8"), level = 2 },
	{ color = hex("46c08c"), level = 3 },
	{ color = hex("8a5ad6"), level = 4 },
	{ color = hex("f0b428"), level = 5 },
}

-- Names are picked from a list, so nobody types anything.
Pets.NAMES = { "Mochi", "Peanut", "Coco", "Waffles", "Pepper", "Sunny", "Pickles", "Luna", "Toffee", "Noodle", "Maple", "Bean", "Churro", "Nacho", "Cookie", "Olive", "Pixel", "Tofu", "Ginger", "Cosmo" }

-- What can be done for it, each worth one heart, once a day.
Pets.CARE = { "feed", "play", "pat" }

-- Hearts that reach each friendship level, and the trick learned there.
Pets.LEVELS = { 0, 6, 15, 30, 50 }
Pets.TRICKS = { { id = "spin", level = 1 }, { id = "hop", level = 2 }, { id = "roll", level = 3 }, { id = "dance", level = 4 } }

Pets.NAP_AFTER = 2 -- days without care before it is sleepy

function Pets.level(hearts: number): number
	local level = 1
	for i, need in ipairs(Pets.LEVELS) do
		if hearts >= need then
			level = i
		end
	end
	return level
end

local function pick(v: any, max: number): number
	return if type(v) == "number" and v % 1 == 0 and v >= 1 and v <= max then v else 1
end

-- A look somebody sent or saved, with anything odd put right.
function Pets.clean(data: any, level: number): Look?
	if type(data) ~= "table" or not table.find(Pets.KINDS, data.kind) then
		return nil
	end
	local collar = pick(data.collar, #Pets.COLLARS)
	if Pets.COLLARS[collar].level > level then
		collar = 1
	end
	return { kind = data.kind, coat = pick(data.coat, #Pets.COATS[data.kind]), collar = collar, name = pick(data.name, #Pets.NAMES) }
end

return Pets
