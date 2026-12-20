--!strict
-- The Critters window: eggs with every chance on show, everything you have
-- met, and the breeds that are sold as passes. Also the hatching itself.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Rarity = require(Shared.Rarity)
local Robux = require(Shared.Robux)
local Rules = require(Shared.Critters)
local Text = require(Shared.Text)
local Critter = require(script.Parent.Critter)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Followers = require(script.Parent.Followers)
local Odds = require(script.Parent.Odds)
local Perks = require(script.Parent.Perks)

local Shop = {}

local GOLD, LIGHT, DARK = Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 244, 224), Color3.fromRGB(34, 24, 30)
local TILE, GREEN = Color3.fromRGB(74, 58, 62), Color3.fromRGB(120, 220, 130)
local W, H = 980, 582

local data: any = { zoo = {}, follow = {}, limit = 1, free = false }
local monies: () -> number = function()
	return 0
end
local tab = "eggs"
local gui: ScreenGui? = nil
local body: Frame? = nil
local steps: { (number, number) -> () } = {}
local waiting = 0

local function hex(n: number): Color3
	return Color3.fromRGB(n // 65536, n // 256 % 256, n % 256)
end
local function round(to: Instance, r: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, r)
	corner.Parent = to
end
local function words(parent: Instance, text: string, size: number, color: Color3, x: number, y: number, w: number, h: number, left: boolean?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, size, color, text
	t.TextWrapped = true
	t.TextXAlignment = if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	t.Parent = parent
	return t
end
local function button(parent: Instance, name: string, text: string, x: number, y: number, w: number, h: number, live: boolean, go: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.BackgroundColor3 = if live then GOLD else TILE
	b.BorderSizePixel = 0
	b.Position, b.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	b.Font, b.TextSize, b.TextColor3, b.Text = Enum.Font.Arcade, 17, if live then DARK else LIGHT, text
	b.AutoButtonColor = live
	round(b, 8)
	b.Parent = parent
	b.Activated:Connect(function()
		Feel.play("ui")
		go()
	end)
	return b
end
local function card(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3): TextButton
	local c = Instance.new("TextButton")
	c.Name = name
	c.Text = ""
	c.AutoButtonColor = false
	c.BackgroundColor3 = Color3.new(1, 1, 1)
	c.BorderSizePixel = 0
	c.Position, c.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	round(c, 10)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.12), color:Lerp(DARK, 0.6))
	shade.Parent = c
	c.Parent = parent
	return c
end
local function edge(of: Instance, color: Color3, thick: number)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness = color, thick
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = of
end
local function number(n: number): string
	local s = tostring(math.floor(n))
	return (string.gsub(string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1,"))), "^,", ""))
end

-- An egg that can be rocked: `turn(angle, grow)`.
local function eggPicture(egg: Rules.Egg, size: UDim2): (ViewportFrame, (number, number) -> ())
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = size
	view.Ambient = Color3.fromRGB(180, 176, 186)
	view.LightColor = Color3.fromRGB(255, 246, 232)
	view.LightDirection = Vector3.new(-0.6, -1, -0.4)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 24
	camera.CFrame = CFrame.lookAt(Vector3.new(9, 3.2, 3), Vector3.new(0, 1.4, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	local parts = {}
	for name, color in pairs({ EggShell = egg.shell, [egg.mesh] = egg.deco }) do
		local p = Meshes.place(view, "cr" .. name, CFrame.new())
		if p then
			p.Color = hex(color)
			p.Material = if name ~= "EggShell" and egg.glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.Anchored = true
			table.insert(parts, p)
		end
	end
	return view, function(angle: number, lean: number)
		for _, p in ipairs(parts) do
			p:PivotTo(CFrame.Angles(0, angle, lean))
		end
	end
end

local function hatch(id: string)
	if os.clock() - waiting > 4 then
		waiting = os.clock()
		Followers.send("egg", { id = id })
	end
end

----------------------------------------------------------------------------
-- The pages
----------------------------------------------------------------------------

local pages: { [string]: (Frame) -> () } = {}

function pages.eggs(page)
	local w = 300
	for i, egg in ipairs(Rules.EGGS) do
		local c = card(page, "Egg_" .. egg.id, (i - 1) * (w + 20), 0, w, 430, hex(egg.shell):Lerp(Color3.fromRGB(96, 60, 110), 0.45))
		local view, turn = eggPicture(egg, UDim2.fromOffset(170, 170))
		view.Position = UDim2.fromOffset(65, 4)
		view.Parent = c
		table.insert(steps, function(t)
			local beat = (t + i * 0.7) % 2.6
			turn(t * 0.5, if beat < 0.5 then math.sin(beat * 38) * 0.16 * (0.5 - beat) * 2 else 0)
		end)
		words(c, egg.name, 22, GOLD, 0, 172, w, 26)
		-- Every chance, always in sight.
		local y = 204
		for _, entry in ipairs(Rules.odds(egg.id)) do
			local color = Rarity.TIER[entry.kind.tier].color
			words(c, entry.kind.name, 14, color, 22, y, 160, 18, true)
			local chance = words(c, Odds.percent(entry.chance), 14, LIGHT, 180, y, 98, 18, true)
			chance.TextXAlignment = Enum.TextXAlignment.Right
			y += 20
		end
		local gift = egg.id == "cosy" and data.free
		local rich = gift or monies() >= egg.price
		button(c, "Hatch", if gift then Text.get("critter.free") elseif rich then Text.get("critter.hatch", { n = number(egg.price) }) else Text.get("critter.short", { n = number(egg.price - monies()) }), 20, 374, w - 40, 44, rich, function()
			if rich then
				hatch(egg.id)
			end
		end)
	end
	local coats = {}
	for _, coat in ipairs(Rules.COATS) do
		table.insert(coats, coat.name .. " " .. Odds.percent(coat.chance))
	end
	words(page, Text.get("critter.coats", { list = table.concat(coats, ",  ") }), 15, GOLD, 0, 438, 940, 20)
	words(page, Text.get("critter.growNote", { a = Rules.GROW[2], b = Rules.GROW[3] }), 14, LIGHT, 0, 460, 940, 18)
end

function pages.mine(page)
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency, list.BorderSizePixel = 1, 0
	list.Size = UDim2.fromOffset(946, 440)
	list.CanvasSize, list.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.Y
	list.ScrollBarThickness, list.ScrollBarImageColor3 = 8, GOLD
	list.Parent = page
	local entries = {}
	for rank, kind in ipairs(Rules.LIST) do
		local has = if kind.pass then Perks.has(kind.pass) else (data.zoo[kind.id] or 0) > 0
		local coats = 0
		for _, coat in ipairs(Rules.COATS) do
			local code = Rules.code(kind.id, coat.id)
			if data.zoo[code] then
				coats += 1
				table.insert(entries, { code = code, kind = kind, count = data.zoo[code], order = rank + 0.1 * coats - 100 })
			end
		end
		table.insert(entries, { code = kind.id, kind = kind, count = if kind.pass then nil else data.zoo[kind.id], has = has, order = rank - (if has then 100 else 0) })
	end
	table.sort(entries, function(a, b)
		return a.order < b.order
	end)
	for i, entry in ipairs(entries) do
		local kind = entry.kind
		local owned = entry.count ~= nil or entry.has
		local tier = Rarity.TIER[kind.tier]
		local x, y = (i - 1) % 5 * 186 + 4, (i - 1) // 5 * 212 + 4
		local c = card(list, "Pet_" .. entry.code, x, y, 176, 202, if owned then tier.color:Lerp(Color3.fromRGB(60, 44, 70), 0.45) else TILE)
		local stage = if kind.pass then 3 elseif entry.count then Rules.stage(entry.count) else 3
		local view, step = Critter.picture(entry.code, UDim2.fromOffset(150, 122), 0.4 + 0.6 * Rules.SCALE[stage], not owned)
		view.Position = UDim2.fromOffset(13, 2)
		view.Parent = c
		local born = 0
		table.insert(steps, function(t, dt)
			-- (a shape only moves until its models have loaded)
			born += dt
			if owned or born < 4 then
				step(t, dt)
			end
		end)
		words(c, if owned then Rules.title(entry.code) else "???", 14, if owned then LIGHT else tier.color, 2, 124, 172, 18)
		words(c, if owned and not kind.pass then Text.get("critter.stage", { tier = tier.name, stage = Rules.STAGES[stage] }) else tier.name, 12, tier.color, 2, 143, 172, 16)
		local note
		if not owned then
			note = if kind.pass then Text.get("critter.special") else Text.get("critter.inEgg")
		elseif kind.pass then
			note = ""
		else
			local need = Rules.GROW[stage + 1]
			note = if need then Text.get("critter.grow", { n = entry.count, need = need }) else Text.get("critter.count", { n = entry.count })
		end
		local along = table.find(data.follow, entry.code) ~= nil
		if owned then
			words(c, note, 11, LIGHT, 2, 159, 172, 14)
			local strip = Instance.new("TextLabel")
			strip.BackgroundColor3 = if along then GREEN else GOLD
			strip.BorderSizePixel = 0
			strip.Position, strip.Size = UDim2.fromOffset(18, 175), UDim2.fromOffset(140, 22)
			strip.Font, strip.TextSize, strip.TextColor3 = Enum.Font.Arcade, 12, DARK
			strip.Text = Text.get(if along then "critter.along" else "critter.come")
			round(strip, 6)
			strip.Parent = c
			if along then
				edge(c, GREEN, 3)
			end
			c.Activated:Connect(function()
				Feel.play("ui")
				Followers.send("critterFollow", { code = entry.code })
			end)
		else
			words(c, note, 12, LIGHT, 2, 168, 172, 16)
		end
	end
	words(page, Text.get(if data.limit > 1 then "critter.limitPlus" else "critter.limit", { n = data.limit }), 14, GOLD, 0, 452, 940, 18)
end

function pages.special(page)
	local w = 225
	local n = 0
	for _, info in ipairs(Robux.PASSES) do
		if info.page ~= "critters" then
			continue
		end
		local c = card(page, "Pass_" .. info.id, n * (w + 13), 0, w, 470, hex(info.color))
		n += 1
		edge(c, GOLD, 2)
		local id = string.match(info.id, "^pet_(%a+)$")
		if id then
			local view, step, pet = Critter.picture(id, UDim2.fromOffset(w - 10, 200), 1)
			view.Position = UDim2.fromOffset(5, 6)
			view.Parent = c
			local offset = n * 1.3
			table.insert(steps, function(t, dt)
				if (t + offset) % 5 < dt then
					pet.trickAt = os.clock() -- (shows off its trick now and then)
				end
				step(t, dt)
			end)
		else
			for i, small in ipairs({ "fox", "owl", "jelly", "axo" }) do
				local view, step = Critter.picture(small, UDim2.fromOffset(104, 98), 0.9)
				view.Position = UDim2.fromOffset(8 + (i - 1) % 2 * 106, 6 + (i - 1) // 2 * 98)
				view.Parent = c
				table.insert(steps, step)
			end
		end
		words(c, info.name, 20, GOLD, 4, 210, w - 8, 24)
		words(c, info.short, 13, LIGHT, 8, 236, w - 16, 34)
		for i, text in ipairs(info.lines) do
			words(c, "+ " .. text, 13, LIGHT, 12, 244 + i * 34, w - 22, 32, true)
		end
		local tried = Perks.state.trying[info.id] == true
		local price = Perks.price(info.id)
		local have = Perks.has(info.id) and not tried
		button(c, "Buy", if have then Text.get("robux.have") elseif price then Text.get("robux.buy", { n = price }) else Text.get("robux.soonShort"), 14, 384, w - 28, 40, price ~= nil and not have, function()
			if not have then
				Perks.buy(info.id)
			end
		end)
		if Perks.state.founder and not have then
			local b = button(c, "Try", Text.get(if tried then "robux.tryStop" else "robux.try"), 14, 430, w - 28, 30, false, function()
				Followers.send("robuxTry", { id = info.id })
			end)
			b.TextSize = 12
			b.AutoButtonColor = true
		elseif have and id then
			local along = table.find(data.follow, id) ~= nil
			local b = button(c, "Follow", Text.get(if along then "critter.along" else "critter.come"), 14, 430, w - 28, 30, true, function()
				Followers.send("critterFollow", { code = id })
			end)
			b.TextSize = 13
		end
	end
end

----------------------------------------------------------------------------
-- The window
----------------------------------------------------------------------------

function Shop.close()
	if gui then
		gui:Destroy()
		gui, body = nil, nil
		steps = {}
	end
end

local function fill()
	local holder = body
	if not holder then
		return
	end
	local old = holder:FindFirstChild("List", true) :: ScrollingFrame?
	local kept = if old then old.CanvasPosition else nil
	holder:ClearAllChildren()
	steps = {}
	pages[tab](holder)
	local list = holder:FindFirstChild("List", true) :: ScrollingFrame?
	if list and kept then
		list.CanvasPosition = kept
	end
end

local function screenGui(name: string, order: number): (ScreenGui, TextButton)
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.DisplayOrder = order
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.new()
	back.BackgroundTransparency = 0.45
	back.AutoButtonColor = false
	back.Text = ""
	back.Parent = g
	Fit.attach(g)
	return g, back
end

function Shop.show(which: string?)
	Shop.close()
	tab = which or tab
	local g, back = screenGui("HabloxCritters", 60)
	back.Activated:Connect(Shop.close)
	local c = Instance.new("TextButton")
	c.Name = "Window"
	c.Text = ""
	c.AutoButtonColor = false
	c.AnchorPoint, c.Position, c.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(W, H)
	c.BackgroundColor3 = DARK
	c.BorderSizePixel = 0
	round(c, 14)
	edge(c, GOLD, 3)
	local room = Instance.new("UIScale")
	room.Parent = c
	local function fit()
		local size = g.AbsoluteSize / math.max(Fit.scale(), 0.01)
		room.Scale = math.min(1.1, (size.X - 16) / W, (size.Y - 16) / H)
	end
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	c.Parent = back
	local tabs = {}
	for i, id in ipairs({ "eggs", "mine", "special" }) do
		tabs[id] = button(c, "Tab_" .. id, Text.get("critter.tab." .. id), 20 + (i - 1) * 226, 18, 216, 42, false, function()
			tab = id
			for name, b in pairs(tabs) do
				b.BackgroundColor3 = if name == id then GOLD else TILE
				b.TextColor3 = if name == id then DARK else LIGHT
			end
			fill()
		end)
		if id == tab then
			tabs[id].BackgroundColor3, tabs[id].TextColor3 = GOLD, DARK
		end
	end
	local purse = words(c, "", 18, LIGHT, 700, 18, 200, 42)
	purse.Name = "Purse"
	purse.TextXAlignment = Enum.TextXAlignment.Right
	button(c, "Close", "X", W - 58, 18, 42, 42, false, Shop.close)
	local holder = Instance.new("Frame")
	holder.Name = "Page"
	holder.BackgroundTransparency = 1
	holder.Position, holder.Size = UDim2.fromOffset(20, 78), UDim2.fromOffset(W - 40, H - 92)
	holder.Parent = c
	gui, body = g, holder
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	fit()
	fill()
	Followers.send("critters")
	local last = os.clock()
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function(dt)
		if gui ~= g then
			link:Disconnect()
			return
		end
		last += dt
		purse.Text = Text.get("critter.purse", { n = number(monies()) })
		for _, step in ipairs(steps) do
			step(last, dt)
		end
	end)
end

----------------------------------------------------------------------------
-- Hatching
----------------------------------------------------------------------------

local scene: ScreenGui? = nil
local function hatched(got: any)
	waiting = 0
	local egg = Rules.EGG[got.egg]
	local kind, coat = Rules.parse(got.code)
	if not egg or not kind then
		return
	end
	if scene then
		scene:Destroy()
	end
	local tier = Rarity.TIER[kind.tier]
	local color = if coat then hex(Rules.COAT[coat].color) else tier.color
	local g, back = screenGui("HabloxHatch", 75)
	scene = g
	if gui then
		gui.Enabled = false -- (nothing behind it to distract)
	end
	back.BackgroundTransparency = 0.18
	back.BackgroundColor3 = Color3.fromRGB(20, 12, 30)
	local middle = Instance.new("Frame")
	middle.BackgroundTransparency = 1
	middle.AnchorPoint, middle.Position, middle.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.46), UDim2.fromOffset(420, 420)
	middle.Parent = back
	local rays = Instance.new("Frame")
	rays.BackgroundTransparency = 1
	rays.AnchorPoint, rays.Position, rays.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	rays.Visible = false
	rays.Parent = middle
	for i = 1, 7 do
		local ray = Instance.new("Frame")
		ray.AnchorPoint, ray.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		ray.Size = UDim2.fromOffset(900, 42)
		ray.Rotation = i * 180 / 7
		ray.BackgroundColor3, ray.BorderSizePixel = color, 0
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) })
		fade.Parent = ray
		ray.Parent = rays
	end
	local view, turn = eggPicture(egg, UDim2.fromScale(1, 1))
	view.AnchorPoint, view.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	view.ZIndex = 3
	view.Parent = middle
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local started, opened, step = os.clock(), 0, nil :: any
	local knocks = 0
	local long = if Rarity.RANK[kind.tier] >= Rarity.RANK.epic or coat then 2.9 else 2.1

	local function open()
		if opened > 0 then
			return
		end
		opened = os.clock()
		Feel.play(if Rarity.RANK[kind.tier] >= Rarity.RANK.epic or coat then "rare" else "place")
		view:Destroy()
		rays.Visible = true
		-- Bits of shell fly off.
		for i = 1, 22 do
			local bit = Instance.new("Frame")
			bit.AnchorPoint, bit.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			bit.Size = UDim2.fromOffset(math.random(10, 26), math.random(10, 26))
			bit.BackgroundColor3 = hex(if i % 3 == 0 then egg.deco else egg.shell)
			bit.BorderSizePixel = 0
			bit.Rotation = math.random(0, 90)
			bit.ZIndex = 5
			bit.Parent = middle
			local a, r = math.random() * 2 * math.pi, 180 + math.random() * 240
			TweenService:Create(bit, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r + 60), Rotation = math.random(-400, 400), BackgroundTransparency = 1,
			}):Play()
		end
		local pic, move, pet = Critter.picture(got.code, UDim2.fromScale(1, 1), 1)
		pic.AnchorPoint, pic.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		pic.ZIndex = 4
		local grow = Instance.new("UIScale")
		grow.Scale = 0.2
		grow.Parent = pic
		pic.Parent = middle
		TweenService:Create(grow, TweenInfo.new(0.55, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		pet.trickAt = os.clock() + 0.25
		step = move
		local base = Instance.new("Frame")
		base.Name = "Words"
		base.BackgroundTransparency = 1
		base.AnchorPoint, base.Position, base.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.46, 190), UDim2.fromOffset(640, 190)
		base.ZIndex = 6
		base.Parent = back
		words(base, Rules.title(got.code), 34, color, 0, 0, 640, 38)
		words(base, tier.name, 18, tier.color, 0, 38, 640, 22)
		local news = if got.fresh then Text.get("critter.new")
			elseif got.grew then Text.get("critter.grew", { stage = Rules.STAGES[got.stage] })
			elseif Rules.GROW[got.stage + 1] then Text.get("critter.grow", { n = got.count, need = Rules.GROW[got.stage + 1] })
			else Text.get("critter.count", { n = got.count })
		words(base, news, 18, if got.fresh or got.grew then GREEN else LIGHT, 0, 62, 640, 22)
		words(base, kind.line, 14, LIGHT, 0, 86, 640, 18)
		local function leave()
			g:Destroy()
			if scene == g then
				scene = nil
			end
			if gui then
				gui.Enabled = true
			end
			fill()
		end
		local along = table.find(data.follow, got.code) ~= nil
		button(base, "Follow", Text.get(if along then "critter.along" else "critter.come"), 20, 116, 190, 46, not along, function()
			if not along then
				Followers.send("critterFollow", { code = got.code })
			end
			leave()
			Shop.close()
		end)
		local rich = monies() >= egg.price
		button(base, "Again", if rich then Text.get("critter.again", { n = number(egg.price) }) else Text.get("critter.short", { n = number(egg.price - monies()) }), 225, 116, 190, 46, rich, function()
			if rich then
				leave()
				hatch(egg.id)
			end
		end)
		button(base, "Done", Text.get("critter.done"), 430, 116, 190, 46, false, leave)
	end
	back.Activated:Connect(function()
		if os.clock() - started > 0.5 then
			open() -- (no need to wait for it)
		end
	end)
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function(dt)
		if not g.Parent then
			link:Disconnect()
			return
		end
		local t = os.clock() - started
		if opened == 0 then
			-- Three knocks from the inside, each one stronger.
			local n = math.floor(t / (long / 3))
			local f = (t % (long / 3)) / (long / 3)
			if n ~= knocks and n < 3 then
				knocks = n
				Feel.play("click")
			end
			turn(0.5 + t * 0.3, math.sin(f * 40) * (1 - f) * (0.12 + 0.12 * n))
			if t > long then
				open()
			end
		else
			rays.Rotation += dt * 14
			step(t, dt)
		end
	end)
