-- The on-screen controls: chat box, furniture bar, the panel for a
-- selected furniture piece, and the "placing" helper.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local IsoRaster = require(Shared.IsoRaster)
local PixelSprite = require(script.Parent.PixelSprite)
local Text = require(Shared.Text)
local Pricing = require(Shared.Pricing)
local Suites = require(Shared.Suites)
local Access = require(Shared.Access)

local Hud = {}

local DARK = Color3.fromRGB(29, 20, 36)
local PANEL = Color3.fromRGB(46, 37, 61)
local LIGHT = Color3.fromRGB(240, 232, 214)
local ACCENT = Color3.fromRGB(255, 196, 61)
local BAR_HEIGHT = 58

local callbacks
local chatBox: TextBox
local selectionPanel: Frame
local selectionTitle: TextLabel
local editButton: TextButton
local editOnly: { GuiObject } = {} -- shown in the bar while editing the room
local playOnly: { GuiObject } = {} -- shown in the bar while playing
local rotateButton: TextButton
local playerPanel: Frame
local playerTitle: TextLabel
local shownPlayer: Player? = nil
local roomLabel: TextLabel
local roomsPanel: Frame
local roomsList: Frame
local suiteButton: TextButton
local suitePanel: Frame
local suiteBody: Frame
local suiteData: any = nil
local walletLabel: TextLabel
local coinsButton: TextButton
local bellPanel: Frame
local bells: { any } = {} -- visitors waiting at our door, first come first served
local ownerButtons: { GuiObject } = {} -- in the player menu, only in our own suite
local placingPanel: Frame
local placingLabel: TextLabel
local toastLabel: TextLabel
local toastToken = 0
local screen: ScreenGui
local liftPanel: Frame? = nil

local function pixelBorder(parent: GuiObject, color: Color3?)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = color or DARK
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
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
	pixelBorder(b)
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

