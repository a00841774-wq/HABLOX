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
export type Song = { id: string, name: string, asset: string, volume: number, kind: string, mix: boolean? }
-- The moods of the jukebox, in the order the picker shows them. Every mood
-- is also a playlist ("mix:chill") that plays its songs one after another.
Looks.KINDS = { "chill", "cosy", "cafe", "classical", "pop", "party", "disco", "retro", "rock", "latin", "winter" }
Looks.MIX_SECONDS = 105 -- how long a playlist stays on one song
local function S(kind: string, id: string, name: string, asset: number, volume: number): Song
	return { id = id, name = name, asset = "rbxassetid://" .. asset, volume = volume, kind = kind }
end
Looks.SONGS = {
	S("chill", "chilljazz", "Chill Jazz", 1845341094, 0.35),
	S("chill", "bossa", "Bossa Breeze", 112264709514001, 0.3),
	S("chill", "lofi", "Lofi Jazz Hop", 100001805913571, 0.35),
	S("chill", "neonwalk", "Neon Sidewalks", 119721983234750, 0.35),
	S("chill", "pastel", "Pastel Corner", 89402602954424, 0.35),
	S("cosy", "peace", "Outdoor Peace", 76861986298261, 0.35),
	S("cosy", "ripple", "Sunset Ripple", 120849191976366, 0.35),
	S("cosy", "breeze", "Acoustic Breeze", 128242358356443, 0.35),
	S("cosy", "autumn", "Autumn Coffee", 78206714645685, 0.35),
	S("cosy", "guitarwalk", "Cozy Guitar Walk", 77311931292797, 0.35),
	S("cosy", "pond", "Mirror Pond", 135541903848688, 0.35),
	S("cafe", "espresso", "Espresso Jazz", 138532500892337, 0.35),
	S("cafe", "whispers", "Autumn Whispers", 135947284128563, 0.35),
	S("cafe", "golden", "Golden Hour Calm", 138251139320432, 0.35),
	S("cafe", "velvet", "Velvet Evening", 138992141339152, 0.35),
	S("cafe", "windowlight", "Windowlight Coffee", 138330265883042, 0.35),
	S("cafe", "hugs", "Gentle Hugs", 135482869922110, 0.35),
	S("party", "electro", "Electro Party", 130356277847574, 0.4),
	S("party", "aimhigh", "Aim High", 1839850159, 0.4),
	S("party", "housemix", "Party House Mix", 80314545116582, 0.4),
	S("party", "latin", "Latin House", 93182402436172, 0.4),
	S("party", "explosive", "House Dance Party", 105013210795122, 0.4),
	S("disco", "groove", "Disco Funk Groove", 130633590241078, 0.4),
	S("disco", "funkthe", "Funk the Disco", 109593406962087, 0.4),
	S("disco", "checkit", "Check It Out", 1835617224, 0.4),
	S("disco", "playful", "Playful Electro Funk", 1836160504, 0.4),
	S("disco", "fatfunk", "Fat Electro Funk", 1836160527, 0.4),
	S("retro", "coin", "Insert Coin", 140486290054589, 0.38),
	S("retro", "eiffel", "Eiffel Disco", 136737694222129, 0.38),
	S("retro", "void", "Infinite Void", 1842960025, 0.38),
	S("retro", "french", "Retro Disco Beat", 131436821410072, 0.38),
	S("retro", "android", "Android Riot", 139052456981928, 0.38),
	S("winter", "snowy", "Snowy Window", 71354242922193, 0.35),
	S("winter", "candle", "Candle Jazz", 82970954377375, 0.35),
	S("winter", "wonder", "Winter Cafe", 118791882166983, 0.35),
	S("winter", "citynights", "City Lights & Jazz", 128166660619681, 0.35),
	S("classical", "gymnopedie", "Gymnopedie No. 1", 9045766377, 0.4),
	S("classical", "spring", "Spring", 9045766074, 0.4),
	S("classical", "nocturne", "Nocturne Op. 9", 9045765634, 0.4),
	S("classical", "furelise", "Fur Elise", 1836283178, 0.4),
	S("classical", "danube", "The Blue Danube", 9045765295, 0.4),
	S("classical", "arabesque", "Arabesque No. 1", 9045764969, 0.4),
	S("classical", "entertainer", "The Entertainer", 9045765625, 0.4),
	S("pop", "upbeatpop", "Upbeat Pop", 1839763279, 0.38),
	S("pop", "euro", "Euro Millions", 1839915338, 0.38),
	S("pop", "stab", "Stab in the Dark", 1839915176, 0.38),
	S("pop", "stellar", "Stellar Blue", 1840736018, 0.38),
	S("disco", "getgroove", "Get The Groove On", 1837863782, 0.4),
	S("rock", "roadtrip", "Road Trip Reflections", 105133453668404, 0.36),
	S("rock", "highway", "Midnight Highway", 127127354604218, 0.36),
	S("rock", "horizons", "Quiet Horizons", 91119752584500, 0.36),
	S("rock", "miles", "Miles Without Words", 130749551719607, 0.36),
	S("rock", "rocknrule", "Rock 'n' Rule", 1842217974, 0.36),
	S("rock", "rockcafe", "Indie Rock Cafe", 1839157597, 0.36),
	S("latin", "conga", "Technoconga", 1845401360, 0.38),
	S("latin", "acordeon", "Tonada Acordeon", 1845401602, 0.38),
	S("latin", "chacha", "Cha Cha Bugalu", 1845400256, 0.38),
} :: { Song }

