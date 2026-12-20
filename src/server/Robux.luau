--!strict
-- Passes and purchases (shared/Robux says what there is).
--
-- A purchase is safe because of the order things happen in:
--   1. Roblox tells us about it (ProcessReceipt) and keeps telling us, also
--      in later visits, until we answer "granted".
--   2. The goods and the number of the receipt go into the same save, in one
--      step. A receipt whose number is in the save never gives anything again.
--   3. We only answer "granted" after Roblox has written that save.
-- So a crash at any moment means the player gets it later, once.
--
-- Passes are never written in a save: Roblox is asked who owns what, again and
-- again, so a free trial or a refund ends by itself.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Rarity = require(Shared.Rarity)
local Rules = require(Shared.Robux)
local SeasonRules = require(Shared.Season)
local Sets = require(Shared.Sets)
local Founder = require(script.Parent.Founder)
local PlayerStore = require(script.Parent.PlayerStore)

local Robux = {}

local ctx: any = nil
local owns: { [number]: { [string]: boolean } } = {} -- what Roblox said last
local trying: { [number]: { [string]: boolean } } = {} -- a founder trying a pass out (this visit only)
local spotlit: { [number]: boolean } = {}

-- Does this player have the pass right now?
function Robux.has(userId: number, id: string): boolean
	local mine, try = owns[userId], trying[userId]
	return (mine ~= nil and mine[id] == true) or (try ~= nil and try[id] == true)
end

function Robux.limit(userId: number, what: string): number
	local limit = Rules.LIMITS[what]
	return if Robux.has(userId, limit.pass) then limit[2] else limit[1]
end

-- How many times the normal speed somebody walks.
function Robux.speed(userId: number): number
	local profile = PlayerStore.get(userId)
	local off = profile and (profile.data :: any).bootsOff == true
	return if not off and Robux.has(userId, "boots") then Rules.SPEED[2] else Rules.SPEED[1]
end

-- Monies somebody earned by playing were just added: with 2x Monies the same
-- again comes on top, and a small note says so.
function Robux.bonus(player: Player, amount: number)
	local profile = PlayerStore.get(player.UserId)
	if profile and amount > 0 and Robux.has(player.UserId, "monies2") then
		profile.data.coins += amount
		profile.dirty = true
		ctx.remote:FireClient(player, "double", amount)
		ctx.sendWallet(player)
	end
end

-- First in the Places list (paid with Habloxs, while the house is open).
function Robux.spotlight(userId: number): boolean
	if spotlit[userId] and not require(script.Parent.OpenHouse).of(userId) then
		spotlit[userId] = nil
	end
	return spotlit[userId] == true
end

----------------------------------------------------------------------------
-- What everybody sees, and what the player's own screen needs to know
----------------------------------------------------------------------------

local function looksOf(data: any): any
	if type(data.looks) ~= "table" then
		data.looks = {}
	end
	if type(data.looks.own) ~= "table" then
		data.looks.own = {}
	end
	return data.looks
end

local function currentSeason(): string?
	local season = SeasonRules.now(os.time())
	return if season then SeasonRules.key(season) else nil
end

-- A name look that comes with something else (the golden season track).
function Robux.giveLook(data: any, id: string)
	looksOf(data).own[id] = true
end

function Robux.send(player: Player)
	local profile = PlayerStore.get(player.UserId)
	if not profile or not ctx then
		return
	end
	local userId, data = player.UserId, profile.data :: any
	local looks = looksOf(data)
	player:SetAttribute("Vip", Robux.has(userId, "vip") or nil)
	player:SetAttribute("Boots", Robux.speed(userId) > 1 or nil)
	player:SetAttribute("NameColor", looks.color)
	player:SetAttribute("NameTitle", looks.title)
	local has = {}
	for _, pass in ipairs(Rules.PASSES) do
		has[pass.id] = Robux.has(userId, pass.id) or nil
	end
	local own = {}
	for id in pairs(looks.own) do
		table.insert(own, id)
	end
	ctx.remote:FireClient(player, "robux", {
		has = has,
		trying = trying[userId] or {},
		boots = data.bootsOff ~= true,
		tickets = data.tickets or 0,
		premium = Robux.golden(data),
		welcome = data.welcome == true,
		dry = data.dry or 0,
		points = data.dryL or 0,
		own = own,
		color = looks.color,
		title = looks.title,
		spotlight = Robux.spotlight(userId),
		founder = Founder.is(player),
		limits = { layouts = Robux.limit(userId, "layouts"), rooms = Robux.limit(userId, "rooms"), furniture = Robux.limit(userId, "furniture") },
	})
	require(script.Parent.Critters :: any).send(player) -- (some critters are passes)
end

-- Has this save the golden track of the season that is on?
function Robux.golden(data: any): boolean
	local key = currentSeason()
	return key ~= nil and type(data.premium) == "table" and data.premium[key] == true
