--!strict
-- Everything an owner can choose for a room besides its furniture: the walls
-- and floor ("look"), and the music, lighting and party effects ("vibe").
-- Both are saved with the room. The server checks every choice with clean().

local Looks = {}

----------------------------------------------------------------------------
-- Walls and floor
----------------------------------------------------------------------------

-- One palette for walls, floor and trim. A look saves the colour's number.
Looks.COLORS = {
	0xe2dcd2, -- 1 cream (the wall of a new room)
	0xf7f4ec, -- 2 white (the trim of a new room)
	0xc4aa8a, -- 3 sand (the floor of a new room)
	0xba7c4c, -- 4 wood
	0x7a4a2c, -- 5 walnut
	0x3a2a26, -- 6 espresso
	0x9aa0a8, -- 7 grey
	0x4a4e58, -- 8 slate
	0x1a181f, -- 9 black
	0xd2463c, -- 10 red
	0xff7a66, -- 11 coral
	0xf28c38, -- 12 orange
	0xf4c542, -- 13 yellow
	0xa6d94a, -- 14 lime
	0x4caf50, -- 15 green
	0x2e6b4a, -- 16 forest
	0x3fb8ad, -- 17 teal
	0x6ec6ff, -- 18 sky
	0x2f6fd6, -- 19 blue
	0x263a7a, -- 20 navy
	0x7e57c2, -- 21 purple
	0xc9b6f2, -- 22 lilac
	0xff5fa2, -- 23 pink
	0xf4b6c8, -- 24 rose
}

export type Surface = { id: string, material: string }

Looks.WALLS = {
	{ id = "paint", material = "SmoothPlastic" },
	{ id = "brick", material = "Brick" },
	{ id = "planks", material = "WoodPlanks" },
	{ id = "wood", material = "Wood" },
	{ id = "concrete", material = "Concrete" },
	{ id = "marble", material = "Marble" },
	{ id = "fabric", material = "Fabric" },
	{ id = "stone", material = "Cobblestone" },
	{ id = "metal", material = "DiamondPlate" },
	{ id = "glow", material = "Neon" },
} :: { Surface }

Looks.FLOORS = {
	{ id = "smooth", material = "SmoothPlastic" },
	{ id = "planks", material = "WoodPlanks" },
	{ id = "wood", material = "Wood" },
	{ id = "carpet", material = "Fabric" },
	{ id = "marble", material = "Marble" },
	{ id = "slate", material = "Slate" },
	{ id = "concrete", material = "Concrete" },
	{ id = "stone", material = "Cobblestone" },
	{ id = "sand", material = "Sand" },
	{ id = "grass", material = "Grass" },
	{ id = "ice", material = "Ice" },
	{ id = "metal", material = "DiamondPlate" },
	{ id = "glow", material = "Neon" },
} :: { Surface }

export type Look = { wall: string, wallColor: number, floor: string, floorColor: number, trimColor: number }

function Looks.defaultLook(): Look
	return { wall = "paint", wallColor = 1, floor = "smooth", floorColor = 3, trimColor = 2 }
end

local function find(list: { Surface }, id: any): Surface?
	for _, entry in ipairs(list) do
		if entry.id == id then
			return entry
		end
	end
	return nil
end

function Looks.wall(id: string): Surface
	return find(Looks.WALLS, id) or Looks.WALLS[1]
end

function Looks.floor(id: string): Surface
	return find(Looks.FLOORS, id) or Looks.FLOORS[1]
end

