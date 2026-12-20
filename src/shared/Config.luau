--!strict
-- Global numbers for HABLOX. Change these to tune the look and feel.
-- All sizes are in "art pixels". One art pixel is drawn as a square of
-- PixelSize screen pixels (picked automatically to fit the screen).

local Config = {
	-- Isometric tile size (classic 2:1 diamond).
	TILE_W = 32,
	TILE_H = 16,

	-- How many art pixels one height level (a stair step) lifts a tile.
	STEP_HEIGHT = 12,

	-- Thickness of the floating floor slab, in art pixels.
	FLOOR_THICKNESS = 6,

	-- Height of the two back walls above floor level 0, in art pixels.
	WALL_HEIGHT = 84,

	-- Seconds an avatar takes to walk one tile.
	STEP_TIME = 0.45,

	-- Seconds between walk animation frames.
	WALK_FRAME_TIME = 0.15,

	-- Most furniture pieces allowed in one room.
	MAX_FURNITURE = 120,
	TINT_PRICE = 20, -- Monies to recolour a piece (back to its own colour is free)
	MAX_BAG = 1000, -- pieces a bag holds
	-- Monies for Habloxs: what you get, the extra on top, what it costs.
	MONIES_PER_HOUR = 1200, -- about what an hour of play earns (shown in the store)
	MONIES_PACKS = {
		{ amount = 1000, bonus = 0, price = 10 },
		{ amount = 5000, bonus = 500, price = 45 },
		{ amount = 12000, bonus = 2000, price = 100 },
		{ amount = 30000, bonus = 8000, price = 220 },
	},
	-- Habloxs for Robux. Not on sale yet: the products and their prices are
	-- set up on Roblox first.
	HABLOXS_PACKS = {
		{ amount = 100, bonus = 0 },
		{ amount = 500, bonus = 50 },
		{ amount = 1200, bonus = 200 },
		{ amount = 3000, bonus = 800 },
	},
	STARTER_KIT = { "chair", "chair", "table", "lamp", "plant", "rug", "sofa" }, -- free, once, for everyone

	-- Limits on how many requests a player can send per second.
	ACTIONS_PER_SECOND = 8,

	-- Chat bubbles.
	BUBBLE_ROW_HEIGHT = 19, -- art pixels between bubble rows
	BUBBLE_DRIFT_TIME = 5, -- seconds before old bubbles move up a row by themselves
	MAX_CHAT_LENGTH = 100,

	-- Music the jukebox plays when it's on, e.g. "rbxassetid://1234567890".
	-- Pick a free track in the Creator Store (Audio > Music) and paste its id.
	-- Empty = the jukebox only lights up and shows music notes.
	JUKEBOX_MUSIC_ID = "",

	-- Snow over the city: "auto" = December to February, "on" or "off".
	SNOW = "auto",

	-- The weather: "auto" changes by itself, or hold one kind from
	-- shared/Weather ("clear", "cloudy", "rain", "storm", "snow", "fog").
	WEATHER = "auto",

	-- Background colour behind the room (the "void").
	VOID_COLOR = 0x0b0f1a,
}

return Config