end

-- The VIP piece of the month, the first time a VIP comes in that month. Only
-- for a pass that was bought: a free trial must not leave things behind.
local function vipMonth(player: Player)
	local profile = PlayerStore.get(player.UserId)
	local pass = Rules.PASS.vip
	if not profile or not profile.canSave or pass.asset == 0 or not Robux.has(player.UserId, "vip") then
		return
	end
	local data = profile.data :: any
	local now = os.date("!*t") :: any
	local month = now.year * 12 + now.month
	if data.vipMonth == month then
		return
	end
	local ok, bought = pcall(function()
		return (MarketplaceService :: any):GetPassOwnershipAsync(player, pass.asset)
	end)
	if not ok or type(bought) ~= "table" or bought.Owned ~= true or PlayerStore.get(player.UserId) ~= profile or data.vipMonth == month then
		return
	end
	data.vipMonth = month
	local n = (if type(data.vipGot) == "number" then data.vipGot else 0) + 1
	data.vipGot = n
	local piece = Rules.VIP_PIECES[n]
	if piece then
		table.insert(profile.data.stored, piece)
		ctx.sendBag(player)
	else
		profile.data.credits += Rules.VIP_AFTER
		ctx.sendWallet(player)
	end
	profile.dirty = true
	ctx.remote:FireClient(player, "vipMonth", { piece = piece, habloxs = if piece then nil else Rules.VIP_AFTER })
	task.spawn(PlayerStore.save, profile)
end

-- Asks Roblox which passes the player has. An answer that doesn't come leaves
-- things as they were.
local function refresh(player: Player)
	local userId = player.UserId
	local changed = owns[userId] == nil
	local mine = owns[userId] or {}
	for _, pass in ipairs(Rules.PASSES) do
		if pass.asset > 0 then
			local ok, has = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(userId, pass.asset)
			end)
			if player.Parent ~= Players then
				return
			end
			if ok and (mine[pass.id] == true) ~= (has == true) then
				mine[pass.id] = has == true or nil
				changed = true
			end
		end
	end
	owns[userId] = mine
	if changed then
		Robux.send(player)
	end
	vipMonth(player)
end

function Robux.joined(player: Player)
	Robux.send(player)
	refresh(player)
end

function Robux.left(userId: number)
	owns[userId], trying[userId], spotlit[userId] = nil, nil, nil
end

task.spawn(function()
	while true do
		task.wait(60)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(refresh, player)
		end
	end
end)

-- "Finished" comes from the player's own screen, so it is only a hint to go
-- and ask Roblox, never a reason to give anything.
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, asset, bought)
	if not bought then
		return
	end
	for _, pass in ipairs(Rules.PASSES) do
		if pass.asset == asset and asset > 0 then
			for _, wait in ipairs({ 0, 2, 4, 8, 16 }) do
				task.wait(wait)
				refresh(player)
				if player.Parent ~= Players then
					return
				elseif Robux.has(player.UserId, pass.id) then
					ctx.remote:FireClient(player, "bought", { pass = pass.id })
					return
				end
			end
		end
	end
end)

----------------------------------------------------------------------------
-- Receipts
----------------------------------------------------------------------------

-- What each product puts in the save. These must not wait for anything, so
-- that the goods and the receipt number are always written together.
local function grant(product: Rules.Product, data: any): any
	if product.habloxs then
		local pack = Config.HABLOXS_PACKS[product.habloxs]
		data.credits += pack.amount + pack.bonus
		return { habloxs = pack.amount + pack.bonus }
	elseif product.id == "style" then
		data.tickets = (if type(data.tickets) == "number" then data.tickets else 0) + 1
		return { ticket = true }
	elseif product.id == "welcome" then
		local pack = Rules.WELCOME
		data.welcome = true
		data.coins += pack.monies
		data.credits += pack.habloxs
		for _, code in ipairs(pack.pieces) do
			table.insert(data.stored, code)
		end
		local looks = looksOf(data)
		looks.own[pack.title] = true
		looks.title = pack.title
		return { welcome = true }
	elseif product.id == "season" then
		local key = currentSeason()
		data.premium = if type(data.premium) == "table" then data.premium else {}
		if key and data.premium[key] ~= true then
			data.premium[key] = true
			return { season = true }
		end
		-- No season on, or they have this one already: it waits for the next.
		data.premiumNext = (if type(data.premiumNext) == "number" then data.premiumNext else 0) + 1
		return { seasonNext = true }
	end
	return nil
end

-- A golden track bought while there was no season opens by itself.
local function useWaitingSeason(profile: PlayerStore.Profile)
	local data, key = profile.data :: any, currentSeason()
	if key and type(data.premiumNext) == "number" and data.premiumNext > 0 and not Robux.golden(data) then
		data.premiumNext -= 1
		data.premium = if type(data.premium) == "table" then data.premium else {}
		data.premium[key] = true
		profile.dirty = true
	end
