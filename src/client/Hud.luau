-- The on-screen controls. They hug the edges so the room stays the star: a
-- menu strip on the left, a small dock at the bottom, the wallet top right,
-- the room's name bottom left, and little windows that open when needed.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local IsoRaster = require(Shared.IsoRaster)
local World3D = require(Shared.World3D)
local PixelSprite = require(script.Parent.PixelSprite)
local Text = require(Shared.Text)
local Config = require(Shared.Config)
local Rarity = require(Shared.Rarity)
local Sets = require(Shared.Sets)
local OpenHouse = require(Shared.OpenHouse)
local Theme = require(Shared.Theme)
local Fit = require(script.Parent.Fit)
local Reel = require(script.Parent.Reel)
local Glyphs = require(script.Parent.Glyphs)
local Feel = require(script.Parent.Feel)
local Tasks = require(Shared.Tasks)
local Levels = require(Shared.Levels)
local Pricing = require(Shared.Pricing)
local Suites = require(Shared.Suites)
local Access = require(Shared.Access)
local Assets = require(Shared.Assets)
local IconSheet = require(Shared.IconSheet)
local Styles = require(script.Parent.Styles)
local Polish = require(Shared.Polish)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")

local Hud = {}

local DARK = Color3.fromRGB(32, 24, 26)
local PANEL = Color3.fromRGB(38, 29, 31)
local TILE = Color3.fromRGB(72, 56, 56)
local LIGHT = Color3.fromRGB(240, 232, 214)
local ACCENT = Color3.fromRGB(255, 196, 61)
local BAR_HEIGHT = 78
local GLASS = 0.14 -- how see-through the dark panels are

local callbacks
local selectionPanel: Frame
local putAwayButton: TextButton
local selectionTitle: TextLabel
local selectionStyle: TextLabel
local nudgeRow: Frame
local openStoreTab = function(_id: string) end -- filled in when the store is built
local tintRow: Frame
local tintDots: { [number]: TextButton } = {}
local editButton: any
local emoteTray: Frame
local sayTray: Frame
local sayBox: TextBox
local inMySuite = false
local homeButton: GuiButton? = nil
local editOnly: { GuiObject } = {} -- shown while editing the room
local playOnly: { GuiObject } = {} -- hidden while editing the room
local rotateButton: TextButton
local playerPanel: Frame
local lastCrate = "wood" -- the crate picked in the store
local muteButton: TextButton
local reportPanel: Frame
local reportRoom = false -- the report is about the lounge, not a person
local flagButton: TextButton
local reportTitle: TextLabel
local reportPlayer: Player? = nil
local bugPanel: Frame
local mutedIds: { [number]: boolean } = {}
local playerTitle: TextLabel
local shownPlayer: Player? = nil
local roomLabel: TextLabel
local roomsPanel: Frame
local roomsList: ScrollingFrame
local suitePanel: Frame
local suiteBody: Frame
local suiteData: any = nil
local roomDetail: TextLabel
local purses: { [string]: any } = {} -- the Monies and Habloxs counters
local testButton: GuiObject
local bellPanel: Frame
local bells: { any } = {} -- visitors waiting at our door, first come first served
local ownerButtons: { GuiObject } = {} -- in the player menu, only in our own suite
local placingPanel: Frame
local revealQueue: { { code: string, crate: string? } } = {}
local sellButton: TextButton
local sellCode: string? = nil
local sellAsked = 0
local doorPanel: Frame
local doorHelp: TextLabel
local doorTitle: TextLabel
local doorBuy: TextButton
local founderPanel: Frame
local guidePanel: Frame
local gamePanel: Frame? = nil
local guideText: TextLabel
local guideDots: TextLabel
local guideGlow: UIStroke? = nil
local levelChip: TextLabel
local taskBadge: TextLabel
local levelMode = "level" -- which half of the level panel shows: "tasks" or "level"
local firstHint: (id: string) -> ()
local levelBar: Frame
local levelPanel: Frame
local todayNow: any = nil -- today's tasks, the row of days, my likes
local likeButton: TextButton
local cosyRow: Frame
local cosyHint: TextLabel
local cosyStars: { Frame } = {}
local collectionPanel: Frame
local newsPanel: Frame
local givePanel: Frame
local givePlayer: Player? = nil
local bookButton: TextButton
local bookPanel: Frame
local awayPanel: Frame
local levelNow = { level = 1, into = 0, need = 100 }
local paintLevel: () -> ()
local owned: { [string]: number } = {} -- pieces in the bag, by type
local paintOwned = function() end
local purseNow = { monies = math.huge, habloxs = math.huge }
local onPurse: { () -> () } = {} -- store pages that repaint when your money changes
-- A buy button that says how much is missing, in grey, when something is too dear.
local function payable(b: TextButton, kind: string, price: number, words: string)
	local short = price - purseNow[kind]
	b.Text = if short > 0 then Text.get(if kind == "habloxs" then "store.shortH" else "store.short", { n = short }) else words
	b.BackgroundColor3 = if short > 0 then LIGHT else ACCENT
	b.BackgroundTransparency = if short > 0 then 0.35 else 0
end
-- ...and its price on the card, in red.
local function tintPrice(card: Instance, kind: string, price: number)
	local label = card:FindFirstChild("Price", true)
	if label and label:IsA("TextLabel") then
		label.TextColor3 = if price > purseNow[kind] then Color3.fromRGB(255, 130, 110) else LIGHT
	end
end
local doorInfo: { price: number?, have: number, saved: number } = { price = nil, have = 0, saved = 0 }
local paintDoorCard = function() end
local phoneBadge: TextLabel
local phoneButton: GuiObject
-- Features the founder has switched off for now (name -> true). The server
-- already refuses them; this only hides their buttons. See Hud.setSwitches.
local switchedOff: { [string]: boolean } = {}
local repaintStore = function() end -- filled in when the store is built
-- Which switch hides which store tab (styles use their own action, not "buy").
local TAB_SWITCH: { [string]: string } = { items = "shop", crates = "crates" }
local shopPanel: Frame
local storeAmounts: { [string]: TextLabel } = {}
local storeBlur: BlurEffect? = nil
local revealPanel: Frame
local roomsTitle: TextLabel
local goalsRow: Frame
local revealRolling = false -- a crate's strip is rolling right now
local founderFinish: string? = nil
local placingLabel: TextLabel
local toastLabel: TextLabel
local toastToken = 0
local screen: ScreenGui
local liftPanel: Frame? = nil

-- 12345 -> "12,345"
local function grouped(amount: number): string
	local digits = tostring(math.floor(amount + 0.5))
	return string.reverse((string.gsub(string.gsub(string.reverse(digits), "(%d%d%d)", "%1,"), ",$", "")))
end

local function tween(object: Instance, seconds: number, goal: any, style: Enum.EasingStyle?)
	TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function outline(parent: GuiObject, color: Color3, thickness: number, transparency: number)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

local function pad(parent: GuiObject, x: number, y: number)
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, x), UDim.new(0, x)
	p.PaddingTop, p.PaddingBottom = UDim.new(0, y), UDim.new(0, y)
	p.Parent = parent
end

-- One small family of sounds for everything you can press.
local function uiSound(kind: string)
	if not screen then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = if kind == "hover" then "rbxasset://sounds/switch.wav" else "rbxasset://sounds/clickfast.wav"
	sound.Volume = if kind == "hover" then 0.05 else 0.22
	sound.PlaybackSpeed = if kind == "hover" then 1.9 else 1.15
	sound.Parent = screen
	sound:Play()
	Debris:AddItem(sound, 1)
end

-- Buttons a key can press: the key, and what pressing does.
local clicks: { [GuiButton]: () -> () } = {}
local keys: { [Enum.KeyCode]: GuiButton } = {}

-- Grows a little under the mouse, squashes when pressed, springs back.
local function springy(b: GuiButton, grow: number, target: GuiObject?)
	local scale = Instance.new("UIScale")
	scale.Parent = target or b
	b.MouseEnter:Connect(function()
		uiSound("hover")
		tween(scale, 0.25, { Scale = grow }, Enum.EasingStyle.Back)
	end)
	b.Activated:Connect(function()
		uiSound("press")
	end)
	b.MouseLeave:Connect(function()
		tween(scale, 0.18, { Scale = 1 })
	end)
	b.MouseButton1Down:Connect(function()
		tween(scale, 0.07, { Scale = 0.86 })
	end)
	b.MouseButton1Up:Connect(function()
		tween(scale, 0.35, { Scale = grow }, Enum.EasingStyle.Back)
	end)
end

local function makeButton(text: string, width: number): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BackgroundColor3 = LIGHT
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(width, 30)
	b.Font = Enum.Font.Arcade
	b.TextSize = 16
	b.TextColor3 = DARK
	b.Text = text
	round(b, 8)
	springy(b, 1.05)
	return b
end

local function makeIcon(name: string, size: number): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Name = "Icon"
	image.BackgroundTransparency = 1
	image.Image = Assets.icons
	image.ImageRectOffset = IconSheet[name]
	image.ImageRectSize = Vector2.new(64, 64)
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	image.Size = UDim2.fromOffset(size, size)
	return image
end

----------------------------------------------------------------------------
-- Life: things that fly, float, burst and bounce, so every gain is felt.
----------------------------------------------------------------------------

local lastClick = Vector2.new(0, 0) -- where the player pressed last
local juiceLayer: Frame? = nil

local function layer(): Frame
	local l = juiceLayer
	if not l then
		l = Instance.new("Frame")
		l.Name = "Life"
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.ZIndex = 60
		l.Active = false
		Fit.raw(l)
		l.Parent = screen
		juiceLayer = l
	end
	return l
end

local function ding(id: string, volume: number, pitch: number)
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = pitch
	sound.Parent = screen
	sound:Play()
	Debris:AddItem(sound, 3)
end

-- A few coins (or gems) fly from one spot on the screen into a button.
local function flyTo(icon: string, count: number, from: Vector2, target: GuiObject)
	local goal = target.AbsolutePosition + target.AbsoluteSize / 2
	for i = 1, count do
		local coin = makeIcon(icon, 26)
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.fromOffset(from.X, from.Y)
		coin.ZIndex = 61
		coin.Parent = layer()
		local burst = from + Vector2.new(math.random(-60, 60), math.random(-70, 10))
		task.delay((i - 1) * 0.05, function()
			tween(coin, 0.22, { Position = UDim2.fromOffset(burst.X, burst.Y), Rotation = math.random(-40, 40) })
			task.wait(0.24)
			TweenService:Create(coin, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(goal.X, goal.Y), Size = UDim2.fromOffset(16, 16), Rotation = 0 }):Play()
			task.wait(0.42)
			coin:Destroy()
			ding("rbxasset://sounds/electronicpingshort.wav", 0.12, 1.5 + i * 0.08)
		end)
	end
end

-- "+120" drifts up from a spot and fades.
local function floatText(text: string, at: Vector2, color: Color3)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromOffset(at.X, at.Y)
	label.Size = UDim2.fromOffset(120, 22)
	label.Font = Enum.Font.Arcade
	label.TextSize = 20
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.3
	label.Text = text
	label.ZIndex = 62
	label.Parent = layer()
	tween(label, 1.1, { Position = UDim2.fromOffset(at.X, at.Y + 34), TextTransparency = 1, TextStrokeTransparency = 1 })
	Debris:AddItem(label, 1.2)
end