-- The beat of the songs people dance to: beats a minute, and the second the
-- first one falls on. Measured once from the songs themselves.
Looks.BEATS = {
	electro = { 125, 0.192 },
	aimhigh = { 139, 0.227 },
	housemix = { 123.7, 0.279 },
	latin = { 125, 0.06 },
	explosive = { 110, 0 },
	groove = { 129.48, 0.22 },
	funkthe = { 112, 0.013 },
	checkit = { 129, 0.233 },
	playful = { 115, 0.013 },
	fatfunk = { 115, 0.013 },
	getgroove = { 120, 0.05 },
	coin = { 100, 0 },
	eiffel = { 121.92, 0.012 },
	void = { 100, 0.21 },
	french = { 118, 0.038 },
	android = { 102, 0.044 },
	upbeatpop = { 96, 0.187 },
	euro = { 128, 0.105 },
	stab = { 130, 0.012 },
	stellar = { 125, 0.252 },
	conga = { 130, 0.15 },
	acordeon = { 156, 0.144 },
	chacha = { 135, 0.311 },
} :: { [string]: { number } }

local byKind: { [string]: { Song } } = {}
for _, kind in ipairs(Looks.KINDS) do
	byKind[kind] = {}
end
for _, song in ipairs(Looks.SONGS) do
	table.insert(byKind[song.kind], song)
end
function Looks.songsOf(kind: string): { Song }
	return byKind[kind] or {}
end

-- A song, or a playlist ("mix:party") dressed up as one.
function Looks.song(id: any): Song?
	if type(id) ~= "string" then
		return nil
	end
	local kind = string.match(id, "^mix:(%a+)$")
	if kind then
		if byKind[kind] and #byKind[kind] > 0 then
			return { id = id, name = kind, asset = "", volume = 0.35, kind = kind, mix = true }
		end
		return nil
	end
	local mine = string.match(id, "^my:([%a%d,]+)$")
	if mine then
		local list = Looks.playlist(id)
		return if #list > 0 then { id = id, name = "", asset = "", volume = 0.35, kind = list[1].kind, mix = true } else nil
	end
	for _, song in ipairs(Looks.SONGS) do
		if song.id == id then
			return song
		end
	end
	return nil
end

-- A DJ's own list ("my:lofi,coin,spring"), up to ten songs in their order.
Looks.PLAYLIST = 10
function Looks.playlist(id: any): { Song }
	local list = {}
	local words = if type(id) == "string" and #id < 160 then string.match(id, "^my:([%a%d,]+)$") else nil
	if words then
		for word in string.gmatch(words, "[%a%d]+") do
			for _, song in ipairs(Looks.SONGS) do
				if song.id == word and #list < Looks.PLAYLIST then
					table.insert(list, song)
				end
			end
		end
	end
	return list