end

local styleFor: { [number]: { set: string, to: number? } } = {} -- what the ticket they are buying is for

local function process(receipt: any): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local product = Rules.productOf(receipt.ProductId)
	if not product then
		warn("[HABLOX] A purchase of something shared/Robux doesn't know: " .. tostring(receipt.ProductId))
		return later
	end
	local userId = receipt.PlayerId
	local player = Players:GetPlayerByUserId(userId)
	-- Their save may still be loading.
	local patience = os.clock() + 25
	while player and player.Parent == Players and not PlayerStore.get(userId) and os.clock() < patience do
		task.wait(0.5)
	end
	local profile = PlayerStore.get(userId)
	if not player or player.Parent ~= Players or not profile or not profile.canSave or profile.released or profile.restored then
		return later
	end
	local id = tostring(receipt.PurchaseId)
	local got: any = nil
	if not profile.data.receipts[id] then
		got = grant(product, profile.data)
		if not got then
			return later
		end
		profile.data.receipts[id] = os.time() :: any
		profile.dirty = true
	end
	-- (Already in the save from an earlier try? Then it only has to be written.)
	if not PlayerStore.save(profile) then
		return later
	end
	if got then
		ctx.sendWallet(player)
		ctx.sendBag(player)
		Robux.send(player)
		if got.season then
			require(script.Parent.Season).send(player)
		end
		ctx.remote:FireClient(player, "bought", got)
		local wish = styleFor[userId]
		if got.ticket and wish then
			styleFor[userId] = nil
			task.defer(Robux.useTicket, player, wish.set, wish.to)
		end
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
MarketplaceService.ProcessReceipt = process

----------------------------------------------------------------------------
-- Style tickets: a whole style, for yourself or for a friend who is here
----------------------------------------------------------------------------

-- Every piece of the style in gold. Nil when the style isn't out yet.
function Robux.stylePieces(setId: string): { string }?
	return Rarity.stylePack(setId, os.time())
end

