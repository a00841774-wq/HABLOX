--!strict
-- Everything that can be bought with Robux, in one place.
--
-- HOW TO PUT SOMETHING ON SALE
--   1. Make the pass or the developer product on create.roblox.com.
--   2. Copy its ID and paste it here, in place of the 0 after `asset =`.
--   3. Publish the game.
-- Anything whose asset is 0 says "Coming soon" and can't be bought. The price
-- players see always comes from Roblox; `robux` is only our suggestion.
--
-- The rules we keep: nothing here wins a game, a contest or a place in a list
-- of best lounges; nothing is random; nothing is sold with a countdown.

local Robux = {}

export type Pass = { id: string, asset: number, robux: number, name: string, short: string, lines: { string }, icon: string, color: number, page: string? }
export type Product = { id: string, asset: number, robux: number, name: string, habloxs: number? }

-- Passes: bought once, theirs for good.
Robux.PASSES = {
	{
		id = "vip", asset = 0, robux = 399, name = "VIP", icon = "pass_vip", color = 0xb8861e,
		short = "The golden guest of the hotel",
		lines = { "A gold name and crown over your head", "The VIP corner in the lobby", "A new VIP piece every month, yours for good", "40 more pieces in each room, a bag twice as big", "Six saved layouts in each room, not three" },
	},
	{
		id = "monies2", asset = 0, robux = 249, name = "2x Monies", icon = "pass_monies2", color = 0xa8681c,
		short = "Earn double, always",
		lines = { "Double Monies for playing, tasks and daily visits", "Double for gifts, levels, tips and arcade games", "Works by itself, for ever" },
	},
	{
		id = "boots", asset = 0, robux = 149, name = "Speed Boots", icon = "pass_boots", color = 0x2a78b8,
		short = "Walk twice as fast",
		lines = { "Twice the walking speed, on every floor", "A golden trail behind your feet", "Take them off and put them on when you like" },
	},
	{
		id = "fx", asset = 0, robux = 149, name = "Room Effects", icon = "pass_fx", color = 0x8a3aa8,
		short = "Make your lounge a show",
		lines = { "Fireworks, snowfall, bubbles and floating hearts", "Turn them on in any room of your lounge", "Every guest sees them too" },
	},
	{
		id = "emotes", asset = 0, robux = 99, name = "Emote Pack", icon = "pass_emotes", color = 0xb83a6a,
		short = "Six moves nobody can miss",
		lines = { "Confetti, hearts, coin rain, stars, snow and rainbow", "Everybody in the room sees them", "Use them as often as you like" },
	},
	{
		id = "rooms", asset = 0, robux = 149, name = "Extra Rooms", icon = "pass_rooms", color = 0x2c7a5a,
		short = "Four more rooms for your lounge",
		lines = { "Up to 10 rooms behind your door, not 6", "Each can have its own style, light and music", "Doors cost the same as always" },
	},
	{
		id = "dj", asset = 0, robux = 99, name = "DJ Pass", icon = "pass_dj", color = 0x3a4ab0,
		short = "Your own playlist",
		lines = { "Pick up to 10 songs from every genre", "They play in your order, for every guest", "Change the list whenever you like" },
	},
	-- Shown in the Critters window, not on the VIP page (shared/Critters).
	{
		id = "petplus", asset = 0, robux = 199, name = "Critter Parade", icon = "", color = 0x2c7a5a, page = "critters",
		short = "Four critters walk with you, not one",
		lines = { "Up to 4 critters follow you at once", "On every floor, for everybody to see" },
	},
	{
		id = "pet_disco", asset = 0, robux = 249, name = "Discodile", icon = "", color = 0xb83a9a, page = "critters",
		short = "Turns every room into a show",
		lines = { "Spinning disco ball with moving lights", "Full grown from the first day", "Never in an egg" },
	},
	{
		id = "pet_cloud", asset = 0, robux = 249, name = "Cloudicorn", icon = "", color = 0x3a8ad0, page = "critters",
		short = "Draws a rainbow behind you",
		lines = { "A real rainbow ribbon as it walks", "Full grown from the first day", "Never in an egg" },
	},
	{
		id = "pet_drake", asset = 0, robux = 499, name = "Royal Drake", icon = "", color = 0x6a34c0, page = "critters",
		short = "The grandest thing in the hotel",
		lines = { "Flies beside you in crown and cape", "Golden fire when you press it", "Never in an egg" },
	},
} :: { Pass }

-- Developer products: can be bought again and again.
Robux.PRODUCTS = {
	-- (the amounts are in shared/Config, HABLOXS_PACKS, in the same order)
	{ id = "habloxs1", asset = 0, robux = 99, name = "100 Habloxs", habloxs = 1 },
	{ id = "habloxs2", asset = 0, robux = 449, name = "550 Habloxs", habloxs = 2 },
	{ id = "habloxs3", asset = 0, robux = 999, name = "1,400 Habloxs", habloxs = 3 },
	{ id = "habloxs4", asset = 0, robux = 2399, name = "3,800 Habloxs", habloxs = 4 },
	-- One whole style in gold: for yourself, or for a friend in the same server.
	{ id = "style", asset = 0, robux = 199, name = "Golden Style Ticket" },
	-- A start for somebody new, once for each player.
	{ id = "welcome", asset = 0, robux = 79, name = "Welcome Pack" },
	-- The golden track of the season that is on.
	{ id = "season", asset = 0, robux = 299, name = "Golden Season Track" },
} :: { Product }

