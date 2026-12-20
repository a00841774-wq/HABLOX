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

export type Set = { id: string, name: string, pieces: { string } }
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
