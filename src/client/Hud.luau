-- The on-screen controls: chat box, furniture bar, the panel for a
-- selected furniture piece, and the "placing" helper.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local IsoRaster = require(Shared.IsoRaster)
local PixelSprite = require(script.Parent.PixelSprite)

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
local placingPanel: Frame
local placingLabel: TextLabel
local toastLabel: TextLabel
local toastToken = 0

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

	-- Furniture buttons (edit mode only).
	local label = Instance.new("TextLabel")
	label.LayoutOrder = 2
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
	for i, info in ipairs({ { "Wave", "wave" }, { "Walk to", "walk" }, { "Add friend", "friend" }, { "X", "close" } }) do
		local b = makeButton(info[1], if info[1] == "X" then 30 else #info[1] * 11 + 18)
		b.LayoutOrder = i
		b.Parent = playerButtons
		b.Activated:Connect(function()
			if info[2] == "close" then
				Hud.showPlayer(nil)
			elseif shownPlayer and callbacks.onPlayerAction then
				callbacks.onPlayerAction(info[2], shownPlayer)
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
end

-- Shows the menu for another player (or hides it with nil).
function Hud.showPlayer(player: Player?)
	if not playerPanel then
		return
	end
	shownPlayer = player
	if player then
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

-- Shows which room we're in.
function Hud.setRoom(name: string, canEdit: boolean, mine: boolean, saving: boolean?)
	editButton.Visible = canEdit
	if not roomLabel then
		return
	end
	local text = name
	if mine and saving == false then
		text ..= "  (not saved: publish first)"
	elseif not canEdit then
		text ..= "  (visiting)"
	end
	roomLabel.Text = text
end

-- Fills the room browser with { id, name, count, mine, here } entries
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
		name.Text = string.format("%s  (%d)", entry.name, entry.count)
		name.LayoutOrder = 1
		name.Parent = line
		local go = makeButton(if entry.here then "Here" else "Go", 56)
		go.Name = "Go_" .. entry.id
		go.LayoutOrder = 2
		go.AutoButtonColor = not entry.here
		go.Parent = line
		if not entry.here then
			go.Activated:Connect(function()
				callbacks.onEnterRoom(entry.id)
			end)
		end
		line.Parent = roomsList
	end
	roomsPanel.Visible = true
end

function Hud.showPlacing(typeId: string?)
	if not placingPanel then
		return
	end
	if typeId then
		placingLabel.Text = "Placing: " .. Furniture.defs[typeId].name
		placingPanel.Visible = true
		selectionPanel.Visible = false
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