local function makePanel(name: string, gui: ScreenGui): Frame
	local p = Instance.new("Frame")
	p.Name = name
	p.AnchorPoint = Vector2.new(1, 1)
	p.Position = UDim2.new(1, -12, 1, -BAR_HEIGHT - 12)
	p.AutomaticSize = Enum.AutomaticSize.XY
	p.BackgroundColor3 = PANEL
	p.BorderSizePixel = 0
	p.Visible = false
	p.ZIndex = 20
	p.Active = true
	pixelBorder(p, ACCENT)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = p
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = p
	p.Parent = gui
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

	-- Bottom bar.
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Position = UDim2.fromScale(0, 1)
	bar.Size = UDim2.new(1, 0, 0, BAR_HEIGHT)
	bar.BackgroundColor3 = PANEL
	bar.BorderSizePixel = 0
	bar.ZIndex = 20
	bar.Active = true -- clicks on the bar don't walk you around
	local topLine = Instance.new("Frame")
	topLine.Size = UDim2.new(1, 0, 0, 3)
	topLine.BackgroundColor3 = ACCENT
	topLine.BorderSizePixel = 0
	topLine.Parent = bar
	bar.Parent = gui

	-- Everything in the bar sits in a row inside this frame (the yellow
	-- top line stays outside the row).
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromScale(1, 1)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 3)
	pad.Parent = row
	makeRow(row, 10)
	row.Parent = bar

	-- Chat box (the 3D version uses Roblox's own chat instead).
	if callbacks.onChat then
		chatBox = Instance.new("TextBox")
		chatBox.Name = "ChatBox"
		chatBox.LayoutOrder = 1
		chatBox.Size = UDim2.new(0.45, 0, 0, 34)
		chatBox.BackgroundColor3 = LIGHT
		chatBox.BorderSizePixel = 0
		chatBox.ClearTextOnFocus = false
		chatBox.Font = Enum.Font.Arcade
		chatBox.TextSize = 18
		chatBox.TextColor3 = DARK
		chatBox.PlaceholderText = "Say something... (press Enter)"
		chatBox.PlaceholderColor3 = Color3.fromRGB(130, 120, 140)
		chatBox.TextXAlignment = Enum.TextXAlignment.Left
		chatBox.Text = ""
		local chatPad = Instance.new("UIPadding")
		chatPad.PaddingLeft = UDim.new(0, 8)
		chatPad.Parent = chatBox
		pixelBorder(chatBox)
		chatBox.FocusLost:Connect(function(enterPressed)
			if enterPressed then
				local text = chatBox.Text
				chatBox.Text = ""
				if text:match("%S") then
					callbacks.onChat(text)
				end
			end
		end)
		chatBox.Parent = row
	end

	-- Switches edit mode on and off (only where you may change the room).
	editButton = makeButton("Edit room", 112)
	editButton.Name = "EditRoom"
	editButton.LayoutOrder = 1
	editButton.Visible = false
	editButton.Parent = row
	editButton.Activated:Connect(function()
		callbacks.onToggleEdit()
	end)

	suiteButton = makeButton("My suite", 104)
	suiteButton.Name = "SuiteButton"
	suiteButton.LayoutOrder = 2
	suiteButton.Visible = false
	suiteButton.Parent = row
	suiteButton.Activated:Connect(function()
		if suitePanel.Visible then
			Hud.showSuite(nil)
		else
			callbacks.onOpenSuite()
		end
	end)

	-- Furniture buttons (edit mode only).
	local label = Instance.new("TextLabel")
	label.LayoutOrder = 3
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromOffset(0, 34)
	label.Font = Enum.Font.Arcade
	label.TextSize = 16
	label.TextColor3 = LIGHT
	label.Text = "Furniture:"
	label.Parent = row
	table.insert(editOnly, label)
	for i, typeId in ipairs(Furniture.order) do
		local b = Instance.new("TextButton")
		b.Name = typeId
		b.LayoutOrder = 10 + i
		b.Size = UDim2.fromOffset(44, 44)
		b.BackgroundColor3 = Color3.fromRGB(70, 58, 92)
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = true
		pixelBorder(b)
		preview(typeId, 44).Parent = b
		b.Activated:Connect(function()
			callbacks.onPickFurniture(typeId)
		end)
		b.Parent = row
		table.insert(editOnly, b)
	end

	-- Emote buttons (while playing).
	if callbacks.onEmote then
		local emoteLabel = label:Clone()
		table.insert(playOnly, emoteLabel)
		emoteLabel.Text = "Emotes:"
		emoteLabel.LayoutOrder = 100
		emoteLabel.Parent = row
		for i, emote in ipairs({ "Wave", "Dance", "Laugh", "Cheer" }) do
			local b = makeButton(emote, #emote * 11 + 18)
			b.Name = "Emote" .. emote
			b.LayoutOrder = 100 + i
			b.Parent = row
			table.insert(playOnly, b)
			b.Activated:Connect(function()
				callbacks.onEmote(string.lower(emote))
			end)
		end
	end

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
		if info[2] == "out" or info[2] == "hour" or info[2] == "forever" then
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
	bellPanel.Position = UDim2.new(0.5, 0, 0, 110)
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
	toastLabel.Position = UDim2.new(0.5, 0, 0, 60)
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
	pixelBorder(toastLabel, ACCENT)
	toastLabel.Parent = gui

	-- Room name and the room browser (top left).
	if callbacks.onOpenRooms then
		local top = Instance.new("Frame")
		top.Name = "RoomBar"
		top.Position = UDim2.fromOffset(12, 64)
		top.AutomaticSize = Enum.AutomaticSize.XY
		top.BackgroundColor3 = PANEL
		top.BorderSizePixel = 0
		top.ZIndex = 20
		top.Active = true
		pixelBorder(top, ACCENT)
		local tpad = Instance.new("UIPadding")
		tpad.PaddingLeft = UDim.new(0, 8)
		tpad.PaddingRight = UDim.new(0, 8)
		tpad.PaddingTop = UDim.new(0, 6)
		tpad.PaddingBottom = UDim.new(0, 6)
		tpad.Parent = top
		makeRow(top, 10)
		local roomsButton = makeButton("Rooms", 76)
		roomsButton.Name = "RoomsButton"
		roomsButton.LayoutOrder = 1
		roomsButton.Parent = top
		roomsButton.Activated:Connect(function()
			if roomsPanel.Visible then
				Hud.showRooms(nil)
			else
				callbacks.onOpenRooms()
			end
		end)
		roomLabel = makeTitle(top)
		roomLabel.LayoutOrder = 2
		roomLabel.Text = ""
		walletLabel = makeTitle(top)
		walletLabel.Name = "Wallet"
		walletLabel.LayoutOrder = 3
		walletLabel.TextColor3 = LIGHT
		walletLabel.Text = ""
		coinsButton = makeButton("+1000 (test)", 120)
		coinsButton.Name = "TestCoins"
		coinsButton.LayoutOrder = 4
		coinsButton.Visible = false
		coinsButton.Parent = top
		coinsButton.Activated:Connect(function()
			callbacks.onTestCoins()
		end)
		top.Parent = gui

		roomsPanel = makePanel("RoomBrowser", gui)
		roomsPanel.AnchorPoint = Vector2.new(0, 0)
		roomsPanel.Position = UDim2.fromOffset(12, 112)
		local title = makeTitle(roomsPanel)
		title.Text = "Rooms"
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
	end

	-- Camera buttons (top right): zoom in/out and turn the room.
	if callbacks.onZoom then
		local cam = Instance.new("Frame")
		cam.Name = "Camera"
		cam.AnchorPoint = Vector2.new(1, 0)
		cam.Position = UDim2.new(1, -12, 0, 64)
		cam.AutomaticSize = Enum.AutomaticSize.XY
		cam.BackgroundColor3 = PANEL
		cam.BorderSizePixel = 0
		cam.ZIndex = 20
		cam.Active = true
		pixelBorder(cam, ACCENT)
		local cp = Instance.new("UIPadding")
		cp.PaddingLeft = UDim.new(0, 6)
		cp.PaddingRight = UDim.new(0, 6)
		cp.PaddingTop = UDim.new(0, 6)
		cp.PaddingBottom = UDim.new(0, 6)
		cp.Parent = cam
		makeRow(cam, 6)
		local camButtons = {
			{ "+", "Zoom in", function() callbacks.onZoom(1) end },
			{ "-", "Zoom out", function() callbacks.onZoom(-1) end },
			{ "<", "Turn left (Q)", function() callbacks.onTurn(-1) end },
			{ ">", "Turn right (E)", function() callbacks.onTurn(1) end },
		}
		for i, info in ipairs(camButtons) do
			local b = makeButton(info[1], 30)
			b.Name = info[2]
			b.LayoutOrder = i
			b.Parent = cam
			b.Activated:Connect(info[3])
		end
		cam.Parent = gui
	end
end

function Hud.focusChat()
	if chatBox then
		chatBox:CaptureFocus()
	end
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

-- Furniture buttons while editing, emotes while playing.
function Hud.setEditing(on: boolean)
	for _, object in ipairs(editOnly) do
		object.Visible = on
	end
	for _, object in ipairs(playOnly) do
		object.Visible = not on
	end
	editButton.Text = if on then "Done" else "Edit room"
	editButton.BackgroundColor3 = if on then ACCENT else LIGHT
end

-- Shows which room we're in. data = the server's snapshot.
function Hud.setRoom(data)
	editButton.Visible = data.canEdit
	suiteButton.Visible = data.mine
	for _, b in ipairs(ownerButtons) do
		b.Visible = data.mine
	end
	if not roomLabel then
		return
	end
	local text
	if data.title then
		text = Text.get(data.title.key, data.title.args)
	else
		text = if data.mine then Text.get("room.mine") else Text.get("room.theirs", { name = data.ownerName })
		if data.address then
			text ..= " " .. data.address
		end
		if data.number > 1 then
			text ..= ", " .. Text.get("room.number", { n = data.number })
		end
		if data.floor > 0 then
			text ..= ", " .. Text.get("floor." .. data.floor)
		end
		if not data.mine then
			text ..= "  " .. Text.get("room.visiting")
		elseif data.saving == false then
			text ..= "  " .. Text.get("room.notSaved")
		end
	end
	roomLabel.Text = text
end

function Hud.setWallet(data)
	if walletLabel then
		walletLabel.Text = string.format("Coins: %d", data.coins)
		coinsButton.Visible = data.studio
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
	pixelBorder(box)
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