Robux.PASS = {} :: { [string]: Pass }
for _, pass in ipairs(Robux.PASSES) do
	Robux.PASS[pass.id] = pass
end
Robux.PRODUCT = {} :: { [string]: Product }
for _, product in ipairs(Robux.PRODUCTS) do
	Robux.PRODUCT[product.id] = product
end

function Robux.productOf(asset: number): Product?
	for _, product in ipairs(Robux.PRODUCTS) do
		if product.asset == asset and asset > 0 then
			return product
		end
	end
	return nil
end

----------------------------------------------------------------------------
-- What the passes change
----------------------------------------------------------------------------

-- { without the pass, with it }
Robux.SPEED = { 1, 2 }
Robux.LIMITS = {
	furniture = { pass = "vip", 120, 160 }, -- pieces in one room
	bag = { pass = "vip", 1000, 2000 },
	layouts = { pass = "vip", 3, 6 },
	rooms = { pass = "rooms", 6, 10 },
} :: { [string]: any }

-- The VIP pieces, one a month in this order, starting with the month somebody
-- becomes VIP. Nobody misses one: a month away only moves the list along.
Robux.VIP_PIECES = { "vipchair", "viplamp", "viptable", "vipfount", "vipcrown", "vipsofa" }
Robux.VIP_AFTER = 30 -- Habloxs a month, for who has them all

-- Tiles of the lobby only VIPs can stand on: x0, y0, x1, y1.
Robux.VIP_CORNER = { 22, 14, 27, 21 }
function Robux.inCorner(x: number, y: number): boolean
	local c = Robux.VIP_CORNER
	return x >= c[1] and x <= c[3] and y >= c[2] and y <= c[4]
end

-- What the Welcome Pack holds: Monies, Habloxs, pieces and a title.
Robux.WELCOME = { monies = 5000, habloxs = 50, title = "t_founder", pieces = { "ghtsofa~gold", "ghttea~gold", "ghtlamp~gold", "ghtrug~gold" } }

Robux.EMOTES = { "confetti", "hearts", "coins", "stars", "snow", "rainbow" }
Robux.PLAYLIST = 10 -- songs in a DJ's own list

----------------------------------------------------------------------------
-- Looks for your name, paid with Habloxs. (Habloxs can't be earned by
-- playing, so this is the friendliest thing to spend a few on.)
----------------------------------------------------------------------------

-- price = nil: not for sale, it comes with something else (from says what).
export type NameLook = { id: string, kind: string, name: string, price: number?, from: string?, color: number?, color2: number? }
Robux.NAMES = {
	{ id = "c_mint", kind = "color", name = "Mint", price = 20, color = 0x7af0b4 },
	{ id = "c_sky", kind = "color", name = "Sky", price = 20, color = 0x7cc8ff },
	{ id = "c_rose", kind = "color", name = "Rose", price = 20, color = 0xff8fc0 },
	{ id = "c_sun", kind = "color", name = "Sunshine", price = 20, color = 0xffe066 },
	{ id = "c_sunset", kind = "color", name = "Sunset", price = 45, color = 0xffc04a, color2 = 0xff5a8a },
	{ id = "c_ocean", kind = "color", name = "Ocean", price = 45, color = 0x6af0e0, color2 = 0x5a8aff },
	{ id = "c_galaxy", kind = "color", name = "Galaxy", price = 45, color = 0xd08aff, color2 = 0x6ad0ff },
	{ id = "c_rainbow", kind = "color", name = "Rainbow", price = 90 },
	{ id = "t_collector", kind = "title", name = "The Collector", price = 25 },
	{ id = "t_decorator", kind = "title", name = "Star Decorator", price = 25 },
	{ id = "t_cat", kind = "title", name = "Cat Person", price = 25 },
	{ id = "t_night", kind = "title", name = "Night Owl", price = 25 },
	{ id = "t_explorer", kind = "title", name = "Floor Explorer", price = 25 },
	{ id = "t_dancer", kind = "title", name = "Dance Star", price = 25 },
	{ id = "t_chef", kind = "title", name = "Pancake Chef", price = 25 },
	{ id = "c_frost", kind = "color", name = "Frost", from = "season", color = 0xe8f8ff, color2 = 0x7ac8ff },
	{ id = "t_founder", kind = "title", name = "First Guest", from = "welcome" },
	{ id = "t_legend", kind = "title", name = "Hotel Legend", price = 60 },
} :: { NameLook }
Robux.NAME = {} :: { [string]: NameLook }
for _, look in ipairs(Robux.NAMES) do
	Robux.NAME[look.id] = look
end

-- First in the Places list while your house is open, for Habloxs.
Robux.SPOTLIGHT = 15

return Robux
