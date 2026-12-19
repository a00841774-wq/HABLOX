-- The on-screen controls. They hug the edges so the room stays the star: a
-- menu strip on the left, a small dock at the bottom, the wallet top right,
-- the room's name bottom left, and little windows that open when needed.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local IsoRaster = require(Shared.IsoRaster)
local PixelSprite = require(script.Parent.PixelSprite)
local Text = require(Shared.Text)
local Pricing = require(Shared.Pricing)
local Suites = require(Shared.Suites)
local Access = require(Shared.Access)
local Assets = require(Shared.Assets)
local IconSheet = require(Shared.IconSheet)
local TweenService = game:GetService("TweenService")

local Hud = {}

local DARK = Color3.fromRGB(32, 24, 26)
local PANEL = Color3.fromRGB(38, 29, 31)
local TILE = Color3.fromRGB(72, 56, 56)
local LIGHT = Color3.fromRGB(240, 232, 214)
local ACCENT = Color3.fromRGB(255, 196, 61)
local BAR_HEIGHT = 64
local GLASS = 0.14 -- how see-through the dark panels are

local callbacks
local selectionPanel: Frame
local selectionTitle: TextLabel
local editButton: any
local emoteTray: Frame
local sayTray: Frame
local sayBox: TextBox
local inMySuite = false
local editOnly: { GuiObject } = {} -- shown while editing the room
local playOnly: { GuiObject } = {} -- hidden while editing the room
local rotateButton: TextButton
local playerPanel: Frame
local playerTitle: TextLabel
local shownPlayer: Player? = nil
local roomLabel: TextLabel
local roomsPanel: Frame
local roomsList: Frame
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
local placingLabel: TextLabel
local toastLabel: TextLabel
local toastToken = 0
local screen: ScreenGui
local liftPanel: Frame? = nil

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

