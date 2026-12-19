--!strict
-- Where real pixel art plugs in.
--
-- Right now every entry is empty, so the game draws its own placeholder art
-- (boxes for furniture, the text drawings in AvatarArt for people).
--
-- When you have drawn a sprite sheet and uploaded it to Roblox (see the
-- README, "Swapping in real art"), fill in an entry like this:
--
--   Art.furniture.chair = {
--       image = "rbxassetid://1234567890", -- your uploaded sheet
--       frameWidth = 40, frameHeight = 48, -- size of one sprite, in art pixels
--       originX = 20, originY = 30,        -- where the tile's top corner is inside the sprite
--       frames = {                          -- "rotation_state" = { column, row } in the sheet (from 0)
--           ["0_0"] = { 0, 0 },
--           ["1_0"] = { 1, 0 },
--           ["2_0"] = { 2, 0 },
--           ["3_0"] = { 3, 0 },
--       },
--   }
--
-- The game then shows that image (crisp, with Pixelated resampling)
-- instead of the placeholder boxes. Nothing else needs to change.

export type Sheet = {
	image: string,
	frameWidth: number,
	frameHeight: number,
	originX: number,
	originY: number,
	frames: { [string]: { number } },
}

local Art = {
	furniture = {} :: { [string]: Sheet },

	-- Avatars work the same way, with frames named "pose_dir", for example
	-- "stand_0", "walk1_0", "walk2_0", "sit_0" ... up to dir 3.
	-- Note: an uploaded avatar sheet can't be recoloured per player, so this
	-- replaces the coloured placeholder people with one fixed look.
	avatar = nil :: Sheet?,
}

return Art
