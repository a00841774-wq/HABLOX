--!strict
-- The VIP page of the shop: the passes, looks for your name and the Welcome
-- Pack. Also the little window of the Golden Style Ticket (on the Styles page)
-- and what happens on the screen after something was bought.

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local Rules = require(Shared.Robux)
local Sets = require(Shared.Sets)
local Text = require(Shared.Text)
local Burst = require(script.Parent.Burst)
local Feel = require(script.Parent.Feel)
local Names = require(script.Parent.Names)
local Perks = require(script.Parent.Perks)

local Vip = {}

local GOLD = Color3.fromRGB(255, 200, 70)
local LIGHT = Color3.fromRGB(255, 244, 224)
local DARK = Color3.fromRGB(34, 24, 30)
local TILE = Color3.fromRGB(74, 58, 62)
local GREEN = Color3.fromRGB(120, 220, 130)

local kit: any
local page: Frame
local views: { [string]: Frame } = {}
local tabs: { [string]: TextButton } = {}
local view = "passes"
local pass, look = "vip", "c_mint"
local paints: { () -> () } = {}

local function hex(n: number): Color3
	return Color3.fromHex(string.format("%06x", n))
end
local function paint()
	for _, fn in ipairs(paints) do
		fn()
	end
end

local function box(parent: Instance, x: number, y: number, w: number, h: number): Frame
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = DARK
	f.BackgroundTransparency = 0.12
	f.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = f
	f.Parent = parent
	return f
end
local function line(parent: Instance, size: number, color: Color3, words: string, x: number, y: number, w: number, h: number): TextLabel
	local t = kit.text(parent, size, color, words)
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	return t
end
local function button(parent: Instance, name: string, x: number, y: number, w: number, h: number): TextButton
	local b = kit.makeButton("", w)
	b.Name = name
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.TextSize = 18
	b.BackgroundColor3 = GOLD
	b.Parent = parent
	return b
end
-- A button that can be pressed, or only says how things are.
local function say(b: TextButton, words: string, live: boolean)
	b.Text = words
	b.BackgroundColor3 = if live then GOLD else LIGHT
	b.BackgroundTransparency = if live then 0 else 0.45
	b.AutoButtonColor = live
end

----------------------------------------------------------------------------
-- Passes
----------------------------------------------------------------------------