-- Grows a little under the mouse, squashes when pressed, springs back.
local function springy(b: GuiButton, grow: number, target: GuiObject?)
	local scale = Instance.new("UIScale")
	scale.Parent = target or b
	b.MouseEnter:Connect(function()
		tween(scale, 0.25, { Scale = grow }, Enum.EasingStyle.Back)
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
	local at = b.AbsolutePosition - screen.AbsolutePosition
	local size = b.AbsoluteSize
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
	b.Activated:Connect(onClick)
	return b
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
local function makePanel(name: string, gui: ScreenGui): Frame
	local p = glass(name, gui)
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

-- A small picture of a furniture piece for its button.
local function preview(typeId: string, size: number): Frame
	local def = Furniture.defs[typeId]
	local grid = IsoRaster.render(Furniture.boxes(def, def.rotations[1], 0), { outline = 0x22181c })
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	local sprite = PixelSprite.fromGrid(grid, 1)
	sprite.AnchorPoint = Vector2.new(0.5, 0.5)
	sprite.Position = UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = math.max(0.5, math.min(2, (size - 8) / math.max(grid.width, grid.height)))
	scale.Parent = sprite
	sprite.Parent = holder
	return holder
end

function Hud.build(gui: ScreenGui, cb)
	callbacks = cb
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
	local emotes = dockButton("smile", "tip.emotes", function()
		sayTray.Visible = false
		emoteTray.Visible = not emoteTray.Visible
	end)
	local say = dockButton("say", "tip.say", function()
		Hud.focusChat()
	end)
	playOnly = { emotes, say } -- their trays sit where the furniture shelf is
	dockButton("phone", "tip.phone", function()
		Hud.toast(Text.get("notice.soon.phone"))
	end)
	dockOrder += 1
	local gap = Instance.new("Frame")
	gap.LayoutOrder = dockOrder
	gap.Size = UDim2.fromOffset(2, 32)
	gap.BackgroundColor3 = LIGHT
	gap.BackgroundTransparency = 0.8
	gap.BorderSizePixel = 0
	gap.Parent = dock
	for _, info in ipairs({
		{ "minus", "tip.zoomOut", "onZoom", -1 },
		{ "plus", "tip.zoomIn", "onZoom", 1 },
		{ "rotate_left", "tip.turnLeft", "onTurn", -1 },
		{ "rotate_right", "tip.turnRight", "onTurn", 1 },
	} :: { { any } }) do
		dockButton(info[1], info[2], function()
			callbacks[info[3]](info[4])
		end).Size = UDim2.fromOffset(40, 40)
	end

	emoteTray = makeTray("Emotes")
	for i, info in ipairs({ { "wave", "wave" }, { "dance", "dance" }, { "laugh", "smile" }, { "cheer", "star" } }) do
		local b = iconButton(info[2], Text.get("tip." .. info[1]), "above", 52, function()
			emoteTray.Visible = false
			callbacks.onEmote(info[1])
		end)
		b.Name = "Emote_" .. info[1]
		b.LayoutOrder = i
		b.Parent = emoteTray
	end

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

	-- Furniture to pick from (edit mode only).
	local furniture = makeTray("Furniture")
	local shelf = Instance.new("ScrollingFrame")
	shelf.Name = "Shelf"
	shelf.BackgroundTransparency = 1
	shelf.BorderSizePixel = 0
	shelf.ScrollBarThickness = 6
	shelf.ScrollBarImageColor3 = ACCENT
	shelf.ScrollingDirection = Enum.ScrollingDirection.X
	shelf.CanvasSize = UDim2.fromOffset(#Furniture.order * 52, 0)
	shelf.Size = UDim2.fromOffset(math.min(#Furniture.order * 52, math.max(260, gui.AbsoluteSize.X - 80)), 58)
	makeRow(shelf, 6)
	shelf.Parent = furniture
	for i, typeId in ipairs(Furniture.order) do
		local b = Instance.new("TextButton")
		b.Name = typeId
		b.LayoutOrder = i
		b.Size = UDim2.fromOffset(46, 46)
		b.BackgroundColor3 = TILE
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = true
		round(b, 8)
		springy(b, 1.08)
		preview(typeId, 46).Parent = b
		b.Activated:Connect(function()
			callbacks.onPickFurniture(typeId)
		end)
		b.Parent = shelf
	end
	table.insert(editOnly, furniture)

	Hud.setEditing(false)

	-- Panel for a selected piece (edit mode).
	selectionPanel = makePanel("Selection", gui)
	selectionTitle = makeTitle(selectionPanel)
	local buttons = Instance.new("Frame")
	buttons.BackgroundTransparency = 1
	buttons.AutomaticSize = Enum.AutomaticSize.XY
	buttons.LayoutOrder = 2
	makeRow(buttons, 8)
	buttons.Parent = selectionPanel
	rotateButton = makeButton("Rotate", 80)
	rotateButton.LayoutOrder = 2
	rotateButton.Parent = buttons
	rotateButton.Activated:Connect(function()
		callbacks.onRotate()
	end)
	local pickup = makeButton("Pick up", 86)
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

	-- Panel for another player you clicked on.
	playerPanel = makePanel("Player", gui)
	playerTitle = makeTitle(playerPanel)
	local playerButtons = Instance.new("Frame")
	playerButtons.BackgroundTransparency = 1
	playerButtons.AutomaticSize = Enum.AutomaticSize.XY
	playerButtons.LayoutOrder = 2
	makeRow(playerButtons, 8)
	playerButtons.Parent = playerPanel
	local menu = { { "Wave", "wave" }, { "Walk to", "walk" }, { "Add friend", "friend" }, { "Send out", "out" }, { "Ban 1 hour", "hour" }, { "Ban 1 day", "day" }, { "Ban", "forever" }, { "X", "close" } }
	for i, info in ipairs(menu) do
		local b = makeButton(info[1], if info[1] == "X" then 30 else #info[1] * 11 + 18)
		b.LayoutOrder = i
		b.Parent = playerButtons
		if info[2] == "out" or info[2] == "hour" or info[2] == "day" or info[2] == "forever" then
			table.insert(ownerButtons, b)
		end
		b.Activated:Connect(function()
			if info[2] == "close" then
				Hud.showPlayer(nil)
			elseif shownPlayer and callbacks.onPlayerAction then
				callbacks.onPlayerAction(info[2], shownPlayer)
			end
		end)
	end

	-- "My suite": size, rooms, and who may come in.
	suitePanel = makePanel("Suite", gui)
	local suiteTitle = makeTitle(suitePanel)
	suiteTitle.Text = Text.get("suite.title")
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

	-- Panel while placing a piece.
	placingPanel = makePanel("Placing", gui)
	placingLabel = makeTitle(placingPanel)
	local help = Instance.new("TextLabel")
	help.BackgroundTransparency = 1
	help.AutomaticSize = Enum.AutomaticSize.XY
	help.Font = Enum.Font.Arcade
	help.TextSize = 14
	help.TextColor3 = LIGHT
	help.TextXAlignment = Enum.TextXAlignment.Left
	help.Text = "Click a tile to place it.  R = rotate,  Esc = cancel"
	help.LayoutOrder = 2
	help.Parent = placingPanel
	local row2 = Instance.new("Frame")
	row2.BackgroundTransparency = 1
	row2.AutomaticSize = Enum.AutomaticSize.XY
	row2.LayoutOrder = 3
	makeRow(row2, 8)
	row2.Parent = placingPanel
	local rot2 = makeButton("Rotate", 80)
	rot2.Parent = row2
	rot2.Activated:Connect(function()
		callbacks.onRotatePlacing()
	end)
	local cancel = makeButton("Cancel", 80)
	cancel.Parent = row2
	cancel.Activated:Connect(function()
		callbacks.onCancelPlacing()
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
	local function stripButton(order: number, icon: string, tip: string, onClick: () -> ())
		local b = iconButton(icon, Text.get(tip), "right", 48, onClick)
		b.LayoutOrder = order
		b.Parent = strip
	end
	stripButton(1, "elevator", "tip.places", function()
		if roomsPanel.Visible then
			Hud.showRooms(nil)
		else
			callbacks.onOpenRooms()
		end
	end)
	stripButton(2, "key", "tip.home", function()
		if suitePanel.Visible then
			Hud.showSuite(nil)
		elseif inMySuite then
			callbacks.onOpenSuite()
		else
			callbacks.onGoHome()
		end
	end)
	stripButton(3, "bag", "tip.shop", function()
		Hud.toast(Text.get("notice.soon.shop"))
	end)
	stripButton(4, "suitcase", "tip.bag", function()
		Hud.toast(Text.get("notice.soon.bag"))
	end)

	roomsPanel = makePanel("RoomBrowser", gui)
	roomsPanel.AnchorPoint = Vector2.new(0, 0.5)
	roomsPanel.Position = UDim2.new(0, 76, 0.45, 0)
	makeTitle(roomsPanel).Text = Text.get("tip.places")
	roomsList = Instance.new("Frame")
	roomsList.Name = "List"
	roomsList.BackgroundTransparency = 1
	roomsList.AutomaticSize = Enum.AutomaticSize.XY
	roomsList.LayoutOrder = 2
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = roomsList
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

	-- The wallet, top right.
	local wallet = glass("Wallet", gui)
	wallet.AnchorPoint = Vector2.new(1, 0)
	wallet.Position = UDim2.new(1, -8, 0, 8)
	pad(wallet, 10, 4)
	makeRow(wallet, 6)
	for i, kind in ipairs({ "monies", "habloxs" }) do
		local icon = iconButton(kind, Text.get("tip." .. kind), "below", 36, function() end)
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
	-- Music on and off; a red cross over the speaker means off.
	local muted = false
	local speaker
	speaker = iconButton("speaker", Text.get("tip.mute"), "below", 36, function()
		muted = not muted
		local icon = speaker:FindFirstChild("Icon") :: ImageLabel
		icon.ImageTransparency = if muted then 0.5 else 0
		(speaker:FindFirstChild("Off") :: ImageLabel).Visible = muted
		speaker:SetAttribute("Tip", Text.get(if muted then "tip.unmute" else "tip.mute"))
		hideTip(speaker)
		callbacks.onMute(muted)
	end)
	speaker.LayoutOrder = 9
	speaker.Parent = wallet
	local off = makeIcon("cross", 18)
	off.Name = "Off"
	off.AnchorPoint = Vector2.new(1, 1)
	off.Position = UDim2.fromScale(1, 1)
	off.Visible = false
	off.ZIndex = 2
	off.Parent = speaker

	testButton = iconButton("gift", Text.get("tip.test"), "below", 32, function()
		callbacks.onTestCoins()
	end)
	testButton.Name = "TestCoins"
	testButton.LayoutOrder = 10
	testButton.Visible = false
	testButton.Parent = wallet

	-- Smaller on small screens.
	local function fit()
		local size = math.clamp(math.min(gui.AbsoluteSize.X / 900, gui.AbsoluteSize.Y / 560), 0.7, 1)
		for _, piece in ipairs({ dock, strip, card, wallet }) do
			local scale = piece:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
			scale.Scale = size
			scale.Parent = piece
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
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
	local def = Furniture.defs[item.type]
	selectionTitle.Text = def.name
	rotateButton.Visible = #def.rotations > 1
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
	end
	playerPanel.Visible = player ~= nil
end

-- The furniture shelf shows while editing.
function Hud.setEditing(on: boolean)
	for _, object in ipairs(editOnly) do
		object.Visible = on
	end
	for _, object in ipairs(playOnly) do
		object.Visible = not on
	end
	emoteTray.Visible = false
	sayTray.Visible = false
	editButton:SetAttribute("On", on)
	editButton.BackgroundTransparency = if on then 0.2 else 1
	local icon = editButton:FindFirstChild("Icon") :: ImageLabel
	icon.ImageRectOffset = IconSheet[if on then "tick" else "hammer"]
	hideTip(editButton)
	editButton:SetAttribute("Tip", Text.get(if on then "tip.done" else "tip.edit"))
end

-- Shows which room we're in. data = the server's snapshot.
function Hud.setRoom(data)
	editButton.Visible = data.canEdit
	inMySuite = data.mine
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
	for kind, amount in pairs({ monies = data.coins, habloxs = data.credits }) do
		local purse = purses[kind]
		if purse.first then
			purse.first = false
			purse.shown.Value = amount
		elseif purse.goal ~= amount then
			if amount > purse.goal then
				purse.scale.Scale = 1.5
				tween(purse.scale, 0.5, { Scale = 1 }, Enum.EasingStyle.Bounce)
			end
			tween(purse.shown, 0.8, { Value = amount })
		end
		purse.goal = amount
	end
	testButton.Visible = data.studio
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
	makeNote(1, Text.get("suite.info", { w = data.width, d = data.depth, floor = Text.get("floor." .. data.floor), rooms = data.rooms, max = Suites.MAX_ROOMS }))

	local price = Pricing.grow(data.steps)
	if price then
		makeNote(2, Text.get("suite.grow", { n = price }), ACCENT)
		-- Laid out like the room on the screen: back sides above, front below.
		local lines = { back = makeLine(3), front = makeLine(4) }
		for _, side in ipairs({ "+x", "-x", "+y", "-y" }) do
			local size = if side == "+x" or side == "-x" then data.width else data.depth
			if size < Suites.MAX_SIZE then
				local label = callbacks.sideLabel(side)
				local line = if string.find(label, "back") then lines.back else lines.front
				payButton(line, if string.find(label, "Left") then 1 else 2, "Grow" .. side, Text.get(label), price, function()
					callbacks.onPreviewGrow(side)
				end, function()
					callbacks.onGrow(side)
				end)
			end
		end
	else
		makeNote(2, Text.get("suite.growFull"), ACCENT)
	end

	local roomPrice = if data.rooms < Suites.MAX_ROOMS then Pricing.room(data.rooms) else nil
	if roomPrice then
		makeNote(5, Text.get("suite.add", { n = roomPrice }), ACCENT)
		local line = makeLine(6)
		payButton(line, 1, "AddBeside", Text.get("suite.beside"), roomPrice, nil, function()
			callbacks.onAddRoom("room")
		end)
		if data.floor + 1 < Suites.MAX_FLOORS then
			payButton(line, 2, "AddUpstairs", Text.get("suite.upstairs"), roomPrice, nil, function()
				callbacks.onAddRoom("up")
			end)
		end
	else
		makeNote(5, Text.get("suite.addFull"), ACCENT)
	end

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
function Hud.showRooms(entries: { any }?)
	if not roomsPanel then
		return
	end
	if not entries then
		roomsPanel.Visible = false
		return
	end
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
		name.TextColor3 = if entry.mine then ACCENT else LIGHT
		name.TextXAlignment = Enum.TextXAlignment.Left
		local title = if entry.title then Text.get(entry.title.key, entry.title.args) elseif entry.mine then Text.get("room.mine") else Text.get("room.theirs", { name = entry.ownerName })
		name.Text = string.format("%s  (%d)", title, entry.count)
		name.LayoutOrder = 1
		name.Parent = line
		local go = makeButton(Text.get("go." .. (if entry.here then "here" else entry.enter)), 76)
		go.Name = "Go_" .. entry.id
		go.LayoutOrder = 2
		go.AutoButtonColor = not entry.here and entry.enter ~= "closed"
		go.Parent = line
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
		local b = makeButton(text, 280)
		b.Name = "Floor" .. floor
		b.LayoutOrder = order
		order += 1
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.Parent = panel
		if floor == data.here then
			b.BackgroundColor3 = ACCENT
			b.AutoButtonColor = false
			b.Text ..= " - " .. Text.get("go.here")
		else
			b.Activated:Connect(function()
				callbacks.onLift(floor)
			end)
		end
	end
	floorButton(0, Text.get("lift.lobby"))
	if data.mine then
		floorButton(data.mine, Text.get("lift.mine", { n = data.mine }))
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
	makeRow(line, 8)
	line.Parent = panel
	local box = Instance.new("TextBox")
	box.Name = "FloorBox"
	box.LayoutOrder = 1
	box.Size = UDim2.fromOffset(196, 30)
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

function Hud.showPlacing(typeId: string?)
	if not placingPanel then
		return
	end
	if typeId then
		placingLabel.Text = "Placing: " .. Furniture.defs[typeId].name
		placingPanel.Visible = true
		selectionPanel.Visible = false
		Hud.showSuite(nil)
	else
		placingPanel.Visible = false
	end
end

function Hud.toast(text: string)
	if not toastLabel then
		return
	end
	toastToken += 1
	local my = toastToken
	toastLabel.Text = text
	toastLabel.Visible = true
	task.delay(2.5, function()
		if toastToken == my then
			toastLabel.Visible = false
		end
	end)
end

return Hud
