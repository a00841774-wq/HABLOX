-- The on-screen controls. They hug the edges so the room stays the star: a
-- menu strip on the left, a small dock at the bottom, the wallet top right,
-- the room's name bottom left, and little windows that open when needed.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local IsoRaster = require(Shared.IsoRaster)
local PixelSprite = require(script.Parent.PixelSprite)
local Text = require(Shared.Text)
local Rarity = require(Shared.Rarity)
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
local BAR_HEIGHT = 78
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
local doorPanel: Frame
local doorHelp: TextLabel
local doorTitle: TextLabel
local doorBuy: TextButton
local founderPanel: Frame
local shopPanel: Frame
local revealPanel: Frame
local founderFinish: string? = nil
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
	labelled(editButton, Text.get("dock.edit"), 84)
	local emotes = dockButton("smile", "tip.emotes", function()
		sayTray.Visible = false
		emoteTray.Visible = not emoteTray.Visible
	end)
	local say = dockButton("say", "tip.say", function()
		Hud.focusChat()
	end)
	playOnly = { emotes, say } -- their trays sit where the furniture shelf is
	labelled(emotes, Text.get("dock.emotes"), 72)
	labelled(say, Text.get("dock.say"), 72)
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
	end
	stripButton(1, "elevator", "tip.places", "dock.places", function()
		if roomsPanel.Visible then
			Hud.showRooms(nil)
		else
			callbacks.onOpenRooms()
		end
	end)
	stripButton(2, "key", "tip.home", "dock.home", function()
		if suitePanel.Visible then
			Hud.showSuite(nil)
		elseif inMySuite then
			callbacks.onOpenSuite()
		else
			callbacks.onGoHome()
		end
	end)

	stripButton(3, "bag", "tip.shop", "dock.shop", function()
		Hud.showShop(not shopPanel.Visible)
	end)

	-- The shop: two shelves that change by the clock, and the crate.
	shopPanel = makePanel("Shop", gui)
	shopPanel.AnchorPoint = Vector2.new(0, 0.5)
	shopPanel.Position = UDim2.new(0, 104, 0.45, 0)
	makeTitle(shopPanel).Text = Text.get("shop.title")
	local chosen: string? = nil
	local shelves: { [string]: { title: TextLabel, row: Frame, upTo: number } } = {}
	local detail = Instance.new("TextLabel")
	local buy = makeButton("", 250)
	local function paintDetail()
		if chosen then
			local tier = Rarity.of(chosen)
			detail.Text = tier.name .. " " .. Furniture.defs[chosen].name
			detail.TextColor3 = tier.color
			buy.Text = Text.get("shop.buy", { n = tier.price })
		else
			detail.Text = Text.get("shop.pick")
			detail.TextColor3 = LIGHT
		end
		buy.Visible = chosen ~= nil
	end
	local function fillShelf(id: string)
		local shelf = shelves[id]
		local list, upTo = Rarity.shelf(id, math.floor(workspace:GetServerTimeNow()))
		shelf.upTo = upTo
		for _, child in ipairs(shelf.row:GetChildren()) do
			if child:IsA("GuiButton") then
				child:Destroy()
			end
		end
		for i, typeId in ipairs(list) do
			local tier = Rarity.of(typeId)
			local b = Instance.new("TextButton")
			b.Name = typeId
			b.LayoutOrder = i
			b.Size = UDim2.fromOffset(64, 78)
			b.BackgroundColor3 = TILE
			b.BorderSizePixel = 0
			b.Text = ""
			round(b, 8)
			outline(b, tier.color, 2, 0)
			local picture = preview(typeId, 58)
			picture.Size = UDim2.new(1, 0, 0, 60)
			picture.Parent = b
			local price = Instance.new("TextLabel")
			price.BackgroundTransparency = 1
			price.AnchorPoint = Vector2.new(0.5, 1)
			price.Position = UDim2.new(0.5, 0, 1, -3)
			price.Size = UDim2.new(1, 0, 0, 14)
			price.Font = Enum.Font.Arcade
			price.TextSize = 14
			price.TextColor3 = ACCENT
			price.Text = tostring(tier.price)
			price.Parent = b
			b.Activated:Connect(function()
				chosen = typeId
				paintDetail()
			end)
			b.Parent = shelf.row
		end
		if chosen and not Rarity.onSale(chosen, math.floor(workspace:GetServerTimeNow())) then
			chosen = nil
			paintDetail()
		end
	end
	for i, shelfInfo in ipairs(Rarity.SHELVES) do
		local title = makeTitle(shopPanel)
		title.LayoutOrder = i * 2
		title.TextSize = 14
		title.TextColor3 = LIGHT
		local row = Instance.new("Frame")
		row.Name = "Shelf_" .. shelfInfo.id
		row.BackgroundTransparency = 1
		row.AutomaticSize = Enum.AutomaticSize.XY
		row.LayoutOrder = i * 2 + 1
		makeRow(row, 6)
		row.Parent = shopPanel
		shelves[shelfInfo.id] = { title = title, row = row, upTo = 0 }
	end
	detail.BackgroundTransparency = 1
	detail.AutomaticSize = Enum.AutomaticSize.XY
	detail.Font = Enum.Font.Arcade
	detail.TextSize = 16
	detail.LayoutOrder = 10
	detail.Parent = shopPanel
	buy.Name = "Buy"
	buy.BackgroundColor3 = ACCENT
	buy.LayoutOrder = 11
	buy.Parent = shopPanel
	buy.Activated:Connect(function()
		if chosen then
			callbacks.onBuy(chosen)
		end
	end)
	paintDetail()
	local crateTitle = makeTitle(shopPanel)
	crateTitle.LayoutOrder = 12
	crateTitle.Text = Text.get("shop.crate")
	local odds = Instance.new("TextLabel")
	odds.BackgroundTransparency = 1
	odds.AutomaticSize = Enum.AutomaticSize.Y
	odds.Size = UDim2.fromOffset(430, 0)
	odds.Font = Enum.Font.Arcade
	odds.TextSize = 13
	odds.TextColor3 = LIGHT
	odds.TextWrapped = true
	odds.RichText = true
	odds.TextXAlignment = Enum.TextXAlignment.Left
	odds.LayoutOrder = 13
	local parts = {}
	for _, tier in ipairs(Rarity.TIERS) do
		table.insert(parts, string.format('<font color="#%s">%s %s%%</font>', tier.color:ToHex(), tier.name, tostring(tier.weight)))
	end
	local finishOdds = {}
	for _, finish in ipairs(Rarity.FINISHES) do
		table.insert(finishOdds, string.format('<font color="#%s">%s %s%%</font>', finish.color:ToHex(), finish.name, tostring(finish.chance / 10)))
	end
	odds.Text = Text.get("shop.odds", { odds = table.concat(parts, "  "), finishes = table.concat(finishOdds, "  "), n = Rarity.PITY })
	odds.Parent = shopPanel
	local crateRow = Instance.new("Frame")
	crateRow.BackgroundTransparency = 1
	crateRow.AutomaticSize = Enum.AutomaticSize.XY
	crateRow.LayoutOrder = 14
	makeRow(crateRow, 8)
	crateRow.Parent = shopPanel
	local open = makeButton(Text.get("shop.open", { n = Rarity.CRATE_PRICE }), 250)
	open.Name = "OpenCrate"
	open.BackgroundColor3 = ACCENT
	open.LayoutOrder = 1
	open.Parent = crateRow
	open.Activated:Connect(function()
		callbacks.onCrate()
	end)
	local shopClose = makeButton(Text.get("founder.close"), 90)
	shopClose.LayoutOrder = 2
	shopClose.Parent = crateRow
	shopClose.Activated:Connect(function()
		Hud.showShop(false)
	end)
	-- The clocks tick while the shop is open; a shelf refills when its time is up.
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
					shelf.title.Text = Text.get("shop." .. id, { time = clock(shelf.upTo - now) })
				end
			end
			task.wait(0.5)
		end
	end)

	-- What came out of a crate.
	revealPanel = makePanel("Reveal", gui)
	revealPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	revealPanel.Position = UDim2.fromScale(0.5, 0.4)
	revealPanel.ZIndex = 20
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
	again.BackgroundColor3 = ACCENT
	again.LayoutOrder = 1
	again.Parent = revealRow
	again.Activated:Connect(function()
		callbacks.onCrate()
	end)
	local revealClose = makeButton(Text.get("shop.nice"), 84)
	revealClose.LayoutOrder = 2
	revealClose.Parent = revealRow
	revealClose.Activated:Connect(function()
		revealPanel.Visible = false
	end)

	roomsPanel = makePanel("RoomBrowser", gui)
	roomsPanel.AnchorPoint = Vector2.new(0, 0.5)
	roomsPanel.Position = UDim2.new(0, 104, 0.45, 0)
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

	-- Smaller on small screens.
	local function fit()
		local size = math.clamp(math.min(gui.AbsoluteSize.X / 900, gui.AbsoluteSize.Y / 560), 0.7, 1)
		for _, piece in ipairs({ dock, strip, card, wallet, views }) do
			local scale = piece:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
			scale.Scale = size
			scale.Parent = piece
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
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
	local def = Furniture.defs[item.type]
	selectionTitle.Text = if Rarity.ownable(item.type) then Rarity.of(item.type).name .. " " .. Rarity.title(item.type, item.finish, item.serial) else def.name
	selectionTitle.TextColor3 = if Rarity.ownable(item.type) then Rarity.of(item.type).color else ACCENT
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
	local label = editButton:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.Text = Text.get(if on then "dock.done" else "dock.edit")
	end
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
	makeNote(1, Text.get("suite.info", { w = data.width, d = data.depth, floor = Text.get("floor." .. data.floor), rooms = data.rooms, max = Suites.MAX_ROOMS }))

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