local function passes(parent: Frame)
	local cards: { [string]: TextButton } = {}
	for i, info in ipairs(Rules.PASSES) do
		if info.page then
			continue -- (sold in the Critters window)
		end
		local big = i == 1
		local col, row = (i - 2) % 3, (i - 2) // 3
		local x, y = if big then 2 else 300 + col * 275, if big then 2 else 2 + row * 168
		local w, h = if big then 286 else 266, if big then 326 else 158
		local b, band = kit.card(parent, x, y, w, h, hex(info.color))
		b.Name = "Pass_" .. info.id
		band.Size = UDim2.new(1, 0, 0, if big then 92 else 56)
		local art = Perks.picture(info.id, if big then 190 else 92)
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.new(0.5, 0, 0.5, if big then -46 else -28)
		art.Parent = b
		local name = kit.text(band, if big then 26 else 18, if big then GOLD else LIGHT, info.name)
		name.Position = UDim2.fromOffset(4, if big then 8 else 6)
		name.Size = UDim2.new(1, -8, 0, if big then 26 else 18)
		if big then
			local short = kit.text(band, 13, LIGHT, info.short)
			short.Position = UDim2.fromOffset(4, 36)
			short.Size = UDim2.new(1, -8, 0, 14)
		end
		local price = kit.text(band, if big then 20 else 15, LIGHT, "")
		price.Name = "Price"
		price.AnchorPoint = Vector2.new(0, 1)
		price.Position = UDim2.new(0, 4, 1, if big then -8 else -7)
		price.Size = UDim2.new(1, -8, 0, if big then 22 else 17)
		cards[info.id] = b
		b.Activated:Connect(function()
			pass = info.id
			paint()
		end)
	end
	local about = box(parent, 2, 340, 1116, 154)
	local title = line(about, 22, GOLD, "", 18, 10, 480, 24)
	local lines = {}
	for i = 1, 5 do
		lines[i] = line(about, 15, LIGHT, "", 18, 15 + i * 22, 520, 18)
	end
	-- VIP: the pieces that come with it, one each month.
	local gifts = Instance.new("Frame")
	gifts.BackgroundTransparency = 1
	gifts.Position = UDim2.fromOffset(530, 8)
	gifts.Size = UDim2.fromOffset(240, 140)
	gifts.Parent = about
	local giftTitle = line(gifts, 13, GOLD, Text.get("vip.monthly"), 0, 0, 240, 14)
	giftTitle.TextXAlignment = Enum.TextXAlignment.Center
	for i, typeId in ipairs(Rules.VIP_PIECES) do
		if Furniture.defs[typeId] then
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.Position = UDim2.fromOffset((i - 1) % 3 * 80, 16 + (i - 1) // 3 * 62)
			holder.Size = UDim2.fromOffset(80, 62)
			kit.preview(typeId, 66).Parent = holder
			holder.Parent = gifts
		end
	end
	local buy = button(about, "Buy", 790, 22, 308, 54)
	local second = button(about, "Second", 790, 88, 308, 40)
	second.TextSize = 15
	table.insert(paints, function()
		local info, state = Rules.PASS[pass], Perks.state
		title.Text = info.name
		for i, label in ipairs(lines) do
			label.Text = if info.lines[i] then "+ " .. info.lines[i] else ""
		end
		gifts.Visible = pass == "vip"
		for id, b in pairs(cards) do
			local label = b:FindFirstChild("Price", true) :: TextLabel
			label.Text = if state.trying[id] then Text.get("robux.trying") elseif Perks.has(id) then Text.get("robux.have") else Perks.priceText(id)
			label.TextColor3 = if Perks.has(id) then GREEN else LIGHT
		end
		kit.choose(cards[pass])
		local tried = state.trying[pass] == true
		if Perks.has(pass) and not tried then
			say(buy, Text.get("robux.have"), false)
		else
			local price = Perks.price(pass)
			say(buy, if price then Text.get("robux.buy", { n = price }) else Text.get("robux.soonShort"), price ~= nil)
		end
		-- Below it: the boots on and off, or a try for the makers of the game.
		second.Visible = true
		if pass == "boots" and Perks.has("boots") and not tried then
			say(second, Text.get(if state.boots then "boots.takeOff" else "boots.putOn"), true)
		elseif state.founder and (tried or not Perks.has(pass)) then
			say(second, Text.get(if tried then "robux.tryStop" else "robux.try"), true)
		else
			second.Visible = false
		end
	end)
	buy.Activated:Connect(function()
		if not Perks.has(pass) or Perks.state.trying[pass] then
			Feel.play("ui")
			Perks.buy(pass)
		end
	end)
	second.Activated:Connect(function()
		Feel.play("ui")
		if pass == "boots" and Perks.has("boots") and not Perks.state.trying.boots then
			Perks.send("boots")
		else
			Perks.send("robuxTry", { id = pass })
		end
	end)
end

----------------------------------------------------------------------------
-- Looks for your name
----------------------------------------------------------------------------

local function names(parent: Frame)
	local player = Players.LocalPlayer
	local stage = box(parent, 2, 2, 330, 492)
	local head = line(stage, 14, LIGHT, Text.get("look.preview"), 0, 14, 330, 16)
	head.TextXAlignment = Enum.TextXAlignment.Center
	local ok, face = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size352x352)
	end)
	local body = Instance.new("ImageLabel")
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(35, 130)
	body.Size = UDim2.fromOffset(260, 260)
	body.Image = if ok then face else ""
	body.Parent = stage
	local crown = Perks.picture("vip", 44)
	crown.Position = UDim2.fromOffset(143, 38)
	crown.Parent = stage
	local mine = line(stage, 26, Color3.new(1, 1, 1), player.DisplayName, 10, 82, 310, 28)
	mine.TextXAlignment = Enum.TextXAlignment.Center
	mine.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 26
	limit.Parent = mine
	local under = line(stage, 16, LIGHT, "", 10, 112, 310, 18)
	under.TextXAlignment = Enum.TextXAlignment.Center
	local act = button(stage, "Buy", 20, 424, 290, 50)

	local marks: { [string]: { card: TextButton, note: TextLabel } } = {}
	local at = { color = 0, title = 0 }
	line(parent, 18, GOLD, Text.get("look.colors"), 350, 4, 400, 20)
	line(parent, 18, GOLD, Text.get("look.titles"), 350, 254, 400, 20)
	for _, info in ipairs(Rules.NAMES) do
		local n = at[info.kind]
		at[info.kind] += 1
		local W = 186
		local b, band = kit.card(parent, 352 + n % 4 * (W + 8), (if info.kind == "color" then 30 else 280) + n // 4 * 72, W, 64, TILE)
		b.Name = "Look_" .. info.id
		band:Destroy()
		local shade = b:FindFirstChildOfClass("UIGradient")
		if shade then
			shade:Destroy()
		end
		local name = line(b, 17, Color3.new(1, 1, 1), info.name, 6, 10, W - 12, 20)
		name.TextXAlignment = Enum.TextXAlignment.Center
		if info.kind == "color" then
			Names.paint(name, info.id, false)
		end
		local note = line(b, 13, LIGHT, "", 6, 38, W - 12, 16)
		note.TextXAlignment = Enum.TextXAlignment.Center
		marks[info.id] = { card = b, note = note }
		b.Activated:Connect(function()
			look = info.id
			paint()
		end)
	end
	table.insert(paints, function()
		local state = Perks.state
		local chosen = Rules.NAME[look]
		local function wearing(id: string): boolean
			return state.color == id or state.title == id
		end
		Names.paint(mine, if chosen.kind == "color" then look else state.color, Perks.has("vip"))
		crown.Visible = Perks.has("vip")
		local title = if chosen.kind == "title" then chosen else if state.title then Rules.NAME[state.title] else nil
		under.Text = if title then title.name else ""
		for id, mark in pairs(marks) do
			local info = Rules.NAME[id]
			mark.note.Text = if wearing(id) then Text.get("look.on")
				elseif state.own[id] then Text.get("look.yours")
				elseif info.price then Text.get("look.price", { n = info.price })
				else Text.get("look.from." .. (info.from :: string))
			mark.note.TextColor3 = if state.own[id] then GREEN else LIGHT
		end
		if views.names.Visible then
			kit.choose(marks[look].card)
		end
		if wearing(look) then
			say(act, Text.get("look.takeOff"), true)
		elseif state.own[look] then
			say(act, Text.get("look.wear"), true)
		elseif chosen.price then
			local short = chosen.price - kit.habloxs()
			say(act, if short > 0 then Text.get("store.shortH", { n = short }) else Text.get("look.buy", { n = chosen.price }), short <= 0)
		else
			say(act, Text.get("look.from." .. (chosen.from :: string)), false)
		end
	end)
	act.Activated:Connect(function()
		Feel.play("ui")
		if Perks.state.own[look] or Rules.NAME[look].price then
			Perks.send("nameLook", { id = look })
		end
	end)
end

----------------------------------------------------------------------------
-- The Welcome Pack
----------------------------------------------------------------------------

local function welcome(parent: Frame)
	local b = box(parent, 2, 2, 1116, 492)
	b.BackgroundColor3 = Color3.fromRGB(92, 52, 30)
	local art = Perks.picture("welcome", 250)
	art.Position = UDim2.fromOffset(40, 60)
	art.Parent = b
	line(b, 30, GOLD, Rules.PRODUCT.welcome.name, 330, 28, 700, 32)
	line(b, 16, LIGHT, Text.get("welcome.note"), 330, 66, 740, 20)
	for i, code in ipairs(Rules.WELCOME.pieces) do
		local typeId, finish = Rarity.parse(code)
		if typeId then
			local tile = box(b, 330 + (i - 1) * 188, 100, 178, 170)
			local picture = Instance.new("Frame")
			picture.BackgroundTransparency = 1
			picture.Size = UDim2.new(1, 0, 1, -34)
			picture.Parent = tile
			kit.preview(typeId, 130, finish).Parent = picture
			local name = line(tile, 13, LIGHT, Rarity.title(typeId, finish), 4, 138, 170, 28)
			name.TextXAlignment = Enum.TextXAlignment.Center
		end
	end
	local pack = Rules.WELCOME
	for i, words in ipairs({
		Text.get("welcome.monies", { n = kit.grouped(pack.monies) }), Text.get("welcome.habloxs", { n = pack.habloxs }), Text.get("welcome.title", { name = Rules.NAME[pack.title].name }),
	}) do
		line(b, 18, LIGHT, "+ " .. words, 330, 262 + i * 28, 740, 22)
	end
	local buy = button(b, "Buy", 330, 404, 420, 56)
	table.insert(paints, function()
		local price = Perks.price("welcome")
		if Perks.state.welcome then
			say(buy, Text.get("robux.have"), false)
		else
			say(buy, if price then Text.get("robux.buy", { n = price }) else Text.get("robux.soonShort"), price ~= nil)
		end
	end)
	buy.Activated:Connect(function()
		if not Perks.state.welcome then
			Feel.play("ui")
			Perks.buy("welcome")
		end
	end)
end

----------------------------------------------------------------------------

local function show(id: string)
	view = id
	for name, v in pairs(views) do
		v.Visible = name == id
		tabs[name].BackgroundColor3 = if name == id then GOLD else TILE
		tabs[name].TextColor3 = if name == id then DARK else LIGHT
	end
	kit.choose(nil)
	paint()
end

-- theKit: the shop's own ways to draw cards, prices and buttons (client/Hud).
function Vip.build(thePage: Frame, theKit: any)
	page, kit = thePage, theKit
	for i, id in ipairs({ "passes", "names", "welcome" }) do
		local b = button(page, "View_" .. id, (i - 1) * 216, -4, 208, 36)
		b.Text = Text.get("vip.view." .. id)
		b.TextSize = 16
		tabs[id] = b
		b.Activated:Connect(function()
			show(id)
		end)
		local v = Instance.new("Frame")
		v.Name = id
		v.Position = UDim2.fromOffset(0, 44)
		v.Size = UDim2.new(1, 0, 1, -44)
		v.BackgroundTransparency = 1
		v.Parent = page
		views[id] = v
	end
	local note = line(page, 14, LIGHT, Text.get("vip.note"), 660, -4, 458, 36)
	note.TextXAlignment = Enum.TextXAlignment.Right
	passes(views.passes)
	names(views.names)
	welcome(views.welcome)
	show("passes")
	Perks.watch(function()
		paint()
	end)
end

function Vip.refresh()
	if page then
		show(view)
	end
end

----------------------------------------------------------------------------
-- The Golden Style Ticket: for yourself or for a friend who is here
----------------------------------------------------------------------------

local window: ScreenGui? = nil
local function close()
	if window then
		window:Destroy()
		window = nil
	end
end

function Vip.ticket(setId: string)
	close()
	local pieces = Rarity.stylePack(setId, math.floor(workspace:GetServerTimeNow()))
	local set = nil
	for _, s in ipairs(Sets.LIST) do
		set = if s.id == setId then s else set
	end
	if not pieces or not set then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "HabloxTicket"
	require(script.Parent.Fit).attach(gui)
	gui.DisplayOrder = 70
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	local back = Instance.new("TextButton")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.new()
	back.BackgroundTransparency = 0.45
	back.Text = ""
	back.AutoButtonColor = false
	back.Parent = gui
	back.Activated:Connect(close)
	local c = box(back, 0, 0, 720, 470)
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	c.Position = UDim2.fromScale(0.5, 0.5)
	c.BackgroundTransparency = 0
	c.Active = true
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = GOLD, 3
	edge.Parent = c
	local art = Perks.picture("style", 84)
	art.Position = UDim2.fromOffset(18, 12)
	art.Parent = c
	line(c, 24, GOLD, Text.get("ticket.title", { style = set.name }), 118, 18, 520, 28)
	line(c, 15, LIGHT, Text.get("ticket.note", { n = #pieces }), 118, 50, 560, 40)
	for i = 1, math.min(#pieces, 10) do
		local typeId, finish = Rarity.parse(pieces[i])
		if typeId then
			local tile = box(c, 18 + (i - 1) % 5 * 138, 106 + (i - 1) // 5 * 98, 130, 90)
			tile.BackgroundColor3 = TILE
			kit.preview(typeId, 82, finish).Parent = tile
		end
	end
	line(c, 15, GOLD, Text.get("ticket.who"), 18, 308, 300, 18)
	local row = Instance.new("ScrollingFrame")
	row.BackgroundTransparency, row.BorderSizePixel = 1, 0
	row.Position, row.Size = UDim2.fromOffset(18, 330), UDim2.fromOffset(684, 46)
	row.CanvasSize, row.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.X
	row.ScrollingDirection, row.ScrollBarThickness = Enum.ScrollingDirection.X, 4
	row.Parent = c
	local stack = Instance.new("UIListLayout")
	stack.FillDirection, stack.Padding = Enum.FillDirection.Horizontal, UDim.new(0, 6)
	stack.Parent = row
	local to: number? = nil
	local buy = button(c, "Buy", 18, 396, 500, 54)
	local picks: { { b: TextButton, id: number? } } = {}
	local function refresh()
		for _, p in ipairs(picks) do
			p.b.BackgroundColor3 = if p.id == to then GOLD else LIGHT
		end
		local friend = if to then Players:GetPlayerByUserId(to) else nil
		local whom = if friend then Text.get("ticket.forFriend", { name = friend.DisplayName }) else Text.get("ticket.forMe")
		local price = Perks.price("style")
		if Perks.state.tickets > 0 then
			say(buy, Text.get("ticket.use", { n = Perks.state.tickets, who = whom }), true)
		else
			say(buy, if price then Text.get("robux.buy", { n = price }) .. " " .. whom else Text.get("robux.soonShort"), price ~= nil)
		end
	end
	local function choice(words: string, id: number?)
		local b = kit.makeButton(words, 100)
		b.AutomaticSize = Enum.AutomaticSize.X
		b.Size = UDim2.fromOffset(100, 34)
		local inset = Instance.new("UIPadding")
		inset.PaddingLeft, inset.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		inset.Parent = b
		b.Parent = row
		table.insert(picks, { b = b, id = id })
		b.Activated:Connect(function()
			to = id
			refresh()
		end)
	end
	choice(Text.get("ticket.me"), nil)
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= Players.LocalPlayer then
			choice(other.DisplayName, other.UserId)
		end
	end
	local leave = button(c, "Close", 532, 396, 170, 54)
	say(leave, Text.get("ticket.close"), true)
	leave.BackgroundColor3 = LIGHT
	leave.Activated:Connect(close)
	buy.Activated:Connect(function()
		Feel.play("ui")
		if Perks.state.tickets > 0 then
			Perks.send("ticket", { set = setId, to = to })
			close()
		else
			Perks.buy("style", { set = setId, to = to })
			close()
		end
	end)
	refresh()
	window = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

----------------------------------------------------------------------------
-- What the server tells us
----------------------------------------------------------------------------

function Vip.install(handlers: any, send: (string, any?) -> (), Hud: any)
	Perks.send = send
	-- Somebody pressed something that comes with a pass: show them which one.
	Perks.offer = function(id: string)
		pass = id
		Hud.openStore("vip")
		if page then
			show("passes")
		end
	end
	handlers.robux = Perks.set
	handlers.prompt = Perks.prompt
	function handlers.double(amount: number)
		if amount >= 50 then
			Hud.toast(Text.get("robux.double", { n = amount }))
		end
	end
	function handlers.bigEmote(data: any)
		Feel.play("place")
		Burst.play(data.id, data.userId)
	end
	function handlers.vipMonth(data: any)
		Feel.play("rare")
		if data.piece then
			Hud.showReveal(data.piece, true)
			Hud.celebrate(Furniture.defs[data.piece].name, Text.get("vip.month"))
		else
			Hud.celebrate(Text.get("vip.monthHabloxs", { n = data.habloxs }), Text.get("vip.month"))
		end
	end
	function handlers.styleGot(data: any)
		Feel.play("rare")
		Hud.celebrate(
			Text.get("ticket.got", { style = data.name }),
			if data.from then Text.get("ticket.gotFrom", { name = data.from, n = data.n }) else Text.get("ticket.gotNote", { n = data.n })
		)
		Burst.play("stars", Players.LocalPlayer.UserId)
	end
	function handlers.bought(data: any)
		Feel.play("rare")
		Burst.play("confetti", Players.LocalPlayer.UserId)
		if data.pass then
			Hud.celebrate(Rules.PASS[data.pass].name, Text.get("bought.pass"))
		elseif data.habloxs then
			Hud.celebrate(Text.get("bought.habloxs", { n = data.habloxs }), Text.get("bought.thanks"))
		elseif data.welcome then
			Hud.celebrate(Rules.PRODUCT.welcome.name, Text.get("bought.welcome"))
		elseif data.season then
			Hud.celebrate(Rules.PRODUCT.season.name, Text.get("bought.season"))
		elseif data.seasonNext then
			Hud.celebrate(Rules.PRODUCT.season.name, Text.get("bought.seasonNext"))
		elseif data.ticket then
			Hud.celebrate(Rules.PRODUCT.style.name, Text.get("bought.ticket"))
		end
	end
end

return Vip
