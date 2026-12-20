-- How rare every piece of furniture is, what it is worth, and where it comes
-- from. A piece somebody owns is written as a short code:
--   "sofa"            a plain sofa
--   "sofa~gold"       in a special finish
--   "djdeck~holo#12"  with its serial number (Legendary and rarer)
-- The server decides everything here; clients only read it to draw the shop.

local Furniture = require(script.Parent.Furniture)
local Sets = require(script.Parent.Sets)
local Theme = require(script.Parent.Theme)

local Rarity = {}

export type Tier = { id: string, name: string, color: Color3, price: number, weight: number }

-- From most common to rarest. price = Monies in the shop, and what a piece
-- adds to a room's value. weight = chance in a crate, out of 100.
Rarity.TIERS = {
	{ id = "common", name = "Common", color = Color3.fromRGB(176, 180, 190), price = 40, weight = 45 },
	{ id = "uncommon", name = "Uncommon", color = Color3.fromRGB(96, 214, 130), price = 90, weight = 30 },
	{ id = "rare", name = "Rare", color = Color3.fromRGB(84, 156, 255), price = 400, weight = 18 },
	{ id = "epic", name = "Epic", color = Color3.fromRGB(190, 110, 255), price = 1500, weight = 5.7 },
	{ id = "legendary", name = "Legendary", color = Color3.fromRGB(255, 190, 60), price = 10000, weight = 1 },
	{ id = "exotic", name = "Exotic", color = Color3.fromRGB(60, 235, 220), price = 40000, weight = 0.25 },
	{ id = "mythic", name = "Mythic", color = Color3.fromRGB(255, 70, 90), price = 150000, weight = 0.05 },
} :: { Tier }
Rarity.TIER = {} :: { [string]: Tier }
Rarity.RANK = {} :: { [string]: number }
for i, tier in ipairs(Rarity.TIERS) do
	Rarity.TIER[tier.id] = tier
	Rarity.RANK[tier.id] = i
end