end

-- What should be playing right now: the song itself, or for a playlist the
-- song it has reached, and when that one began. Everyone works it out from
-- the same clock, so everyone hears the same thing.
function Looks.track(id: any, since: number?, now: number): (Song?, number?)
	local song = Looks.song(id)
	if not song or not song.mix then
		return song, since
	end
	local list = if string.sub(song.id, 1, 3) == "my:" then Looks.playlist(song.id) else byKind[song.kind]
	local step = math.max(0, math.floor((now - (since or now)) / Looks.MIX_SECONDS))
	return list[step % #list + 1], (since or now) + step * Looks.MIX_SECONDS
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

-- The light of the hotel's own floors (not one of the choices for a lounge).
Looks.FLOOR_MOODS = {
	{ id = "dancehall", swatch = rgb(110, 80, 190), ambient = rgb(186, 166, 236), sun = 0, tint = rgb(246, 238, 255), saturation = 0.15, contrast = 0.04, lamp = 0 },
	{ id = "arcade", swatch = rgb(90, 110, 230), ambient = rgb(206, 196, 246), sun = 0.3, tint = rgb(250, 246, 255), saturation = 0.08, contrast = 0, lamp = 0 },
	{ id = "garden", swatch = rgb(150, 210, 130), ambient = rgb(214, 218, 206), sun = 1.8, tint = rgb(255, 252, 240), saturation = 0.1, contrast = 0.04, lamp = 0 },
	{ id = "gallery", swatch = rgb(220, 160, 120), ambient = rgb(220, 206, 190), sun = 1.2, tint = rgb(255, 248, 236), saturation = 0.02, contrast = 0.02, lamp = 1 },
	{ id = "cinema", swatch = rgb(150, 60, 80), ambient = rgb(206, 184, 204), sun = 0.4, tint = rgb(255, 240, 236), saturation = 0.05, contrast = 0.04, lamp = 0.4 },
	{ id = "rooftop", swatch = rgb(90, 90, 170), ambient = rgb(206, 198, 232), sun = 0.7, tint = rgb(255, 238, 236), saturation = 0.1, contrast = 0.05, lamp = 1 },
	{ id = "lounge", swatch = rgb(230, 170, 100), ambient = rgb(232, 204, 176), sun = 0.9, tint = rgb(255, 244, 228), saturation = 0, contrast = 0, lamp = 1 },
} :: { Mood }

function Looks.mood(id: any): Mood
	for _, list in ipairs({ Looks.MOODS, Looks.FLOOR_MOODS }) do
		for _, mood in ipairs(list) do
			if mood.id == id then
				return mood
			end
		end
	end
	return Looks.MOODS[1]
end

Looks.EFFECTS = { "disco", "fog", "lasers", "confetti", "fireworks", "snowfall", "bubbles", "hearts" }
Looks.PASS_EFFECTS = { "fireworks", "snowfall", "bubbles", "hearts" } -- (these come with the Room Effects pass)

-- One tap sets music, lighting and effects together. The owner can still
-- change any of the three afterwards.
Looks.THEMES = {
	{ id = "fireside", song = "mix:cosy", mood = "candle", fx = {} },
	{ id = "cafe", song = "mix:cafe", mood = "sunset", fx = {} },
	{ id = "lounge", song = "mix:chill", mood = "moon", fx = {} },
	{ id = "house", song = "mix:party", mood = "club", fx = { "disco", "confetti" } },
	{ id = "disco", song = "mix:disco", mood = "neon", fx = { "disco", "lasers" } },
	{ id = "arcade", song = "mix:retro", mood = "ocean", fx = { "lasers", "fog" } },
	{ id = "snow", song = "mix:winter", mood = "bright", fx = { "fog" } },
} :: { { id: string, song: string, mood: string, fx: { string } } }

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
	return (song ~= nil and (song.kind == "party" or song.kind == "disco" or song.kind == "retro")) or vibe.fx.disco == true or vibe.fx.lasers == true
end

return Looks