end

----------------------------------------------------------------------------

function Shop.toggle()
	if gui then
		Shop.close()
	else
		Shop.show("eggs")
	end
end

-- The button in the menu: an egg, with a mark while the first one is free.
Shop.onFree = (function(_free: boolean) end) :: (boolean) -> ()
function Shop.badge(b: any)
	b.Name = "critters"
	local picture = b:FindFirstChild("Icon", true)
	if picture then
		picture.ImageTransparency = 1
	end
	local egg = require(script.Parent.Glyphs).make("egg", 1)
	egg.Position = UDim2.new(0.5, 0, 0.5, -7)
	egg.Parent = b
	local mark = words(b, Text.get("critter.badge"), 11, DARK, 44, 0, 36, 15)
	mark.BackgroundTransparency, mark.BackgroundColor3 = 0, GOLD
	mark.Visible = false
	round(mark, 5)
	Shop.onFree = function(free)
		mark.Visible = free
	end
end

function Shop.install(handlers: any, send: (string, any?) -> (), money: () -> number)
	Followers.send = send
	monies = money
	function handlers.critters(new: any)
		data = new
		Shop.onFree(new.free == true)
		if gui and not scene then
			fill()
		end
	end
	handlers.hatched = hatched
	function handlers.critterTrick(news: any)
		Followers.trick(news.userId, news.slot)
	end
	Perks.watch(function()
		if gui and tab ~= "eggs" then
			fill()
		end
	end)
	send("critters")
end

return Shop