-- Paper squares rain from a spot.
local CONFETTI = { Color3.fromRGB(255, 196, 92), Color3.fromRGB(240, 96, 110), Color3.fromRGB(110, 200, 255), Color3.fromRGB(130, 230, 150), Color3.fromRGB(200, 140, 255), Color3.fromRGB(255, 255, 255) }
local function confetti(at: Vector2, count: number)
	for _ = 1, count do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = CONFETTI[math.random(1, #CONFETTI)]
		bit.Size = UDim2.fromOffset(math.random(5, 9), math.random(5, 9))
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.Position = UDim2.fromOffset(at.X, at.Y)
		bit.Rotation = math.random(0, 360)
		bit.ZIndex = 61
		bit.Parent = layer()
		local angle, reach = math.rad(math.random(200, 340)), math.random(80, 260)
		local up = at + Vector2.new(math.cos(angle) * reach, math.sin(angle) * reach)
		local life = 0.9 + math.random() * 0.7
		tween(bit, 0.35, { Position = UDim2.fromOffset(up.X, up.Y), Rotation = bit.Rotation + math.random(-200, 200) })
		task.delay(0.35, function()
			TweenService:Create(bit, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(up.X + math.random(-40, 40), up.Y + 420), Rotation = bit.Rotation + math.random(-400, 400), BackgroundTransparency = 1 }):Play()
		end)
		Debris:AddItem(bit, life + 0.5)
	end
end

-- A big line across the middle for the best moments ("Level 6!").
local bannerNow: Frame? = nil
local function banner(text: string, small: string?)
	local at = layer().AbsoluteSize
	if bannerNow then
		bannerNow:Destroy() -- two levels at once: only the newest shows
	end
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.16)
	holder.Size = UDim2.fromOffset(700, 110)
	holder.ZIndex = 62
	holder.Parent = layer()
	bannerNow = holder
	local scale = Instance.new("UIScale")
	scale.Scale = 0.2
	scale.Parent = holder
	local big = Instance.new("TextLabel")
	big.BackgroundTransparency = 1
	big.Size = UDim2.new(1, 0, 0, 70)
	big.Font = Enum.Font.Arcade
	big.TextSize = 64
	big.TextColor3 = ACCENT
	big.TextStrokeTransparency = 0
	big.TextStrokeColor3 = Color3.fromRGB(40, 22, 16)
	big.Text = text
	big.ZIndex = 62
	big.Parent = holder
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromOffset(0, 72)
	sub.Size = UDim2.new(1, 0, 0, 30)
	sub.Font = Enum.Font.Arcade
	sub.TextSize = 24
	sub.TextColor3 = LIGHT
	sub.TextStrokeTransparency = 0.2
	sub.Text = small or ""
	sub.ZIndex = 62
	sub.Parent = holder
	tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	confetti(Vector2.new(at.X / 2, at.Y * 0.16), 70)
	ding("rbxasset://sounds/electronicpingshort.wav", 0.35, 0.8)
	task.delay(0.12, ding, "rbxasset://sounds/electronicpingshort.wav", 0.35, 1.0)
	task.delay(0.24, ding, "rbxasset://sounds/electronicpingshort.wav", 0.35, 1.2)
	task.delay(2.2, function()
		if not holder.Parent then
			return
		end
		tween(scale, 0.3, { Scale = 0.6 })
		tween(big, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
		tween(sub, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
	end)
	Debris:AddItem(holder, 2.6)
end

function Hud.celebrate(text: string, small: string?)
	banner(text, small)
end

-- The little name that shows next to the picture button under the mouse. One
-- label for all of them, outside the panels so it never stretches one.
local tipLabel: TextLabel? = nil
local tipOwner: GuiObject? = nil
local function hideTip(b: GuiObject)
	if tipOwner == b and tipLabel then
		tipOwner = nil
		tipLabel.Visible = false
	end
end
local function showTip(b: GuiObject, side: string)
	local label = tipLabel
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "Tip"
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.BackgroundColor3 = DARK
		label.BorderSizePixel = 0
		label.Font = Enum.Font.Arcade
		label.TextSize = 14
		label.TextColor3 = LIGHT
		label.ZIndex = 60
		pad(label, 8, 5)
		round(label, 6)
		label.Parent = screen
		tipLabel = label
	end
	local at = (b.AbsolutePosition - screen.AbsolutePosition) / Fit.scale()
	local size = b.AbsoluteSize / Fit.scale()
	label.Text = b:GetAttribute("Tip")
	label.AnchorPoint = if side == "right" then Vector2.new(0, 0.5) elseif side == "above" then Vector2.new(0.5, 1) else Vector2.new(1, 0)
	label.Position = if side == "right"
		then UDim2.fromOffset(at.X + size.X + 14, at.Y + size.Y / 2)
		elseif side == "above" then UDim2.fromOffset(at.X + size.X / 2, at.Y - 12)
		else UDim2.fromOffset(at.X + size.X, at.Y + size.Y + 12)
	label.Visible = true
	tipOwner = b
end

-- A chunky picture button. Its name pops up next to it under the mouse.
-- side = where the name goes: "right", "above" or "below".
local function iconButton(icon: string, tip: string, side: string, size: number, onClick: () -> ()): any
	local b = Instance.new("TextButton")
	b.Name = icon
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = TILE
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(size, size)
	round(b, 10)
	local image = makeIcon(icon, size - 12)
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.Parent = b
	b:SetAttribute("Tip", tip)
	springy(b, 1.14, image)
	b.MouseEnter:Connect(function()
		showTip(b, side)
		tween(b, 0.12, { BackgroundTransparency = 0.2 })
	end)
	b.MouseLeave:Connect(function()
		hideTip(b)
		tween(b, 0.2, { BackgroundTransparency = if b:GetAttribute("On") then 0.2 else 1 })
	end)
	b.Activated:Connect(function()
		hideTip(b) -- the name would sit on top of whatever just opened
		onClick()
	end)
	clicks[b] = onClick
	return b
end

-- Gives a picture button a key, and shows it in the button's name.
local function hotkey(b: GuiButton, key: Enum.KeyCode)
	keys[key] = b
	if not Text.touch() then
		b:SetAttribute("Tip", (b:GetAttribute("Tip") or "") .. "  [" .. key.Name .. "]")
	end
end

-- A key was pressed: presses its button, if that button is on screen.
function Hud.key(key: Enum.KeyCode): boolean
	local b = keys[key]
	local click = b and clicks[b]
	if b and click and b.Visible and b:IsDescendantOf(screen) then
		local ancestor = b.Parent
		while ancestor and ancestor ~= screen do
			if ancestor:IsA("GuiObject") and not ancestor.Visible then
				return false
			end
			ancestor = ancestor.Parent
		end
		uiSound("press")
		click()
		return true
	end
	return false
end

local function makeRow(parent: Instance, padding: number): UIListLayout
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, padding)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = parent
	return list
end

-- Dark glass with soft corners.
local function glass(name: string, parent: Instance): Frame
	local p = Instance.new("Frame")
	p.Name = name
	p.AutomaticSize = Enum.AutomaticSize.XY
	p.BackgroundColor3 = PANEL
	p.BackgroundTransparency = GLASS
	p.BorderSizePixel = 0
	p.ZIndex = 20
	p.Active = true -- clicks on it don't walk you around
	round(p, 12)
	outline(p, Color3.fromRGB(255, 226, 180), 1, 0.8)
	p.Parent = parent
	return p
end

-- A window that pops open (bottom right, unless it is moved).
-- Windows the player opens on purpose. Only one is ever on screen: opening
-- one puts the others away, so the room never fills up with panels.
local ONE_AT_A_TIME = { News = true, Collection = true, Give = true, Guestbook = true, Away = true, Player = true, Report = true, Bug = true, Suite = true, Founder = true, RoomBrowser = true, LevelRoad = true, Lift = true }
local windows: { Frame } = {}
local function closeWindows(except: Frame?)
	for _, other in ipairs(windows) do
		if other ~= except and other.Visible then
			other.Visible = false
		end
	end
end

-- The phone came out: the windows step aside for it.
Hud.setSeason = (function() end) :: (n: number?) -> () -- (filled in with the goals)

function Hud.clearWindows()
	closeWindows()
end

local function makePanel(name: string, gui: ScreenGui): Frame
	local p = glass(name, gui)
	if ONE_AT_A_TIME[name] then
		table.insert(windows, p)
	end
	p.AnchorPoint = Vector2.new(1, 1)
	p.Position = UDim2.new(1, -12, 1, -12)
	p.Visible = false
	p.BackgroundTransparency = 0.06
	pad(p, 14, 12)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = p
	local scale = Instance.new("UIScale")
	scale.Parent = p
	p:GetPropertyChangedSignal("Visible"):Connect(function()
		if p.Visible then
			if ONE_AT_A_TIME[name] then
				closeWindows(p)
				callbacks.onWindow() -- the phone goes back in the pocket
			end
			scale.Scale = 0.85
			tween(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	return p
end

local function makeTitle(parent: Instance): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Font = Enum.Font.Arcade
	t.TextSize = 18
	t.TextColor3 = ACCENT
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.LayoutOrder = 1
	t.Parent = parent
	return t
end

-- Writes a button's name under its picture, so nobody has to guess.
local function labelled(b: GuiObject, text: string, width: number)
	local size = b.Size.Y.Offset
	b.Size = UDim2.fromOffset(width, size + 14)
	local image = b:FindFirstChild("Icon")
	if image and image:IsA("GuiObject") then
		image.Position = UDim2.new(0.5, 0, 0.5, -7)
	end
	local t = Instance.new("TextLabel")
	t.Name = "Label"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 1)
	t.Position = UDim2.new(0.5, 0, 1, -2)
	t.Size = UDim2.new(1, 0, 0, 14)
	t.Font = Enum.Font.Arcade
	t.TextSize = 13
	t.TextColor3 = LIGHT
	t.Text = text
	t.Parent = b
end

-- A small picture of a furniture piece for its button.
-- The old picture of a piece: its simple blocks drawn in pixels. Still used
-- if the real model cannot be built.
local function pixelPreview(typeId: string, size: number, holder: Frame)
	local def = Furniture.defs[typeId]
	local grid = IsoRaster.render(Furniture.boxes(def, def.rotations[1], 0), { outline = 0x22181c })
	local sprite = PixelSprite.fromGrid(grid, 1)
	sprite.AnchorPoint = Vector2.new(0.5, 0.5)
	sprite.Position = UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = math.max(0.5, math.min(2, (size - 8) / math.max(grid.width, grid.height)))
	scale.Parent = sprite
	sprite.Parent = holder
end

-- A picture of a piece: the real model, seen from the same side as in a
-- room, so what you see in the bag, the shop and the book is what you get.
local PICTURE_GRID: any = { width = 1, depth = 1, heights = {}, door = { x = 0, y = 0 }, doors = {}, name = "", rugs = {}, origin = Vector3.zero }
local PICTURE_FROM = Vector3.new(1, 0.8, 1).Unit
-- `finish` and `tint` are the piece's own special finish and paint, so a
-- gold or repainted piece shows gold or repainted. A piece that lights up
-- is shown lit, which is how it looks at its best in a room.
local function preview(typeId: string, size: number, finish: string?, tint: number?): Frame
	local def = Furniture.defs[typeId]
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	local shownState = if def.toggle or typeId == "dice" or typeId == "glowtube" then 1 else 0
	local ok, model = pcall(World3D.buildItem, PICTURE_GRID, typeId, 0, 0, def.rotations[1], shownState, nil, tint)
	if not ok or not model then
		pixelPreview(typeId, size, holder)
		return holder
	end
	if finish and Rarity.FINISH[finish] then
		pcall(World3D.dress, model, Rarity.of(typeId), Rarity.FINISH[finish], typeId)
	end
	for _, d in ipairs(model:GetDescendants()) do
		-- A picture stands still: nothing in it sways, twinkles or sparks.
		for _, tag in ipairs(d:GetTags()) do
			d:RemoveTag(tag)
		end
		if d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Sound") then
			d:Destroy()
		end
	end
	local view = Instance.new("ViewportFrame")
	view.Name = "Picture"
	view.BackgroundTransparency = 1
	view.AnchorPoint = Vector2.new(0.5, 0.5)
	view.Position = UDim2.fromScale(0.5, 0.5)
	view.Size = UDim2.fromOffset(size, size)
	view.Ambient = Color3.fromRGB(205, 198, 190)
	view.LightColor = Color3.fromRGB(255, 244, 228)
	view.LightDirection = Vector3.new(-0.5, -1, -0.9)
	local at, box = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 18
	local reach = (box.Magnitude / 2) / math.sin(math.rad(camera.FieldOfView / 2)) * 0.9
	camera.CFrame = CFrame.lookAt(at.Position + PICTURE_FROM * reach, at.Position)
	camera.Parent = view
	view.CurrentCamera = camera
	model.Parent = view
	view.Parent = holder
	return holder
end

function Hud.build(gui: ScreenGui, cb)
	callbacks = cb
	Reel.start(PICTURE_GRID)
	screen = gui

	-- The dock, bottom middle.
	local dock = glass("Dock", gui)
	dock.AnchorPoint = Vector2.new(0.5, 1)
	dock.Position = UDim2.new(0.5, 0, 1, -8)
	pad(dock, 8, 4)
	makeRow(dock, 4)
	local dockOrder = 0
	local function dockButton(icon: string, tip: string, onClick: () -> ()): any
		dockOrder += 1
		local b = iconButton(icon, Text.get(tip), "above", 48, onClick)
		b.LayoutOrder = dockOrder
		b.Parent = dock
		return b
	end
	-- A row of extras above the dock.
	local function makeTray(name: string): Frame
		local tray = makePanel(name, gui)
		tray.AnchorPoint = Vector2.new(0.5, 1)
		tray.Position = UDim2.new(0.5, 0, 1, -BAR_HEIGHT - 10)
		local list = tray:FindFirstChildOfClass("UIListLayout") :: UIListLayout
		list.FillDirection = Enum.FillDirection.Horizontal
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		return tray
	end

	-- Switches edit mode on and off (only where you may change the room).
	editButton = dockButton("hammer", "tip.edit", function()
		callbacks.onToggleEdit()
	end)
	editButton.Name = "EditRoom"
	editButton.Visible = false
	labelled(editButton, Text.get("dock.edit"), 84)
	local emotes = dockButton("smile", "tip.emotes", function()
		sayTray.Visible = false
		emoteTray.Visible = not emoteTray.Visible
	end)
	local say = dockButton("say", "tip.say", function()
		Hud.focusChat()
	end)
	-- The phone: drawn in pixels here, smooth once it is in your hand.
	local phone = dockButton("say", "tip.phone", function()
		callbacks.onPhone()
	end)
	phone.Name = "PhoneButton"
	local sheetIcon = phone:FindFirstChild("Icon")
	if sheetIcon then
		sheetIcon:Destroy()
	end
	local pixelPhone = Glyphs.make("phone", 1)
	pixelPhone.Name = "Icon"
	pixelPhone.Parent = phone
	phoneBadge = Instance.new("TextLabel")
	phoneBadge.Name = "Badge"
	phoneBadge.AnchorPoint = Vector2.new(1, 0)
	phoneBadge.Position = UDim2.new(1, -10, 0, 2)
	phoneBadge.Size = UDim2.fromOffset(18, 16)
	phoneBadge.BackgroundColor3 = Color3.fromRGB(236, 76, 76)
	phoneBadge.BorderSizePixel = 0
	phoneBadge.Font = Enum.Font.Arcade
	phoneBadge.TextSize = 13
	phoneBadge.TextColor3 = LIGHT
	phoneBadge.Visible = false
	phoneBadge.ZIndex = 5
	round(phoneBadge, 4)
	phoneBadge.Parent = phone
	phoneButton = phone
	phone.Visible = not switchedOff.phone -- (in case the switches came first)
	hotkey(phone, Enum.KeyCode.P)
	hotkey(emotes, Enum.KeyCode.T)
	hotkey(editButton, Enum.KeyCode.F)
	playOnly = { emotes, say } -- their trays sit where the furniture shelf is
	labelled(emotes, Text.get("dock.emotes"), 72)
	labelled(say, Text.get("dock.say"), 72)
	labelled(phone, Text.get("dock.phone"), 72)
	-- The camera buttons are small and out of the way, on the right edge
	-- (the mouse wheel and Q / E do the same).
	local views = glass("Camera", gui)
	views.AnchorPoint = Vector2.new(1, 0.5)
	views.Position = UDim2.new(1, -8, 0.5, 0)
	views.BackgroundTransparency = 0.35
	pad(views, 3, 3)
	local viewList = Instance.new("UIListLayout")
	viewList.Padding = UDim.new(0, 2)
	viewList.SortOrder = Enum.SortOrder.LayoutOrder
	viewList.Parent = views
	-- On a phone they grow to finger size and move down to the corner, under
	-- the pet card.
	local viewScale = Instance.new("UIScale")
	viewScale.Parent = views
	Fit.watch(function()
		local small = Fit.scale() < 0.8
		viewScale.Scale = if small then 1.35 else 1
		views.AnchorPoint = Vector2.new(1, if small then 1 else 0.5)
		views.Position = if small then UDim2.new(1, -8, 1, -8) else UDim2.new(1, -8, 0.5, 0)
	end)
	for i, info in ipairs({
		{ "minus", "tip.zoomOut", "onZoom", -1 },
		{ "plus", "tip.zoomIn", "onZoom", 1 },
		{ "rotate_left", "tip.turnLeft", "onTurn", -1 },
		{ "rotate_right", "tip.turnRight", "onTurn", 1 },
	} :: { { any } }) do
		local b = iconButton(info[1], Text.get(info[2]), "left", 34, function()
			callbacks[info[3]](info[4])
		end)
		b.LayoutOrder = i
		b.Parent = views
	end

	-- The wheel: emotes in the middle, ready-made phrases around them (for
	-- anyone who can't or doesn't want to type).
	local PHRASES = 8
	emoteTray = Instance.new("Frame")
	emoteTray.Name = "Wheel"
	emoteTray.AnchorPoint = Vector2.new(0.5, 1)
	emoteTray.Position = UDim2.new(0.5, 0, 1, -BAR_HEIGHT - 10)
	emoteTray.Size = UDim2.fromOffset(390, 330)
	emoteTray.BackgroundTransparency = 1
	emoteTray.ZIndex = 20
	emoteTray.Visible = false
	emoteTray.Parent = gui
	local disc = Instance.new("Frame")
	disc.Name = "Disc"
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.Size = UDim2.fromOffset(300, 300)
	disc.BackgroundColor3 = PANEL
	disc.BackgroundTransparency = GLASS
	disc.BorderSizePixel = 0
	disc.Active = true
	disc.ZIndex = 20
	round(disc, 150)
	outline(disc, Color3.fromRGB(255, 226, 180), 1, 0.8)
	disc.Parent = emoteTray
	for i, info in ipairs({ { "wave", "wave" }, { "dance", "dance" }, { "laugh", "smile" }, { "cheer", "star" } }) do
		local b = iconButton(info[2], Text.get("tip." .. info[1]), "above", 50, function()
			emoteTray.Visible = false
			callbacks.onEmote(info[1])
		end)
		b.Name = "Emote_" .. info[1]
		labelled(b, Text.get("tip." .. info[1]), 58) -- the word under the picture
		local angle = (i - 1) * math.pi / 2 - math.pi / 2
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.new(0.5, math.cos(angle) * 54, 0.5, math.sin(angle) * 50)
		b.ZIndex = 22
		b.Parent = emoteTray
	end
	for n = 1, PHRASES do
		local b = makeButton(Text.get("phrase." .. n), 104)
		b.Name = "Phrase_" .. n
		b.Visible = not switchedOff.phrases
		local angle = (n - 1) * 2 * math.pi / PHRASES - math.pi / 2
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.new(0.5, math.cos(angle) * 138, 0.5, math.sin(angle) * 132)
		b.TextSize = 13
		b.ZIndex = 22
		b.Parent = emoteTray
		b.Activated:Connect(function()
			emoteTray.Visible = false
			callbacks.onPhrase(n)
		end)
	end

	-- Above the wheel: the six big ones of the Emote Pack.
	require(script.Parent.BigEmotes).build(emoteTray, Hud.kit, iconButton)

	-- Talking: only a bubble over your head, no chat window.
	sayTray = makeTray("Say")
	sayBox = Instance.new("TextBox")
	sayBox.Name = "SayBox"
	sayBox.Size = UDim2.fromOffset(340, 32)
	sayBox.BackgroundColor3 = LIGHT
	sayBox.BorderSizePixel = 0
	sayBox.ClearTextOnFocus = false
	sayBox.Font = Enum.Font.Arcade
	sayBox.TextSize = 15
	sayBox.TextColor3 = DARK
	sayBox.PlaceholderText = Text.get("say.hint")
	sayBox.PlaceholderColor3 = Color3.fromRGB(130, 112, 104)
	sayBox.TextXAlignment = Enum.TextXAlignment.Left
	sayBox.TextTruncate = Enum.TextTruncate.AtEnd
	sayBox.Text = ""
	pad(sayBox, 8, 0)
	round(sayBox, 8)
	sayBox.Parent = sayTray
	sayBox.FocusLost:Connect(function(enterPressed)
		local text = sayBox.Text
		sayBox.Text = ""
		sayTray.Visible = false
		if enterPressed and text:match("%S") then
			callbacks.onSay(text)
		end
	end)

	Hud.setEditing(false)

	-- Panel for a selected piece (edit mode).
	selectionPanel = makePanel("Selection", gui)
	selectionPanel.AnchorPoint = Vector2.new(1, 0)
	selectionPanel.Position = UDim2.new(1, -12, 0, 64)
	selectionTitle = makeTitle(selectionPanel)
	local buttons = Instance.new("Frame")
	buttons.BackgroundTransparency = 1
	buttons.AutomaticSize = Enum.AutomaticSize.XY
	buttons.LayoutOrder = 2
	makeRow(buttons, 8)
	buttons.Parent = selectionPanel
	rotateButton = makeButton(Text.get("edit.rotate"), 104)
	rotateButton.LayoutOrder = 2
	rotateButton.Parent = buttons
	rotateButton.Activated:Connect(function()
		callbacks.onRotate()
	end)
	local pickup = makeButton(Text.get("edit.putAway"), 150)
	putAwayButton = pickup
	pickup.LayoutOrder = 3
	pickup.Parent = buttons
	pickup.Activated:Connect(function()
		callbacks.onPickUp()
	end)
	local close = makeButton("X", 30)
	close.LayoutOrder = 4
	close.Parent = buttons
	close.Activated:Connect(function()
		callbacks.onDeselect()
	end)
	-- Which style or set the piece belongs to.
	selectionStyle = makeTitle(selectionPanel)
	selectionStyle.Name = "Style"
	selectionStyle.LayoutOrder = 1
	selectionStyle.TextSize = 13
	selectionStyle.TextColor3 = LIGHT
	selectionStyle.TextTransparency = 0.25
	selectionTitle.LayoutOrder = 0
	-- Colour dots for pieces whose main part can be recoloured.
	tintRow = Instance.new("Frame")
	tintRow.Name = "Colours"
	tintRow.BackgroundTransparency = 1
	tintRow.AutomaticSize = Enum.AutomaticSize.XY
	tintRow.LayoutOrder = 3
	makeRow(tintRow, 5)
	tintRow.Parent = selectionPanel
	local paintWord = Instance.new("TextLabel")
	paintWord.Name = "Word"
	paintWord.BackgroundTransparency = 1
	paintWord.AutomaticSize = Enum.AutomaticSize.X
	paintWord.Size = UDim2.fromOffset(0, 20)
	paintWord.Font = Enum.Font.Arcade
	paintWord.TextSize = 13
	paintWord.TextColor3 = LIGHT
	paintWord.TextTransparency = 0.25
	paintWord.Text = Text.get("edit.repaint", { n = Config.TINT_PRICE })
	paintWord.LayoutOrder = 99
	paintWord.Parent = tintRow
	for n = 0, #Furniture.TINTS do
		local dot = Instance.new("TextButton")
		dot.Name = "Tint" .. n
		dot.LayoutOrder = n
		dot.Text = ""
		dot.Size = UDim2.fromOffset(20, 20)
		dot.BorderSizePixel = 0
		dot.BackgroundColor3 = if n == 0 then DARK else Color3.fromHex(string.format("%06x", Furniture.TINTS[n]))
		round(dot, 10)
		local ring = Instance.new("UIStroke")
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Color = ACCENT
		ring.Thickness = 0
		ring.Parent = dot
		dot.Parent = tintRow
		dot:SetAttribute("Tip", if n == 0 then Text.get("edit.tintOwn") else Text.get("edit.tint", { n = Config.TINT_PRICE }))
		dot.MouseEnter:Connect(function()
			showTip(dot, "bottom")
		end)
		dot.MouseLeave:Connect(function()
			hideTip(dot)
		end)
		dot.Activated:Connect(function()
			callbacks.onTint(n)
		end)
		tintDots[n] = dot
	end
	-- Small pieces: four arrows that slide it a little off the middle of
	-- its tile.
	nudgeRow = Instance.new("Frame")
	nudgeRow.Name = "Nudge"
	nudgeRow.BackgroundTransparency = 1
	nudgeRow.AutomaticSize = Enum.AutomaticSize.XY
	nudgeRow.LayoutOrder = 3
	makeRow(nudgeRow, 5).VerticalAlignment = Enum.VerticalAlignment.Center
	nudgeRow.Parent = selectionPanel
	tintRow.LayoutOrder = 4
	local nudgeWord = Instance.new("TextLabel")
	nudgeWord.BackgroundTransparency = 1
	nudgeWord.AutomaticSize = Enum.AutomaticSize.X
	nudgeWord.Size = UDim2.fromOffset(0, 26)
	nudgeWord.Font = Enum.Font.Arcade
	nudgeWord.TextSize = 13
	nudgeWord.TextColor3 = LIGHT
	nudgeWord.TextTransparency = 0.25
	nudgeWord.Text = Text.get("edit.nudge") .. " "
	nudgeWord.LayoutOrder = 0
	nudgeWord.Parent = nudgeRow
	for i, arrow in ipairs({ { "<", -1, 0 }, { ">", 1, 0 }, { "^", 0, -1 }, { "v", 0, 1 } }) do
		local b = makeButton(arrow[1], 30)
		b.Name = "Nudge" .. i
		b.Size = UDim2.fromOffset(30, 26)
		b.LayoutOrder = i
		b.Parent = nudgeRow
		b.Activated:Connect(function()
			callbacks.onNudge(arrow[2], arrow[3])
		end)
	end
	local moveHint = makeTitle(selectionPanel)
	moveHint.Name = "Hint"
	moveHint.LayoutOrder = 5
	moveHint.TextSize = 13
	moveHint.TextColor3 = LIGHT
	moveHint.TextTransparency = 0.25
	moveHint.Text = Text.get("edit.moveHint")

	-- Panel for another player you clicked on. First row: things anyone can
	-- do. Second row: only in your own suite.
	playerPanel = makePanel("Player", gui)
	playerTitle = makeTitle(playerPanel)
	for rowIndex, menu in ipairs({
		{ { Text.get("player.wave"), "wave" }, { Text.get("player.walk"), "walk" }, { Text.get("player.friend"), "friend" }, { Text.get("give.button"), "give" }, { Text.get("player.mute"), "mute" }, { Text.get("player.report"), "report" }, { "X", "close" } },
		{ { Text.get("help.ask"), "help" } },
		{ { Text.get("player.out"), "out" }, { Text.get("player.hour"), "hour" }, { Text.get("player.day"), "day" }, { Text.get("player.forever"), "forever" } },
	}) do
		local playerButtons = Instance.new("Frame")
		playerButtons.Name = "Row" .. rowIndex
		playerButtons.BackgroundTransparency = 1
		playerButtons.AutomaticSize = Enum.AutomaticSize.XY
		playerButtons.LayoutOrder = 1 + rowIndex
		makeRow(playerButtons, 8)
		playerButtons.Parent = playerPanel
		if rowIndex == 2 then
			table.insert(ownerButtons, playerButtons)
		elseif rowIndex == 3 then
			table.insert(ownerButtons, playerButtons)
			-- Says whose buttons these are: only the host of the lounge has them.
			local host = Instance.new("TextLabel")
			host.Name = "Host"
			host.BackgroundTransparency = 1
			host.Size = UDim2.fromOffset(112, 30)
			host.Font = Enum.Font.Arcade
			host.TextSize = 14
			host.TextColor3 = LIGHT
			host.TextTransparency = 0.25
			host.TextXAlignment = Enum.TextXAlignment.Left
			host.Text = Text.get("player.host")
			host.LayoutOrder = 0
			host.Parent = playerButtons
		end
		for i, info in ipairs(menu) do
			local b = makeButton(info[1], if info[1] == "X" then 30 else #info[1] * 11 + 18)
			b.Name = info[2]
			b.LayoutOrder = i
			b.Parent = playerButtons
			-- Friendly things are bright; mute and report are quiet; sending
			-- somebody away is red, so nobody presses it by mistake.
			if info[2] == "mute" or info[2] == "report" then
				b.BackgroundColor3 = TILE
				b.TextColor3 = LIGHT
			elseif rowIndex == 3 then
				b.BackgroundColor3 = Color3.fromRGB(150, 54, 50)
				b.TextColor3 = LIGHT
			end
			if info[2] == "mute" then
				muteButton = b
				b.Size = UDim2.fromOffset(84, 30)
			end
			b.Activated:Connect(function()
				if info[2] == "close" then
					Hud.showPlayer(nil)
				elseif info[2] == "report" and shownPlayer then
					Hud.showReport(shownPlayer)
				elseif info[2] == "give" and shownPlayer then
					givePlayer = shownPlayer
					callbacks.onGiveList()
				elseif shownPlayer and callbacks.onPlayerAction then
					callbacks.onPlayerAction(info[2], shownPlayer)
				end
			end)
		end
	end

	-- Giving somebody Monies or a piece from the bag.
	givePanel = makePanel("Give", gui)
	givePanel.AnchorPoint = Vector2.new(0.5, 0.5)
	givePanel.Position = UDim2.fromScale(0.5, 0.45)

	-- Reporting somebody: pick what happened.
	reportPanel = makePanel("Report", gui)
	reportPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	reportPanel.Position = UDim2.fromScale(0.5, 0.45)
	reportPanel.ZIndex = 40
	reportTitle = makeTitle(reportPanel)
	for n = 1, 4 do
		local b = makeButton(Text.get("report.reason." .. n), 330)
		b.Name = "Reason" .. n
		b.LayoutOrder = 1 + n
		b.Parent = reportPanel
		b.Activated:Connect(function()
			local who = reportPlayer
			local room = reportRoom
			Hud.showReport(nil)
			if room then
				callbacks.onReport(nil, n)
			elseif who then
				callbacks.onReport(who, n)
			end
		end)
	end
	local reportHelp = makeTitle(reportPanel)
	reportHelp.LayoutOrder = 8
	reportHelp.TextSize = 12
	reportHelp.TextColor3 = LIGHT
	reportHelp.AutomaticSize = Enum.AutomaticSize.Y
	reportHelp.Size = UDim2.fromOffset(330, 0)
	reportHelp.TextWrapped = true
	reportHelp.Text = Text.get("report.help")
	local reportCancel = makeButton("X", 30)
	reportCancel.LayoutOrder = 9
	reportCancel.Parent = reportPanel
	reportCancel.Activated:Connect(function()
		Hud.showReport(nil)
	end)

	-- Telling the hotel about a bug: a few words, sent to the staff.
	bugPanel = makePanel("Bug", gui)
	bugPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	bugPanel.Position = UDim2.fromScale(0.5, 0.45)
	bugPanel.ZIndex = 40
	makeTitle(bugPanel).Text = Text.get("bug.title")
	local bugBox = Instance.new("TextBox")
	bugBox.Name = "Words"
	bugBox.LayoutOrder = 2
	bugBox.Size = UDim2.fromOffset(360, 90)
	bugBox.BackgroundColor3 = LIGHT
	bugBox.BorderSizePixel = 0
	bugBox.ClearTextOnFocus = false
	bugBox.MultiLine = true
	bugBox.TextWrapped = true
	bugBox.Font = Enum.Font.Arcade
	bugBox.TextSize = 14
	bugBox.TextColor3 = DARK
	bugBox.PlaceholderText = Text.get("bug.hint")
	bugBox.PlaceholderColor3 = Color3.fromRGB(130, 112, 104)
	bugBox.TextXAlignment = Enum.TextXAlignment.Left
	bugBox.TextYAlignment = Enum.TextYAlignment.Top
	bugBox.Text = ""
	pad(bugBox, 8, 6)
	round(bugBox, 8)
	bugBox.Parent = bugPanel
	bugBox:GetPropertyChangedSignal("Text"):Connect(function()
		if #bugBox.Text > 300 then
			bugBox.Text = string.sub(bugBox.Text, 1, 300)
		end
	end)
	local bugRow = Instance.new("Frame")
	bugRow.BackgroundTransparency = 1
	bugRow.AutomaticSize = Enum.AutomaticSize.XY
	bugRow.LayoutOrder = 3
	makeRow(bugRow, 8)
	bugRow.Parent = bugPanel
	local bugSend = makeButton(Text.get("bug.send"), 110)
	bugSend.Name = "Send"
	bugSend.BackgroundColor3 = ACCENT
	bugSend.Parent = bugRow
	bugSend.Activated:Connect(function()
		local words = bugBox.Text
		if string.find(words, "%S") then
			bugBox.Text = ""
			bugPanel.Visible = false
			callbacks.onBug(words)
		end
	end)
	local bugCancel = makeButton("X", 30)
	bugCancel.LayoutOrder = 2
	bugCancel.Parent = bugRow
	bugCancel.Activated:Connect(function()
		bugPanel.Visible = false
	end)
	-- Its button: small, with the camera buttons on the right edge.
	local bugButton = iconButton("info", Text.get("bug.button"), "left", 34, function()
		bugPanel.Visible = not bugPanel.Visible
	end)
	bugButton.Name = "BugButton"
	bugButton.LayoutOrder = 9
	bugButton.Parent = gui:FindFirstChild("Camera")

	-- "My suite": size, rooms, and who may come in.
	suitePanel = makePanel("Suite", gui)
	-- Opens right next to its button, like Places does.
	suitePanel.AnchorPoint = Vector2.new(0, 0.5)
	suitePanel.Position = UDim2.new(0, 104, 0.45, 0)
	local suiteTitle = makeTitle(suitePanel)
	suiteTitle.Text = Text.get("dock.homeIn")
	suiteBody = Instance.new("Frame")
	suiteBody.Name = "Body"
	suiteBody.BackgroundTransparency = 1
	suiteBody.AutomaticSize = Enum.AutomaticSize.XY
	suiteBody.LayoutOrder = 2
	local bodyList = Instance.new("UIListLayout")
	bodyList.Padding = UDim.new(0, 8)
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Parent = suiteBody
	suiteBody.Parent = suitePanel

	-- The first-visit guide: one short line at a time, top centre.
	guidePanel = makePanel("Guide", gui)
	guidePanel.AnchorPoint = Vector2.new(0.5, 0)
	guidePanel.Position = UDim2.new(0.5, 0, 0, 12)
	guidePanel.ZIndex = 25
	local guideRow = Instance.new("Frame")
	guideRow.BackgroundTransparency = 1
	guideRow.AutomaticSize = Enum.AutomaticSize.XY
	makeRow(guideRow, 10).VerticalAlignment = Enum.VerticalAlignment.Center
	guideRow.Parent = guidePanel
	guideDots = makeTitle(guideRow)
	guideDots.TextSize = 14
	guideText = makeTitle(guideRow)
	guideText.LayoutOrder = 2
	guideText.TextSize = 15
	guideText.TextColor3 = LIGHT
	guideText.AutomaticSize = Enum.AutomaticSize.Y
	guideText.Size = UDim2.fromOffset(430, 0)
	guideText.TextWrapped = true
	local skip = makeButton(Text.get("tour.skip"), 60)
	skip.Name = "Skip"
	skip.LayoutOrder = 3
	skip.BackgroundTransparency = 0.5
	skip.Parent = guideRow
	skip.Activated:Connect(function()
		callbacks.onTourSkip()
	end)

	-- Someone at the door.
	bellPanel = makePanel("Bell", gui)
	bellPanel.AnchorPoint = Vector2.new(0.5, 0)
	bellPanel.Position = UDim2.new(0.5, 0, 0, 66)
	bellPanel.ZIndex = 40
	makeTitle(bellPanel).Name = "Title"
	local bellRow = Instance.new("Frame")
	bellRow.BackgroundTransparency = 1
	bellRow.AutomaticSize = Enum.AutomaticSize.XY
	bellRow.LayoutOrder = 2
	makeRow(bellRow, 8)
	bellRow.Parent = bellPanel
	for i, reply in ipairs({ "in", "always", "no" }) do
		local text = Text.get("bell." .. reply)
		local b = makeButton(text, #text * 10 + 22)
		b.Name = "Bell_" .. reply
		b.LayoutOrder = i
		b.Parent = bellRow
		b.Activated:Connect(function()
			local visitor = bells[1]
			if visitor then
				Hud.removeBell(visitor.userId)
				callbacks.onAnswer(visitor.userId, reply)
			end
		end)
	end

	-- Panel while picking the spot for a new door.
	doorPanel = makePanel("DoorPick", gui)
	doorPanel.AnchorPoint = Vector2.new(1, 0)
	doorPanel.Position = UDim2.new(1, -12, 0, 64)
	doorTitle = makeTitle(doorPanel)
	doorHelp = makeTitle(doorPanel)
	doorHelp.TextSize = 14
	doorHelp.TextColor3 = LIGHT
	doorHelp.LayoutOrder = 2
	local doorRow = Instance.new("Frame")
	doorRow.BackgroundTransparency = 1
	doorRow.AutomaticSize = Enum.AutomaticSize.XY
	doorRow.LayoutOrder = 3
	makeRow(doorRow, 8)
	doorRow.Parent = doorPanel
	doorBuy = makeButton("", 250)
	doorBuy.Name = "Buy"
	doorBuy.LayoutOrder = 1
	doorBuy.Parent = doorRow
	doorBuy.Activated:Connect(function()
		callbacks.onDoorBuy()
	end)
	local doorCancel = makeButton(Text.get("door.cancel"), 90)
	doorCancel.Name = "Cancel"
	doorCancel.LayoutOrder = 2
	doorCancel.Parent = doorRow
	doorCancel.Activated:Connect(function()
		callbacks.onDoorCancel()
	end)

	-- The founder's powers. The button only shows for the founder, and the
	-- server checks again every time one is used.
	founderPanel = makePanel("Founder", gui)
	founderPanel.AnchorPoint = Vector2.new(1, 0)
	founderPanel.Position = UDim2.new(1, -12, 0, 64)
	makeTitle(founderPanel).Text = Text.get("founder.title")
	local gifts = { { "monies", 1000 }, { "monies", 10000 }, { "habloxs", 100 }, { "habloxs", 1000 } }
	local giftRow = Instance.new("Frame")
	giftRow.BackgroundTransparency = 1
	giftRow.AutomaticSize = Enum.AutomaticSize.XY
	giftRow.LayoutOrder = 2
	local giftGrid = Instance.new("UIGridLayout")
	giftGrid.CellSize = UDim2.fromOffset(176, 30)
	giftGrid.CellPadding = UDim2.fromOffset(8, 8)
	giftGrid.FillDirectionMaxCells = 2
	giftGrid.SortOrder = Enum.SortOrder.LayoutOrder
	giftGrid.Parent = giftRow
	giftRow.Parent = founderPanel
	for i, gift in ipairs(gifts) do
		local b = makeButton(Text.get("founder." .. gift[1], { n = gift[2] }), 176)
		b.Name = "Give_" .. gift[1] .. "_" .. gift[2]
		b.LayoutOrder = i
		b.Parent = giftRow
		b.Activated:Connect(function()
			callbacks.onFounder({ power = "money", kind = gift[1], amount = gift[2] })
		end)
	end
	-- Any amount: type it, then pick which coin.
	local amountBox = Instance.new("TextBox")
	amountBox.Name = "Amount"
	amountBox.LayoutOrder = 5
	amountBox.BackgroundColor3 = DARK
	amountBox.BorderSizePixel = 0
	amountBox.Font = Enum.Font.Arcade
	amountBox.TextSize = 16
	amountBox.TextColor3 = LIGHT
	amountBox.PlaceholderText = Text.get("founder.amount")
	amountBox.PlaceholderColor3 = TILE
	amountBox.Text = ""
	amountBox.ClearTextOnFocus = false
	round(amountBox, 8)
	outline(amountBox, ACCENT, 1, 0.4)
	amountBox.Parent = giftRow
	amountBox:GetPropertyChangedSignal("Text"):Connect(function()
		local digits = string.sub(string.gsub(amountBox.Text, "%D", ""), 1, 10)
		if digits ~= amountBox.Text then
			amountBox.Text = digits
		end
	end)
	local anyRow = Instance.new("Frame")
	anyRow.Name = "GiveAny"
	anyRow.LayoutOrder = 6
	anyRow.BackgroundTransparency = 1
	anyRow.Parent = giftRow
	for i, kind in ipairs({ "monies", "habloxs" }) do
		local b = makeButton(Text.get("founder.give." .. kind), 84)
		b.Name = "Any_" .. kind
		b.Position = UDim2.fromOffset((i - 1) * 92, 0)
		b.BackgroundColor3 = ACCENT
		b.Parent = anyRow
		b.Activated:Connect(function()
			local amount = tonumber(amountBox.Text)
			if amount and amount >= 1 then
				callbacks.onFounder({ power = "money", kind = kind, amount = math.floor(amount) })
			end
		end)
	end
	-- Try things again: the first-visit guide, and a push up the Hotel Level.
	local tryRow = Instance.new("Frame")
	tryRow.Name = "Try"
	tryRow.BackgroundTransparency = 1
	tryRow.AutomaticSize = Enum.AutomaticSize.XY
	tryRow.LayoutOrder = 9
	makeRow(tryRow, 8)
	tryRow.Parent = founderPanel
	local again = makeButton(Text.get("founder.tour"), 176)
	again.Name = "Tour"
	again.Parent = tryRow
	again.Activated:Connect(function()
		callbacks.onFounder({ power = "tour" })
	end)
	local points = makeButton(Text.get("founder.xp"), 176)
	points.Name = "Xp"
	points.LayoutOrder = 2
	points.Parent = tryRow
	points.Activated:Connect(function()
		callbacks.onFounder({ power = "xp", amount = 200 })
	end)
	local staff = makeButton(Text.get("staff.open"), 176)
	staff.Name = "Staff"
	staff.BackgroundColor3 = ACCENT
	staff.LayoutOrder = 11
	staff.Parent = founderPanel
	staff.Activated:Connect(function()
		founderPanel.Visible = false
		callbacks.onStaff()
	end)
	local gift = makeButton(Text.get("founder.gift"), 176)
	gift.Name = "Gift"
	gift.LayoutOrder = 10
	gift.Parent = founderPanel
	gift.Activated:Connect(function()
		callbacks.onFounder({ power = "gift" })
	end)
	local finishRow = Instance.new("Frame")
	finishRow.BackgroundTransparency = 1
	finishRow.AutomaticSize = Enum.AutomaticSize.XY
	finishRow.LayoutOrder = 3
	makeRow(finishRow, 6)
	finishRow.Parent = founderPanel
	local finishButtons: { [string]: TextButton } = {}
	local function paintFinishes()
		for id, b in pairs(finishButtons) do
			b.BackgroundColor3 = if (founderFinish or "plain") == id then ACCENT else LIGHT
		end
	end
	for i, id in ipairs({ "plain", "gold", "neon", "holo" }) do
		local b = makeButton(if id == "plain" then Text.get("founder.plain") else Rarity.FINISH[id].name, 84)
		b.Name = "Finish_" .. id
		b.LayoutOrder = i
		b.Parent = finishRow
		finishButtons[id] = b
		b.Activated:Connect(function()
			founderFinish = if id == "plain" then nil else id
			paintFinishes()
		end)
	end
	paintFinishes()
	local bagNote = makeTitle(founderPanel)
	bagNote.TextSize = 14
	bagNote.TextColor3 = LIGHT
	bagNote.LayoutOrder = 4
	bagNote.Text = Text.get("founder.furniture")
	local shelf = Instance.new("ScrollingFrame")
	shelf.Name = "Shelf"
	shelf.BackgroundTransparency = 1
	shelf.BorderSizePixel = 0
	shelf.Size = UDim2.fromOffset(360, 60)
	shelf.CanvasSize = UDim2.new()
	shelf.AutomaticCanvasSize = Enum.AutomaticSize.X
	shelf.ScrollingDirection = Enum.ScrollingDirection.X
	shelf.ScrollBarThickness = 4
	shelf.ScrollBarImageColor3 = ACCENT
	shelf.LayoutOrder = 5
	makeRow(shelf, 6)
	shelf.Parent = founderPanel
	for i, typeId in ipairs(Furniture.order) do
		if Rarity.ownable(typeId) then
			local b = Instance.new("TextButton")
			b.Name = typeId
			b.LayoutOrder = i
			b.Size = UDim2.fromOffset(50, 50)
			b.BackgroundColor3 = TILE
			b.BorderSizePixel = 0
			b.Text = ""
			round(b, 8)
			preview(typeId, 50).Parent = b
			outline(b, Rarity.of(typeId).color, 2, 0)
			b:SetAttribute("Tip", Rarity.of(typeId).name .. " " .. Furniture.defs[typeId].name)
			b.MouseEnter:Connect(function()
				showTip(b, "below")
			end)
			b.MouseLeave:Connect(function()
				hideTip(b)
			end)
			b.Activated:Connect(function()
				callbacks.onFounder({ power = "item", type = typeId, count = 1, finish = founderFinish })
			end)
			b.Parent = shelf
		end
	end
	local founderClose = makeButton(Text.get("founder.close"), 90)
	founderClose.LayoutOrder = 6
	founderClose.Parent = founderPanel
	founderClose.Activated:Connect(function()
		founderPanel.Visible = false
	end)

	-- Panel while placing a piece.
	placingPanel = makePanel("Placing", gui)
	placingPanel.AnchorPoint = Vector2.new(1, 0)
	placingPanel.Position = UDim2.new(1, -12, 0, 64)
	placingLabel = makeTitle(placingPanel)
	local help = Instance.new("TextLabel")
	help.BackgroundTransparency = 1
	help.AutomaticSize = Enum.AutomaticSize.XY
	help.Font = Enum.Font.Arcade
	help.TextSize = 14
	help.TextColor3 = LIGHT
	help.TextXAlignment = Enum.TextXAlignment.Left
	help.Text = Text.get("edit.placeHelp")
	help.LayoutOrder = 2
	help.Parent = placingPanel
	local row2 = Instance.new("Frame")
	row2.BackgroundTransparency = 1
	row2.AutomaticSize = Enum.AutomaticSize.XY
	row2.LayoutOrder = 3
	makeRow(row2, 8)
	row2.Parent = placingPanel
	local rot2 = makeButton(Text.get("edit.rotate"), 104)
	rot2.Parent = row2
	rot2.Activated:Connect(function()
		callbacks.onRotatePlacing()
	end)
	local cancel = makeButton(Text.get("edit.stop"), 80)
	cancel.Parent = row2
	cancel.Activated:Connect(function()
		callbacks.onCancelPlacing()
	end)
	-- Selling the piece in hand: a second press within 3 seconds does it.
	sellButton = makeButton("", 130)
	sellButton.Name = "Sell"
	sellButton.Parent = row2
	sellButton.Activated:Connect(function()
		local amount = Rarity.sells(sellCode)
		if not amount then
			return
		end
		if os.clock() - sellAsked < 3 then
			sellAsked = 0
			callbacks.onSell(sellCode)
		else
			sellAsked = os.clock()
			sellButton.Text = Text.get("edit.sellSure", { n = amount })
			local code = sellCode
			task.delay(3, function()
				if sellCode == code and os.clock() - sellAsked >= 3 then
					sellButton.Text = Text.get("edit.sell", { n = amount })
				end
			end)
		end
	end)

	UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			lastClick = Vector2.new(input.Position.X, input.Position.Y)
		end
	end)

	-- Short messages ("Can't place that there").
	toastLabel = Instance.new("TextLabel")
	toastLabel.Name = "Toast"
	toastLabel.AnchorPoint = Vector2.new(0.5, 0)
	toastLabel.Position = UDim2.new(0.5, 0, 0, 20)
	toastLabel.AutomaticSize = Enum.AutomaticSize.XY
	toastLabel.BackgroundColor3 = PANEL
	toastLabel.BorderSizePixel = 0
	toastLabel.Font = Enum.Font.Arcade
	toastLabel.TextSize = 18
	toastLabel.TextColor3 = ACCENT
	toastLabel.Visible = false
	toastLabel.ZIndex = 30
	local tp = Instance.new("UIPadding")
	tp.PaddingLeft = UDim.new(0, 10)
	tp.PaddingRight = UDim.new(0, 10)
	tp.PaddingTop = UDim.new(0, 6)
	tp.PaddingBottom = UDim.new(0, 6)
	tp.Parent = toastLabel
	round(toastLabel, 10)
	outline(toastLabel, ACCENT, 1, 0.5)
	toastLabel.Parent = gui

	-- The menu strip on the left.
	local strip = glass("Menu", gui)
	strip.AnchorPoint = Vector2.new(0, 0.5)
	strip.Position = UDim2.new(0, 8, 0.45, 0)
	pad(strip, 4, 6)
	local stripList = Instance.new("UIListLayout")
	stripList.Padding = UDim.new(0, 4)
	stripList.SortOrder = Enum.SortOrder.LayoutOrder
	stripList.Parent = strip
	local function stripButton(order: number, icon: string, tip: string, label: string, onClick: () -> ())
		local b = iconButton(icon, Text.get(tip), "right", 48, onClick)
		b.LayoutOrder = order
		b.Parent = strip
		labelled(b, Text.get(label), 76)
		hotkey(b, ({ Enum.KeyCode.M, Enum.KeyCode.H, Enum.KeyCode.B, Enum.KeyCode.K })[order])
		if order == 4 then
			require(script.Parent.CritterShop).badge(b)
		end
		if order ~= 3 then
			table.insert(playOnly, b) -- going places waits until you are done editing
		end
		if order == 2 then
			homeButton = b
		end
	end
	stripButton(1, "elevator", "tip.places", "dock.places", function()
		if roomsPanel.Visible and roomsTitle.Text == Text.get("dock.places") then
			Hud.showRooms(nil)
		else
			callbacks.onOpenRooms()
			firstHint("places")
		end
	end)
	stripButton(2, "key", "tip.home", "dock.home", function()
		if suitePanel.Visible then
			Hud.showSuite(nil)
		elseif inMySuite then
			callbacks.onOpenSuite()
			firstHint("lounge")
		else
			callbacks.onGoHome()
		end
	end)

	stripButton(3, "bag", "tip.shop", "dock.shop", function()
		Hud.showShop(not shopPanel.Visible)
		if shopPanel.Visible then
			firstHint("shop")
		end
	end)
	stripButton(4, "bag", "tip.critters", "dock.critters", function()
		require(script.Parent.CritterShop).toggle()
	end)

	-- The store fills the screen: tabs on top, the room blurred and dimmed
	-- behind it. Monies on the left, the item shop in the middle, Habloxs right.
	shopPanel = Instance.new("Frame")
	shopPanel.Name = "Store"
	shopPanel.Size = UDim2.fromScale(1, 1)
	shopPanel.BackgroundColor3 = Color3.fromRGB(12, 8, 14)
	shopPanel.BackgroundTransparency = 0.55
	shopPanel.BorderSizePixel = 0
	shopPanel.Visible = false
	shopPanel.Active = true -- clicks don't fall through to the room
	shopPanel.ZIndex = 30
	shopPanel.Parent = gui
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	stage.Size = UDim2.fromOffset(1120, 620)
	stage.BackgroundTransparency = 1
	stage.Parent = shopPanel
	local stageScale = Instance.new("UIScale")
	stageScale.Parent = stage
	local function fitStage()
		local size = gui.AbsoluteSize
		-- (Smaller than the screen on purpose: the room shows all around it.)
		-- On a phone or a tablet it takes nearly all of it, so the words stay
		-- big enough.
		local room = if Fit.scale() < 0.9 or size.X < 1200 then Vector2.new(1190, 690) else Vector2.new(1480, 800)
		stageScale.Scale = math.clamp(math.min(size.X / room.X, size.Y / room.Y), 0.45, 1.2) / Fit.scale()
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitStage)
	Fit.watch(fitStage)

	local function text(parent: Instance, size: number, color: Color3, value: string): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.Arcade
		t.TextSize = size
		t.TextColor3 = color
		t.Text = value
		t.Parent = parent
		return t
	end

	-- Tabs.
	local storeTab = "items"
	local tabButtons: { [string]: TextButton } = {}
	local pagesOf: { [string]: Frame } = {}
	-- Crates and packs are thousands of little squares, so each page is drawn
	-- the first time somebody opens it.
	local builders: { [string]: () -> () } = {}
	local function ready(id: string)
		local build = builders[id]
		if build then
			builders[id] = nil
			build()
		end
	end
	local function paintTabs()
		-- A switched-off tab hides; if it was the open one, show Monies instead.
		local gate = TAB_SWITCH[storeTab]
		if gate and switchedOff[gate] then
			storeTab = "monies"
		end
		ready(storeTab)
		for id, b in pairs(tabButtons) do
			local tabGate = TAB_SWITCH[id]
			b.Visible = not (tabGate and switchedOff[tabGate])
			b.BackgroundColor3 = if id == storeTab then ACCENT else TILE
			b.TextColor3 = if id == storeTab then DARK else LIGHT
			pagesOf[id].Visible = id == storeTab
		end
	end
	openStoreTab = function(id: string)
		storeTab = id
		paintTabs()
	end
	repaintStore = paintTabs
	local tabBar = Instance.new("Frame")
	tabBar.Name = "Tabs"
	tabBar.AnchorPoint = Vector2.new(0.5, 0)
	tabBar.Position = UDim2.new(0.5, 46, 0, 0) -- (your money needs its room on the left)
	tabBar.AutomaticSize = Enum.AutomaticSize.XY
	tabBar.BackgroundTransparency = 1
	makeRow(tabBar, 8)
	tabBar.Parent = stage
	for i, id in ipairs({ "vip", "monies", "items", "styles", "crates", "habloxs" }) do
		local b = makeButton(Text.get("store.tab." .. id), if id == "vip" then 84 elseif id == "items" then 150 else 118)
		b.Name = "Tab_" .. id
		b.Size = UDim2.fromOffset(b.Size.X.Offset, 40)
		b.TextSize = 18
		b.LayoutOrder = i
		b.Parent = tabBar
		tabButtons[id] = b
		local page = Instance.new("Frame")
		page.Name = "Page_" .. id
		page.Position = UDim2.fromOffset(0, 64)
		page.Size = UDim2.new(1, 0, 1, -64)
		page.BackgroundTransparency = 1
		page.Parent = stage
		pagesOf[id] = page
		b.Activated:Connect(function()
			storeTab = id
			paintTabs()
		end)
	end
	local closeStore = makeButton("X", 40)
	closeStore.Name = "Close"
	closeStore.Size = UDim2.fromOffset(40, 40)
	closeStore.AnchorPoint = Vector2.new(1, 0)
	closeStore.Position = UDim2.fromScale(1, 0)
	closeStore.TextSize = 20
	closeStore.Parent = stage
	closeStore.Activated:Connect(function()
		Hud.showShop(false)
	end)
	-- What you have, top left, so the prices mean something.
	local purse = Instance.new("Frame")
	purse.Name = "Purse"
	purse.AutomaticSize = Enum.AutomaticSize.XY
	purse.BackgroundTransparency = 1
	makeRow(purse, 6).VerticalAlignment = Enum.VerticalAlignment.Center
	purse.Parent = stage
	for i, kind in ipairs({ "monies", "habloxs" }) do
		local icon = makeIcon(kind, 30)
		icon.LayoutOrder = i * 2 - 1
		icon.Parent = purse
		local amount = text(purse, 20, LIGHT, "0")
		amount.AutomaticSize = Enum.AutomaticSize.XY
		amount.LayoutOrder = i * 2
		storeAmounts[kind] = amount
	end

	-- A section heading: its name on the left, a clock on the right.
	local function banner(parent: Instance, x: number, width: number, title: string): TextLabel
		local bar = Instance.new("Frame")
		bar.Position = UDim2.fromOffset(x, 0)
		bar.Size = UDim2.fromOffset(width, 34)
		bar.BackgroundColor3 = DARK
		bar.BackgroundTransparency = 0.15
		bar.BorderSizePixel = 0
		round(bar, 8)
		bar.Parent = parent
		local name = text(bar, 20, ACCENT, title)
		name.Position = UDim2.fromOffset(12, 0)
		name.Size = UDim2.new(0.6, 0, 1, 0)
		name.TextXAlignment = Enum.TextXAlignment.Left
		local clockLabel = text(bar, 18, LIGHT, "")
		clockLabel.AnchorPoint = Vector2.new(1, 0)
		clockLabel.Position = UDim2.new(1, -12, 0, 0)
		clockLabel.Size = UDim2.new(0.4, 0, 1, 0)
		clockLabel.TextXAlignment = Enum.TextXAlignment.Right
		return clockLabel
	end
	local function darker(color: Color3, by: number): Color3
		return color:Lerp(Color3.new(0, 0, 0), by)
	end
	-- A big card: a picture on a coloured back, a name band and a price.
	local selectedCard: GuiObject? = nil
	local function card(parent: Instance, x: number, y: number, w: number, h: number, color: Color3): (TextButton, Frame)
		local b = Instance.new("TextButton")
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(w, h)
		b.BackgroundColor3 = color
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.ClipsDescendants = true
		round(b, 10)
		local shade = Instance.new("UIGradient")
		shade.Rotation = 90
		shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.55, 0.55, 0.6))
		shade.Parent = b
		local stroke = Instance.new("UIStroke")
		stroke.Name = "Edge"
		stroke.Thickness = 3
		stroke.Color = darker(color, 0.45)
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = b
		local band = Instance.new("Frame")
		band.Name = "Band"
		band.AnchorPoint = Vector2.new(0, 1)
		band.Position = UDim2.fromScale(0, 1)
		band.Size = UDim2.new(1, 0, 0, 62)
		band.BackgroundColor3 = DARK
		band.BackgroundTransparency = 0.12
		band.BorderSizePixel = 0
		band.Parent = b
		b.Parent = parent
		return b, band
	end
	local function choose(b: GuiObject?)
		if selectedCard and selectedCard.Parent then
			local edge = selectedCard:FindFirstChild("Edge") :: UIStroke
			edge.Color = darker(selectedCard.BackgroundColor3, 0.45)
			edge.Thickness = 3
		end
		selectedCard = b
		if b then
			local edge = b:FindFirstChild("Edge") :: UIStroke
			edge.Color = ACCENT
			edge.Thickness = 5
		end
	end
	local function priceRow(band: Frame, icon: string?, value: string)
		local row = Instance.new("Frame")
		row.AnchorPoint = Vector2.new(0.5, 1)
		row.Position = UDim2.new(0.5, 0, 1, -4)
		row.AutomaticSize = Enum.AutomaticSize.XY
		row.BackgroundTransparency = 1
		makeRow(row, 5).VerticalAlignment = Enum.VerticalAlignment.Center
		row.Parent = band
		if icon then
			makeIcon(icon, 24).Parent = row
		end
		local t = text(row, 20, LIGHT, value)
		t.Name = "Price"
		t.AutomaticSize = Enum.AutomaticSize.XY
		t.LayoutOrder = 2
	end

	-- The item shop.
	local items = pagesOf.items
	local chosen: string? = nil
	local buyBar = makeButton("", 420)
	local shelves: { [string]: { clock: TextLabel, holder: Frame, upTo: number } } = {}
	local LAYOUT = {
		featured = { x = 0, width = 540, cols = 3, w = 172, h = 380, picture = 168 },
		hourly = { x = 568, width = 552, cols = 3, w = 176, h = 185, picture = 96 },
	}
	local function paintBuy()
		buyBar.Visible = chosen ~= nil and (chosen ~= "door" or doorInfo.price ~= nil)
		if chosen == "door" then
			buyBar.Text = Text.get("store.buy", { name = Furniture.defs.door.name, n = doorInfo.price or 0 })
		elseif chosen then
			buyBar.Text = Text.get("store.buy", { name = Furniture.defs[chosen].name, n = Rarity.of(chosen).price })
		end
		-- Too dear right now: the bar says how much is missing.
		local price = if chosen == "door" then doorInfo.price elseif chosen then Rarity.of(chosen).price else nil
		local short = if price then price - purseNow.monies else 0
		if short > 0 then
			buyBar.Text = Text.get("store.short", { n = grouped(short) })
		end
		buyBar.BackgroundColor3 = if short > 0 then LIGHT else ACCENT
		buyBar.BackgroundTransparency = if short > 0 then 0.35 else 0
	end
	local function fillShelf(id: string)
		local shelf, shape = shelves[id], LAYOUT[id]
		local list, upTo = Rarity.shelf(id, math.floor(workspace:GetServerTimeNow()))
		shelf.upTo = upTo
		shelf.holder:ClearAllChildren()
		for i, typeId in ipairs(list) do
			local tier = Rarity.of(typeId)
			local col, line = (i - 1) % shape.cols, (i - 1) // shape.cols
			local b, band = card(shelf.holder, col * (shape.w + 10) + 2, line * (shape.h + 10) + 2, shape.w, shape.h, darker(tier.color, 0.25))
			b.Name = typeId
			local picture = preview(typeId, shape.picture)
			picture.AnchorPoint = Vector2.new(0.5, 0.5)
			picture.Position = UDim2.new(0.5, 0, 0.5, -31)
			picture.Parent = b
			local name = text(band, 16, LIGHT, Furniture.defs[typeId].name)
			name.Position = UDim2.fromOffset(4, 4)
			name.Size = UDim2.new(1, -8, 0, 16)
			name.TextTruncate = Enum.TextTruncate.AtEnd
			local rare = text(band, 13, tier.color, tier.name)
			rare.Position = UDim2.fromOffset(4, 20)
			rare.Size = UDim2.new(1, -8, 0, 13)
			priceRow(band, "monies", tostring(tier.price))
			-- Which style it belongs to, so a room can be built to match.
			local set = Sets.of(typeId)
			if set then
				local style = text(b, 12, LIGHT, set.name)
				style.Name = "Style"
				style.BackgroundTransparency = 0.25
				style.BackgroundColor3 = DARK
				style.Position = UDim2.fromOffset(6, 6)
				style.AutomaticSize = Enum.AutomaticSize.X
				style.Size = UDim2.fromOffset(0, 18)
				pad(style, 6, 0)
				round(style, 5)
			end
			b.Activated:Connect(function()
				chosen = typeId
				choose(b)
				paintBuy()
			end)
		end
		paintOwned()
		if chosen and chosen ~= "door" and not Rarity.onSale(chosen, math.floor(workspace:GetServerTimeNow())) then
			chosen = nil
			choose(nil)
			paintBuy()
		end
	end
	-- "In your bag" on what you have already, and a red price on what costs
	-- more than you have.
	paintOwned = function()
		for _, shelf in pairs(shelves) do
			for _, b in ipairs(shelf.holder:GetChildren()) do
				if b:IsA("TextButton") then
					local n = owned[b.Name] or 0
					local tag = b:FindFirstChild("Owned") :: TextLabel?
					if n > 0 and not tag then
						local made = text(b, 12, ACCENT, "")
						made.Name = "Owned"
						made.BackgroundTransparency = 0.25
						made.BackgroundColor3 = DARK
						made.AnchorPoint = Vector2.new(1, 1)
						made.Position = UDim2.new(1, -6, 1, -68)
						made.AutomaticSize = Enum.AutomaticSize.X
						made.Size = UDim2.fromOffset(0, 18)
						pad(made, 6, 0)
						round(made, 5)
						tag = made
					end
					if tag then
						tag.Visible = n > 0
						tag.Text = Text.get("store.owned", { n = n })
					end
					local price = b:FindFirstChild("Price", true)
					if price and price:IsA("TextLabel") then
						price.TextColor3 = if Rarity.of(b.Name).price > purseNow.monies then Color3.fromRGB(255, 130, 110) else LIGHT
					end
				end
			end
		end
		paintBuy()
	end
	for _, shelfInfo in ipairs(Rarity.SHELVES) do
		local shape = LAYOUT[shelfInfo.id]
		local clockLabel = banner(items, shape.x, shape.width, Text.get("store." .. shelfInfo.id))
		local holder = Instance.new("Frame")
		holder.Name = "Shelf_" .. shelfInfo.id
		holder.Position = UDim2.fromOffset(shape.x, 44)
		holder.Size = UDim2.fromOffset(shape.width, 390)
		holder.BackgroundTransparency = 1
		holder.Parent = items
		shelves[shelfInfo.id] = { clock = clockLabel, holder = holder, upTo = 0 }
	end
	-- Always for sale: a door, which is how a suite gets another room.
	local doorCard = Instance.new("TextButton")
	doorCard.Name = "Door"
	doorCard.Position = UDim2.fromOffset(0, 446)
	doorCard.Size = UDim2.fromOffset(540, 50)
	doorCard.BackgroundColor3 = Color3.fromRGB(120, 78, 44)
	doorCard.BorderSizePixel = 0
	doorCard.Text = ""
	doorCard.AutoButtonColor = false
	round(doorCard, 10)
	local doorEdge = Instance.new("UIStroke")
	doorEdge.Name = "Edge"
	doorEdge.Thickness = 3
	doorEdge.Color = darker(doorCard.BackgroundColor3, 0.45)
	doorEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	doorEdge.Parent = doorCard
	doorCard.Parent = items
	local doorPicture = preview("door", 46)
	doorPicture.Size = UDim2.fromOffset(50, 50)
	doorPicture.Parent = doorCard
	local doorName = text(doorCard, 18, ACCENT, Text.get("store.door"))
	doorName.Position = UDim2.fromOffset(60, 6)
	doorName.Size = UDim2.fromOffset(200, 18)
	doorName.TextXAlignment = Enum.TextXAlignment.Left
	local doorNote = text(doorCard, 13, LIGHT, Text.get("store.door.help"))
	doorNote.Position = UDim2.fromOffset(60, 27)
	doorNote.Size = UDim2.fromOffset(250, 14)
	doorNote.TextXAlignment = Enum.TextXAlignment.Left
	local doorCost = text(doorCard, 18, LIGHT, "")
	doorCost.AnchorPoint = Vector2.new(1, 0)
	doorCost.Position = UDim2.new(1, -12, 0, 0)
	doorCost.Size = UDim2.new(0, 220, 1, 0)
	doorCost.TextXAlignment = Enum.TextXAlignment.Right
	paintDoorCard = function()
		doorCost.Text = if doorInfo.price then Text.get("price.monies", { n = doorInfo.price }) else Text.get("store.door.all")
		doorNote.Text = if doorInfo.have > 0 then Text.get("store.door.have", { n = doorInfo.have }) else Text.get("store.door.help")
		paintBuy()
	end
	paintDoorCard()
	doorCard.Activated:Connect(function()
		chosen = "door"
		choose(doorCard)
		paintBuy()
	end)
	buyBar.Name = "Buy"
	buyBar.Size = UDim2.fromOffset(552, 50)
	buyBar.Position = UDim2.fromOffset(568, 446)
	buyBar.BackgroundColor3 = ACCENT
	buyBar.TextSize = 18
	buyBar.Parent = items
	buyBar.Activated:Connect(function()
		if chosen then
			callbacks.onBuy(chosen)
		end
	end)
	local hint = text(items, 16, LIGHT, Text.get("shop.pick"))
	hint.Position = UDim2.fromOffset(568, 446)
	hint.Size = UDim2.fromOffset(552, 50)
	buyBar:GetPropertyChangedSignal("Visible"):Connect(function()
		hint.Visible = not buyBar.Visible
	end)
	paintBuy()
	hint.Visible = true

	-- Things that move, to make the big things look big. All of it is
	-- tweens that repeat by themselves: no code runs while they play.
	local function forever(object: Instance, seconds: number, goal: any, back: boolean, wait: number?)
		TweenService:Create(object, TweenInfo.new(seconds, if back then Enum.EasingStyle.Sine else Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, back, wait or 0), goal):Play()
	end
	local function sparkle(parent: Instance, x: number, y: number, size: number, wait: number, z: number)
		local star = Instance.new("Frame")
		star.Name = "Sparkle"
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Position = UDim2.new(0.5, x, 0.42, y)
		star.Size = UDim2.fromOffset(size, size)
		star.BackgroundTransparency = 1
		star.ZIndex = z
		for _, shape in ipairs({ Vector2.new(1, 0.28), Vector2.new(0.28, 1) }) do
			local bar = Instance.new("Frame")
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = UDim2.fromScale(shape.X, shape.Y)
			bar.BackgroundColor3 = Color3.new(1, 1, 1)
			bar.BorderSizePixel = 0
			bar.ZIndex = z
			bar.Parent = star
		end
		local scale = Instance.new("UIScale")
		scale.Scale = 0.1
		scale.Parent = star
		star.Parent = parent
		forever(scale, 0.7, { Scale = 1 }, true, wait)
	end
	-- Light fanning out from behind the picture, turning slowly.
	local function rays(parent: Instance, color: Color3, z: number)
		local wheel = Instance.new("Frame")
		wheel.Name = "Rays"
		wheel.AnchorPoint = Vector2.new(0.5, 0.5)
		wheel.Position = UDim2.fromScale(0.5, 0.42)
		wheel.Size = UDim2.fromOffset(10, 10)
		wheel.BackgroundTransparency = 1
		wheel.ZIndex = z
		for i = 1, 8 do
			local ray = Instance.new("Frame")
			ray.AnchorPoint = Vector2.new(0.5, 0.5)
			ray.Position = UDim2.fromScale(0.5, 0.5)
			ray.Size = UDim2.fromOffset(360, 26)
			ray.Rotation = i * 22.5
			ray.BackgroundColor3 = color
			ray.BackgroundTransparency = 0.8
			ray.BorderSizePixel = 0
			ray.ZIndex = z
			ray.Parent = wheel
		end
		wheel.Parent = parent
		forever(wheel, 24, { Rotation = 360 }, false)
	end
	-- A ribbon across the corner of a card.
	local function ribbon(parent: Instance, words: string, color: Color3)
		local tag = text(parent, 13, DARK, words)
		tag.Name = "Ribbon"
		tag.BackgroundTransparency = 0
		tag.BackgroundColor3 = color
		tag.AnchorPoint = Vector2.new(0.5, 0.5)
		tag.Position = UDim2.new(1, -44, 0, 26)
		tag.Size = UDim2.fromOffset(170, 22)
		tag.Rotation = 35
		tag.ZIndex = 25
	end

	-- The crates. Left: the special ones that are still to come. Right: the
	-- ones on sale, each with its own chances written out.
	builders.crates = function()
		local page = pagesOf.crates
		local soon = Instance.new("Frame")
		soon.Name = "Soon"
		soon.Size = UDim2.fromOffset(340, 496)
		soon.BackgroundColor3 = Color3.fromRGB(44, 30, 60)
		soon.BackgroundTransparency = 0.1
		soon.BorderSizePixel = 0
		soon.ClipsDescendants = true
		round(soon, 10)
		outline(soon, Color3.fromRGB(176, 104, 236), 2, 0.4)
		soon.Parent = page
		local soonTitle = text(soon, 20, Color3.fromRGB(214, 170, 255), Text.get("store.soon.title"))
		soonTitle.Position = UDim2.fromOffset(0, 12)
		soonTitle.Size = UDim2.new(1, 0, 0, 22)
		rays(soon, Color3.fromRGB(176, 104, 236), 1)
		-- A table with three covered crates on it.
		local top = Instance.new("Frame")
		top.Position = UDim2.fromOffset(24, 290)
		top.Size = UDim2.fromOffset(292, 18)
		top.BackgroundColor3 = Color3.fromRGB(122, 76, 44)
		top.BorderSizePixel = 0
		top.ZIndex = 3
		round(top, 4)
		top.Parent = soon
		for _, x in ipairs({ 44, 280 }) do
			local leg = Instance.new("Frame")
			leg.Position = UDim2.fromOffset(x, 306)
			leg.Size = UDim2.fromOffset(16, 70)
			leg.BackgroundColor3 = Color3.fromRGB(96, 58, 34)
			leg.BorderSizePixel = 0
			leg.ZIndex = 2
			leg.Parent = soon
		end
		for i, spot in ipairs({ { 78, 250, 3 }, { 262, 250, 3 }, { 170, 226, 4 } }) do
			local box = Glyphs.make("crate_soon", spot[3])
			box.Position = UDim2.fromOffset(spot[1], spot[2])
			box.ZIndex = 3 + i
			for _, dot in ipairs(box:GetChildren()) do
				(dot :: GuiObject).ZIndex = 3 + i
			end
			box.Parent = soon
			sparkle(soon, spot[1] - 170 + 20, spot[2] - 208 - 50, 14, i * 0.5, 9)
		end
		local soonWord = text(soon, 34, Color3.fromRGB(255, 226, 140), Text.get("store.soon"))
		soonWord.Position = UDim2.fromOffset(0, 396)
		soonWord.Size = UDim2.new(1, 0, 0, 36)
		soonWord.ZIndex = 9
		local soonNote = text(soon, 13, LIGHT, Text.get("store.soon.note"))
		soonNote.Position = UDim2.fromOffset(20, 438)
		soonNote.Size = UDim2.new(1, -40, 0, 44)
		soonNote.TextWrapped = true
		soonNote.ZIndex = 9

		local CRATE_COLORS = { wood = Color3.fromRGB(150, 98, 58), silver = Color3.fromRGB(120, 130, 150), gold = Color3.fromRGB(206, 150, 44) }
		local odds = text(page, 13, LIGHT, "")
		odds.Name = "Odds"
		odds.Position = UDim2.fromOffset(372, 330)
		odds.Size = UDim2.fromOffset(748, 96)
		odds.BackgroundTransparency = 0.15
		odds.BackgroundColor3 = DARK
		odds.TextWrapped = true
		odds.RichText = true
		odds.TextXAlignment = Enum.TextXAlignment.Left
		odds.TextYAlignment = Enum.TextYAlignment.Top
		pad(odds, 12, 10)
		round(odds, 10)
		local details = makeButton(Text.get("odds.button"), 110)
		details.Name = "Details"
		details.AnchorPoint = Vector2.new(1, 0)
		details.Position = UDim2.fromOffset(1112, 338)
		details.BackgroundColor3 = ACCENT
		details.TextSize = 15
		details.ZIndex = 3
		details.Parent = page
		details.Activated:Connect(function()
			require(script.Parent.Odds).show(lastCrate)
		end)
		local open = makeButton("", 420)
		open.Name = "OpenCrate"
		open.Size = UDim2.fromOffset(748, 56)
		open.Position = UDim2.fromOffset(372, 440)
		open.BackgroundColor3 = ACCENT
		open.TextSize = 18
		open.Parent = page
		local function paintCrate()
			local crate = Rarity.CRATE[lastCrate]
			local parts = {}
			for _, tier in ipairs(Rarity.TIERS) do
				local weight = Rarity.weight(crate, tier.id)
				if weight > 0 then
					table.insert(parts, string.format('<font color="#%s">%s %s%%</font>', tier.color:ToHex(), tier.name, tostring(weight)))
				end
			end
			local finishOdds = {}
			for _, finish in ipairs(Rarity.FINISHES) do
				table.insert(finishOdds, string.format('<font color="#%s">%s %s%%</font>', finish.color:ToHex(), finish.name, tostring(finish.chance * crate.finishes / 10)))
			end
			odds.Text = Text.get("shop.odds", { odds = table.concat(parts, "   "), finishes = table.concat(finishOdds, "   "), n = Rarity.PITY })
			payable(open, "monies", crate.price, Text.get("shop.open", { name = crate.name, n = crate.price }))
			for _, other in ipairs(Rarity.CRATES) do
				local b = page:FindFirstChild("Crate_" .. other.id)
				if b then
					tintPrice(b, "monies", other.price)
				end
			end
		end
		for i, crate in ipairs(Rarity.CRATES) do
			local b, band = card(page, 372 + (i - 1) * 254, 0, 240, 316, CRATE_COLORS[crate.id] or TILE)
			b.Name = "Crate_" .. crate.id
			if i >= 2 then
				rays(b, Color3.new(1, 1, 1), 1)
			end
			local picture = Glyphs.make("crate_" .. crate.id, 4 + math.min(i, 2))
			picture.Position = UDim2.new(0.5, 0, 0.42, 0)
			picture.ZIndex = 3
			for _, dot in ipairs(picture:GetChildren()) do
				(dot :: GuiObject).ZIndex = 3
			end
			picture.Parent = b
			if i >= 2 then
				sparkle(b, -70, -60, 16, 0, 6)
				sparkle(b, 74, -20, 12, 0.4, 6)
			end
			if i == 3 then
				sparkle(b, 50, -84, 20, 0.8, 6)
				sparkle(b, -80, 30, 12, 1.1, 6)
			end
			band.ZIndex = 10
			local name = text(band, 18, LIGHT, crate.name)
			name.Position = UDim2.fromOffset(0, 6)
			name.Size = UDim2.new(1, 0, 0, 20)
			name.ZIndex = 11
			priceRow(band, "monies", tostring(crate.price))
			for _, d in ipairs(band:GetDescendants()) do
				if d:IsA("GuiObject") then
					d.ZIndex = 11
				end
			end
			b.Activated:Connect(function()
				lastCrate = crate.id
				choose(b)
				paintCrate()
			end)
		end
		open.Activated:Connect(function()
			callbacks.onCrate(lastCrate)
		end)
		paintCrate()
		table.insert(onPurse, paintCrate)
		choose(page:FindFirstChild("Crate_" .. lastCrate) :: GuiObject)
	end
	tabButtons.crates.Activated:Connect(function()
		ready("crates")
		choose(pagesOf.crates:FindFirstChild("Crate_" .. lastCrate) :: GuiObject)
	end)

	-- The two money stores: four packs, each drawn bigger than the last (a few
	-- on the floor, a pouch, a chest, a golden chest that overflows).
	local Perks = require(script.Parent.Perks)
	local function packPage(id: string, packs: { any }, color: Color3)
		local page = pagesOf[id]
		local note = text(page, 16, LIGHT, Text.get("store." .. id .. ".note"))
		note.Position = UDim2.fromOffset(0, 0)
		note.Size = UDim2.new(1, 0, 0, 34)
		local pick = 1
		local pay = makeButton("", 420)
		local function paintPay()
			local pack = packs[pick]
			if id == "monies" then
				payable(pay, "habloxs", pack.price, Text.get("store.monies.buy", { n = pack.price }))
				for i, other in ipairs(packs) do
					local b = page:FindFirstChild("Pack_" .. i)
					if b then
						tintPrice(b, "habloxs", other.price)
					end
				end
			else
				local price = Perks.price("habloxs" .. pick)
				pay.Text = if price then Text.get("store.habloxs.pay", { h = grouped(pack.amount + pack.bonus), n = price }) else Text.get("store.habloxs.buy")
				pay.BackgroundColor3 = if price then ACCENT else LIGHT
				pay.BackgroundTransparency = if price then 0 else 0.45
			end
			-- What the pack is worth in time, so nobody has to guess.
			if id == "monies" then
				local hours = (pack.amount + pack.bonus) / Config.MONIES_PER_HOUR
				local shown = if hours < 1.5 then Text.get("store.play.one") else Text.get("store.play.many", { n = math.floor(hours + 0.5) })
				note.Text = Text.get("store.monies.note") .. ". " .. shown
			else
				-- What these Habloxs turn into, taking the biggest packs first.
				local left, monies = pack.amount + pack.bonus, 0
				for n = #Config.MONIES_PACKS, 1, -1 do
					local other = Config.MONIES_PACKS[n]
					monies += left // other.price * (other.amount + other.bonus)
					left %= other.price
				end
				note.Text = Text.get("store.habloxs.worth", { h = pack.amount + pack.bonus, m = grouped(monies) })
			end
		end
		local W, GAP = 236, 18
		local left = (1120 - (#packs * W + (#packs - 1) * GAP)) / 2
		for i, pack in ipairs(packs) do
			-- Bigger packs sit on a brighter card.
			local b, band = card(page, left + (i - 1) * (W + GAP), 44, W, 340, color:Lerp(Color3.new(1, 1, 1), (i - 1) * 0.06))
			b.Name = "Pack_" .. i
			if i >= 3 then
				rays(b, Color3.new(1, 1, 1), 1)
			end
			local picture = Glyphs.make("pack_" .. id .. i, 4 + math.ceil(i / 2))
			picture.Position = UDim2.new(0.5, 0, 0.4, 0)
			picture.ZIndex = 3
			for _, dot in ipairs(picture:GetChildren()) do
				(dot :: GuiObject).ZIndex = 3
			end
			picture.Parent = b
			-- A slow breath for the two biggest.
			if i >= 3 then
				local breath = Instance.new("UIScale")
				breath.Parent = picture
				forever(breath, 1.6, { Scale = 1.05 }, true)
			end
			for n = 1, (i - 1) * 2 do
				sparkle(b, ((n * 53) % 170) - 85, ((n * 37) % 150) - 95, 10 + (n % 3) * 5, n * 0.35, 6)
			end
			-- Only what can be counted: how much more it gives than the first pack.
			if pack.bonus > 0 then
				local more = math.floor(pack.bonus / pack.amount * 100 + 0.5)
				ribbon(b, Text.get("store.more", { n = more }), if i == #packs then Color3.fromRGB(255, 226, 140) else LIGHT)
			end
			band.Size = UDim2.new(1, 0, 0, 92)
			band.ZIndex = 20
			local amount = text(band, 26, LIGHT, tostring(pack.amount))
			amount.Position = UDim2.fromOffset(0, 8)
			amount.Size = UDim2.new(1, 0, 0, 26)
			amount.ZIndex = 21
			local bonus = text(band, 16, ACCENT, if pack.bonus > 0 then Text.get("store.bonus", { n = pack.bonus }) else "")
			bonus.Position = UDim2.fromOffset(0, 36)
			bonus.Size = UDim2.new(1, 0, 0, 16)
			bonus.ZIndex = 21
			if pack.price then
				priceRow(band, "habloxs", tostring(pack.price))
				for _, d in ipairs(band:GetDescendants()) do
					if d:IsA("GuiObject") then
						d.ZIndex = 21
					end
				end
			end
			b.Activated:Connect(function()
				pick = i
				choose(b)
				paintPay()
			end)
		end
		pay.Name = "Pay"
		pay.Size = UDim2.fromOffset(440, 56)
		pay.AnchorPoint = Vector2.new(0.5, 0)
		pay.Position = UDim2.new(0.5, 0, 0, 404)
		pay.BackgroundColor3 = ACCENT
		pay.TextSize = 18
		pay.Parent = page
		pay.Activated:Connect(function()
			if id == "monies" then
				callbacks.onExchange(pick)
			else
				Perks.buy("habloxs" .. pick)
			end
		end)
		paintPay()
		table.insert(onPurse, paintPay)
		if id == "habloxs" then
			Perks.watch(paintPay)
		end
	end
	builders.monies = function()
		packPage("monies", Config.MONIES_PACKS, Color3.fromRGB(176, 122, 36))
		choose(pagesOf.monies:FindFirstChild("Pack_1") :: GuiObject)
	end
	builders.habloxs = function()
		packPage("habloxs", Config.HABLOXS_PACKS, Color3.fromRGB(130, 70, 170))
		choose(pagesOf.habloxs:FindFirstChild("Pack_1") :: GuiObject)
	end
	for _, id in ipairs({ "monies", "habloxs" }) do
		tabButtons[id].Activated:Connect(function()
			ready(id)
			choose(pagesOf[id]:FindFirstChild("Pack_1") :: GuiObject)
		end)
	end
	tabButtons.items.Activated:Connect(function()
		chosen = nil
		choose(nil)
		paintBuy()
	end)
	-- Whole styles, three on sale each day (client/Styles).
	builders.styles = function()
		Styles.build(pagesOf.styles, {
			gui = gui, preview = preview, card = card, text = text, banner = banner, priceRow = priceRow, choose = choose, makeButton = makeButton,
			grouped = grouped, monies = function()
				return purseNow.monies
			end,
		}, callbacks)
	end
	tabButtons.styles.Activated:Connect(callbacks.onFound)
	-- Passes, looks for your name and the Welcome Pack (client/Vip).
	builders.vip = function()
		require(script.Parent.Vip).build(pagesOf.vip, {
			preview = preview, card = card, text = text, choose = choose, makeButton = makeButton, grouped = grouped, habloxs = function()
				return purseNow.habloxs
			end,
		})
	end
	tabButtons.vip.Activated:Connect(function()
		require(script.Parent.Vip).refresh()
	end)
	table.insert(onPurse, function()
		if storeTab == "vip" then
			require(script.Parent.Vip).refresh()
		end
	end)
	paintTabs()

	-- The clocks tick while the store is open; a shelf refills when its time is up.
	local function clock(seconds: number): string
		seconds = math.max(0, seconds)
		return if seconds >= 3600
			then string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
			else string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	task.spawn(function()
		while true do
			if shopPanel.Visible then
				local now = math.floor(workspace:GetServerTimeNow())
				for id, shelf in pairs(shelves) do
					if now >= shelf.upTo then
						fillShelf(id)
					end
					shelf.clock.Text = clock(shelf.upTo - now)
				end
			end
			task.wait(0.5)
		end
	end)

	-- What came out of a crate.
	revealPanel = makePanel("Reveal", gui)
	revealPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	revealPanel.Position = UDim2.fromScale(0.5, 0.4)
	revealPanel.ZIndex = 40
	makeTitle(revealPanel).Text = Text.get("shop.got")
	local revealPicture = Instance.new("Frame")
	revealPicture.Name = "Picture"
	revealPicture.Size = UDim2.fromOffset(240, 110)
	revealPicture.BackgroundColor3 = TILE
	revealPicture.BorderSizePixel = 0
	revealPicture.LayoutOrder = 2
	round(revealPicture, 10)
	outline(revealPicture, LIGHT, 3, 0)
	revealPicture.Parent = revealPanel
	local revealName = makeTitle(revealPanel)
	revealName.Name = "Name"
	revealName.LayoutOrder = 3
	local revealTier = makeTitle(revealPanel)
	revealTier.Name = "Tier"
	revealTier.TextSize = 14
	revealTier.LayoutOrder = 4
	local revealRow = Instance.new("Frame")
	revealRow.BackgroundTransparency = 1
	revealRow.AutomaticSize = Enum.AutomaticSize.XY
	revealRow.LayoutOrder = 5
	makeRow(revealRow, 8)
	revealRow.Parent = revealPanel
	local again = makeButton(Text.get("shop.again", { n = Rarity.CRATE_PRICE }), 150)
	again.Name = "Again"
	again.BackgroundColor3 = ACCENT
	again.LayoutOrder = 1
	again.Parent = revealRow
	again.Activated:Connect(function()
		callbacks.onCrate(lastCrate)
	end)
	-- In your own lounge: straight from the crate onto the floor.
	local placeNow = makeButton(Text.get("shop.placeNow"), 150)
	placeNow.Name = "PlaceNow"
	placeNow.LayoutOrder = 2
	placeNow.Parent = revealRow
	placeNow.Activated:Connect(function()
		local code = revealPanel:GetAttribute("Code")
		revealPanel.Visible = false
		table.clear(revealQueue)
		Hud.showShop(false)
		if type(code) == "string" then
			callbacks.onPlaceNow(code)
		end
	end)
	local revealClose = makeButton(Text.get("shop.nice"), 84)
	revealClose.LayoutOrder = 3
	revealClose.Parent = revealRow
	revealClose.Activated:Connect(function()
		revealPanel.Visible = false
		-- Rewards that came at the same moment are shown one after another.
		local nextCode = table.remove(revealQueue, 1)
		if nextCode then
			Hud.showReveal(nextCode.code, true, nextCode.crate)
		end
	end)

	roomsPanel = makePanel("RoomBrowser", gui)
	roomsPanel.AnchorPoint = Vector2.new(0, 0.5)
	roomsPanel.Position = UDim2.new(0, 104, 0.45, 0)
	roomsTitle = makeTitle(roomsPanel)
	roomsTitle.Text = Text.get("dock.places")
	-- (a full hotel has more lounges than fit on a screen, so it scrolls)
	roomsList = Instance.new("ScrollingFrame")
	roomsList.Name = "List"
	roomsList.BackgroundTransparency = 1
	roomsList.BorderSizePixel = 0
	roomsList.ScrollBarThickness = 6
	roomsList.ScrollBarImageColor3 = ACCENT
	roomsList.ScrollingDirection = Enum.ScrollingDirection.Y
	roomsList.CanvasSize = UDim2.new()
	roomsList.LayoutOrder = 2
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = roomsList
	local function fitList()
		local size = listLayout.AbsoluteContentSize / Fit.scale()
		roomsList.CanvasSize = UDim2.fromOffset(0, size.Y)
		roomsList.Size = UDim2.fromOffset(size.X + 10, math.min(size.Y, 420))
	end
	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitList)
	fitList()
	roomsList.Parent = roomsPanel

	-- Where we are, bottom left.
	local card = glass("RoomCard", gui)
	card.AnchorPoint = Vector2.new(0, 1)
	card.Position = UDim2.new(0, 8, 1, -8)
	pad(card, 12, 8)
	local cardList = Instance.new("UIListLayout")
	cardList.Padding = UDim.new(0, 3)
	cardList.SortOrder = Enum.SortOrder.LayoutOrder
	cardList.Parent = card
	roomLabel = makeTitle(card)
	roomLabel.Name = "RoomName"
	roomLabel.Text = ""
	roomDetail = makeTitle(card)
	roomDetail.Name = "RoomDetail"
	roomDetail.LayoutOrder = 2
	roomDetail.TextSize = 13
	roomDetail.TextColor3 = LIGHT
	roomDetail.TextTransparency = 0.25
	roomDetail.Text = ""
	-- The cosy score of the lounge we are in: five little stars and, for the
	-- owner, one idea for the next star.
	cosyRow = Instance.new("Frame")
	cosyRow.Name = "Cosy"
	cosyRow.BackgroundTransparency = 1
	cosyRow.Size = UDim2.fromOffset(150, 18)
	cosyRow.LayoutOrder = 2
	cosyRow.Visible = false
	cosyRow.Parent = card
	local cosyName = makeTitle(cosyRow)
	cosyName.TextSize = 13
	cosyName.TextColor3 = LIGHT
	cosyName.Position = UDim2.fromOffset(0, 2)
	cosyName.Text = Text.get("cosy.name")
	for i = 1, 5 do
		local star = Instance.new("Frame")
		star.Name = "Star" .. i
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Size = UDim2.fromOffset(10, 10)
		star.Position = UDim2.fromOffset(52 + i * 17, 9)
		star.Rotation = 45
		star.BorderSizePixel = 0
		star.BackgroundColor3 = TILE
		star.Parent = cosyRow
		cosyStars[i] = star
	end
	cosyHint = makeTitle(card)
	cosyHint.Name = "CosyHint"
	cosyHint.LayoutOrder = 2
	cosyHint.TextSize = 12
	cosyHint.TextColor3 = LIGHT
	cosyHint.TextTransparency = 0.35
	cosyHint.Visible = false
	-- Likes of the suite we are in; a guest can add one a day.
	likeButton = makeButton("", 150)
	likeButton.Name = "Like"
	likeButton.LayoutOrder = 3
	likeButton.Visible = false
	likeButton.Parent = card
	likeButton.Activated:Connect(function()
		if likeButton.AutoButtonColor then
			callbacks.onLike()
		end
	end)

	-- Telling the staff about a lounge that breaks the rules.
	flagButton = makeButton(Text.get("report.roomButton"), 150)
	flagButton.Name = "ReportRoom"
	flagButton.LayoutOrder = 6
	flagButton.Size = UDim2.fromOffset(150, 22)
	flagButton.TextSize = 12
	flagButton.BackgroundTransparency = 1
	flagButton.TextColor3 = LIGHT
	flagButton.TextTransparency = 0.3
	flagButton.Visible = false
	flagButton.Parent = card
	flagButton.Activated:Connect(function()
		Hud.showRoomReport()
	end)
	-- The guestbook of the lounge we are in.
	bookButton = makeButton("", 150)
	bookButton.Name = "Guestbook"
	bookButton.LayoutOrder = 4
	bookButton.Visible = false
	bookButton.BackgroundColor3 = TILE
	bookButton.TextColor3 = LIGHT
	bookButton.Parent = card
	bookPanel = makePanel("Guestbook", gui)
	bookPanel.AnchorPoint = Vector2.new(0, 1)
	bookPanel.Position = UDim2.new(0, 220, 1, -12)
	bookButton.Activated:Connect(function()
		bookPanel.Visible = not bookPanel.Visible
	end)
	newsPanel = makePanel("News", gui)
	newsPanel.AnchorPoint = Vector2.new(0.5, 0)
	newsPanel.Position = UDim2.new(0.5, 0, 0, 70)
	awayPanel = makePanel("Away", gui)
	awayPanel.AnchorPoint = Vector2.new(0.5, 0)
	awayPanel.Position = UDim2.new(0.5, 0, 0, 70)

	-- The wallet, top right.
	local wallet = glass("Wallet", gui)
	wallet.AnchorPoint = Vector2.new(1, 0)
	wallet.Position = UDim2.new(1, -8, 0, 8)
	pad(wallet, 10, 4)
	makeRow(wallet, 6)
	for i, kind in ipairs({ "monies", "habloxs" }) do
		local icon = iconButton(kind, Text.get("tip." .. kind), "below", 36, function()
			-- Each coin opens its own page of the store.
			local open = not shopPanel.Visible
			Hud.showShop(open)
			if open then
				openStoreTab(kind)
			end
		end)
		icon.LayoutOrder = i * 2
		icon.Parent = wallet
		local amount = makeTitle(wallet)
		amount.Name = kind
		amount.LayoutOrder = i * 2 + 1
		amount.TextColor3 = LIGHT
		amount.Text = "0"
		local shown = Instance.new("NumberValue")
		shown.Parent = amount
		shown.Changed:Connect(function(value)
			local digits = tostring(math.floor(value + 0.5))
			amount.Text = (string.gsub(string.gsub(string.reverse(digits), "(%d%d%d)", "%1,"), ",$", ""))
			amount.Text = string.reverse(amount.Text)
		end)
		purses[kind] = { shown = shown, scale = icon:FindFirstChild("Icon"):FindFirstChildOfClass("UIScale"), first = true }
	end
	-- The goals row, under the wallet: one button for each thing to aim for,
	-- each with a picture, a plain word, and a line of help under the mouse.
	local goals = glass("Goals", gui)
	goalsRow = goals
	goals.AnchorPoint = Vector2.new(1, 0)
	goals.Position = UDim2.new(1, -8, 0, 58)
	pad(goals, 4, 2)
	makeRow(goals, 2)
	local function goalButton(order: number, icon: string, tip: string, label: string, onClick: () -> ()): any
		local b = iconButton(icon, Text.get(tip), "below", 40, onClick)
		b.Name = "Goal_" .. string.sub(label, 6) -- "goal.tasks" -> "Goal_tasks"
		b.LayoutOrder = order
		b.Parent = goals
		labelled(b, Text.get(label), 62)
		return b
	end
	collectionPanel = makePanel("Collection", gui)
	collectionPanel.AnchorPoint = Vector2.new(1, 0)
	collectionPanel.Position = UDim2.new(1, -12, 0, 126)
	collectionPanel.ZIndex = 30
	levelPanel = makePanel("LevelRoad", gui)
	levelPanel.AnchorPoint = Vector2.new(1, 0)
	levelPanel.Position = UDim2.new(1, -12, 0, 126)
	levelPanel.ZIndex = 30
	local function openLevel(mode: string)
		collectionPanel.Visible = false
		if levelPanel.Visible and levelMode == mode then
			levelPanel.Visible = false
			return
		end
		levelMode = mode
		levelPanel.Visible = true
		paintLevel()
		firstHint(mode)
	end
	-- Today's tasks, with how many are done on a small badge.
	Hud.openLevel = openLevel
	local tasksButton = goalButton(1, "calendar", "tip.goalTasks", "goal.tasks", function()
		openLevel("tasks")
	end)
	taskBadge = Instance.new("TextLabel")
	taskBadge.Name = "Badge"
	taskBadge.AnchorPoint = Vector2.new(1, 0)
	taskBadge.Position = UDim2.new(1, -4, 0, 1)
	taskBadge.Size = UDim2.fromOffset(26, 15)
	taskBadge.BackgroundColor3 = ACCENT
	taskBadge.BorderSizePixel = 0
	taskBadge.Font = Enum.Font.Arcade
	taskBadge.TextSize = 12
	taskBadge.TextColor3 = DARK
	taskBadge.Text = ""
	taskBadge.Visible = false
	taskBadge.ZIndex = 5
	round(taskBadge, 4)
	local badgeScale = Instance.new("UIScale")
	badgeScale.Parent = taskBadge
	taskBadge.Parent = tasksButton
	-- Hotel Level: the word under the picture is the level itself, and a
	-- thin bar shows how far along it is.
	local levelButton = goalButton(2, "trophy", "tip.goalLevel", "goal.level", function()
		openLevel("level")
	end)
	levelButton.Name = "Level"
	levelChip = levelButton:FindFirstChild("Label") :: TextLabel
	levelChip.TextColor3 = ACCENT
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Position = UDim2.new(0.5, 0, 0, 2)
	track.Size = UDim2.new(1, -14, 0, 4)
	track.BackgroundColor3 = DARK
	track.BorderSizePixel = 0
	round(track, 2)
	track.Parent = levelButton
	levelBar = Instance.new("Frame")
	levelBar.Size = UDim2.fromScale(0, 1)
	levelBar.BackgroundColor3 = ACCENT
	levelBar.BorderSizePixel = 0
	round(levelBar, 2)
	levelBar.Parent = track
	-- The collection book.
	local bookChip = goalButton(3, "scroll", "tip.goalBook", "goal.book", function()
		levelPanel.Visible = false
		if collectionPanel.Visible then
			collectionPanel.Visible = false
		else
			callbacks.onCollection()
			firstHint("book")
		end
	end)
	bookChip.Name = "Book"
	-- The most liked lounges.
	goalButton(4, "star", "tip.goalTop", "goal.top", function()
		levelPanel.Visible = false
		collectionPanel.Visible = false
		if roomsPanel.Visible and roomsTitle.Text == Text.get("top.button") then
			roomsPanel.Visible = false
			return
		end
		callbacks.onTop()
		firstHint("top")
	end).Name = "Top"

	-- Music on and off; a red cross over the speaker means off.
	local muted = false
	local speaker
	speaker = goalButton(5, "speaker", "tip.mute", "goal.music", function()
		muted = not muted
		local icon = speaker:FindFirstChild("Icon") :: ImageLabel
		icon.ImageTransparency = if muted then 0.5 else 0
		(speaker:FindFirstChild("Off") :: ImageLabel).Visible = muted
		speaker:SetAttribute("Tip", Text.get(if muted then "tip.unmute" else "tip.mute"))
		hideTip(speaker)
		callbacks.onMute(muted)
	end)
	local off = makeIcon("cross", 18)
	off.Name = "Off"
	off.AnchorPoint = Vector2.new(1, 0)
	off.Position = UDim2.new(1, -8, 0, 4)
	off.Visible = false
	off.ZIndex = 2
	off.Parent = speaker
	-- Effects: the auras of rare pieces, full or calm (only on this screen).
	local calm = false
	local sparkle
	sparkle = goalButton(6, "gem_legendary", "tip.effects", "goal.effects", function()
		calm = not calm
		Players.LocalPlayer:SetAttribute("CalmEffects", calm);
		(sparkle:FindFirstChild("Icon") :: ImageLabel).ImageTransparency = if calm then 0.55 else 0
		sparkle:SetAttribute("Tip", Text.get(if calm then "tip.effectsOff" else "tip.effects"))
		hideTip(sparkle)
		Hud.toast(Text.get(if calm then "goal.effectsCalm" else "goal.effectsFull"))
	end)
	-- The season's free rewards; a badge counts those that are ready.
	local seasonButton = goalButton(0, "star", "tip.season", "goal.season", function()
		callbacks.onSeason()
	end)
	local flake = Glyphs.make("snowflake", 1)
	flake.Position = UDim2.new(0.5, 0, 0.5, -7);
	(seasonButton:FindFirstChild("Icon") :: ImageLabel).ImageTransparency = 1
	flake.Parent = seasonButton
	local ready = taskBadge:Clone()
	ready.Size = UDim2.fromOffset(18, 15)
	ready.Parent = seasonButton
	seasonButton.Visible = false
	Hud.setSeason = function(n: number?)
		Hud.opens.season = n ~= nil
		seasonButton.Visible = n ~= nil and Hud.isOpen("Goal_season")
		ready.Visible = n ~= nil and n > 0
		ready.Text = tostring(n)
	end
	table.insert(playOnly, goals) -- while editing, only the editing tools show

	testButton = iconButton("gift", Text.get("tip.founder"), "below", 32, function()
		founderPanel.Visible = not founderPanel.Visible
		if founderPanel.Visible then
			selectionPanel.Visible = false
			placingPanel.Visible = false
			Hud.showDoorPick(nil)
		end
	end)
	testButton.Name = "Founder"
	testButton.LayoutOrder = 10
	testButton.Visible = false
	testButton.Parent = wallet
end

-- The building blocks of this look, for the other on-screen pieces (Drawer).
Hud.kit = {
	DARK = DARK,
	PANEL = PANEL,
	TILE = TILE,
	LIGHT = LIGHT,
	ACCENT = ACCENT,
	BAR_HEIGHT = BAR_HEIGHT,
	tween = tween,
	round = round,
	outline = outline,
	pad = pad,
	springy = springy,
	makeRow = makeRow,
	makePanel = makePanel,
	preview = preview,
	showTip = showTip,
	hideTip = hideTip,
	monies = function(): number
		return purseNow.monies
	end,
}

-- Something that only shows while editing the room.
function Hud.addEditOnly(object: GuiObject)
	table.insert(editOnly, object)
	object.Visible = editButton:GetAttribute("On") == true
end

-- Opens the little box for saying something.
function Hud.focusChat()
	emoteTray.Visible = false
	sayTray.Visible = true
	task.defer(function()
		sayBox:CaptureFocus()
	end)
end

-- item = the selected piece (or nil to hide the panel).
function Hud.showSelection(item)
	if not selectionPanel then
		return
	end
	if not item then
		selectionPanel.Visible = false
		return
	end
	local helper = editButton:GetAttribute("Helper") == true
	putAwayButton.Visible = not helper
	local def = Furniture.defs[item.type]
	selectionTitle.Text = if Rarity.ownable(item.type) then Rarity.of(item.type).name .. " " .. Rarity.title(item.type, item.finish, item.serial) else def.name
	selectionTitle.TextColor3 = if Rarity.ownable(item.type) then Rarity.of(item.type).color else ACCENT
	nudgeRow.Visible = Furniture.nudges(def)
	local set = Sets.of(item.type)
	selectionStyle.Text = if set then Text.get("edit.partOf", { name = set.name }) else ""
	selectionStyle.Visible = set ~= nil
	rotateButton.Visible = #def.rotations > 1
	tintRow.Visible = def.tint ~= nil and not helper
	if def.tint and def.kit then
		tintDots[0].BackgroundColor3 = Color3.fromHex(string.format("%06x", def.kit[def.tint][2]))
		for n, dot in pairs(tintDots) do
			local ring = dot:FindFirstChildOfClass("UIStroke")
			if ring then
				ring.Thickness = if (item.tint or 0) == n then 2 else 0
			end
		end
	end
	selectionPanel.Visible = true
	if playerPanel then
		playerPanel.Visible = false
	end
	Hud.showSuite(nil)
end

-- Shows the menu for another player (or hides it with nil).
function Hud.showPlayer(player: Player?)
	if not playerPanel then
		return
	end
	shownPlayer = player
	if player then
		Hud.showSuite(nil)
		selectionPanel.Visible = false
		playerTitle.Text = player.DisplayName .. " (@" .. player.Name .. ")"
		local rank = player:GetAttribute("Designer")
		if type(rank) == "number" then
			playerTitle.Text ..= "\n" .. Text.get("designer." .. rank)
		end
		muteButton.Text = Text.get(if mutedIds[player.UserId] then "player.unmute" else "player.mute")
	end
	playerPanel.Visible = player ~= nil
end

-- Who we have muted (so the button says the right thing).
function Hud.setMuted(ids: { [number]: boolean })
	mutedIds = ids
	if shownPlayer then
		muteButton.Text = Text.get(if mutedIds[shownPlayer.UserId] then "player.unmute" else "player.mute")
	end
end

-- The "what happened?" panel for reporting somebody (nil hides it).
function Hud.showReport(player: Player?)
	reportPlayer = player
	reportRoom = false
	if player then
		reportTitle.Text = Text.get("report.title", { name = player.DisplayName })
	end
	reportPanel.Visible = player ~= nil
end

-- The same panel about the lounge we are standing in.
function Hud.showRoomReport()
	reportPlayer = nil
	reportRoom = true
	reportTitle.Text = Text.get("report.roomTitle")
	reportPanel.Visible = true
end

-- The furniture shelf shows while editing.
-- A helper in somebody else's lounge only moves things: no bag, no doors.
function Hud.setEditing(on: boolean, helper: boolean?)
	editButton:SetAttribute("Helper", helper == true)
	for _, object in ipairs(editOnly) do
		object.Visible = on and not helper
	end
	for _, object in ipairs(playOnly) do
		object.Visible = not on
	end
	emoteTray.Visible = false
	sayTray.Visible = false
	editButton:SetAttribute("On", on)
	-- While editing, the card is only the stars: the drawer needs the room.
	for _, b in ipairs({ likeButton, bookButton }) do
		b.Visible = not on and b:GetAttribute("Here") == true
	end
	if on then
		callbacks.onWindow() -- the phone goes away too
		levelPanel.Visible = false
		collectionPanel.Visible = false
		firstHint("edit")
	end
	editButton.BackgroundTransparency = if on then 0.2 else 1
	local icon = editButton:FindFirstChild("Icon") :: ImageLabel
	icon.ImageRectOffset = IconSheet[if on then "tick" else "hammer"]
	hideTip(editButton)
	editButton:SetAttribute("Tip", Text.get(if on then "tip.done" else "tip.edit"))
	local label = editButton:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.Text = Text.get(if on then "dock.done" else "dock.edit")
	end
end

-- The host asked us to help arrange the room (or no longer does).
function Hud.setHelping(on: boolean)
	if not inMySuite then
		editButton.Visible = on
	end
end

-- Shows which room we're in. data = the server's snapshot.
function Hud.setRoom(data)
	editButton.Visible = data.canEdit
	inMySuite = data.mine
	-- The key button takes you home; once you are home it opens your
	-- lounge's settings, and says so.
	if homeButton then
		local label = homeButton:FindFirstChild("Label")
		if label and label:IsA("TextLabel") then
			label.Text = Text.get(if data.mine then "dock.homeIn" else "dock.home")
		end
		hideTip(homeButton)
		homeButton:SetAttribute("Tip", Text.get(if data.mine then "tip.homeIn" else "tip.home") .. (if Text.touch() then "" else "  [H]"))
	end
	for _, b in ipairs(ownerButtons) do
		b.Visible = data.mine
	end
	if data.title then
		roomLabel.Text = Text.get(data.title.key, data.title.args)
		roomDetail.Text = Text.get((string.gsub(data.title.key, "^room", "card")))
		return
	end
	roomLabel.Text = if data.mine then Text.get("room.mine") else Text.get("room.theirs", { name = data.ownerName })
	local parts = {}
	if data.address then
		table.insert(parts, Text.get("card.suite", { n = data.address }))
	end
	if data.number > 1 then
		table.insert(parts, Text.get("room.number", { n = data.number }))
	end
	if data.floor > 0 then
		table.insert(parts, Text.get("floor." .. data.floor))
	end
	local owner = Players:GetPlayerByUserId(data.ownerId)
	local rank = owner and owner:GetAttribute("Designer")
	if type(rank) == "number" then
		table.insert(parts, Text.get("designer." .. rank))
	end
	local text = table.concat(parts, ", ")
	if not data.mine then
		text ..= " " .. Text.get("room.visiting")
	elseif data.saving == false then
		text ..= " " .. Text.get("room.notSaved")
	end
	roomDetail.Text = text
end


-- The numbers roll to their new value, and the icon hops when you gain some.
function Hud.setWallet(data)
	purseNow.monies, purseNow.habloxs = data.coins or 0, data.credits or 0
	paintOwned()
	for _, paint in ipairs(onPurse) do
		paint()
	end
	for kind, amount in pairs({ monies = data.coins, habloxs = data.credits }) do
		if storeAmounts[kind] then
			storeAmounts[kind].Text = grouped(amount)
		end
		local purse = purses[kind]
		if purse.first then
			purse.first = false
			purse.shown.Value = amount
		elseif purse.goal ~= amount then
			local gain = amount - purse.goal
			local label = purse.shown.Parent :: GuiObject
			local under = label.AbsolutePosition + Vector2.new(label.AbsoluteSize.X / 2, label.AbsoluteSize.Y + 2)
			if gain > 0 then
				-- Coins fly in from where the player last pressed, then the number rolls.
				local from = if lastClick.Magnitude > 0 then lastClick else layer().AbsoluteSize / 2
				flyTo(kind, math.clamp(math.ceil(gain / 40), 3, 9), from, label)
				floatText("+" .. gain, under, if kind == "monies" then ACCENT else Color3.fromRGB(230, 150, 255))
				task.delay(0.6, function()
					purse.scale.Scale = 1.5
					tween(purse.scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Bounce)
				end)
			else
				floatText(tostring(gain), under, Color3.fromRGB(255, 130, 120))
			end
			tween(purse.shown, 0.9, { Value = amount })
		end
		purse.goal = amount
	end
	if data.level then
		local grew = data.level > levelNow.level
		local more = data.level > levelNow.level or (data.level == levelNow.level and data.into > levelNow.into)
		if more and levelNow.need > 0 and levelBar.Parent then
			-- The bar flashes when it grows.
			local track = levelBar.Parent :: GuiObject
			local shine = Instance.new("Frame")
			shine.BorderSizePixel = 0
			shine.BackgroundColor3 = Color3.new(1, 1, 1)
			shine.BackgroundTransparency = 0.2
			shine.Size = UDim2.fromScale(1, 1)
			shine.ZIndex = levelBar.ZIndex + 1
			shine.Parent = track
			tween(shine, 0.7, { BackgroundTransparency = 1 })
			Debris:AddItem(shine, 0.8)
		end
		levelNow = { level = data.level, into = data.into, need = data.need }
		Hud.opens.known = true
		Hud.openButtons()
		levelChip.Text = Text.get("level.chip", { n = data.level })
		tween(levelBar, 0.6, { Size = UDim2.fromScale(if data.need > 0 then data.into / data.need else 1, 1) })
		if grew or levelPanel.Visible then
			paintLevel()
		end
	end
	testButton.Visible = data.founder == true
	if not data.founder then
		founderPanel.Visible = false
	end
end

local function makeLine(order: number): Frame
	local line = Instance.new("Frame")
	line.BackgroundTransparency = 1
	line.AutomaticSize = Enum.AutomaticSize.XY
	line.LayoutOrder = order
	makeRow(line, 8)
	line.Parent = suiteBody
	return line
end

local function makeNote(order: number, text: string, color: Color3?)
	local t = makeTitle(suiteBody)
	t.TextSize = 15
	t.TextColor3 = color or LIGHT
	t.LayoutOrder = order
	t.Text = text
end

-- A button that asks once more before spending: first click shows the price.
local armed: TextButton? = nil
local function disarm()
	if armed then
		armed.Text = armed:GetAttribute("Label")
		armed.BackgroundColor3 = LIGHT
		armed = nil
	end
	callbacks.onPreviewGrow(nil)
end
local function payButton(parent: Instance, order: number, name: string, text: string, price: number, onArm: (() -> ())?, onPay: () -> ())
	local b = makeButton(text, 124)
	b.Name = name
	b.LayoutOrder = order
	b:SetAttribute("Label", text)
	b.Parent = parent
	b.Activated:Connect(function()
		if armed == b then
			disarm()
			onPay()
		else
			disarm()
			armed = b
			b.Text = Text.get("suite.sure", { n = price })
			b.BackgroundColor3 = ACCENT
			if onArm then
				onArm()
			end
		end
	end)
end

-- Fills the "My suite" window (or hides it with nil).
function Hud.showSuite(data)
	if not suitePanel then
		return
	end
	disarm()
	suiteData = data
	suitePanel.Visible = data ~= nil
	for _, child in ipairs(suiteBody:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if not data then
		return
	end
	selectionPanel.Visible = false
	playerPanel.Visible = false
	makeNote(1, Text.get("suite.info", { w = data.width, d = data.depth, floor = Text.get("floor." .. data.floor), rooms = data.rooms, max = require(script.Parent.Perks).state.limits.rooms }))

	-- The open house: what it is for, or how long it still lasts.
	if data.mayOpen then
		makeNote(2, Text.get("open.title"), ACCENT)
		makeNote(3, if data.open then Text.get("open.on", { n = data.open.minutes }) else Text.get("open.help", { n = OpenHouse.MINUTES }))
		local line: Frame
		for i, idea in ipairs(OpenHouse.IDEAS) do
			if i % 3 == 1 then
				line = makeLine(4 + i // 3)
			end
			local text = Text.get("open." .. idea)
			local b = makeButton(text, #text * 10 + 16)
			b.Name = "Open_" .. idea
			b.LayoutOrder = i
			b.BackgroundColor3 = if data.open and data.open.idea == idea then ACCENT else LIGHT
			b.Parent = line
			b.Activated:Connect(function()
				callbacks.onOpenHouse(idea)
			end)
		end
		if data.open then
			local stop = makeButton(Text.get("open.stop"), 160)
			stop.Name = "Open_stop"
			stop.LayoutOrder = 6
			stop.Parent = suiteBody
			stop.Activated:Connect(function()
				callbacks.onOpenHouse(nil)
			end)
			-- First in the Places list, for a few Habloxs.
			local Perks = require(script.Parent.Perks)
			local lit = Perks.state.spotlight
			local first = makeButton(Text.get(if lit then "spotlight.lit" else "spotlight.buy", { n = require(Shared.Robux).SPOTLIGHT }), 330)
			first.Name = "Open_spotlight"
			first.LayoutOrder = 6
			first.BackgroundColor3 = if lit then ACCENT else LIGHT
			first.Parent = suiteBody
			first.Activated:Connect(function()
				if not lit then
					Perks.send("spotlight")
				end
			end)
		end
	end
	-- Growing the room and adding rooms happen in edit mode now.
	makeNote(7, Text.get("suite.who"), ACCENT)
	local modes = makeLine(8)
	for i, mode in ipairs(Access.MODES) do
		local text = Text.get("mode." .. mode)
		local b = makeButton(text, #text * 10 + 16)
		b.Name = "Mode_" .. mode
		b.LayoutOrder = i
		b.BackgroundColor3 = if mode == data.mode then ACCENT else LIGHT
		b.Parent = modes
		b.Activated:Connect(function()
			callbacks.onSetMode(mode)
		end)
	end
	makeNote(9, Text.get("mode." .. data.mode .. ".help"))

	if #data.people > 0 then
		makeNote(10, Text.get("suite.people"), ACCENT)
		local scroll = Instance.new("ScrollingFrame")
		scroll.LayoutOrder = 11
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 6
		scroll.Size = UDim2.fromOffset(380, math.min(#data.people, 3) * 36)
		scroll.CanvasSize = UDim2.fromOffset(0, #data.people * 36)
		scroll.Parent = suiteBody
		for i, person in ipairs(data.people) do
			local name = Instance.new("TextLabel")
			name.BackgroundTransparency = 1
			name.Position = UDim2.fromOffset(0, (i - 1) * 36)
			name.Size = UDim2.fromOffset(320, 30)
			name.Font = Enum.Font.Arcade
			name.TextSize = 15
			name.TextColor3 = LIGHT
			name.TextTruncate = Enum.TextTruncate.AtEnd
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = Text.get("suite." .. person.kind, { name = person.name })
			name.Parent = scroll
			local remove = makeButton("X", 30)
			remove.Position = UDim2.fromOffset(330, (i - 1) * 36 + 2)
			remove.Parent = scroll
			remove.Activated:Connect(function()
				callbacks.onForget(person.userId)
			end)
		end
	end
end

-- The camera turned: the sides have other names now.
function Hud.refreshSuite()
	if suiteData then
		Hud.showSuite(suiteData)
	end
end

local function showBell()
	local visitor = bells[1]
	bellPanel.Visible = visitor ~= nil
	if visitor then
		(bellPanel:FindFirstChild("Title") :: TextLabel).Text = Text.get("bell.title", { name = visitor.name })
	end
end

function Hud.addBell(visitor)
	Hud.removeBell(visitor.userId)
	table.insert(bells, visitor)
	showBell()
end

function Hud.removeBell(userId: number)
	for i = #bells, 1, -1 do
		if bells[i].userId == userId then
			table.remove(bells, i)
		end
	end
	showBell()
end

-- Fills the room browser with the server's entries
-- (or hides it with nil).
-- Today's tasks changed (or the day's reward was paid).
local taskCount = -1
function Hud.setTasks(data: any)
	todayNow = data
	-- A small badge on the Tasks button keeps today's goal in sight.
	if type(data) == "table" and type(data.list) == "table" and #data.list > 0 and taskBadge then
		local done = 0
		for _, task in ipairs(data.list) do
			if task.got then
				done += 1
			end
		end
		taskBadge.Visible = true
		taskBadge.Text = if done >= #data.list then Text.get("goal.done") else done .. "/" .. #data.list
		taskBadge.BackgroundColor3 = if done >= #data.list then Color3.fromRGB(130, 220, 160) else ACCENT
		if taskCount >= 0 and done > taskCount then
			-- One more done: the badge jumps.
			local scale = taskBadge:FindFirstChildOfClass("UIScale") :: UIScale
			scale.Scale = 1.8
			tween(scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		taskCount = done
	end
	if levelPanel and levelPanel.Visible then
		paintLevel()
	end
end

-- The cosy score of the lounge we are in. nil = not in a lounge.
-- gained = it just went up, so the new star pops.
function Hud.setCosy(data: { stars: number, hint: string? }?, mine: boolean?, gained: boolean?)
	cosyRow.Visible = data ~= nil
	cosyHint.Visible = data ~= nil and mine == true and data.hint ~= nil
	if not data then
		return
	end
	if data.hint then
		cosyHint.Text = Text.get(data.hint)
	end
	for i, star in ipairs(cosyStars) do
		local on = i <= data.stars
		star.BackgroundColor3 = if on then ACCENT else TILE
		if on and gained and i == data.stars then
			star.Size = UDim2.fromOffset(22, 22)
			TweenService:Create(star, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(10, 10) }):Play()
		else
			star.Size = UDim2.fromOffset(10, 10)
		end
	end
end

-- The likes of the suite we are in. nil = not in a suite.
function Hud.setLikes(data: { likes: number, mine: boolean, liked: boolean }?)
	likeButton:SetAttribute("Here", data ~= nil)
	likeButton.Visible = data ~= nil and editButton:GetAttribute("On") ~= true
	flagButton.Visible = data ~= nil and not data.mine
	if not data then
		return
	end
	local can = not data.mine and not data.liked
	likeButton.AutoButtonColor = can
	likeButton.BackgroundColor3 = if can then ACCENT else TILE
	likeButton.TextColor3 = if can then DARK else LIGHT
	likeButton.Text = Text.get(if can then "like.button" elseif data.mine then "like.mine" else "like.liked", { n = data.likes })
end

-- The guestbook of the lounge we are in: its stamps, and (for a guest who
-- has not stamped today) the stamps to pick from. nil = not in a lounge.
local STAMP_COLORS = { Color3.fromRGB(240, 120, 110), Color3.fromRGB(255, 196, 92), Color3.fromRGB(200, 140, 255), Color3.fromRGB(255, 150, 190), Color3.fromRGB(255, 226, 120), Color3.fromRGB(120, 200, 230), Color3.fromRGB(130, 220, 160), Color3.fromRGB(250, 246, 236) }
function Hud.setGuestbook(data: { list: { any }, mine: boolean, stamped: boolean }?)
	bookButton:SetAttribute("Here", data ~= nil)
	bookButton.Visible = data ~= nil and editButton:GetAttribute("On") ~= true
	if not data then
		bookPanel.Visible = false
		return
	end
	bookButton.Text = Text.get("book.button", { n = #data.list })
	for _, child in ipairs(bookPanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	makeTitle(bookPanel).Text = Text.get("book.title")
	local function line(order: number, text: string, color: Color3?, size: number?): TextLabel
		local l = makeTitle(bookPanel)
		l.LayoutOrder = order
		l.TextSize = size or 14
		l.TextColor3 = color or LIGHT
		l.Text = text
		return l
	end
	if not data.mine then
		if data.stamped then
			line(2, Text.get("book.done")).TextTransparency = 0.3
		else
			line(2, Text.get("book.pick"))
			local grid = Instance.new("Frame")
			grid.BackgroundTransparency = 1
			grid.Size = UDim2.fromOffset(4 * 100, 2 * 34)
			grid.LayoutOrder = 3
			local cells = Instance.new("UIGridLayout")
			cells.CellSize = UDim2.fromOffset(96, 30)
			cells.CellPadding = UDim2.fromOffset(4, 4)
			cells.SortOrder = Enum.SortOrder.LayoutOrder
			cells.Parent = grid
			for i = 1, 8 do
				local b = makeButton(Text.get("stamp." .. i), 96)
				b.LayoutOrder = i
				b.TextSize = 13
				b.BackgroundColor3 = STAMP_COLORS[i]
				b.Parent = grid
				b.Activated:Connect(function()
					confetti(b.AbsolutePosition + b.AbsoluteSize / 2, 24)
					callbacks.onStamp(i)
				end)
			end
			grid.Parent = bookPanel
		end
	end
	if #data.list == 0 then
		line(4, Text.get("book.empty")).TextTransparency = 0.3
	end
	for i, entry in ipairs(data.list) do
		if i > 12 then
			break
		end
		local when = if entry.days <= 0 then Text.get("book.today") else Text.get("book.days", { n = entry.days })
		line(4 + i, Text.get("stamp." .. entry.stamp) .. "  " .. entry.name .. "  (" .. when .. ")", STAMP_COLORS[entry.stamp], 13)
	end
end

-- The collection book: every piece there is, by rarity. Found ones show
-- their name in their rarity's colour; the rest are question marks.
local collectionRun = 0
local bookAt: { kind: string, id: string }? = nil -- the next book opens at this set or piece
function Hud.openBookAt(kind: string, id: string)
	bookAt = { kind = kind, id = id }
end
local onPolished: ((any) -> ())? = nil -- the open book, waiting for a new star
function Hud.setPolished(data: { type: string, stars: number, spares: number })
	Hud.toast(Text.get("polish.up", { name = Furniture.defs[data.type].name, n = data.stars }))
	if onPolished then
		onPolished(data)
	end
end

function Hud.showCollection(data: { ids: { string }, count: number, paid: number, stars: { [string]: number }, spares: { [string]: number } })
	for _, child in ipairs(collectionPanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local found: { [string]: boolean } = {}
	for _, id in ipairs(data.ids) do
		found[id] = true
	end
	local all: { string } = {}
	for _, id in ipairs(Furniture.order) do
		if Rarity.ownable(id) and (found[id] or Sets.out(id, os.time())) then
			table.insert(all, id)
		end
	end
	table.sort(all, function(a, b)
		local ra, rb = Rarity.RANK[Rarity.of(a).id], Rarity.RANK[Rarity.of(b).id]
		return if ra ~= rb then ra < rb else Furniture.defs[a].name < Furniture.defs[b].name
	end)
	makeTitle(collectionPanel).Text = Text.get("col.title", { n = data.count, all = #all })
	local nextStep = Sets.MILESTONES[data.paid + 1]
	local hint = makeTitle(collectionPanel)
	hint.LayoutOrder = 2
	hint.TextSize = 13
	hint.TextColor3 = LIGHT
	hint.Text = if nextStep then Text.get("col.next", { n = nextStep[1], m = nextStep[2] }) else Text.get("col.done")
	-- The sets: gold once every piece of one has been found.
	local setsHint = makeTitle(collectionPanel)
	setsHint.LayoutOrder = 2
	setsHint.TextSize = 13
	setsHint.TextColor3 = LIGHT
	setsHint.TextTransparency = 0.25
	setsHint.Text = Text.get("set.hint", { m = Sets.REWARD })
	local setsRow = Instance.new("Frame")
	setsRow.Name = "Sets"
	setsRow.BackgroundTransparency = 1
	setsRow.LayoutOrder = 2
	local setsTall = math.ceil((#Sets.LIST + 2) / 4) * 24
	setsRow.Size = UDim2.fromOffset(4 * 134, setsTall)
	local setCells = Instance.new("UIGridLayout")
	setCells.CellSize = UDim2.fromOffset(130, 22)
	setCells.CellPadding = UDim2.fromOffset(4, 2)
	setCells.SortOrder = Enum.SortOrder.LayoutOrder
	setCells.Parent = setsRow
	-- Every piece as a picture, rarest last. One you have not found yet is
	-- a question mark in its rarity's colour; hover for the name.
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Pieces"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.LayoutOrder = 3
	-- (a low screen gets a shorter list, so the window ends above the edge)
	grid.Size = UDim2.fromOffset(4 * 134, math.clamp(screen.AbsoluteSize.Y / Fit.scale() - 300 - setsTall, 130, 290))
	grid.CanvasSize = UDim2.new()
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.ScrollBarThickness = 5
	grid.ScrollBarImageColor3 = ACCENT
	pad(grid, 3, 3)
	local cells = Instance.new("UIGridLayout")
	cells.CellSize = UDim2.fromOffset(60, 60)
	cells.CellPadding = UDim2.fromOffset(5, 5)
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.Parent = grid
	-- The strip under the pictures: the piece you pressed, its stars, and
	-- what one more star takes (shared/Polish).
	local strip = Instance.new("Frame")
	strip.Name = "Polish"
	strip.LayoutOrder = 4
	strip.Size = UDim2.fromOffset(4 * 134, 54)
	strip.BackgroundColor3 = TILE
	strip.BackgroundTransparency = 0.3
	strip.BorderSizePixel = 0
	round(strip, 8)
	local function words(y: number, size: number, color: Color3): TextLabel
		local t = makeTitle(strip)
		t.AutomaticSize = Enum.AutomaticSize.None
		t.Position = UDim2.fromOffset(12, y)
		t.Size = UDim2.fromOffset(270, 18)
		t.TextSize = size
		t.TextColor3 = color
		t.TextTruncate = Enum.TextTruncate.AtEnd
		return t
	end
	local stripName = words(8, 15, LIGHT)
	local stripStars = words(28, 14, ACCENT)
	local polishButton = makeButton("", 236)
	polishButton.Name = "Do"
	polishButton.AnchorPoint = Vector2.new(1, 0.5)
	polishButton.Position = UDim2.new(1, -8, 0.5, 0)
	polishButton.Size = UDim2.fromOffset(236, 38)
	polishButton.TextSize = 13
	polishButton.TextWrapped = true
	polishButton.Parent = strip
	local chosen: string? = nil
	local marks: { [string]: TextLabel } = {}
	local function paintStrip()
		polishButton.Visible = chosen ~= nil
		if not chosen then
			stripName.Text = Text.get("polish.hint")
			stripName.Size = UDim2.fromOffset(510, 18)
			stripStars.Text = Text.get("polish.hint2")
			stripStars.Size = UDim2.fromOffset(510, 18)
			return
		end
		stripName.Size, stripStars.Size = UDim2.fromOffset(270, 18), UDim2.fromOffset(270, 18)
		local id = chosen
		local stars = Polish.stars(data.stars, id)
		local have = data.spares[id] or 0
		local need, price = Polish.cost(id, stars)
		stripName.Text = Furniture.defs[id].name
		stripName.TextColor3 = Rarity.of(id).color
		stripStars.Text = Polish.text(stars)
		local ready = false
		if not need or not price then
			polishButton.Text = Text.get(if Polish.can(id) then "polish.max" else "polish.never")
		else
			ready = have >= need and purseNow.monies >= price
			polishButton.Text = Text.get("polish.do", { s = stars + 1, have = math.min(have, need), n = need, m = grouped(price) })
		end
		polishButton.BackgroundColor3 = if ready then ACCENT else LIGHT
		polishButton.BackgroundTransparency = if ready then 0 else 0.35
		polishButton.AutoButtonColor = ready
	end
	polishButton.Activated:Connect(function()
		local id = chosen
		if not id then
			return
		end
		local need = Polish.cost(id, Polish.stars(data.stars, id))
		if need then
			callbacks.onPolish(id)
		end
	end)
	onPolished = function(news)
		data.stars[news.type] = news.stars
		data.spares[news.type] = news.spares
		local mark = marks[news.type]
		if mark and mark.Parent then
			mark.Text = Polish.text(news.stars)
			mark.TextSize = 22
			tween(mark, 0.5, { TextSize = 11 }, Enum.EasingStyle.Back)
			local dot = (mark.Parent :: Instance):FindFirstChild("Ready")
			local need = Polish.cost(news.type, news.stars)
			if dot and not (need and news.spares >= need) then
				dot:Destroy()
			end
		end
		paintStrip()
	end
	paintStrip()
	-- Shows the pieces of one set (or all of them, or the ones in no set).
	-- One set is short enough to show the shape of what is still missing.
	local function fill(pieces: { string })
		local shapes = #pieces <= 20
		collectionRun += 1
		local run = collectionRun
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		grid.CanvasPosition = Vector2.zero
		task.spawn(function()
			for i, id in ipairs(pieces) do
				if run ~= collectionRun then
					return
				end
				local tier = Rarity.of(id)
				local cell = Instance.new("Frame")
				cell.Name = id
				cell.LayoutOrder = i
				cell.BackgroundColor3 = TILE
				cell.BackgroundTransparency = if found[id] then 0 else 0.55
				cell.BorderSizePixel = 0
				round(cell, 7)
				outline(cell, tier.color, 2, if found[id] then 0.1 else 0.6)
				if found[id] or shapes then
					local shown = preview(id, 54)
					shown.Size = UDim2.fromScale(1, 1)
					shown.Parent = cell
					if not found[id] then
						for _, part in ipairs({ shown, unpack(shown:GetDescendants()) }) do
							if part:IsA("ViewportFrame") or part:IsA("ImageLabel") then
								part.ImageColor3 = Color3.new()
								part.ImageTransparency = 0.35
							end
						end
					end
				else
					local q = Instance.new("TextLabel")
					q.BackgroundTransparency = 1
					q.Size = UDim2.fromScale(1, 1)
					q.Font = Enum.Font.Arcade
					q.TextSize = 26
					q.TextColor3 = tier.color
					q.TextTransparency = 0.45
					q.Text = "?"
					q.Parent = cell
				end
				if found[id] then
					local stars = Polish.stars(data.stars, id)
					local mark = Instance.new("TextLabel")
					mark.Name = "Stars"
					mark.BackgroundTransparency = 1
					mark.AnchorPoint = Vector2.new(0.5, 1)
					mark.Position = UDim2.new(0.5, 0, 1, -1)
					mark.Size = UDim2.new(1, 0, 0, 12)
					mark.Font = Enum.Font.GothamBold
					mark.TextSize = 11
					mark.TextColor3 = ACCENT
					mark.TextStrokeTransparency = 0.4
					mark.ZIndex = 3
					mark.Text = if stars > 1 then Polish.text(stars) else ""
					mark.Parent = cell
					marks[id] = mark
					-- A green dot: enough spares in the bag for one more star.
					local need = Polish.cost(id, stars)
					if need and (data.spares[id] or 0) >= need then
						local dot = Instance.new("Frame")
						dot.Name = "Ready"
						dot.AnchorPoint = Vector2.new(1, 0)
						dot.Position = UDim2.new(1, -4, 0, 4)
						dot.Size = UDim2.fromOffset(10, 10)
						dot.BackgroundColor3 = Color3.fromRGB(120, 220, 130)
						dot.BorderSizePixel = 0
						dot.ZIndex = 3
						round(dot, 5)
						dot.Parent = cell
					end
					local press = Instance.new("TextButton")
					press.Name = "Press"
					press.BackgroundTransparency = 1
					press.Size = UDim2.fromScale(1, 1)
					press.Text = ""
					press.ZIndex = 4
					press.Activated:Connect(function()
						uiSound("press")
						chosen = id
						paintStrip()
					end)
					press.Parent = cell
				end
				cell:SetAttribute("Tip", if found[id] or shapes then Furniture.defs[id].name .. " (" .. tier.name .. ")" else Text.get("col.hidden", { tier = tier.name }))
				cell.MouseEnter:Connect(function()
					showTip(cell, "above")
				end)
				cell.MouseLeave:Connect(function()
					hideTip(cell)
				end)
				cell.Parent = grid
				if i % 8 == 0 then
					task.wait() -- a row at a time, so opening the book never stutters
				end
			end
		end)
	end
	-- One button for each style and set: press it to see only its pieces.
	-- "All" comes first and "Special" (pieces in no set) last.
	local inSet: { [string]: boolean } = {}
	for _, set in ipairs(Sets.LIST) do
		for _, id in ipairs(set.pieces) do
			inSet[id] = true
		end
	end
	local special: { string } = {}
	for _, id in ipairs(all) do
		if not inSet[id] then
			table.insert(special, id)
		end
	end
	local function ranked(pieces: { string }): { string }
		local out: { string } = {}
		for _, id in ipairs(all) do -- `all` is already sorted by rarity
			if table.find(pieces, id) then
				table.insert(out, id)
			end
		end
		return out
	end
	local rings: { [TextButton]: UIStroke } = {}
	local picks: { [string]: () -> () } = {}
	local function tab(order: number, name: string, have: number, pieces: { string }, done: boolean): TextButton
		local l = Instance.new("TextButton")
		l.Name = name
		l.AutoButtonColor = true
		l.LayoutOrder = order
		l.BackgroundColor3 = if done then ACCENT else TILE
		l.BackgroundTransparency = if done then 0 else 0.2
		l.BorderSizePixel = 0
		l.Font = Enum.Font.Arcade
		l.TextSize = 11
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.TextColor3 = if done then DARK else LIGHT
		l.Text = Text.get("set.cell", { name = name, n = have, all = #pieces })
		round(l, 5)
		local ring = Instance.new("UIStroke")
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Color = LIGHT
		ring.Thickness = 2
		ring.Enabled = false
		ring.Parent = l
		rings[l] = ring
		local function pick()
			for _, other in pairs(rings) do
				other.Enabled = false
			end
			ring.Enabled = true
			fill(pieces)
		end
		l.Activated:Connect(pick)
		picks[name] = pick
		l.Parent = setsRow
		return l
	end
	local everything = tab(0, Text.get("set.all"), data.count, all, false)
	rings[everything].Enabled = true
	-- The sets closest to done come first, the finished ones last.
	local lines = {}
	for _, set in ipairs(Sets.LIST) do
		if Sets.out(set.pieces[1], os.time()) then
			table.insert(lines, set)
		end
	end
	local function near(set: any): number
		local have = Sets.have(set, found)
		return if have == #set.pieces then -1 else have / #set.pieces
	end
	local place: { [any]: number } = {}
	for i, set in ipairs(lines) do
		place[set] = i
	end
	table.sort(lines, function(a, b)
		local na, nb = near(a), near(b)
		return if na ~= nb then na > nb else place[a] < place[b]
	end)
	for i, set in ipairs(lines) do
		local have = Sets.have(set, found)
		tab(i, set.name, have, ranked(set.pieces), have == #set.pieces)
	end
	tab(#Sets.LIST + 1, Text.get("set.special"), Sets.have({ id = "", name = "", pieces = special }, found), special, false)
	setsRow.Parent = collectionPanel
	local at = bookAt
	bookAt = nil
	local atSet = nil
	if at and at.kind == "polish" then
		chosen = at.id
		paintStrip()
		local set = Sets.of(at.id)
		atSet = if set then set.name else Text.get("set.special")
	elseif at and at.kind == "set" then
		for _, set in ipairs(Sets.LIST) do
			if set.id == at.id then
				atSet = set.name
			end
		end
	end
	if atSet and picks[atSet] then
		picks[atSet]()
	else
		fill(all)
	end
	grid.Parent = collectionPanel
	strip.Parent = collectionPanel
	collectionPanel.Visible = true
end

-- The gift window, filled with what the server says we may still give.
function Hud.showGive(data: { codes: { string }, monies: number, pieces: number, locked: boolean, level: number })
	local who = givePlayer
	if not who or not who.Parent then
		givePanel.Visible = false
		return
	end
	for _, child in ipairs(givePanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	makeTitle(givePanel).Text = Text.get("give.title", { name = who.DisplayName })
	local function line(order: number, text: string): TextLabel
		local l = makeTitle(givePanel)
		l.LayoutOrder = order
		l.TextSize = 14
		l.TextColor3 = LIGHT
		l.Text = text
		return l
	end
	local function row(order: number): Frame
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.AutomaticSize = Enum.AutomaticSize.XY
		f.LayoutOrder = order
		makeRow(f, 6)
		f.Parent = givePanel
		return f
	end
	if data.locked then
		line(2, Text.get("give.lockedHint", { n = data.level })).TextTransparency = 0.2
	else
		line(2, Text.get("give.monies", { n = data.monies }))
		local amounts = row(3)
		for i, amount in ipairs({ 25, 100, 500 }) do
			local b = makeButton(tostring(amount), 80)
			b.LayoutOrder = i
			b.BackgroundColor3 = ACCENT
			b.Visible = amount <= data.monies
			b.Parent = amounts
			b.Activated:Connect(function()
				callbacks.onGive({ to = who.UserId, monies = amount })
			end)
		end
		line(4, if #data.codes == 0 then Text.get("give.empty") else Text.get("give.pieces", { n = data.pieces }))
		if data.pieces > 0 and #data.codes > 0 then
			local grid = Instance.new("Frame")
			grid.BackgroundTransparency = 1
			grid.LayoutOrder = 5
			grid.Size = UDim2.fromOffset(3 * 154, math.ceil(#data.codes / 3) * 32)
			local cells = Instance.new("UIGridLayout")
			cells.CellSize = UDim2.fromOffset(150, 28)
			cells.CellPadding = UDim2.fromOffset(4, 4)
			cells.SortOrder = Enum.SortOrder.LayoutOrder
			cells.Parent = grid
			for i, code in ipairs(data.codes) do
				local typeId, finish, serial = Rarity.parse(code)
				local def = typeId and Furniture.defs[typeId]
				if def and typeId then
					local name = def.name .. (if serial then " #" .. serial else "")
					local b = makeButton(name, 150)
					b.LayoutOrder = i
					b.TextSize = 12
					b.TextTruncate = Enum.TextTruncate.AtEnd
					b.BackgroundColor3 = TILE
					b.TextColor3 = Rarity.of(typeId).color
					b.Parent = grid
					b.Activated:Connect(function()
						callbacks.onGive({ to = who.UserId, code = code })
					end)
				end
			end
			grid.Parent = givePanel
		end
	end
	local close = makeButton("X", 30)
	close.LayoutOrder = 9
	close.Parent = givePanel
	close.Activated:Connect(function()
		givePanel.Visible = false
	end)
	givePanel.Visible = true
end

-- What happened in our lounge while we were somewhere else.
function Hud.showAway(data: { visits: number, likes: number, stamps: number, tips: number, pet: any })
	for _, child in ipairs(awayPanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	makeTitle(awayPanel).Text = Text.get("away.title")
	local order = 1
	for _, what in ipairs({ "visits", "likes", "stamps", "tips" }) do
		local n = (data :: any)[what]
		if n and n > 0 then
			order += 1
			local l = makeTitle(awayPanel)
			l.LayoutOrder = order
			l.TextSize = 15
			l.TextColor3 = if what == "tips" then ACCENT else LIGHT
			l.Text = Text.get("away." .. what, { n = n })
		end
	end
	if data.pet then
		local l = makeTitle(awayPanel)
		l.LayoutOrder = order + 1
		l.TextSize = 15
		l.TextColor3 = LIGHT
		l.Text = Text.get(if data.pet.sleepy then "away.petSleepy" else "away.pet", { name = require(Shared.Pets).NAMES[data.pet.name] })
	end
	local ok = makeButton(Text.get("away.ok"), 150)
	ok.LayoutOrder = 9
	ok.BackgroundColor3 = ACCENT
	ok.Parent = awayPanel
	ok.Activated:Connect(function()
		awayPanel.Visible = false
	end)
	awayPanel.Visible = true
	local at = layer().AbsoluteSize
	confetti(Vector2.new(at.X / 2, 90), 30)
end

-- The lobby's notice board, read up close.
function Hud.showNews(data: { snow: boolean, guests: number })
	for _, child in ipairs(newsPanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local order = 1
	local function line(text: string, color: Color3?, size: number?)
		order += 1
		local l = makeTitle(newsPanel)
		l.LayoutOrder = order
		l.TextSize = size or 14
		l.TextColor3 = color or LIGHT
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.Size = UDim2.fromOffset(520, 0)
		l.TextWrapped = true
		l.Text = text
	end
	makeTitle(newsPanel).Text = Text.get("news.title")
	line(Text.get("news.beta"))
	if data.snow then
		line(Text.get("news.snow"), Color3.fromRGB(170, 220, 255))
	end
	line(Text.get("news.new"), ACCENT, 16)
	for i = 1, 5 do
		line("- " .. Text.get("news." .. i))
	end
	line(Text.get("news.guests", { n = data.guests }), ACCENT)
	line(Text.get("news.keys"), Color3.fromRGB(190, 184, 200), 13)
	local ok = makeButton(Text.get("news.ok"), 150)
	ok.LayoutOrder = 99
	ok.BackgroundColor3 = ACCENT
	ok.Parent = newsPanel
	ok.Activated:Connect(function()
		newsPanel.Visible = false
	end)
	newsPanel.Visible = true
end

-- The most liked suites of the whole hotel, in the Places window.
function Hud.showTop(data: { list: { any }, mine: number, week: any? })
	-- The same panel as Places, but under its own button, top right.
	roomsTitle.Text = Text.get("top.button")
	roomsPanel.AnchorPoint = Vector2.new(1, 0)
	roomsPanel.Position = UDim2.new(1, -12, 0, 126)
	for _, child in ipairs(roomsList:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	-- A line has the whole width, unless a Visit button needs its end.
	local function line(order: number, words: string, color: Color3, visit: boolean?): Frame
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.AutomaticSize = Enum.AutomaticSize.XY
		row.LayoutOrder = order
		makeRow(row, 10)
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromOffset(if visit then 254 else 340, 30)
		name.TextTruncate = Enum.TextTruncate.AtEnd
		name.Font = Enum.Font.Arcade
		name.TextSize = 16
		name.TextColor3 = color
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Text = words
		name.LayoutOrder = 1
		name.Parent = row
		row.Parent = roomsList
		return row
	end
	local function small(order: number, words: string)
		local l = makeTitle(roomsList)
		l.LayoutOrder = order
		l.TextSize = 13
		l.TextColor3 = LIGHT
		l.TextTransparency = 0.25
		l.Text = words
	end
	-- Lounge of the week first: a fresh race every week, so new players can win.
	local week = data.week
	if week then
		line(-20, Text.get("week.title"), ACCENT)
		local days = math.max(1, math.ceil(week.left / 86400))
		small(-19, Text.get(if days == 1 then "week.left1" else "week.left", { n = days, m = grouped(week.prize) }))
		local theme = Theme.now(math.floor(workspace:GetServerTimeNow()))
		line(-28, Text.get("theme.title", { name = theme.name }), ACCENT)
		small(-27, Text.get("theme.styles", { names = Theme.styles(theme) }))
		small(-26, Text.get(if week.theme.had then "theme.had" else "theme.need", { n = math.min(week.theme.pieces, Theme.NEED), m = Theme.NEED }))
		small(-25, Text.get("theme.double"))
		small(-24, " ")
		if week.champion then
			small(-18, Text.get("week.champion", { name = week.champion.name, n = week.champion.likes }))
		end
		if #week.list == 0 then
			line(-17, Text.get("week.empty"), LIGHT)
		end
		for i, entry in ipairs(week.list) do
			local row = line(-17 + i, Text.get("top.line", { i = i, name = entry.name, n = entry.likes }), if i == 1 then ACCENT else LIGHT, entry.here)
			if entry.here then
				local go = makeButton(Text.get("go.visit"), 76)
				go.Name = "WeekGo_" .. entry.userId
				go.LayoutOrder = 2
				go.Parent = row
				go.Activated:Connect(function()
					callbacks.onEnterRoom("home:" .. entry.userId .. ":1")
				end)
			end
		end
		small(-1, " ")
	end
	line(0, Text.get("top.title"), ACCENT)
	if #data.list == 0 then
		line(1, Text.get("top.empty"), LIGHT)
	end
	for i, entry in ipairs(data.list) do
		local row = line(i, Text.get("top.line", { i = i, name = entry.name, n = entry.likes }), if i <= 3 then ACCENT else LIGHT, entry.here)
		if entry.here then
			local go = makeButton(Text.get("go.visit"), 76)
			go.Name = "Go_" .. entry.userId
			go.LayoutOrder = 2
			go.Parent = row
			go.Activated:Connect(function()
				callbacks.onEnterRoom("home:" .. entry.userId .. ":1")
			end)
		end
	end
	line(99, Text.get("top.mine", { n = data.mine }), LIGHT)
	roomsPanel.Visible = true
end

function Hud.showRooms(entries: { any }?)
	if not roomsPanel then
		return
	end
	if not entries then
		roomsPanel.Visible = false
		return
	end
	roomsTitle.Text = Text.get("dock.places")
	roomsPanel.AnchorPoint = Vector2.new(0, 0.5)
	roomsPanel.Position = UDim2.new(0, 104, 0.45, 0)
	for _, child in ipairs(roomsList:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for i, entry in ipairs(entries) do
		local line = Instance.new("Frame")
		line.BackgroundTransparency = 1
		line.AutomaticSize = Enum.AutomaticSize.XY
		line.LayoutOrder = i
		makeRow(line, 10)
		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromOffset(230, 30)
		name.Font = Enum.Font.Arcade
		name.TextSize = 16
		name.TextColor3 = if entry.mine or entry.idea then ACCENT else LIGHT
		name.TextXAlignment = Enum.TextXAlignment.Left
		local title = if entry.title then Text.get(entry.title.key, entry.title.args) elseif entry.mine then Text.get("room.mine") else Text.get("room.theirs", { name = entry.ownerName })
		name.Text = if entry.count > 0 then string.format("%s  (%d)", title, entry.count) else title
		name.LayoutOrder = 1
		name.Parent = line
		if entry.idea then -- an open house says what it is for, underneath
			name.TextYAlignment = Enum.TextYAlignment.Top
			name.Size = UDim2.fromOffset(230, 40)
			local what = Instance.new("TextLabel")
			what.Name = "Idea"
			what.BackgroundTransparency = 1
			what.Position, what.Size = UDim2.fromOffset(0, 20), UDim2.new(1, 0, 0, 16)
			what.Font, what.TextSize, what.TextColor3 = Enum.Font.Arcade, 13, LIGHT
			what.TextXAlignment = Enum.TextXAlignment.Left
			what.Text = Text.get("open.tag", { what = Text.get("open." .. entry.idea) })
			if entry.spotlight then
				what.Text = Text.get("spotlight.tag") .. "  " .. what.Text
				what.TextColor3 = ACCENT
			end
			what.Parent = name
		end
		-- A floor you have no stamp from yet says so.
		local floorKey = string.match(entry.id, "^venue:(.+)$")
		if floorKey and not callbacks.stamped(floorKey) then
			local new = Instance.new("TextLabel")
			new.Name = "New"
			new.BackgroundTransparency = 1
			new.AnchorPoint = Vector2.new(1, 0.5)
			new.Position = UDim2.new(1, 0, 0.5, 0)
			new.Size = UDim2.fromOffset(60, 20)
			new.Font = Enum.Font.Arcade
			new.TextSize = 12
			new.TextColor3 = ACCENT
			new.TextXAlignment = Enum.TextXAlignment.Right
			new.Text = Text.get("room.new")
			new.Parent = name
		end
		local go = makeButton(Text.get("go." .. (if entry.here then "here" else entry.enter)), 76)
		go.Name = "Go_" .. entry.id
		go.LayoutOrder = 2
		go.AutoButtonColor = not entry.here and entry.enter ~= "closed"
		go.Parent = line
		if entry.here then
			go.BackgroundTransparency = 0.85
			go.TextColor3 = LIGHT
		end
		if not entry.here and entry.enter ~= "closed" then
			go.Activated:Connect(function()
				callbacks.onEnterRoom(entry.id)
			end)
		end
		line.Parent = roomsList
	end
	roomsPanel.Visible = true
end

-- The elevator's panel: the floors that matter to you, and a box to type any
-- other floor (nil hides it).
function Hud.showLift(data: any?)
	if liftPanel then
		liftPanel:Destroy()
		liftPanel = nil
	end
	if not data then
		return
	end
	local panel = makePanel("Lift", screen)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.45)
	makeTitle(panel).Text = Text.get("lift.title")
	local order = 10
	local function floorButton(floor: number, text: string)
		local b = makeButton(text, 388)
		b.Name = "Floor" .. floor
		b.LayoutOrder = order
		order += 1
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.Parent = panel
		if floor == data.here then
			-- Where we are: quiet, so it does not look like the one to press.
			b.BackgroundTransparency = 0.8
			b.TextColor3 = LIGHT
			b.AutoButtonColor = false
			b.Text ..= " - " .. Text.get("go.here")
		else
			if floor == data.mine then
				b.BackgroundColor3 = ACCENT
			end
			b.Activated:Connect(function()
				callbacks.onLift(floor)
			end)
		end
	end
	if data.mine then -- home comes first
		floorButton(data.mine, Text.get("lift.mine", { n = data.mine }))
	end
	floorButton(0, Text.get("lift.lobby"))
	local pair: Frame? = nil
	for i, place in ipairs(data.venues or {}) do
		-- The public floors, two by two: one press and the doors close.
		if i % 2 == 1 then
			local line = Instance.new("Frame")
			line.BackgroundTransparency = 1
			line.AutomaticSize = Enum.AutomaticSize.XY
			line.LayoutOrder = order
			order += 1
			makeRow(line, 8)
			line.Parent = panel
			pair = line
		end
		local b = makeButton(if place.count > 0 then Text.get("lift.venue", { name = Text.get("room." .. place.key), n = place.count }) else Text.get("room." .. place.key), 190)
		b.Name = "Venue_" .. place.key
		if callbacks.stamped(place.key) then
			-- Its page in the Hotel Passport is stamped.
			local star = makeIcon("star", 20)
			star.AnchorPoint = Vector2.new(1, 0.5)
			star.Position = UDim2.new(1, -5, 0.5, 0)
			star.Parent = b
		end
		b.LayoutOrder = i
		b.Parent = pair
		if place.here then
			b.BackgroundTransparency = 0.8
			b.TextColor3 = LIGHT
			b.AutoButtonColor = false
			b.Text = Text.get("room." .. place.key) .. " - " .. Text.get("go.here")
		else
			b.BackgroundColor3 = Color3.fromRGB(255, 222, 190)
			b.Activated:Connect(function()
				callbacks.onVenue(place)
			end)
		end
	end
	-- The passport takes the free place next to the last floor.
	if pair and #(data.venues or {}) % 2 == 1 then
		local pass = makeButton(Text.get("lift.pass", { n = callbacks.stamps() }), 190)
		pass.Name = "Passport"
		pass.LayoutOrder = 99
		pass.BackgroundColor3 = Color3.fromRGB(122, 34, 46)
		pass.TextColor3 = ACCENT
		pass.Parent = pair
		pass.Activated:Connect(function()
			Hud.showLift(nil)
			callbacks.onPassport()
		end)
	end
	for i, entry in ipairs(data.floors) do
		if i <= 6 then
			floorButton(entry.floor, Text.get("lift.theirs", { n = entry.floor, name = table.concat(entry.names, ", ") }))
		end
	end
	local line = Instance.new("Frame")
	line.BackgroundTransparency = 1
	line.AutomaticSize = Enum.AutomaticSize.XY
	line.LayoutOrder = order
	line.Visible = data.top > 1 -- (one floor of lounges: nothing to type)
	makeRow(line, 8)
	line.Parent = panel
	local box = Instance.new("TextBox")
	box.Name = "FloorBox"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(304, 30)
	box.BackgroundColor3 = DARK
	box.BorderSizePixel = 0
	box.Font = Enum.Font.Arcade
	box.TextSize = 16
	box.TextColor3 = LIGHT
	box.PlaceholderText = Text.get("lift.type", { n = data.top })
	box.Text = ""
	box.ClearTextOnFocus = true
	box.Parent = line
	round(box, 8)
	local go = makeButton(Text.get("go.in"), 76)
	go.Name = "FloorGo"
	go.LayoutOrder = 2
	go.Parent = line
	local function typed()
		local floor = tonumber(box.Text)
		if floor and floor % 1 == 0 then
			callbacks.onLift(floor)
		end
	end
	go.Activated:Connect(typed)
	box.FocusLost:Connect(function(enter)
		if enter then
			typed()
		end
	end)
	panel.Visible = true
	liftPanel = panel
end

function Hud.showPlacing(typeId: string?, code: string?)
	if not placingPanel then
		return
	end
	sellCode, sellAsked = code, 0
	local amount = Rarity.sells(code)
	sellButton.Visible = amount ~= nil
	if amount then
		sellButton.Text = Text.get("edit.sell", { n = amount })
	end
	if typeId then
		placingLabel.Text = Text.get("edit.placing", { name = Furniture.defs[typeId].name })
		placingPanel.Visible = true
		selectionPanel.Visible = false
		Hud.showSuite(nil)
	else
		placingPanel.Visible = false
	end
end

-- One offer at a time, top right: what is being bought (a door, floor
-- tiles), a line of help, and the button that pays. ready = the button works;
-- bad = the help line is a warning. nil hides it.
function Hud.showOffer(data: { title: string, help: string, button: string, ready: boolean, bad: boolean? }?)
	if not doorPanel then
		return
	end
	doorPanel.Visible = data ~= nil
	if not data then
		return
	end
	selectionPanel.Visible = false
	placingPanel.Visible = false
	founderPanel.Visible = false
	doorTitle.Text = data.title
	doorHelp.Text = data.help
	doorHelp.TextColor3 = if data.bad then Color3.fromRGB(255, 150, 130) else LIGHT
	doorBuy.Text = data.button
	doorBuy.Visible = data.button ~= ""
	doorBuy.Active = data.ready
	doorBuy.AutoButtonColor = data.ready
	doorBuy.BackgroundColor3 = if data.ready then ACCENT else LIGHT
	doorBuy.BackgroundTransparency = if data.ready then 0 else 0.6
end

function Hud.showDoorPick(data: { price: number, chosen: boolean, why: string?, saved: boolean? }?)
	Hud.showOffer(if data then {
		title = Text.get("door.title"),
		help = if data.why then Text.get(data.why) elseif data.chosen then Text.get("door.chosen") elseif data.saved then Text.get("door.saved") else Text.get("door.help"),
		button = Text.get("door.buy"),
		ready = data.chosen,
		bad = data.why ~= nil,
	} else nil)
end

-- A small label by the pointer: the piece under it, in its rarity's colour.
local itemTip: TextLabel? = nil
function Hud.showItemTip(item: any?, at: Vector2)
	local label = itemTip
	if not item then
		if label then
			label.Visible = false
		end
		return
	end
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "ItemTip"
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.BackgroundColor3 = DARK
		label.BorderSizePixel = 0
		label.Font = Enum.Font.Arcade
		label.TextSize = 14
		label.ZIndex = 55
		label.Active = false
		pad(label, 8, 5)
		round(label, 6)
		label.Parent = screen
		itemTip = label
	end
	local tier = Rarity.of(item.type)
	label.Text = tier.name .. " " .. Rarity.title(item.type, item.finish, item.serial) .. (if (item.stars or 1) > 1 then "  " .. Polish.text(item.stars) else "")
	label.TextColor3 = if item.finish then Rarity.FINISH[item.finish].color else tier.color
	local inset = game:GetService("GuiService"):GetGuiInset()
	label.Position = UDim2.fromOffset(at.X + 16, at.Y - inset.Y * (if screen.IgnoreGuiInset then 0 else 1) + 14)
	label.Visible = true
end

-- Signature rooms (shared/Signature): signed = style ids, rooms = the most
-- pieces of each style we have in one room.
Hud.signature = { signed = {}, rooms = {} } :: any
function Hud.setSignature(data: any)
	Hud.signature = data
	Styles.setSignature(data)
	if levelPanel.Visible then
		paintLevel()
	end
end

-- The Hotel Level panel: where you are, how to get further, and the road
-- of pieces that can only be earned.
paintLevel = function()
	for _, child in ipairs(levelPanel:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local title = makeTitle(levelPanel)
	title.Text = if levelMode == "tasks" then Text.get("goal.tasksTitle") else Text.get("level.title", { n = levelNow.level })
	local function note(order: number, value: string, color: Color3?): TextLabel
		local t = makeTitle(levelPanel)
		t.TextSize = 14
		t.TextColor3 = color or LIGHT
		t.LayoutOrder = order
		t.Text = value
		return t
	end
	note(2, if levelNow.need > 0 then Text.get("level.next", { a = levelNow.into, b = levelNow.need, n = levelNow.level + 1 }) else Text.get("level.max"))
	-- How far into this level, as a bar that fills when the panel opens.
	if levelNow.need > 0 then
		local track = Instance.new("Frame")
		track.Name = "LevelBar"
		track.LayoutOrder = 2
		track.Size = UDim2.fromOffset(330, 10)
		track.BackgroundColor3 = TILE
		track.BorderSizePixel = 0
		round(track, 5)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = ACCENT
		fill.BorderSizePixel = 0
		round(fill, 5)
		fill.Parent = track
		track.Parent = levelPanel
		TweenService:Create(fill, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(math.clamp(levelNow.into / levelNow.need, 0.02, 1), 1),
		}):Play()
	end
	local rank = Players.LocalPlayer:GetAttribute("Designer")
	if levelMode ~= "tasks" and type(rank) == "number" then
		note(3, Text.get("designer.mine", { name = Text.get("designer." .. rank) }), ACCENT)
		local ways = note(3, Text.get("designer.how"))
		ways.AutomaticSize = Enum.AutomaticSize.Y
		ways.Size = UDim2.fromOffset(330, 0)
		ways.TextWrapped = true
	end
	if levelMode ~= "tasks" then
		local Signature = require(Shared.Signature)
		local n, medals = 0, { 0, 0, 0 }
		for _, medal in pairs(Hud.signature.signed) do
			n += 1
			medals[medal] += 1
		end
		local at, piece = Signature.next(n)
		note(3, Text.get("signature.mine", { a = medals[1], b = medals[2], c = medals[3] }), ACCENT)
		local ways = note(3, Text.get("signature.how") .. (if at and piece then " " .. Text.get("signature.next", { n = at, name = Furniture.defs[piece].name }) else ""))
		ways.AutomaticSize = Enum.AutomaticSize.Y
		ways.Size = UDim2.fromOffset(330, 0)
		ways.TextWrapped = true
	end
	local how = note(3, Text.get("level.how"))
	how.AutomaticSize = Enum.AutomaticSize.Y
	how.Size = UDim2.fromOffset(330, 0)
	how.TextWrapped = true
	-- Today's three tasks, and what tomorrow brings.
	if todayNow then
		note(4, Text.get("task.title", { m = Tasks.MONIES }), ACCENT)
		for i, task in ipairs(todayNow.list) do
			-- A tick box, the task, and a thin bar for how far along it is.
			local row = Instance.new("Frame")
			row.Name = "Task_" .. i
			row.LayoutOrder = 4 + i
			row.Size = UDim2.fromOffset(370, 26)
			row.BackgroundColor3 = TILE
			row.BackgroundTransparency = 0.35
			row.BorderSizePixel = 0
			round(row, 6)
			local box = Instance.new("Frame")
			box.Name = "Tick"
			box.AnchorPoint = Vector2.new(0, 0.5)
			box.Position = UDim2.new(0, 7, 0.5, 0)
			box.Size = UDim2.fromOffset(14, 14)
			box.BackgroundColor3 = if task.got then Color3.fromRGB(110, 220, 130) else DARK
			box.BorderSizePixel = 0
			round(box, 4)
			box.Parent = row
			local words = Instance.new("TextLabel")
			words.BackgroundTransparency = 1
			words.Position = UDim2.fromOffset(29, 0)
			words.Size = UDim2.new(1, -80, 1, -3)
			words.Font = Enum.Font.Arcade
			words.TextSize = 13
			words.TextXAlignment = Enum.TextXAlignment.Left
			words.TextTruncate = Enum.TextTruncate.AtEnd
			words.TextColor3 = LIGHT
			words.TextTransparency = if task.got then 0.45 else 0
			words.Text = Text.get("task." .. task.id, { n = task.need })
			words.Parent = row
			local count = Instance.new("TextLabel")
			count.BackgroundTransparency = 1
			count.AnchorPoint = Vector2.new(1, 0)
			count.Position = UDim2.new(1, -8, 0, 0)
			count.Size = UDim2.new(0, 44, 1, -3)
			count.Font = Enum.Font.Arcade
			count.TextSize = 13
			count.TextXAlignment = Enum.TextXAlignment.Right
			count.TextColor3 = if task.got then Color3.fromRGB(110, 220, 130) else ACCENT
			count.Text = if task.got then Text.get("task.tick") else task.n .. "/" .. task.need
			count.Parent = row
			-- One press takes you to where it is done.
			-- (crates are in the store, and furniture goes in your own lounge)
			local there = if task.id == "place" then string.format("home:%d:1", Players.LocalPlayer.UserId) else Tasks.WHERE[task.id]
			if not task.got and (task.id == "crate" or (there and there ~= callbacks.where())) then
				count.Position = UDim2.new(1, -52, 0, 0)
				words.Size = UDim2.new(1, -124, 1, -3)
				local go = makeButton(Text.get("task.go"), 40)
				go.Name = "Go"
				go.AnchorPoint = Vector2.new(1, 0.5)
				go.Position = UDim2.new(1, -5, 0.5, 0)
				go.Size = UDim2.fromOffset(40, 18)
				go.TextSize = 13
				go.BackgroundColor3 = ACCENT
				go.Parent = row
				go.Activated:Connect(function()
					levelPanel.Visible = false
					if there then
						callbacks.onEnterRoom(there)
					else
						Hud.showShop(true)
						openStoreTab("crates")
					end
				end)
			end
			local bar = Instance.new("Frame")
			bar.Name = "Bar"
			bar.AnchorPoint = Vector2.new(0, 1)
			bar.Position = UDim2.new(0, 6, 1, -2)
			bar.Size = UDim2.new(0, 0, 0, 2)
			bar.BackgroundColor3 = if task.got then Color3.fromRGB(110, 220, 130) else ACCENT
			bar.BorderSizePixel = 0
			bar.Parent = row
			row.Parent = levelPanel
			local share = if task.got then 1 else math.clamp(task.n / math.max(task.need, 1), 0, 1)
			TweenService:Create(bar, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(share, -12 * share, 0, 2) }):Play()
		end
		note(8, Text.get(if todayNow.all then "task.allDone" else "task.all", { name = Rarity.CRATE[Tasks.CRATE].name })).TextTransparency = 0.25
		local stay = makeButton(Text.get("stay.see", { d = todayNow.stay or 0 }), 330)
		stay.Name = "Stay"
		stay.LayoutOrder = 9
		stay.Parent = levelPanel
		stay.Activated:Connect(function()
			callbacks.onStayCard(todayNow.stay or 0)
		end)
	end
	note(14, Text.get("level.road"), ACCENT)
	local road = Instance.new("ScrollingFrame")
	road.Name = "Road"
	road.LayoutOrder = 15
	road.BackgroundTransparency = 1
	road.BorderSizePixel = 0
	road.Size = UDim2.fromOffset(330, 86)
	road.CanvasSize = UDim2.new()
	road.AutomaticCanvasSize = Enum.AutomaticSize.X
	road.ScrollingDirection = Enum.ScrollingDirection.X
	road.ScrollBarThickness = 4
	road.ScrollBarImageColor3 = ACCENT
	makeRow(road, 6)
	road.Parent = levelPanel
	local coming = 1
	for i, step in ipairs(Levels.road()) do
		local have = levelNow.level >= step.level
		if have then
			coming = i + 1
		end
		local tier = Rarity.of(step.typeId)
		local cell = Instance.new("Frame")
		cell.Name = step.typeId
		cell.LayoutOrder = i
		cell.Size = UDim2.fromOffset(64, 78)
		cell.BackgroundColor3 = TILE
		cell.BackgroundTransparency = if have then 0 else 0.5
		cell.BorderSizePixel = 0
		round(cell, 8)
		outline(cell, if have then tier.color else DARK, 2, 0)
		cell.Parent = road
		local picture = preview(step.typeId, 56)
		picture.Size = UDim2.fromOffset(64, 56)
		picture.Parent = cell
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(0, 58)
		label.Size = UDim2.fromOffset(64, 16)
		label.Font = Enum.Font.Arcade
		label.TextSize = 12
		label.TextColor3 = if have then ACCENT else LIGHT
		label.Text = if have then Text.get("level.got") else Text.get("level.at", { n = step.level })
		label.Parent = cell
		cell:SetAttribute("Tip", Furniture.defs[step.typeId].name)
		cell.MouseEnter:Connect(function()
			showTip(cell, "below")
		end)
		cell.MouseLeave:Connect(function()
			hideTip(cell)
		end)
	end
	-- It opens at the next reward, with the last earned one beside it.
	task.defer(function()
		road.CanvasPosition = Vector2.new(math.max(0, coming - 2) * 70, 0)
	end)
	-- One purpose at a time: the Tasks button shows today's tasks, the Level
	-- button shows the level and its rewards.
	for _, child in ipairs(levelPanel:GetChildren()) do
		if child:IsA("GuiObject") and child ~= title then
			local aboutTasks = child.LayoutOrder >= 4 and child.LayoutOrder <= 9
			child.Visible = (levelMode == "tasks") == aboutTasks
		end
	end
end

-- The first time a panel is opened, one line says what it is for. It sits
-- at the top middle for a few seconds and never comes back for that panel.
local hinted: { [string]: boolean } = {}
local hintLabel: TextLabel? = nil
local hintRun = 0
function Hud.setHints(seen: { [string]: boolean }?)
	for id, yes in pairs(seen or {}) do
		hinted[id] = yes == true
	end
end
firstHint = function(id: string)
	if hinted[id] then
		return
	end
	hinted[id] = true
	if callbacks and callbacks.onHint then
		callbacks.onHint(id)
	end
	local label = hintLabel
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "Hint"
		label.AnchorPoint = Vector2.new(0.5, 0)
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.BackgroundColor3 = DARK
		label.BackgroundTransparency = 0.08
		label.BorderSizePixel = 0
		label.Font = Enum.Font.Arcade
		label.TextSize = 16
		label.TextColor3 = LIGHT
		label.ZIndex = 58
		pad(label, 14, 9)
		round(label, 10)
		outline(label, ACCENT, 2, 0.1)
		label.Parent = screen
		hintLabel = label
	end
	hintRun += 1
	local mine = hintRun
	label.Text = Text.get("hint." .. id)
	label.Visible = true
	label.TextTransparency, label.BackgroundTransparency = 1, 1
	label.Position = UDim2.new(0.5, 0, 0, 40)
	tween(label, 0.3, { TextTransparency = 0, BackgroundTransparency = 0.08, Position = UDim2.new(0.5, 0, 0, 58) }, Enum.EasingStyle.Back)
	task.delay(7, function()
		if hintRun == mine and label.Parent then
			tween(label, 0.4, { TextTransparency = 1, BackgroundTransparency = 1 })
			task.wait(0.45)
			if hintRun == mine then
				label.Visible = false
			end
		end
	end)
end
Hud.firstHint = firstHint

-- A new player meets a few buttons at a time: Level and Music on the first
-- visit, Tasks and Effects when the guide is finished, and then one more at
-- each of the next Hotel Levels.
Hud.OPENS = { Goal_tasks = 1, Goal_effects = 1, Book = 3, Goal_season = 4, Top = 5 } :: { [string]: number }
Hud.opens = {} :: any -- guide (still on it?), known (our level came in), season, last

-- Is this button there yet?
function Hud.isOpen(name: string): boolean
	return Hud.opens.guide == false and levelNow.level >= (Hud.OPENS[name] or 1)
end

function Hud.openButtons()
	local now = Hud.opens
	if not goalsRow or not now.known or now.guide == nil then
		return
	end
	local last, fresh = now.last, {}
	now.last = {}
	for name in pairs(Hud.OPENS) do
		local b = goalsRow:FindFirstChild(name) :: GuiObject?
		local on = Hud.isOpen(name)
		now.last[name] = on
		if b then
			b.Visible = on and (name ~= "Goal_season" or now.season == true)
			if last and on and not last[name] and b.Visible then
				if name ~= "Goal_effects" then -- (a setting, not news)
					table.insert(fresh, name)
				end
				local scale = Instance.new("UIScale")
				scale.Scale = 0.3
				scale.Parent = b
				tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
				task.delay(0.6, function()
					scale:Destroy()
				end)
			end
		end
	end
	for _, name in ipairs(fresh) do
		Hud.toast(Text.get("goal.unlocked." .. name))
	end
end

function Hud.setNewcomer(on: boolean)
	Hud.opens.guide = on
	Hud.openButtons()
end

-- The game table's board, for the two who are playing (nil hides it).
-- data = { id, board, seats, names, turn, result? }; me = our userId.
function Hud.showGame(data: any?, me: number?)
	if gamePanel then
		gamePanel:Destroy()
		gamePanel = nil
	end
	if not data then
		return
	end
	local panel = makePanel("Game", screen)
	panel.AnchorPoint = Vector2.new(0, 0.5)
	panel.Position = UDim2.new(0, 120, 0.5, 0)
	gamePanel = panel
	makeTitle(panel).Text = Text.get("game.title")
	local mySeat = table.find(data.seats, me) or 1
	local other = 3 - mySeat
	local otherName = if data.seats[other] == 0 then Text.get("game.hotel") else data.names[other]
	local status = makeTitle(panel)
	status.TextSize = 14
	status.TextColor3 = LIGHT
	status.LayoutOrder = 2
	status.AutomaticSize = Enum.AutomaticSize.Y
	status.Size = UDim2.fromOffset(204, 0)
	status.TextWrapped = true
	local over = data.result ~= nil
	status.Text = if data.result == mySeat
		then Text.get("game.won")
		elseif data.result == other then Text.get("game.lost", { name = otherName })
		elseif data.result == 0 then Text.get("game.draw")
		elseif over then Text.get("game.ended")
		elseif data.turn == mySeat then Text.get("game.yours")
		else Text.get("game.theirs", { name = otherName })
	local COLORS = { Color3.fromRGB(226, 82, 72), Color3.fromRGB(63, 140, 255) }
	local grid = Instance.new("Frame")
	grid.Name = "Board"
	grid.LayoutOrder = 3
	grid.Size = UDim2.fromOffset(204, 204)
	grid.BackgroundTransparency = 1
	grid.Parent = panel
	for cell = 1, 9 do
		local b = Instance.new("TextButton")
		b.Name = "Cell" .. cell
		b.Position = UDim2.fromOffset((cell - 1) % 3 * 70, (cell - 1) // 3 * 70)
		b.Size = UDim2.fromOffset(64, 64)
		b.BackgroundColor3 = TILE
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = data.board[cell] == 0 and not over and data.turn == mySeat
		round(b, 8)
		b.Parent = grid
		local piece = data.board[cell]
		if piece ~= 0 then
			local dot = Instance.new("Frame")
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.fromScale(0.5, 0.5)
			dot.Size = UDim2.fromOffset(40, 40)
			dot.BackgroundColor3 = COLORS[piece]
			dot.BorderSizePixel = 0
			round(dot, if piece == 1 then 6 else 20)
			dot.Parent = b
		elseif not over then
			b.Activated:Connect(function()
				callbacks.onGameMove(data.id, cell)
			end)
		end
	end
	local you = makeTitle(panel)
	you.TextSize = 13
	you.LayoutOrder = 4
	you.TextColor3 = COLORS[mySeat]
	you.Text = if data.seats[other] == 0 and not over then Text.get("game.wait") else ""
	you.AutomaticSize = Enum.AutomaticSize.Y
	you.Size = UDim2.fromOffset(204, 0)
	you.TextWrapped = true
	you.Visible = you.Text ~= ""
	if not over then
		local leave = makeButton(Text.get("game.leave"), 90)
		leave.Name = "Leave"
		leave.LayoutOrder = 5
		leave.Parent = panel
		leave.Activated:Connect(function()
			callbacks.onGameLeave(data.id)
		end)
	end
	panel.Visible = true
end

-- The guide's line (nil hides it), and the dock button it points at.
function Hud.showGuide(data: { text: string, step: number, total: number, button: string? }?)
	if guideGlow then
		guideGlow:Destroy()
		guideGlow = nil
	end
	guidePanel.Visible = data ~= nil
	if not data then
		return
	end
	guideText.Text = data.text
	guideDots.Text = data.step .. "/" .. data.total
	if data.button == "edit" then
		local glow = Instance.new("UIStroke")
		glow.Name = "GuideGlow"
		glow.Color = ACCENT
		glow.Thickness = 3
		glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		glow.Parent = editButton
		guideGlow = glow
		task.spawn(function()
			while glow.Parent do
				tween(glow, 0.5, { Transparency = 0.7 })
				task.wait(0.5)
				tween(glow, 0.5, { Transparency = 0 })
				task.wait(0.5)
			end
		end)
	end
end

-- What is in the bag, for the little tags in the store.
function Hud.setOwned(codes: { string })
	owned = {}
	for _, code in ipairs(codes) do
		local id = Rarity.parse(code)
		if id then
			owned[id] = (owned[id] or 0) + 1
		end
	end
	paintOwned()
end

-- What the next door costs and how many are in the bag (for the store).
function Hud.setDoors(info: { price: number?, have: number, saved: number })
	doorInfo = info
	paintDoorCard()
end

-- The number on the phone button (0 hides it).
local phoneBob: Tween? = nil
-- The founder's switches (name -> on). Hides the buttons of features that are
-- off for now: the phone, the ready-made phrases, and the Items and Crates
-- tabs of the store. The server refuses them either way.
function Hud.setSwitches(list: { [string]: boolean })
	switchedOff = {}
	for name, on in pairs(list) do
		if on == false then
			switchedOff[name] = true
		end
	end
	if phoneButton then
		phoneButton.Visible = not switchedOff.phone
	end
	if emoteTray then
		for _, b in ipairs(emoteTray:GetChildren()) do
			if b:IsA("GuiObject") and string.sub(b.Name, 1, 7) == "Phrase_" then
				b.Visible = not switchedOff.phrases
			end
		end
	end
	repaintStore()
end

function Hud.setPhoneBadge(n: number)
	-- With something unread the phone bobs gently, and nothing else moves.
	local icon = phoneButton:FindFirstChild("Icon")
	if icon and icon:IsA("GuiObject") then
		if n > 0 and not phoneBob then
			local bob = TweenService:Create(icon, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.new(0.5, 0, 0.5, -4) })
			bob:Play()
			phoneBob = bob
		elseif n <= 0 and phoneBob then
			phoneBob:Cancel()
			phoneBob = nil
			icon.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	phoneBadge.Visible = n > 0
	phoneBadge.Text = if n > 9 then "9+" else tostring(n)
end

-- The phone button shakes: something new arrived.
function Hud.buzzPhone()
	local icon = phoneButton:FindFirstChild("Icon")
	if icon and icon:IsA("GuiObject") then
		task.spawn(function()
			for i = 1, 6 do
				icon.Rotation = if i % 2 == 0 then -14 else 14
				task.wait(0.06)
			end
			icon.Rotation = 0
		end)
	end
end

function Hud.openStore(tab: string)
	Hud.showShop(true)
	openStoreTab(tab)
end

function Hud.showShop(on: boolean)
	shopPanel.Visible = on
	-- The room goes soft and dark behind the store; you still see yourself.
	local blur = storeBlur
	if not blur then
		blur = Instance.new("BlurEffect")
		blur.Name = "StoreBlur"
		blur.Size = 0
		blur.Parent = game:GetService("Lighting")
		storeBlur = blur
	end
	tween(blur, 0.25, { Size = if on then 14 else 0 })
	-- The store has the whole screen to itself (it shows your money itself).
	goalsRow.Visible = not on and editButton:GetAttribute("On") ~= true
	for _, id in ipairs({ "HabloxGoals", "HabloxPassportCard" }) do
		local card = (screen.Parent :: Instance):FindFirstChild(id)
		if card and card:IsA("ScreenGui") then
			card.Enabled = not on
		end
	end
	for _, id in ipairs({ "Dock", "Camera", "Menu", "RoomCard", "Wallet" }) do
		local piece = screen:FindFirstChild(id)
		if piece and piece:IsA("GuiObject") then
			piece.Visible = not on
		end
	end
	Players.LocalPlayer:WaitForChild("PlayerGui"):SetAttribute("StoreOpen", on) -- (the Lost keys card steps aside)
	-- The edit drawer steps aside too, so nothing shows through the store.
	for _, object in ipairs(editOnly) do
		object.Visible = not on and editButton:GetAttribute("On") == true and editButton:GetAttribute("Helper") ~= true
	end
	if on then
		levelPanel.Visible = false
		collectionPanel.Visible = false
		Hud.showRooms(nil)
		Hud.showSuite(nil)
		closeWindows()
	else
		revealPanel.Visible = false
	end
end

-- Shows the piece a crate gave: its picture, its name, how rare it is.
-- reward = it came from a Hotel Level, not a crate (no "open another").
local revealRun = 0
function Hud.showReveal(code: string, reward: boolean?, crateId: string?)
	local typeId, finish, serial = Rarity.parse(code)
	if not typeId then
		return
	end
	if reward and (revealPanel.Visible or revealRolling) then
		table.insert(revealQueue, { code = code, crate = crateId })
		return
	end
	local again = revealPanel:FindFirstChild("Again", true)
	if again and again:IsA("TextButton") then
		again.Text = Text.get("shop.again", { n = Rarity.CRATE[lastCrate].price })
		again.Visible = not reward
	end
	revealPanel:SetAttribute("Code", code)
	local placeNow = revealPanel:FindFirstChild("PlaceNow", true)
	if placeNow and placeNow:IsA("TextButton") then
		placeNow.Visible = editButton.Visible and inMySuite
	end
	local tier = Rarity.of(typeId)
	local picture = revealPanel:FindFirstChild("Picture") :: Frame
	picture:ClearAllChildren()
	round(picture, 10)
	outline(picture, tier.color, 3, 0)
	preview(typeId, 104, finish, select(4, Rarity.parse(code))).Parent = picture
	local name = revealPanel:FindFirstChild("Name") :: TextLabel
	name.Text = Rarity.title(typeId, finish, serial)
	name.TextColor3 = if finish then Rarity.FINISH[finish].color else tier.color
	local tierLabel = revealPanel:FindFirstChild("Tier") :: TextLabel
	tierLabel.Text = tier.name
	tierLabel.TextColor3 = tier.color
	revealPanel.Visible = false
	revealPanel.Visible = true

	-- The moment itself: the strip rolls (below), then the piece pops out.
	revealRun += 1
	local run = revealRun
	local stroke = picture:FindFirstChildOfClass("UIStroke")
	local piece = picture:FindFirstChildWhichIsA("GuiObject")
	if not stroke or not piece then
		return
	end
	local rank = Rarity.RANK[tier.id]
	local finalName, finalTier = name.Text, tierLabel.Text
	local finalNameColor = name.TextColor3
	piece.Visible = false
	name.Text, tierLabel.Text = Text.get("reveal.opening"), ""
	name.TextColor3 = LIGHT
	if again and again:IsA("TextButton") then
		again.Visible = false
	end
	-- The roll: a strip of pieces from this crate races past a marker,
	-- slows down, ticking, and stops on the prize. The server has already
	-- chosen the prize; the other pieces on the strip are drawn with the
	-- crate's real chances, so the strip never teases more than is fair.
	-- A click skips to the end.
	revealPanel.Visible = false
	revealRolling = true
	local CELL, GAP, COUNT, WIN = 86, 6, 34, 30
	-- Everything behind goes dim, so the roll is the only thing to watch.
	local dim = Instance.new("TextButton")
	dim.Name = "ReelDim"
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.Size = UDim2.fromScale(1, 1)
	dim.BackgroundColor3 = Color3.new(0, 0, 0)
	dim.BackgroundTransparency = 1
	dim.BorderSizePixel = 0
	dim.ZIndex = 39
	dim.Parent = screen
	tween(dim, 0.25, { BackgroundTransparency = 0.45 })
	local heading = Instance.new("TextLabel")
	heading.BackgroundTransparency = 1
	heading.AnchorPoint = Vector2.new(0.5, 1)
	heading.Position = UDim2.new(0.5, 0, 0.4, -78)
	heading.Size = UDim2.fromOffset(680, 26)
	heading.Font = Enum.Font.Arcade
	heading.TextSize = 22
	heading.TextColor3 = ACCENT
	local from = Rarity.CRATE[crateId or (if reward then "" else lastCrate)]
	heading.Text = if from then Text.get("reveal.rolling", { name = from.name }) else Text.get("reveal.opening")
	heading.ZIndex = 40
	heading.Parent = dim
	local skipNote = Instance.new("TextLabel")
	skipNote.BackgroundTransparency = 1
	skipNote.AnchorPoint = Vector2.new(0.5, 0)
	skipNote.Position = UDim2.new(0.5, 0, 0.4, 76)
	skipNote.Size = UDim2.fromOffset(680, 18)
	skipNote.Font = Enum.Font.Arcade
	skipNote.TextSize = 14
	skipNote.TextColor3 = LIGHT
	skipNote.TextTransparency = 0.3
	skipNote.Text = Text.get("reveal.skip")
	skipNote.ZIndex = 40
	skipNote.Parent = dim
	local reel = Instance.new("TextButton")
	reel.Name = "Reel"
	reel.Text = ""
	reel.AutoButtonColor = false
	reel.AnchorPoint = Vector2.new(0.5, 0.5)
	reel.Position = UDim2.fromScale(0.5, 0.4)
	reel.Size = UDim2.fromOffset(680, 124)
	reel.BackgroundColor3 = PANEL
	reel.BackgroundTransparency = 0.05
	reel.BorderSizePixel = 0
	reel.ClipsDescendants = true
	reel.ZIndex = 40
	round(reel, 12)
	outline(reel, ACCENT, 2, 0.2)
	reel.Parent = screen
	local strip = Instance.new("Frame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.Size = UDim2.fromOffset(COUNT * (CELL + GAP), 100)
	strip.Position = UDim2.fromOffset(0, 12)
	strip.ZIndex = 41
	strip.Parent = reel
	local crate = Rarity.CRATE[crateId or (if reward then "wood" else lastCrate)] or Rarity.CRATES[1]
	local byTier: { [string]: { string } } = {}
	for _, id in ipairs(Furniture.order) do
		local def = Furniture.defs[id]
		if Rarity.ownable(id) and not def.earn and Sets.out(id, os.time()) then
			local t = Rarity.of(id).id
			byTier[t] = byTier[t] or {}
			table.insert(byTier[t], id)
		end
	end
	local total = 0
	for _, t in ipairs(Rarity.TIERS) do
		total += if byTier[t.id] then Rarity.weight(crate, t.id) else 0
	end
	local function draw(): string
		local at = math.random() * total
		for _, t in ipairs(Rarity.TIERS) do
			local list = byTier[t.id]
			if list then
				at -= Rarity.weight(crate, t.id)
				if at <= 0 then
					return Reel.pick(t.id) or list[math.random(1, #list)]
				end
			end
		end
		return typeId
	end
	local winCell: Frame? = nil
	for i = 1, COUNT do
		local id = if i == WIN then typeId else draw()
		local cellTier = Rarity.of(id)
		local cell = Instance.new("Frame")
		cell.Name = "Cell" .. i
		cell.Position = UDim2.fromOffset((i - 1) * (CELL + GAP), 0)
		cell.Size = UDim2.fromOffset(CELL, 100)
		cell.BackgroundColor3 = TILE
		cell.BorderSizePixel = 0
		cell.ZIndex = 41
		round(cell, 8)
		outline(cell, cellTier.color, 2, 0.35)
		local shown = preview(id, 78)
		shown.Position = UDim2.fromOffset(4, 4)
		shown.ZIndex = 42
		shown.Parent = cell
		local band = Instance.new("Frame")
		band.Name = "Band"
		band.AnchorPoint = Vector2.new(0, 1)
		band.Position = UDim2.new(0, 6, 1, -5)
		band.Size = UDim2.new(1, -12, 0, 6)
		band.BackgroundColor3 = cellTier.color
		band.BorderSizePixel = 0
		band.ZIndex = 43
		round(band, 3)
		band.Parent = cell
		cell.Parent = strip
		if i == WIN then
			winCell = cell
		end
	end
	local marker = Instance.new("Frame")
	marker.Name = "Marker"
	marker.AnchorPoint = Vector2.new(0.5, 0)
	marker.Position = UDim2.fromScale(0.5, 0)
	marker.Size = UDim2.new(0, 3, 1, 0)
	marker.BackgroundColor3 = ACCENT
	marker.BorderSizePixel = 0
	marker.ZIndex = 46
	marker.Parent = reel
	for _, y in ipairs({ 0, 1 }) do
		local tip = Instance.new("Frame")
		tip.AnchorPoint = Vector2.new(0.5, 0.5)
		tip.Position = UDim2.fromScale(0.5, y)
		tip.Size = UDim2.fromOffset(16, 16)
		tip.Rotation = 45
		tip.BackgroundColor3 = ACCENT
		tip.BorderSizePixel = 0
		tip.ZIndex = 46
		tip.Parent = reel
	end
	local skip = false
	reel.Activated:Connect(function()
		skip = true
	end)
	dim.Activated:Connect(function()
		skip = true
	end)
	reel.Destroying:Connect(function()
		dim:Destroy()
	end)
	task.spawn(function()
		-- Where the strip must end: the prize under the marker, a little off
		-- centre so no two rolls stop alike.
		local stopAt = (WIN - 1) * (CELL + GAP) + CELL / 2 + (math.random() - 0.5) * (CELL - 24)
		local length = 4.4
		local began = os.clock()
		local lastCell = 0
		while true do
			local k = math.clamp((os.clock() - began) / length, 0, 1)
			if skip or run ~= revealRun or not reel.Parent then
				k = 1
			end
			local travelled = stopAt * (1 - (1 - k) ^ 4)
			strip.Position = UDim2.fromOffset(340 - travelled, 12)
			local cellNow = math.floor(travelled / (CELL + GAP))
			if cellNow ~= lastCell then
				lastCell = cellNow
				if k < 1 then
					Feel.play("click")
				end
			end
			if k >= 1 then
				break
			end
			RunService.RenderStepped:Wait()
		end
		if run ~= revealRun then
			reel:Destroy()
			return
		end
		-- The prize is held up for a moment before the strip goes away.
		if winCell then
			local edge = winCell:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Transparency = 0
				edge.Thickness = 4
			end
			local grow = Instance.new("UIScale")
			grow.Parent = winCell
			winCell.ZIndex = 44
			tween(grow, 0.25, { Scale = 1.1 }, Enum.EasingStyle.Back)
		end
		Feel.play("toggle")
		task.wait(if skip then 0.25 else 0.7)
		reel:Destroy()
		if run ~= revealRun then
			return
		end
		revealRolling = false
		revealPanel.Visible = true
		stroke.Color = tier.color
		piece.Visible = true
		name.Text, tierLabel.Text = finalName, finalTier
		name.TextColor3 = finalNameColor
		if again and again:IsA("TextButton") then
			again.Visible = not reward
		end
		Feel.play("place")
		-- the piece pops, a flash fades, and good pulls throw confetti
		local scale = picture:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		scale.Parent = picture
		scale.Scale = 1.35
		tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		local flash = Instance.new("Frame")
		flash.Size = UDim2.fromScale(1, 1)
		flash.BackgroundColor3 = tier.color
		flash.BackgroundTransparency = 0.25
		flash.BorderSizePixel = 0
		flash.ZIndex = 5
		round(flash, 10)
		flash.Parent = picture
		tween(flash, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.55, function()
			flash:Destroy()
		end)
		if rank >= Rarity.RANK.rare or finish then
			local from = picture.AbsolutePosition + picture.AbsoluteSize / 2
			local count = 8 + rank * 5
			local colors = { tier.color, ACCENT, Color3.fromRGB(255, 255, 255), if finish then Rarity.FINISH[finish].color else tier.color }
			for i = 1, count do
				local bit = Instance.new("Frame")
				bit.AnchorPoint = Vector2.new(0.5, 0.5)
				bit.Size = UDim2.fromOffset(7, 7)
				bit.Position = UDim2.fromOffset(from.X, from.Y)
				bit.Rotation = (i * 37) % 90
				bit.BackgroundColor3 = colors[i % #colors + 1]
				bit.BorderSizePixel = 0
				bit.ZIndex = 60
				bit.Parent = layer()
				local angle = (i / count) * math.pi * 2 + (i % 3) * 0.2
				local far = 90 + (i * 53) % 110 + rank * 12
				tween(bit, 0.75 + (i % 4) * 0.08, {
					Position = UDim2.fromOffset(from.X + math.cos(angle) * far, from.Y + math.sin(angle) * far + 50),
					Rotation = bit.Rotation + 220,
					BackgroundTransparency = 1,
				}, Enum.EasingStyle.Quad)
				task.delay(1.1, function()
					bit:Destroy()
				end)
			end
		end
	end)
end

-- A small chip under the wallet for the next hotel gift: where and when. It
-- only shows in the last five minutes, and while a gift is waiting. Pressing
-- it takes you there.
local giftChip: TextButton? = nil
local giftDue, giftOut = 0, false
local giftWhere, giftName = "lobby", ""
function Hud.setGiftClock(wait: number, out: boolean, where: string, name: string)
	giftDue, giftOut = os.clock() + wait, out
	giftWhere, giftName = where, name
	if giftChip then
		return
	end
	local chip = Instance.new("TextButton")
	chip.Name = "GiftChip"
	chip.Activated:Connect(function()
		if callbacks.where() ~= giftWhere then
			callbacks.onEnterRoom(giftWhere)
		end
	end)
	chip.AnchorPoint = Vector2.new(1, 0)
	chip.Position = UDim2.new(1, -8, 0, 126)
	chip.AutomaticSize = Enum.AutomaticSize.XY
	chip.BackgroundColor3 = PANEL
	chip.BackgroundTransparency = GLASS
	chip.BorderSizePixel = 0
	chip.Font = Enum.Font.Arcade
	chip.TextSize = 14
	chip.TextColor3 = LIGHT
	chip.ZIndex = 19
	chip.Visible = false
	pad(chip, 10, 5)
	round(chip, 10)
	outline(chip, Color3.fromRGB(255, 226, 180), 1, 0.8)
	chip.Parent = screen
	giftChip = chip
	task.spawn(function()
		while chip.Parent do
			local left = math.floor(giftDue - os.clock())
			local show = (giftOut or (left > 0 and left <= 300)) and not shopPanel.Visible and Hud.opens.guide == false
			if show and not chip.Visible then
				chip.Position = UDim2.new(1, 200, 0, 126)
				chip.Visible = true
				tween(chip, 0.35, { Position = UDim2.new(1, -8, 0, 126) }, Enum.EasingStyle.Back)
			elseif not show then
				chip.Visible = false
			end
			if giftOut then
				-- Gold while it waits somewhere else: press it to go.
				local here = callbacks.where() == giftWhere
				chip.Text = Text.get(if here then "gift.chipHere" else "gift.chipOut", { name = giftName })
				chip.BackgroundColor3 = if here then PANEL else ACCENT
				chip.TextColor3 = if here then ACCENT else DARK
			elseif show then
				chip.BackgroundColor3 = PANEL
				chip.Text = Text.get("gift.chip", { name = giftName, t = string.format("%d:%02d", left // 60, left % 60) })
				chip.TextColor3 = if left <= 30 and left % 2 == 0 then ACCENT else LIGHT
			end
			task.wait(1)
		end
	end)
end

-- Messages wait their turn, so two that come together are both read. With
-- more waiting, each one stays a little shorter.
local toastQueue: { { text: string, color: Color3? } } = {}
local toasting = false
function Hud.toast(text: string, color: Color3?)
	if not toastLabel then
		return
	end
	local last = toastQueue[#toastQueue]
	if last and last.text == text then
		return -- the same thing twice in a row says nothing new
	end
	table.insert(toastQueue, { text = text, color = color })
	while #toastQueue > 5 do
		table.remove(toastQueue, 1)
	end
	if toasting then
		return
	end
	toasting = true
	task.spawn(function()
		while #toastQueue > 0 do
			local now = table.remove(toastQueue, 1) :: { text: string, color: Color3? }
			toastLabel.TextColor3 = now.color or ACCENT
			toastLabel.Text = now.text
			toastLabel.Visible = true
			toastLabel.Position = UDim2.new(0.5, 0, 0, -30)
			toastLabel.TextTransparency, toastLabel.BackgroundTransparency = 0, 0
			-- (under the guide's line while there is one; and a long one on a
			-- narrow screen goes under the wallet and the buttons)
			local top = if guidePanel.Visible then 20 + guidePanel.AbsoluteSize.Y / Fit.scale() else 20
			local screen = toastLabel.Parent :: ScreenGui
			local wallet = screen:FindFirstChild("Wallet") :: GuiObject?
			if wallet and (screen.AbsoluteSize.X + toastLabel.AbsoluteSize.X) / 2 > wallet.AbsolutePosition.X - 8 then
				top = math.max(top, 128)
			end
			tween(toastLabel, 0.3, { Position = UDim2.new(0.5, 0, 0, top) }, Enum.EasingStyle.Back)
			local shown = os.clock()
			-- Long enough to read; shorter once others are waiting.
			while os.clock() - shown < (if #toastQueue > 0 then 1.7 else math.max(2.6, #now.text * 0.06)) do
				task.wait(0.1)
			end
			tween(toastLabel, 0.25, { Position = UDim2.new(0.5, 0, 0, -30), TextTransparency = 1, BackgroundTransparency = 1 })
			task.wait(0.28)
		end
		toastLabel.Visible = false
		toasting = false
	end)
end

return Hud
