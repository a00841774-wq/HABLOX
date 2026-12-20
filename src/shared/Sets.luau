--!strict
-- Furniture sets: lines of pieces that belong together. Finding every piece
-- of a set (it only has to pass through your hands once) pays Monies, once.

local Sets = {}

Sets.REWARD = 500 -- Monies for each finished set

-- Pieces found in all -> Monies, paid once each.
Sets.MILESTONES = {
	{ 5, 100 }, { 12, 250 }, { 20, 500 }, { 30, 1000 }, { 40, 2000 }, { 50, 4000 }, { 60, 6000 }, { 72, 8000 },
	{ 100, 10000 }, { 140, 12000 }, { 190, 15000 }, { 250, 18000 }, { 320, 22000 }, { 400, 30000 },
}

export type Set = { id: string, name: string, pieces: { string }, friday: number? }

-- A new style arrives every Friday: friday = 1 comes on the first one, 2 a
-- week later, and so on. Moving this one date moves them all. (Year, month,
-- day; they arrive at noon in London, when it is Friday nearly everywhere.)
Sets.FIRST_FRIDAY = os.time({ year = 2026, month = 12, day = 25, hour = 12 })
Sets.LIST = {
	{ id = "modern", name = "Modern", pieces = { "modernsofa", "modernarmchair", "modernchair", "moderntable", "moderncoffee", "modernlamp", "modernshelf", "modernrug", "modernplant", "modernsideboard", "modernmirror" } },
	{ id = "scandi", name = "Scandinavian", pieces = { "scandisofa", "scandichair", "scandistool", "scandibench", "scanditable", "scandilamp", "scandishelf", "scandirug", "scandiplant", "scandidresser" } },
	{ id = "mcm", name = "Mid-Century", pieces = { "mcmsofa", "mcmarmchair", "mcmchair", "mcmpod", "mcmtable", "mcmcoffee", "mcmlamp", "mcmcredenza", "mcmrug", "mcmplant", "mcmcart" } },
	{ id = "japandi", name = "Japandi", pieces = { "japandisofa", "japandichair", "japandicushion", "japanditea", "japanditable", "japandilamp", "japandishelf", "japandirug", "japandibonsai", "japandisideboard", "japandiscreen" } },
	{ id = "indus", name = "Industrial", pieces = { "indussofa", "indusarmchair", "induschair", "industable", "induscart", "induslamp", "indusshelf", "indusrug", "indusplant", "induslocker", "induschest" } },
	{ id = "bau", name = "Bauhaus", pieces = { "bausofa", "bauarmchair", "bauchair", "baustool", "bautable", "baucoffee", "baulamp", "baushelf", "baurug", "bauplant", "baucabinet" } },
	{ id = "deco", name = "Art Deco", pieces = { "decosofa", "decotub", "decochair", "decotable", "decocoffee", "decolamp", "decoshelf", "decorug", "decopalm", "decocabinet", "decovanity" } },
	{ id = "trad", name = "Traditional", pieces = { "tradsofa", "tradwing", "tradchair", "tradtable", "tradcoffee", "tradlamp", "tradcase", "tradrug", "tradfern", "tradboard", "tradclock" } },
	{ id = "contemp", name = "Contemporary", pieces = { "contempsofa", "contemptub", "contempchair", "contemptable", "contempcoffee", "contempside", "contemplamp", "contempshelf", "contemprug", "contempplant", "contempboard" } },
	{ id = "mini", name = "Minimalist", pieces = { "minisofa", "minicube", "minichair", "minitable", "minicoffee", "minilamp", "minibench", "miniconsole", "minirug", "miniplant", "miniboard" } },
	{ id = "diner", name = "Diner", pieces = { "dinerbooth", "dinerstool", "dinertable", "dinercounter", "dinerfountain", "dinershake", "dinergum", "dinersign", "dinerfridge", "dinercar", "dinerrug", "dinerfries" } },
	{ id = "morocco", name = "Moroccan", pieces = { "marosofa", "marochair", "maropouf", "marotea", "marolamp", "maroarch", "maroscreen", "marofount", "maroroll", "marocamel", "marorug", "marotree" } },
	{ id = "castle", name = "Castle", pieces = { "castlethrone", "castlebench", "castletable", "castlewall", "castletower", "castletorch", "castlechest", "castledragon", "castleshield", "castlerug", "castlesword" } },
	{ id = "zen", name = "Japanese Garden", pieces = { "zenbench", "zencushion", "zengate", "zenbridge", "zenkoi", "zenlantern", "zenblossom", "zenspout", "zensand", "zendrum", "zencat", "zenmat" } },
	{ id = "sea", name = "Nautical", pieces = { "seaboat", "seachair", "seabarrel", "seatable", "sealight", "seawheel", "seaanchor", "seaport", "seacrate", "seagull", "seabottle", "searug" } },
	{ id = "candy", name = "Candy", pieces = { "candysofa", "candychair", "candystool", "candytable", "candylolly", "candyarch", "candyhouse", "candycone", "candybear", "candychoco", "candyrug" } },
	{ id = "fairy", name = "Fairy Forest", pieces = { "fairysofa", "fairytulip", "fairyswing", "fairystool", "fairytable", "fairylamp", "fairyjar", "fairyhouse", "fairytree", "fairysnail", "fairyrug" } },
	{ id = "studio", name = "Creator Studio", pieces = { "studiodesk", "studiochair", "studiosofa", "studiomix", "studiomic", "studiospeak", "studiopanel", "studioring", "studiocam", "studiosign", "studiohex", "studiosynth", "studioshelf", "studiocase", "studiorug" } },
	{ id = "lodge", name = "Winter Lodge", pieces = { "lodgesofa", "lodgechair", "lodgestool", "lodgecar", "lodgesled", "lodgefire", "lodgelamp", "lodgeski", "lodgecocoa", "lodgebear", "lodgepeng", "lodgeigloo", "lodgeglobe", "lodgewood", "lodgerug" } },
	{ id = "toys", name = "Toy Shop", friday = 1, pieces = { "toysofa", "toyblock", "toyhorse", "toytrain", "toyring", "toyrobot", "toyjack", "toyhouse", "toychest", "toynut", "toyduck", "toyrug" } },
	{ id = "bakery", name = "Bakery", friday = 2, pieces = { "baksofa", "bakcup", "baktoast", "bakcookie", "bakcase", "bakoven", "bakdonut", "bakmix", "bakcake", "bakrack", "bakginger", "bakrug" } },
	{ id = "cloud", name = "Cloud Nine", friday = 3, pieces = { "cldsofa", "cldmoon", "cldstar", "cldtable", "cldlamp", "cldbow", "cldsheep", "cldjar", "cldcastle", "cldswing", "cldrug" } },
	{ id = "carnival", name = "Carnival", friday = 4, pieces = { "carnsofa", "carntea", "carnhorse", "carnstool", "carntable", "carnlamp", "carnbell", "carnwheel", "carncart", "carncandy", "carntent", "carnrug" } },
	{ id = "wizard", name = "Wizard Tower", friday = 5, pieces = { "wizsofa", "wizchair", "wizstool", "wizdesk", "wizpot", "wizball", "wizshelf", "wizowl", "wizbook", "wizhat", "wizorb", "wizrug" } },
	{ id = "movie", name = "Movie Night", pieces = { "movsofa", "movchair", "movtub", "movreel", "movscreen", "movbooth", "movcam", "movlight", "movclap", "movrope", "movstar", "movcandy", "movrug" } },
	{ id = "grand", name = "Grand Hotel", pieces = { "ghtsofa", "ghtwing", "ghtchair", "ghtbell", "ghttable", "ghttea", "ghtlamp", "ghtclock", "ghtvase", "ghtcafe", "ghtumb", "ghthedge", "ghtrug" } },
	{ id = "popstar", name = "Pop Star", pieces = { "popsofa", "popdrum", "poprec", "popcase", "popmic", "popball", "popamp", "popdress", "poprail", "popguit", "popbar", "popgold", "poprug" } },
	{ id = "dino", name = "Dino Camp", friday = 6, pieces = { "dinosofa", "dinoegg", "dinorock", "dinotrike", "dinoslab", "dinovolc", "dinopalm", "dinoskull", "dinonest", "dinofence", "dinosign", "dinorug", "dinorex" } },
	{ id = "museum", name = "Museum", pieces = { "museumbench", "museumrope", "museumlamp", "museumrug", "museumvase", "museumbust", "museumglobe", "museumeasel", "museumcase", "museumknight", "museummeteor", "museumdino" } },
	{ id = "tropical", name = "Tropical", pieces = { "tikisofa", "tikichair", "tikistool", "tikitable", "tikihut", "tikitorch", "tikisurf", "tikipalm", "tikiparrot", "tikiclam", "tikirug", "tikicanoe" } },
	{ id = "cottage", name = "Cottage", pieces = { "cottagesofa", "cottagebench", "cottagechair", "cottagetable", "cottagehutch", "cottagestove", "cottagelamp", "cottagerug", "cottagebarrow", "cottagebird", "cottagewell" } },
	{ id = "greenhouse", name = "Greenhouse", pieces = { "cactus", "monstera", "fernstand", "terrarium", "wicker", "planterbench", "birdbath" } },
	{ id = "neon", name = "Neon Night", pieces = { "neonheart", "lavalamp", "glowcube", "neonpalm", "neonsign" } },
	{ id = "snow", name = "Snow Days", pieces = { "snowman", "pinetree", "giftpile", "sled", "cocoa", "icelantern" } },
	{ id = "cafe", name = "Cafe Corner", pieces = { "espresso", "pastry", "bistrotable", "bistrochair", "menuboard", "teatrolley" } },
	{ id = "play", name = "Game Room", pieces = { "playstool", "playbag", "playbench", "playracer", "playtable", "playclaw", "playhockey", "playhoop", "playtoken", "playshelf", "playlamp", "playrug" } },
	{ id = "games", name = "Game Night", pieces = { "foosball", "popcorn", "pinball", "gameshelf", "snacktable", "puzzlerug" } },
	{ id = "library", name = "Library Nook", pieces = { "readingchair", "ladder", "globe", "bankerlamp", "writingdesk", "bookstack" } },
	{ id = "space", name = "Space Station", pieces = { "spacepod", "spacerocket", "spacetable", "spacebot", "spacesuit", "spaceflag", "spacerug" } },
	{ id = "arch", name = "Architect", pieces = { "archcolumn", "archruin", "archway", "archbrick", "archflower", "archhalf", "archrail", "archglass", "archwindow", "archstain", "archfire", "archstair", "archstage", "archniche" } },
	{ id = "velvet", name = "Velvet Lounge", pieces = { "velvetsofa", "velvetchair", "velvetstool", "velvettable", "velvetcoffee", "velvetlamp", "velvetcart", "velvetscreen", "velvetpalm", "velvetjuke", "velvetrug" } },
	{ id = "terrace", name = "Terrace", pieces = { "terracesofa", "terracearmchair", "terracechair", "terracepouf", "terracehammock", "terracetable", "terracecoffee", "terracelantern", "terraceparasol", "terracetree", "terracescreen", "terracerug" } },
	{ id = "music", name = "Music Room", pieces = { "piano", "pianostool", "drumkit", "guitarstand", "recordplayer", "musicstand" } },
} :: { Set }