function Robux.useTicket(player: Player, setId: any, toId: any)
	local profile = PlayerStore.get(player.UserId)
	local pieces = if type(setId) == "string" then Robux.stylePieces(setId) else nil
	if not profile or not profile.canSave or not pieces then
		return
	end
	local data = profile.data :: any
	if type(data.tickets) ~= "number" or data.tickets < 1 then
		return
	end
	local friend = if type(toId) == "number" and toId ~= player.UserId then Players:GetPlayerByUserId(toId) else nil
	if type(toId) == "number" and toId ~= player.UserId and not friend then
		ctx.notice(player, "ticket.gone") -- they left: the ticket stays with the buyer
		return
	end
	local theirs = if friend then PlayerStore.get(friend.UserId) else profile
	local who = friend or player
	if not theirs or not theirs.canSave then
		ctx.notice(player, "ticket.gone")
		return
	end
	if #theirs.data.stored + #pieces > Robux.limit(who.UserId, "bag") then
		ctx.notice(player, if friend then "ticket.friendFull" else "notice.bagFull")
		return
	end
	local set = nil
	for _, s in ipairs(Sets.LIST) do
		if s.id == setId then
			set = s
		end
	end
	data.tickets -= 1
	for _, typeId in ipairs(pieces) do
		table.insert(theirs.data.stored, typeId)
	end
	profile.dirty, theirs.dirty = true, true
	ctx.sendBag(who)
	Robux.send(player)
	local name = if set then set.name else setId
	ctx.remote:FireClient(who, "styleGot", { set = setId, name = name, n = #pieces, from = if friend then player.DisplayName else nil })
	if friend then
		ctx.notice(player, "ticket.given", { name = friend.DisplayName, style = name })
	end
	-- The friend's save first: if anything goes wrong, nobody loses a ticket.
	task.spawn(function()
		PlayerStore.save(theirs)
		if friend then
			PlayerStore.save(profile)
		end
	end)
end

----------------------------------------------------------------------------

function Robux.install(actions: { [string]: (Player, any) -> () }, theCtx: any)
	ctx = theCtx

	actions.robux = function(player: Player)
		Robux.send(player)
	end

	-- "Buy": we only say whether it can be bought. Their own screen opens
	-- Roblox's window, so the price and the button to confirm are Roblox's.
	actions.robuxBuy = function(player: Player, data: any)
		if type(data) ~= "table" or type(data.id) ~= "string" then
			return
		end
		local pass, product = Rules.PASS[data.id], Rules.PRODUCT[data.id]
		local asset = if pass then pass.asset elseif product then product.asset else 0
		if asset == 0 then
			ctx.notice(player, "robux.soon")
			return
		end
		if pass then
			if not Robux.has(player.UserId, pass.id) then
				ctx.remote:FireClient(player, "prompt", { pass = asset })
			end
			return
		end
		local profile = PlayerStore.get(player.UserId)
		if not profile or not profile.canSave then
			ctx.notice(player, "robux.noSave") -- never sell what we couldn't keep
			return
		end
		if data.id == "season" and (Robux.golden(profile.data) or not currentSeason()) then
			return
		end
		if data.id == "welcome" and (profile.data :: any).welcome then
			return
		end
		styleFor[player.UserId] = nil
		if data.id == "style" then
			if type(data.set) ~= "string" or not Robux.stylePieces(data.set) then
				return
			end
			styleFor[player.UserId] = { set = data.set, to = if type(data.to) == "number" then data.to else nil }
		end
		ctx.remote:FireClient(player, "prompt", { product = asset })
	end

	actions.ticket = function(player: Player, data: any)
		if type(data) == "table" then
			Robux.useTicket(player, data.set, data.to)
		end
	end

	-- Speed Boots on or off.
	actions.boots = function(player: Player)
		local profile = PlayerStore.get(player.UserId)
		if profile and Robux.has(player.UserId, "boots") then
			local data = profile.data :: any
			data.bootsOff = if data.bootsOff then nil else true
			profile.dirty = true
			Robux.send(player)
			ctx.notice(player, if data.bootsOff then "boots.off" else "boots.on")
		end
	end

	local lastEmote: { [number]: number } = {}
	actions.bigEmote = function(player: Player, data: any)
		local id = type(data) == "table" and data.id
		if type(id) ~= "string" or not table.find(Rules.EMOTES, id) then
			return
		elseif not Robux.has(player.UserId, "emotes") then
			ctx.notice(player, "robux.needEmotes")
			return
		elseif os.clock() - (lastEmote[player.UserId] or 0) < 3 then
			return
		end
		lastEmote[player.UserId] = os.clock()
		ctx.tellRoomOf(player, "bigEmote", { userId = player.UserId, id = id })
	end

	-- A colour or a title for your name: buy it once, then wear it or not.
	actions.nameLook = function(player: Player, data: any)
		local look = if type(data) == "table" and type(data.id) == "string" then Rules.NAME[data.id] else nil
		local profile = PlayerStore.get(player.UserId)
		if not look or not profile then
			return
		end
		local looks = looksOf(profile.data)
		if not looks.own[look.id] then
			if not look.price then
				return
			end
			if profile.data.credits < look.price then
				ctx.notice(player, "notice.needHabloxs", { n = look.price - profile.data.credits })
				return
			end
			profile.data.credits -= look.price
			looks.own[look.id] = true
			looks[look.kind] = look.id
			ctx.sendWallet(player)
			ctx.notice(player, "name.bought", { name = look.name })
			task.spawn(PlayerStore.save, profile)
		else
			looks[look.kind] = if looks[look.kind] ~= look.id then look.id else nil
		end
		profile.dirty = true
		Robux.send(player)
	end

	actions.spotlight = function(player: Player)
		local profile = PlayerStore.get(player.UserId)
		if not profile or Robux.spotlight(player.UserId) then
			return
		elseif not require(script.Parent.OpenHouse).of(player.UserId) then
			ctx.notice(player, "spotlight.closed")
			return
		elseif profile.data.credits < Rules.SPOTLIGHT then
			ctx.notice(player, "notice.needHabloxs", { n = Rules.SPOTLIGHT - profile.data.credits })
			return
		end
		profile.data.credits -= Rules.SPOTLIGHT
		profile.dirty = true
		spotlit[player.UserId] = true
		ctx.sendWallet(player)
		Robux.send(player)
		ctx.notice(player, "spotlight.on")
	end

	-- Founders can try every pass before it is on sale (this visit only, and
	-- nothing they get that way is saved).
	actions.robuxTry = function(player: Player, data: any)
		if type(data) ~= "table" or not Rules.PASS[data.id] or not Founder.is(player) then
			return
		end
		local mine = trying[player.UserId] or {}
		trying[player.UserId] = mine
		mine[data.id] = if mine[data.id] then nil else true
		Robux.send(player)
	end
	local profileReady = Robux.joined
	Robux.joined = function(player: Player)
		local profile = PlayerStore.get(player.UserId)
		if profile then
			useWaitingSeason(profile)
		end
		profileReady(player)
	end

	if RunService:IsStudio() then
		-- For tests in Studio only: pretend a receipt arrived.
		local test = Instance.new("BindableFunction")
		test.Name = "HabloxTestReceipt"
		test.OnInvoke = function(receipt: any, fakeAsset: string?)
			if fakeAsset then
				Rules.PRODUCT[fakeAsset].asset = receipt.ProductId
			end
			return process(receipt).Name
		end
		test.Parent = game:GetService("ServerStorage")
	end
end

return Robux