-- Pieces not listed are Common.
local OF: { [string]: string } = {
	sofa = "uncommon", beanbag = "uncommon", bookshelf = "uncommon", dice = "uncommon",
	balloons = "uncommon", punch = "uncommon", glowtube = "uncommon",
	gametable = "rare", bar = "rare", tv = "rare", vending = "rare", speaker = "rare", fireplace = "rare",
	jukebox = "epic", dancefloor = "epic", teleporter = "epic",
	starclock = "legendary", littlehotel = "legendary", raincloud = "exotic", emberegg = "mythic",
	djdeck = "legendary", harp = "legendary", telescope = "legendary", crystallamp = "legendary",
	arcade = "exotic", aquarium = "exotic", crystaltree = "exotic",
	throne = "mythic", skyballoon = "mythic", galaxyorb = "mythic",
	-- Greenhouse, Neon Night and Snow Days (cactus, giftpile and icelantern are Common).
	monstera = "uncommon", fernstand = "uncommon", wicker = "uncommon", lavalamp = "uncommon", snowman = "uncommon", sled = "uncommon",
	terrarium = "rare", planterbench = "rare", birdbath = "rare", glowcube = "rare", neonheart = "rare", pinetree = "rare",
	neonpalm = "epic", cocoa = "epic", neonsign = "epic",
	-- Cafe Corner and Game Night (bistrotable, bistrochair and menuboard are Common).
	teatrolley = "uncommon", gameshelf = "uncommon", snacktable = "uncommon", puzzlerug = "uncommon",
	espresso = "rare", pastry = "rare", popcorn = "rare",
	foosball = "epic", pinball = "epic",
	-- Library Nook and Music Room (bookstack, musicstand and pianostool are Common).
	globe = "uncommon", bankerlamp = "uncommon", guitarstand = "uncommon", ladder = "uncommon",
	readingchair = "rare", writingdesk = "rare", recordplayer = "rare",
	piano = "epic", drumkit = "epic",
	-- Modern (chair, coffee table, rug, plant and mirror are Common).
	modernsofa = "uncommon", modernarmchair = "uncommon", moderntable = "uncommon", modernlamp = "uncommon", modernshelf = "uncommon", modernsideboard = "uncommon",
	-- Scandinavian (chair, stool, rug, plant and lamp are Common).
	scandisofa = "uncommon", scandibench = "uncommon", scanditable = "uncommon", scandishelf = "uncommon", scandidresser = "uncommon",
	-- Mid-Century (shell chair, kidney table, rug, plant and lamp are Common; the pod chair is Rare).
	mcmsofa = "uncommon", mcmarmchair = "uncommon", mcmtable = "uncommon", mcmcredenza = "uncommon", mcmcart = "uncommon", mcmpod = "rare",
	-- Japandi (chair, cushion, tea table, rug and lantern are Common; the screen is Rare).
	japandisofa = "uncommon", japanditable = "uncommon", japandishelf = "uncommon", japandisideboard = "uncommon", japandibonsai = "uncommon", japandiscreen = "rare",
	-- Industrial (chair, cart table, rug, plant and lamp are Common; the lockers are Rare).
	indussofa = "uncommon", indusarmchair = "uncommon", industable = "uncommon", indusshelf = "uncommon", induschest = "uncommon", induslocker = "rare",
	-- Bauhaus (chair, stool, coffee table, rug, plant and lamp are Common; the cabinet is Rare).
	bausofa = "uncommon", bauarmchair = "uncommon", bautable = "uncommon", baushelf = "uncommon", baucabinet = "rare",
	-- Art Deco (chair, coffee table, rug, palm and lamp are Common; cabinet and bookcase are Rare).
	decosofa = "uncommon", decotub = "uncommon", decotable = "uncommon", decovanity = "uncommon", decocabinet = "rare", decoshelf = "rare",
	-- Traditional (chair, coffee table, rug, fern and lamp are Common; the clock is Rare).
	tradsofa = "uncommon", tradwing = "uncommon", tradtable = "uncommon", tradcase = "uncommon", tradboard = "uncommon", tradclock = "rare",
	-- Contemporary (chair, both small tables, rug, plant and lamp are Common; the curve sofa is Rare).
	contemptub = "uncommon", contemptable = "uncommon", contempshelf = "uncommon", contempboard = "uncommon", contempsofa = "rare",
	-- Minimalist (chair, coffee table, rug, plant and lamp are Common; the bench is Rare).
	minisofa = "uncommon", minicube = "uncommon", minitable = "uncommon", miniconsole = "uncommon", miniboard = "uncommon", minibench = "rare",
	-- Space Station (the flag and the rug are Common).
	spacetable = "uncommon", spacepod = "rare", spacebot = "rare", spacesuit = "epic", spacerocket = "epic",
	-- Terrace (chair, garden table, pouf, rug and lanterns are Common).
	terracesofa = "uncommon", terracearmchair = "uncommon", terracecoffee = "uncommon", terracetree = "uncommon", terraceparasol = "rare", terracescreen = "rare", terracehammock = "epic",
	-- Architecture (half wall, railing and old column are Common).
	archcolumn = "uncommon", archway = "uncommon", archbrick = "uncommon", archglass = "uncommon", archwindow = "rare", archniche = "rare", archstage = "rare", archflower = "epic", archfire = "epic", archstair = "epic", archstain = "legendary",
	-- Velvet Lounge (stool, lamp table and palm are Common).
	velvetchair = "uncommon", velvetcoffee = "uncommon", velvetlamp = "uncommon", velvetrug = "uncommon", velvetsofa = "rare", velvetcart = "rare", velvetscreen = "rare", velvetjuke = "legendary",
	-- Game Room (stool, bean bag, token machine and rug are Common).
	playtable = "uncommon", playshelf = "uncommon", playlamp = "uncommon", playbench = "rare", playracer = "rare", playhoop = "rare", playhockey = "epic", playclaw = "legendary",
	-- Cottage (chair, tea table, rug and birdhouse are Common).
	cottagesofa = "uncommon", cottagebench = "uncommon", cottagelamp = "uncommon", cottagebarrow = "uncommon", cottagehutch = "rare", cottagestove = "rare", cottagewell = "epic",
	-- Tropical (drum stool, torch, surfboard table and rug are Common).
	tikisofa = "uncommon", tikisurf = "uncommon", tikipalm = "uncommon", tikicanoe = "uncommon", tikichair = "rare", tikiclam = "rare", tikiparrot = "rare", tikihut = "epic",
	-- Museum (bench, rope, picture lamp and vase are Common).
	museumrug = "uncommon", museumglobe = "uncommon", museumeasel = "uncommon", museumbust = "rare", museumknight = "rare", museummeteor = "epic", museumcase = "epic", museumdino = "legendary",
	-- Diner (stool, rug, fridge and fries are Common).
	dinerbooth = "uncommon", dinertable = "uncommon", dinercounter = "uncommon", dinerfountain = "uncommon", dinergum = "rare", dinersign = "rare", dinershake = "epic", dinercar = "legendary",
	-- Moroccan (pouf, rug, orange tree and basket are Common).
	marosofa = "uncommon", marochair = "uncommon", marotea = "uncommon", maroscreen = "rare", marolamp = "rare", maroarch = "rare", marocamel = "epic", marofount = "legendary",
	-- Castle (fire bowl, carpet and treasure chest are Common).
	castlebench = "uncommon", castletable = "uncommon", castleshield = "uncommon", castlewall = "rare", castlethrone = "rare", castletower = "epic", castlesword = "epic", castledragon = "legendary",
	-- Japanese Garden (cushion, mats, stone lantern and bamboo fountain are Common).
	zenbench = "uncommon", zensand = "uncommon", zendrum = "uncommon", zencat = "rare", zenbridge = "rare", zengate = "rare", zenblossom = "epic", zenkoi = "legendary",
	-- Nautical (barrel stool, anchor, crates and rug are Common).
	seachair = "uncommon", seatable = "uncommon", seawheel = "uncommon", seagull = "uncommon", sealight = "rare", seabottle = "rare", seaport = "epic", seaboat = "epic",
	-- Candy (macaron stool, doughnut table and rug are Common).
	candysofa = "uncommon", candychair = "uncommon", candybear = "uncommon", candylolly = "uncommon", candycone = "rare", candyarch = "rare", candychoco = "rare", candyhouse = "epic",
	-- Fairy Forest (toadstool, stump table, snail and rug are Common).
	fairysofa = "uncommon", fairytulip = "uncommon", fairylamp = "uncommon", fairyjar = "rare", fairyhouse = "rare", fairyswing = "epic", fairytree = "legendary",
	-- Creator Studio (flight case, speaker, sound panels and rug are Common).
	studiodesk = "epic", studiochair = "uncommon", studiosofa = "rare", studiomix = "rare", studiomic = "uncommon", studioring = "uncommon", studiocam = "rare", studiosign = "uncommon", studiohex = "rare", studiosynth = "uncommon", studioshelf = "uncommon",
	-- Winter Lodge (log stool, sled table, firewood and rug are Common).
	lodgesofa = "uncommon", lodgechair = "uncommon", lodgecar = "epic", lodgefire = "rare", lodgelamp = "uncommon", lodgeski = "uncommon", lodgecocoa = "rare", lodgebear = "rare", lodgepeng = "uncommon", lodgeigloo = "epic", lodgeglobe = "legendary",
	-- Toy Shop (arrives on a Friday).
	toyblock = "common", toyrug = "common", toyring = "uncommon", toychest = "uncommon", toyhorse = "uncommon", toyrobot = "rare", toyjack = "rare", toyhouse = "rare", toynut = "rare", toysofa = "epic", toytrain = "epic", toyduck = "legendary",
	-- Bakery (arrives on a Friday).
	bakcup = "common", bakrug = "common", bakcookie = "common", baktoast = "uncommon", bakdonut = "uncommon", bakmix = "uncommon", bakginger = "uncommon", baksofa = "rare", bakcake = "rare", bakrack = "rare", bakcase = "epic", bakoven = "epic",
	-- The winter season's rewards (never sold, never in a crate).
	winowl = "rare", winfish = "rare", winsleigh = "epic", winaurora = "epic", wintrophy = "legendary",
	-- The VIP pieces, one a month with the pass.
	vipchair = "epic", viplamp = "epic", viptable = "epic", vipfount = "epic", vipcrown = "legendary", vipsofa = "legendary",
	-- What signature rooms bring (never sold, never in a crate).
	sigplaque = "rare", sigmodel = "epic", sigdesk = "epic", sigwall = "legendary", sigkey = "legendary",
	-- Cloud Nine (friday 3).
	cldstar = "common", cldrug = "common", cldtable = "common", cldlamp = "uncommon", cldsheep = "uncommon", cldsofa = "uncommon", cldbow = "rare", cldjar = "rare", cldmoon = "rare", cldcastle = "epic", cldswing = "epic",
	-- Carnival (friday 4).
	carnstool = "common", carnrug = "common", carntable = "common", carnlamp = "uncommon", carnsofa = "uncommon", carncandy = "uncommon", carncart = "uncommon", carntea = "rare", carnbell = "rare", carnhorse = "epic", carntent = "epic", carnwheel = "legendary",
	-- Wizard Tower (friday 5).
	wizstool = "common", wizrug = "common", wizowl = "uncommon", wizhat = "uncommon", wizdesk = "uncommon", wizsofa = "uncommon", wizshelf = "rare", wizchair = "rare", wizball = "rare", wizbook = "epic", wizpot = "epic", wizorb = "legendary",
	-- Movie Night (the cinema floor).
	movtub = "common", movrug = "common", movrope = "common", movchair = "uncommon", movreel = "uncommon", movlight = "uncommon", movcandy = "uncommon", movclap = "uncommon", movsofa = "rare", movcam = "rare", movbooth = "epic", movstar = "epic", movscreen = "legendary",
	-- Grand Hotel (the lobby's own furniture).
	ghtchair = "common", ghttable = "common", ghtrug = "common", ghtumb = "common", ghtlamp = "uncommon", ghtbell = "uncommon", ghthedge = "uncommon", ghtwing = "uncommon", ghttea = "uncommon", ghtsofa = "rare", ghtvase = "rare", ghtcafe = "epic", ghtclock = "epic",
	-- Pop Star (a concert stage and its dressing room).
	popdrum = "common", poprug = "common", poprec = "common", popcase = "uncommon", popmic = "uncommon", poprail = "uncommon", popbar = "uncommon", popsofa = "rare", popamp = "rare", popguit = "rare", popdress = "epic", popgold = "epic", popball = "legendary",
	-- Dino Camp (friendly dinosaurs, eggs and bones).
	dinorock = "common", dinorug = "common", dinofence = "common", dinopalm = "uncommon", dinoslab = "uncommon", dinoskull = "uncommon", dinoegg = "rare", dinosofa = "rare", dinovolc = "rare", dinosign = "rare", dinonest = "epic", dinotrike = "epic", dinorex = "legendary",
	-- Hotel Level rewards.
	welcomemat = "uncommon", trophy1 = "rare", luggage = "rare", trophy2 = "epic", hotelsign = "epic",
	trophy3 = "legendary", fountain = "exotic",
}

-- Special finishes: the same piece, much harder to get, worth much more.
-- chance = out of 1000 crate openings.
export type Finish = { id: string, name: string, color: Color3, times: number, chance: number }
Rarity.FINISHES = {
	{ id = "gold", name = "Gold", color = Color3.fromRGB(255, 200, 70), times = 4, chance = 50 },
	{ id = "neon", name = "Neon", color = Color3.fromRGB(255, 90, 210), times = 8, chance = 20 },
	{ id = "holo", name = "Holographic", color = Color3.fromRGB(120, 235, 255), times = 20, chance = 5 },
} :: { Finish }
Rarity.FINISH = {} :: { [string]: Finish }
for _, finish in ipairs(Rarity.FINISHES) do
	Rarity.FINISH[finish.id] = finish
end

Rarity.SERIALS = 500 -- how many of each Legendary (or rarer) piece get a number
Rarity.CRATE_PRICE = 300 -- Monies; crates are never sold for Habloxs or Robux

-- The crates on sale. weights = chance of each rarity, out of 100 (nil = the
-- weights of the tiers above). finishes = how many times likelier a special
-- finish is than in a wooden crate. The dearer the crate, the cheaper a
-- Legendary is on average (about 23,000 / 20,000 / 16,700 Monies), so each
-- crate has a reason: wooden to fill a room, golden to hunt.
export type Crate = { id: string, name: string, price: number, points: number, weights: { [string]: number }?, finishes: number }
Rarity.CRATES = {
	{ id = "wood", name = "Wooden Crate", price = Rarity.CRATE_PRICE, points = 1, finishes = 1 },
	{ id = "silver", name = "Silver Crate", price = 900, points = 3, finishes = 1.5, weights = { uncommon = 50, rare = 35, epic = 10.5, legendary = 3.5, exotic = 0.8, mythic = 0.2 } },
	{ id = "gold", name = "Golden Crate", price = 2500, points = 8, finishes = 2, weights = { rare = 55, epic = 30, legendary = 11.5, exotic = 2.8, mythic = 0.7 } },
} :: { Crate }
Rarity.CRATE = {} :: { [string]: Crate }
for _, crate in ipairs(Rarity.CRATES) do
	Rarity.CRATE[crate.id] = crate
end

-- The chance of a rarity in a crate, out of 100.
function Rarity.weight(crate: Crate, tierId: string): number
	if crate.weights then
		return crate.weights[tierId] or 0
	end
	return Rarity.TIER[tierId].weight
end
Rarity.PITY = 10 -- this many crates without an Epic or better: the next one is
-- A Legendary is promised too. Every crate without one adds its points
-- (dearer crates add more); at this many, the next crate holds a Legendary.
-- So nobody spends more than about 20,000 Monies without one.
Rarity.PITY_LEGEND = 60

-- The shop changes by the clock, the same for everybody on every server.
Rarity.SHELVES = {
	{ id = "hourly", seconds = 3600, count = 6, tiers = { "common", "uncommon" } },
	{ id = "featured", seconds = 5 * 3600, count = 3, tiers = { "rare", "epic" } },
}

function Rarity.of(typeId: string): Tier
	return Rarity.TIER[OF[typeId] or "common"]
end

-- Can players own this piece at all?
function Rarity.ownable(typeId: string): boolean
	local def = Furniture.defs[typeId]
	return def ~= nil and not def.hotel and not def.special
end

-- tint = the colour a player gave it (Furniture.TINTS), written "@3".
function Rarity.code(typeId: string, finish: string?, serial: number?, tint: number?): string
	return typeId .. (if finish then "~" .. finish else "") .. (if serial then "#" .. serial else "") .. (if tint and tint > 0 then "@" .. tint else "")
end

-- type, finish, serial, tint; nil if it isn't a piece players can own.
function Rarity.parse(code: any): (string?, string?, number?, number?)
	if type(code) ~= "string" or #code > 40 then
		return nil, nil, nil
	end
	local typeId, finish, serial, tint = string.match(code, "^(%w+)~?(%a*)#?(%d*)@?(%d*)$")
	if not typeId or not Rarity.ownable(typeId) or (finish ~= "" and not Rarity.FINISH[finish]) then
		return nil, nil, nil, nil
	end
	local n = tonumber(tint)
	if n and not (Furniture.defs[typeId].tint and Furniture.TINTS[n]) then
		return nil, nil, nil, nil
	end
	return typeId, if finish ~= "" then finish else nil, tonumber(serial), n
end

-- What a piece is worth, for showing off.
function Rarity.value(typeId: string, finish: string?): number
	local times = if finish and Rarity.FINISH[finish] then Rarity.FINISH[finish].times else 1
	return Rarity.of(typeId).price * times
end

-- What the hotel pays for a piece from the bag: a quarter of its worth.
-- (A wooden crate gives back about 165 Monies of pieces on average for its
-- 300, so crates can never be turned into money.) nil = can't be sold:
-- doors and Hotel Level rewards.
Rarity.SELL = 0.25
function Rarity.sells(code: any): number?
	local typeId, finish = Rarity.parse(code)
	if not typeId or typeId == "door" or Furniture.defs[typeId].earn then
		return nil
	end
	return math.max(1, math.floor(Rarity.value(typeId, finish) * Rarity.SELL))
end

-- "Epic Jukebox", "Gold Sofa", "Holographic DJ Deck #12".
function Rarity.title(typeId: string, finish: string?, serial: number?): string
	local def = Furniture.defs[typeId]
	local name = if def then def.name else typeId
	if finish and Rarity.FINISH[finish] then
		name = Rarity.FINISH[finish].name .. " " .. name
	end
	if serial then
		name ..= " #" .. serial
	end
	return name
end

-- Every piece of these tiers, always in the same order.
local function pool(tiers: { string }, now: number): { string }
	local list = {}
	for _, id in ipairs(Furniture.order) do
		if Rarity.ownable(id) and not Furniture.defs[id].earn and Sets.out(id, now) and table.find(tiers, Rarity.of(id).id) then
			table.insert(list, id)
		end
	end
	return list
end

-- What a shelf sells at `now` (seconds since 1970), and when it changes.
function Rarity.shelf(shelfId: string, now: number): ({ string }, number)
	for _, shelf in ipairs(Rarity.SHELVES) do
		if shelf.id == shelfId then
			local turn = now // shelf.seconds
			local list = pool(shelf.tiers, turn * shelf.seconds)
			local random = Random.new(turn * 31 + #shelfId)
			for i = #list, 2, -1 do
				local j = random:NextInteger(1, i)
				list[i], list[j] = list[j], list[i]
			end
			local picked = {}
			for i = 1, math.min(shelf.count, #list) do
				picked[i] = list[i]
			end
			return picked, (turn + 1) * shelf.seconds
		end
	end
	return {}, now
end

-- The Styles page: three whole styles are on sale each day, the same for
-- everybody, and every style comes round again. Nothing is ever "last chance".
Rarity.STYLES_A_DAY = 3
local DAY = 24 * 3600
local styleOrder: { string } = {}
for _, set in ipairs(Sets.LIST) do
	table.insert(styleOrder, set.id)
end
do
	local random = Random.new(7)
	for i = #styleOrder, 2, -1 do
		local j = random:NextInteger(1, i)
		styleOrder[i], styleOrder[j] = styleOrder[j], styleOrder[i]
	end
end

-- Days until a style is on sale (0 = today).
function Rarity.styleWait(setId: string, now: number): number
	for _, set in ipairs(Sets.LIST) do
		if set.id == setId and set.friday then
			local at = Sets.arrives(set) :: number
			if now < at then
				return math.ceil((at - now) / DAY) -- not here yet
			elseif Sets.isNew(set, now) then
				return 0
			end
		end
	end
	if Theme.now(now).sets[1] == setId then
		return 0 -- the contest's theme is on sale all week
	end
	local at = table.find(styleOrder, setId)
	if not at then
		return math.huge
	end
	local first = (now // DAY) * Rarity.STYLES_A_DAY -- today's first place in the round
	return ((at - 1 - first) % #styleOrder) // Rarity.STYLES_A_DAY
end

-- Can this piece be bought on its style's day? (Legendary and rarer pieces
-- only come out of crates, rewards only from what they reward.)
function Rarity.styleSells(typeId: string): boolean
	return Rarity.ownable(typeId) and not Furniture.defs[typeId].earn and Rarity.RANK[Rarity.of(typeId).id] <= Rarity.RANK.epic
end

-- What a Golden Style Ticket brings: every piece of the style that is ever
-- sold, each in its Gold finish. Nil while the style isn't out.
function Rarity.stylePack(setId: string, now: number): { string }?
	for _, set in ipairs(Sets.LIST) do
		if set.id == setId and Sets.out(set.pieces[1], now) then
			local list = {}
			for _, typeId in ipairs(set.pieces) do
				if Rarity.styleSells(typeId) then
					table.insert(list, Rarity.code(typeId, "gold"))
				end
			end
			return list
		end
	end
	return nil
end

-- Is this piece in the shop right now?
function Rarity.onSale(typeId: string, now: number): boolean
	local set = Sets.of(typeId)
	if set and Rarity.styleSells(typeId) and Rarity.styleWait(set.id, now) == 0 then
		return true
	end
	for _, shelf in ipairs(Rarity.SHELVES) do
		if table.find((Rarity.shelf(shelf.id, now)), typeId) then
			return true
		end
	end
	return false
end

-- The exact chances of the next crate, out of 100: each rarity, and every
-- piece of it (all pieces of one rarity are as likely as each other). The
-- promises count too: when the next one must be an Epic or a Legendary, the
-- chances say so. Keep this in step with Rarity.roll below.
function Rarity.odds(crateId: string, dry: number, points: number, now: number): { { tier: Tier, chance: number, pieces: { string } } }
	local crate = Rarity.CRATE[crateId] or Rarity.CRATES[1]
	local floor = 1
	if dry + 1 >= Rarity.PITY then
		floor = Rarity.RANK.epic
	end
	if points + crate.points >= Rarity.PITY_LEGEND then
		floor = Rarity.RANK.legendary
	end
	local chances, all = {}, 0
	for i, tier in ipairs(Rarity.TIERS) do
		chances[i] = (chances[i] or 0) + Rarity.weight(crate, tier.id)
		all += Rarity.weight(crate, tier.id)
	end
	for i = 1, floor - 1 do
		chances[floor] += chances[i]
		chances[i] = 0
	end
	local list = {}
	for i, tier in ipairs(Rarity.TIERS) do
		if chances[i] > 0 then
			table.insert(list, { tier = tier, chance = chances[i] / all * 100, pieces = pool({ tier.id }, now) })
		end
	end
	return list
end

-- Opens a crate. `dry` = crates opened since the last Epic or better.
-- `points` = Legendary points gathered so far.
function Rarity.roll(random: Random, dry: number, crateId: string?, points: number?): (string, string?)
	local crate = Rarity.CRATE[crateId or "wood"] or Rarity.CRATES[1]
	local tierId: string? = nil
	local at = random:NextNumber(0, 100)
	for _, tier in ipairs(Rarity.TIERS) do
		local weight = Rarity.weight(crate, tier.id)
		if weight > 0 then
			tierId = tierId or tier.id -- (the most common one this crate holds, if the numbers fall short)
			at -= weight
			if at < 0 then
				tierId = tier.id
				break
			end
		end
	end
	tierId = tierId or "common"
	if dry + 1 >= Rarity.PITY and Rarity.RANK[tierId] < Rarity.RANK.epic then
		tierId = "epic"
	end
	if (points or 0) + crate.points >= Rarity.PITY_LEGEND and Rarity.RANK[tierId] < Rarity.RANK.legendary then
		tierId = "legendary"
	end
	local list = pool({ tierId }, os.time())
	local typeId = list[random:NextInteger(1, #list)]
	local finish: string? = nil
	local luck = random:NextNumber(0, 1000)
	for i = #Rarity.FINISHES, 1, -1 do
		luck -= Rarity.FINISHES[i].chance * crate.finishes
		if luck < 0 then
			finish = Rarity.FINISHES[i].id
			break
		end
	end
	return typeId, finish
end

return Rarity