function Looks.color(index: number): Color3
	local c = Looks.COLORS[index] or Looks.COLORS[1]
	return Color3.fromRGB((c // 65536) % 256, (c // 256) % 256, c % 256)
end

local function colorIndex(n: any, fallback: number): number
	if type(n) == "number" and n == math.floor(n) and Looks.COLORS[n] then
		return n
	end
	return fallback
end

-- A safe copy of whatever a player (or an old save) gave us.
function Looks.cleanLook(given: any): Look
	local look = Looks.defaultLook()
	if type(given) == "table" then
		look.wall = if find(Looks.WALLS, given.wall) then given.wall else look.wall
		look.floor = if find(Looks.FLOORS, given.floor) then given.floor else look.floor
		look.wallColor = colorIndex(given.wallColor, look.wallColor)
		look.floorColor = colorIndex(given.floorColor, look.floorColor)
		look.trimColor = colorIndex(given.trimColor, look.trimColor)
	end
	return look
end

----------------------------------------------------------------------------
-- Vibe: music, lighting, party effects
----------------------------------------------------------------------------

-- Songs from the Roblox Creator Store. volume evens out how loud each one is.
export type Song = { id: string, name: string, asset: string, volume: number, kind: string }
Looks.SONGS = {
	{ id = "chilljazz", name = "Chill Jazz", asset = "rbxassetid://1845341094", volume = 0.35, kind = "chill" },
	{ id = "bossa", name = "Bossa Breeze", asset = "rbxassetid://112264709514001", volume = 0.3, kind = "chill" },
	{ id = "lofi", name = "Lofi Jazz Hop", asset = "rbxassetid://100001805913571", volume = 0.35, kind = "chill" },
	{ id = "neonwalk", name = "Neon Sidewalks", asset = "rbxassetid://119721983234750", volume = 0.35, kind = "chill" },
	{ id = "pastel", name = "Pastel Corner", asset = "rbxassetid://89402602954424", volume = 0.35, kind = "chill" },
	{ id = "electro", name = "Electro Party", asset = "rbxassetid://130356277847574", volume = 0.4, kind = "party" },
	{ id = "aimhigh", name = "Aim High", asset = "rbxassetid://1839850159", volume = 0.4, kind = "party" },
	{ id = "housemix", name = "Party House Mix", asset = "rbxassetid://80314545116582", volume = 0.4, kind = "party" },
	{ id = "latin", name = "Latin House", asset = "rbxassetid://93182402436172", volume = 0.4, kind = "party" },
	{ id = "explosive", name = "House Dance Party", asset = "rbxassetid://105013210795122", volume = 0.4, kind = "party" },
} :: { Song }

function Looks.song(id: any): Song?
	for _, song in ipairs(Looks.SONGS) do
		if song.id == id then
			return song
		end
	end
	return nil
end

-- Lighting moods. ambient = the light that fills the room (nil keeps the
-- hotel's own day and night); sun = how strong daylight is; the rest tints
-- the whole picture. swatch is the colour of its button.
export type Mood = {
	id: string,
	swatch: Color3,
	ambient: Color3?,
	sun: number,
	tint: Color3,
	saturation: number,
	contrast: number,
	lamp: number, -- how strong the room's own ceiling glow is (1 = as built)
}
local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
Looks.MOODS = {
	{ id = "cosy", swatch = rgb(255, 214, 150), ambient = nil, sun = 0.8, tint = rgb(255, 255, 255), saturation = 0, contrast = 0, lamp = 1 },
	{ id = "bright", swatch = rgb(250, 250, 255), ambient = rgb(226, 226, 232), sun = 1, tint = rgb(255, 255, 255), saturation = 0.05, contrast = 0, lamp = 1 },
	{ id = "sunset", swatch = rgb(255, 150, 96), ambient = rgb(206, 150, 124), sun = 0.5, tint = rgb(255, 214, 190), saturation = 0.12, contrast = 0.04, lamp = 1 },
	{ id = "candle", swatch = rgb(196, 120, 60), ambient = rgb(128, 98, 78), sun = 0.1, tint = rgb(255, 212, 170), saturation = 0.05, contrast = 0.08, lamp = 2 },
	{ id = "moon", swatch = rgb(110, 130, 220), ambient = rgb(92, 104, 158), sun = 0, tint = rgb(196, 210, 255), saturation = 0, contrast = 0.06, lamp = 0 },
	{ id = "club", swatch = rgb(48, 36, 78), ambient = rgb(88, 74, 130), sun = 0, tint = rgb(236, 226, 255), saturation = 0.2, contrast = 0.06, lamp = 0 },
	{ id = "neon", swatch = rgb(255, 80, 190), ambient = rgb(150, 62, 140), sun = 0, tint = rgb(255, 196, 240), saturation = 0.25, contrast = 0.1, lamp = 0 },
	{ id = "ocean", swatch = rgb(40, 150, 210), ambient = rgb(44, 108, 146), sun = 0, tint = rgb(186, 236, 255), saturation = 0.15, contrast = 0.08, lamp = 0 },
	{ id = "jungle", swatch = rgb(70, 170, 90), ambient = rgb(64, 122, 78), sun = 0, tint = rgb(208, 255, 208), saturation = 0.15, contrast = 0.08, lamp = 0 },
	{ id = "lava", swatch = rgb(220, 50, 40), ambient = rgb(150, 46, 46), sun = 0, tint = rgb(255, 196, 184), saturation = 0.2, contrast = 0.1, lamp = 0 },
} :: { Mood }

function Looks.mood(id: any): Mood
	for _, mood in ipairs(Looks.MOODS) do
		if mood.id == id then
			return mood
		end
	end
	return Looks.MOODS[1]
end

Looks.EFFECTS = { "disco", "fog", "lasers", "confetti" }

export type Vibe = {
	song: string, -- a song's id, or "" for silence
	mood: string,
	fx: { [string]: boolean },
	since: number?, -- when the song started (server time), so everyone hears the same part
}

function Looks.defaultVibe(): Vibe
	return { song = "", mood = "cosy", fx = {} }
end

function Looks.cleanVibe(given: any): Vibe
	local vibe = Looks.defaultVibe()
	if type(given) == "table" then
		vibe.song = if Looks.song(given.song) then given.song else ""
		vibe.mood = Looks.mood(given.mood).id
		if type(given.fx) == "table" then
			for _, name in ipairs(Looks.EFFECTS) do
				if given.fx[name] == true then
					vibe.fx[name] = true
				end
			end
		end
		if type(given.since) == "number" and given.since == given.since then
			vibe.since = given.since
		end
	end
	return vibe
end

-- Is this room a party? (Step 2 uses it for the hallway.)
function Looks.isParty(vibe: Vibe): boolean
	local song = Looks.song(vibe.song)
	return (song ~= nil and song.kind == "party") or vibe.fx.disco == true or vibe.fx.lasers == true
end

return Looks
