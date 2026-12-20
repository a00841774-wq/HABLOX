-- The Hotel Passport on this screen (shared/Passport): a small card that says
-- what to do on this floor, the passport itself with its seven stamps, and
-- the moment a new stamp comes down.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Pages = require(Shared.Passport)
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local Fit = require(script.Parent.Fit)
local Feel = require(script.Parent.Feel)
local Glyphs = require(script.Parent.Glyphs)
local Hud = require(script.Parent.Hud)

local Passport = {}

-- Something else fills the screen (a game, the telescope): stamps wait.
Passport.busy = function(): boolean
	return false
end

local PAPER, PAPER_DARK, INK = Color3.fromRGB(246, 234, 206), Color3.fromRGB(222, 203, 164), Color3.fromRGB(74, 46, 40)
local COVER, PANEL = Color3.fromRGB(122, 34, 46), Color3.fromRGB(38, 29, 31)
local LIGHT, ACCENT = Color3.fromRGB(240, 232, 214), Color3.fromRGB(255, 196, 61)

local done: { [string]: boolean } = {}
local known = false -- the server has told us
local roomId = ""
local quiet = false -- the first guide is still showing the way
local opened = false -- the passport was opened with a click
local showing = 0 -- counts the stamps coming down, so an old one can't close a new one

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxPassport"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 8
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function hex(n: number): Color3
	return Color3.fromRGB((n // 65536) % 256, (n // 256) % 256, n % 256)
end

local function round(o: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function edge(o: Instance, color: Color3, thick: number, see: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency = color, thick, see
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

local function words(parent: Instance, text: string, size: number, color: Color3, x: number, y: number, w: number, h: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, size, color, text
	t.TextWrapped = true
	t.Parent = parent
	return t
end

-- One round stamp, or the empty place for it.
local function stampOf(page: Pages.Page, size: number, inked: boolean): Frame
	local s = Instance.new("Frame")
	s.Name = "Stamp_" .. page.key
	s.AnchorPoint = Vector2.new(0.5, 0.5)
	s.Size = UDim2.fromOffset(size, size)
	s.BackgroundColor3 = if inked then hex(page.color) else PAPER_DARK
	s.BackgroundTransparency = if inked then 0 else 0.45
	s.BorderSizePixel = 0
	round(s, size)
	edge(s, if inked then INK else Color3.fromRGB(176, 150, 112), if inked then 3 else 2, if inked then 0 else 0.3)
	local art = Glyphs.make("pass_" .. page.key, 1)
	art.Parent = s
	local scale = Instance.new("UIScale")
	scale.Scale = size / 46
	scale.Parent = art
	if not inked then
		-- (just the shadow of the picture until it is earned)
		for _, dot in ipairs(art:GetChildren()) do
			if dot:IsA("Frame") then
				dot.BackgroundColor3 = Color3.fromRGB(176, 150, 112)
				dot.BackgroundTransparency = 0.35
			end
		end
	end
	return s
end

----------------------------------------------------------------------------
-- The passport: seven places for stamps, and the prize
----------------------------------------------------------------------------

local W, H, CELL = 640, 330, 148
local book: Frame? = nil
local spots: { [string]: Frame } = {}

local function closeBook()
	opened = false
	if book then
		local old = book
		book = nil
		local scale = old:FindFirstChildOfClass("UIScale")
		if scale then
			TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 }):Play()
		end
		task.delay(0.18, function()
			old:Destroy()
		end)
	end
end

local function showBook(without: string?)
	if book then
		book:Destroy()
	end
	local b = Instance.new("Frame")
	b.Name = "Book"
	b.Active = true
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, 0.45)
	b.Size = UDim2.fromOffset(W + 20, H + 20)
	b.BackgroundColor3 = COVER
	b.BorderSizePixel = 0
	round(b, 18)
	edge(b, ACCENT, 2, 0.2)
	local paper = Instance.new("Frame")
	paper.Name = "Paper"
	paper.Position, paper.Size = UDim2.fromOffset(10, 10), UDim2.fromOffset(W, H)
	paper.BackgroundColor3 = PAPER
	paper.BorderSizePixel = 0
	round(paper, 10)
	paper.Parent = b
	words(paper, Text.get("pass.title"), 26, INK, 0, 10, W, 28)
	words(paper, Text.get("pass.help", { m = Pages.MONIES }), 13, INK, 50, 38, W - 100, 32)
	spots = {}
	for i, page in ipairs(Pages.PAGES) do
		-- four on top, three and the prize below
		local x, y = 16 + CELL * ((i - 1) % 4) + 8, 80 + 124 * ((i - 1) // 4)
		local spot = Instance.new("Frame")
		spot.Name = page.key
		spot.BackgroundTransparency = 1
		spot.Position, spot.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(CELL, 116)
		spot.Parent = paper
		spots[page.key] = spot
		local inked = done[page.key] == true and page.key ~= without
		local stamp = stampOf(page, 62, inked)
		stamp.Position = UDim2.fromOffset(CELL / 2, 34)
		stamp.Rotation = if inked then (i * 37) % 17 - 8 else 0
		stamp.Parent = spot
		words(spot, Text.get("room." .. page.key), 14, INK, 0, 68, CELL, 16)
		local how = words(spot, Text.get("pass.do." .. page.key), 11, INK, 6, 84, CELL - 12, 26)
		how.TextTransparency = 0.25
		how.TextYAlignment = Enum.TextYAlignment.Top
	end
	local prize = Instance.new("Frame")
	prize.Name = "Prize"
	prize.BackgroundColor3 = PANEL
	prize.BorderSizePixel = 0
	prize.Position, prize.Size = UDim2.fromOffset(16 + CELL * 3 + 16, 204), UDim2.fromOffset(CELL - 16, 112)
	round(prize, 10)
	edge(prize, ACCENT, 2, 0)
	prize.Parent = paper
	local picture = (Hud :: any).kit.preview(Pages.PRIZE, 78)
	picture.Position, picture.Size = UDim2.fromOffset(0, 2), UDim2.new(1, 0, 0, 78)
	picture.Parent = prize
	words(prize, Text.get("pass.prize", { name = Furniture.defs[Pages.PRIZE].name }), 11, ACCENT, 4, 80, CELL - 24, 28)
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position, close.Size = UDim2.new(1, -16, 0, 16), UDim2.fromOffset(30, 30)
	close.BackgroundColor3, close.TextColor3 = COVER, LIGHT
	close.BorderSizePixel = 0
	close.Font, close.TextSize, close.Text = Enum.Font.Arcade, 16, "X"
	round(close, 8)
	close.Activated:Connect(function()
		Feel.play("ui")
		showing += 1
		closeBook()
	end)
	close.Parent = b
	local scale = Instance.new("UIScale")
	scale.Scale = 0.7
	scale.Parent = b
	b.Parent = gui
	book = b
	TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

function Passport.open()
	Feel.play("ui")
	if book then
		showing += 1
		closeBook()
	else
		opened = true
		showBook()
	end
end

----------------------------------------------------------------------------
-- The card, bottom left over the room's name
----------------------------------------------------------------------------

local card = Instance.new("TextButton")
card.Name = "Card"
card.Text = ""
card.AutoButtonColor = false
card.AnchorPoint = Vector2.new(0, 1)
card.Position = UDim2.new(0, 8, 1, -70)
card.Size = UDim2.fromOffset(268, 58)
card.BackgroundColor3 = PANEL
card.BackgroundTransparency = 0.1
card.BorderSizePixel = 0
card.Visible = false
round(card, 12)
edge(card, Color3.fromRGB(255, 226, 180), 1, 0.8)
-- On its own layer under the menus, so the store and the windows cover it.
local under = Instance.new("ScreenGui")
under.Name = "HabloxPassportCard"
under.ResetOnSpawn = false
under.IgnoreGuiInset = true
under.DisplayOrder = -1
Fit.attach(under)
under.Parent = gui.Parent
card.Parent = under
card.MouseEnter:Connect(function()
	card.BackgroundColor3 = Color3.fromRGB(58, 44, 46)
end)
card.MouseLeave:Connect(function()
	card.BackgroundColor3 = PANEL
end)
card.Activated:Connect(function()
	Passport.open()
end)
local art = Instance.new("Frame")
art.BackgroundTransparency = 1
art.Position, art.Size = UDim2.fromOffset(8, 8), UDim2.fromOffset(42, 42)
art.Parent = card
local head = words(card, "", 14, ACCENT, 58, 8, 202, 16)
head.TextXAlignment = Enum.TextXAlignment.Left
local line = words(card, "", 13, LIGHT, 58, 25, 202, 28)
line.TextXAlignment, line.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top

local function paint()
	local venue = Venues.get(roomId)
	local page = venue and Pages.page(venue.key)
	local n = Pages.count(done)
	local at: Pages.Page? = nil
	if known and not quiet and n < #Pages.PAGES then
		if page then
			at = if done[page.key] then nil else page
		elseif roomId == "lobby" then
			for _, p in ipairs(Pages.PAGES) do
				if not done[p.key] then
					at = p -- (the next floor up)
					break
				end
			end
		end
	end
	card.Visible = at ~= nil
	if at then
		head.Text = Text.get("pass.card", { n = n })
		line.Text = if page then Text.get("pass.do." .. at.key) else Text.get("pass.lobby")
		art:ClearAllChildren()
		local stamp = stampOf(at, 40, true)
		stamp.Position = UDim2.fromScale(0.5, 0.5)
		stamp.Parent = art
	end
end

----------------------------------------------------------------------------
-- A new stamp
----------------------------------------------------------------------------

local function comeDown(key: string, monies: number, prize: string?)
	showing += 1
	local run = showing
	for _ = 1, 600 do
		if not Passport.busy() then
			break
		end
		task.wait(0.2)
	end
	if run ~= showing then
		return
	end
	showBook(key)
	task.wait(0.55)
	local spot, page = spots[key], Pages.page(key)
	if run ~= showing or not book or not spot or not page then
		return
	end
	local old = spot:FindFirstChild("Stamp_" .. key)
	local stamp = stampOf(page, 62, true)
	stamp.Position = UDim2.fromOffset(CELL / 2, 34)
	stamp.Rotation = -38
	stamp.ZIndex = 5
	local scale = Instance.new("UIScale")
	scale.Scale = 3.2
	scale.Parent = stamp
	stamp.Parent = spot
	TweenService:Create(stamp, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Rotation = -7 }):Play()
	local fall = TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 })
	fall:Play()
	fall.Completed:Wait()
	if old then
		old:Destroy()
	end
	Feel.play("place", nil, 0.75)
	-- The book jumps, and a ring of ink runs out from the stamp.
	if book then
		local at = UDim2.fromScale(0.5, 0.45)
		book.Position = at + UDim2.fromOffset(0, 9)
		TweenService:Create(book, TweenInfo.new(0.35, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Position = at }):Play()
	end
	local splash = Instance.new("Frame")
	splash.AnchorPoint = Vector2.new(0.5, 0.5)
	splash.Position, splash.Size = stamp.Position, UDim2.fromOffset(62, 62)
	splash.BackgroundTransparency = 1
	round(splash, 200)
	local stroke = edge(splash, hex(page.color), 6, 0)
	splash.Parent = spot
	TweenService:Create(splash, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(150, 150) }):Play()
	TweenService:Create(stroke, TweenInfo.new(0.5), { Transparency = 1, Thickness = 1 }):Play()
	task.wait(0.15)
	Hud.toast(Text.get("pass.stamped", { name = Text.get("room." .. key) }) .. "  " .. Text.get("pass.paid", { m = monies, n = Pages.count(done) }))
	task.wait(if prize then 1.4 else 2)
	if run == showing then
		closeBook()
	end
	if prize then
		Hud.celebrate(Text.get("pass.full"), Text.get("pass.fullSub"))
		Feel.play("rare")
		task.wait(1.2)
		Hud.showReveal(prize, true)
	end
end

function Passport.update(data: any)
	done = data.done or {}
	known = true
	paint()
	if data.got then
		task.spawn(comeDown, data.got, data.monies, data.prize)
	end
end

-- Is that floor's page stamped? (For the elevator's buttons.)
function Passport.has(key: string): boolean
	return done[key] == true
end

function Passport.count(): number
	return Pages.count(done)
end

function Passport.setRoom(id: string)
	if id ~= roomId then
		roomId = id
		if opened then
			closeBook()
		end
	end
	paint()
end

function Passport.setQuiet(on: boolean)
	quiet = on
	paint()
end

function Passport.setShown(on: boolean)
	gui.Enabled = on
	under.Enabled = on
end

return Passport
