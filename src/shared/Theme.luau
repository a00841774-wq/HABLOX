--!strict
-- The design theme of the week, for the lounge contest. Every player who puts
-- enough pieces of it in one room gets a crate, so nobody needs votes to take
-- part; a lounge that fits the theme also counts double in the race.

local Sets = require(script.Parent.Sets)

local Theme = {}

Theme.NEED = 6 -- different pieces, in one room
Theme.CRATE = "silver"

-- The first style of a theme is in the shop the whole week.
export type Entry = { id: string, name: string, sets: { string } }
Theme.LIST = {
	{ id = "star", name = "Music star", sets = { "studio", "music" } },
	{ id = "tale", name = "Fairy tale", sets = { "fairy", "castle" } },
	{ id = "space", name = "Space trip", sets = { "space", "neon" } },
	{ id = "museum", name = "Museum night", sets = { "museum", "library", "arch" } },
	{ id = "garden", name = "Secret garden", sets = { "zen", "greenhouse", "cottage" } },
	{ id = "retro", name = "Retro days", sets = { "diner", "mcm" } },
	{ id = "beach", name = "Beach holiday", sets = { "tropical", "sea", "terrace" } },
	{ id = "arcade", name = "Game room", sets = { "play", "games", "neon" } },
	{ id = "winter", name = "Cosy winter", sets = { "lodge", "snow" } },
	{ id = "sweet", name = "Sweet shop", sets = { "candy", "cafe" } },
	{ id = "palace", name = "Grand palace", sets = { "velvet", "deco", "morocco" } },
	{ id = "calm", name = "Calm and simple", sets = { "japandi", "scandi", "mini" } },
} :: { Entry }

local WEEK = 7 * 86400

-- The theme at `now` (seconds since 1970): each one once in twelve weeks.
function Theme.now(now: number): Entry
	return Theme.LIST[(now // WEEK) % #Theme.LIST + 1]
end

-- How many different pieces of the theme are among `items`.
function Theme.count(theme: Entry, items: { [any]: any }): number
	local seen: { [string]: boolean } = {}
	local n = 0
	for _, item in pairs(items) do
		local set = Sets.of(item.type)
		if set and not seen[item.type] and table.find(theme.sets, set.id) then
			seen[item.type] = true
			n += 1
		end
	end
	return n
end

-- The names of its styles, for telling people what to look for.
function Theme.styles(theme: Entry): string
	local names = {}
	for _, id in ipairs(theme.sets) do
		for _, set in ipairs(Sets.LIST) do
			if set.id == id then
				table.insert(names, set.name)
			end
		end
	end
	return table.concat(names, ", ")
end

return Theme