function Hud.showDoorPick(data: { price: number, chosen: boolean, why: string? }?)
	Hud.showOffer(if data then {
		title = Text.get("door.title"),
		help = if data.why then Text.get(data.why) elseif data.chosen then Text.get("door.chosen") else Text.get("door.help"),
		button = Text.get("door.buy", { n = data.price }),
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
	label.Text = tier.name .. " " .. Rarity.title(item.type, item.finish, item.serial)
	label.TextColor3 = if item.finish then Rarity.FINISH[item.finish].color else tier.color
	local inset = game:GetService("GuiService"):GetGuiInset()
	label.Position = UDim2.fromOffset(at.X + 16, at.Y - inset.Y * (if screen.IgnoreGuiInset then 0 else 1) + 14)
	label.Visible = true
end

function Hud.showShop(on: boolean)
	shopPanel.Visible = on
	if on then
		Hud.showRooms(nil)
		Hud.showSuite(nil)
	end
end

-- Shows the piece a crate gave: its picture, its name, how rare it is.
function Hud.showReveal(code: string)
	local typeId, finish, serial = Rarity.parse(code)
	if not typeId then
		return
	end
	local tier = Rarity.of(typeId)
	local picture = revealPanel:FindFirstChild("Picture") :: Frame
	picture:ClearAllChildren()
	round(picture, 10)
	outline(picture, tier.color, 3, 0)
	preview(typeId, 104).Parent = picture
	local name = revealPanel:FindFirstChild("Name") :: TextLabel
	name.Text = Rarity.title(typeId, finish, serial)
	name.TextColor3 = if finish then Rarity.FINISH[finish].color else tier.color
	local tierLabel = revealPanel:FindFirstChild("Tier") :: TextLabel
	tierLabel.Text = tier.name
	tierLabel.TextColor3 = tier.color
	revealPanel.Visible = false
	revealPanel.Visible = true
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