-- The style or set a piece belongs to, if any.
local OF: { [string]: Set } = {}
for _, set in ipairs(Sets.LIST) do
	for _, id in ipairs(set.pieces) do
		OF[id] = set
	end
end
function Sets.of(typeId: string): Set?
	return OF[typeId]
end

-- When a set arrives (seconds since 1970); nil = it was always here.
function Sets.arrives(set: Set): number?
	return if set.friday then Sets.FIRST_FRIDAY + (set.friday - 1) * 7 * 24 * 3600 else nil
end

-- Is a piece out yet? Until then no shop, crate or page has it, but whoever
-- does hold one keeps it: this only hides, it never takes away.
function Sets.out(typeId: string, now: number): boolean
	local set = OF[typeId]
	local at = if set then Sets.arrives(set) else nil
	return at == nil or now >= at
end

-- The sets to show now: all that are here, and the one that comes next.
function Sets.shown(now: number): { Set }
	local list: { Set } = {}
	local coming: Set? = nil
	for _, set in ipairs(Sets.LIST) do
		local at = Sets.arrives(set)
		if not at or now >= at then
			table.insert(list, set)
		elseif not coming or (set.friday :: number) < (coming.friday :: number) then
			coming = set
		end
	end
	if coming then
		table.insert(list, coming)
	end
	return list
end

-- In its first week a new style is on sale every day.
function Sets.isNew(set: Set, now: number): boolean
	local at = Sets.arrives(set)
	return at ~= nil and now >= at and now < at + 7 * 24 * 3600
end

-- How many pieces of a set are in `found` (a set of piece ids).
function Sets.have(set: Set, found: { [string]: any }): number
	local n = 0
	for _, id in ipairs(set.pieces) do
		if found[id] then
			n += 1
		end
	end
	return n
end

return Sets
