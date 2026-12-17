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
	MAX_FURNITURE = 80,

	-- Limits on how many requests a player can send per second.
	ACTIONS_PER_SECOND = 8,

	-- Chat bubbles.
	BUBBLE_ROW_HEIGHT = 19, -- art pixels between bubble rows
	BUBBLE_DRIFT_TIME = 5, -- seconds before old bubbles move up a row by themselves
	MAX_CHAT_LENGTH = 100,

	-- Can anyone move furniture in public rooms (the lounge)? Players can
	-- always change their own room, and only theirs.
	PUBLIC_ROOMS_EDITABLE = true,

	-- Music the jukebox plays when it's on, e.g. "rbxassetid://1234567890".
	-- Pick a free track in the Creator Store (Audio > Music) and paste its id.
	-- Empty = the jukebox only lights up and shows music notes.
	JUKEBOX_MUSIC_ID = "",

	-- Background colour behind the room (the "void").
	VOID_COLOR = 0x0b0f1a,
}

return Config
