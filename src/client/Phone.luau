--!strict
-- The phone: a smooth, modern handset on the right of the screen. Its apps
-- are the hotel's chats (server/Phone makes the channels; Roblox filters the
-- words) and a few shortcuts. Smooth on purpose: it is a gadget, not part of
-- the pixel world.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")

local Text = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Text"))

local Phone = {}

local me = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("HabloxRemote") :: RemoteEvent

local REGULAR = Font.fromEnum(Enum.Font.BuilderSans)
local MEDIUM = Font.fromEnum(Enum.Font.BuilderSansMedium)
local BOLD = Font.fromEnum(Enum.Font.BuilderSansBold)
local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(20, 22, 30)
local SOFT = Color3.fromRGB(150, 156, 172)
local BLUE = Color3.fromRGB(52, 132, 255)
local GREY = Color3.fromRGB(46, 50, 64)
local SHEET = Color3.fromRGB(18, 20, 28)
local RED = Color3.fromRGB(255, 76, 76)
local W, H = 268, 556

type Message = { from: number?, name: string, text: string }
type Conv = {
	key: string,
	kind: string, -- "hotel", "dm" or "group"
	title: string,
	channel: TextChannel?,
	messages: { Message },
	unread: number,
	id: number?, -- group id
	with: number?, -- the other player in a private chat
	members: { number }?,
}

local convs: { [string]: Conv } = {}
local invites: { [number]: { from: number, members: { number } } } = {}
local seen: { [string]: boolean } = {}
local page = "home" -- "home", "chats", "groups", "chat", "invite"
local openKey: string? = nil
local opened = false

local body: Frame
local pages: { [string]: Frame } = {}
local badge: TextLabel
local listHolder: ScrollingFrame
local listTitle: TextLabel
local listAction: TextButton
local chatTitle: TextLabel
local chatScroll: ScrollingFrame
local chatBox: TextBox
local chatAction: TextButton
local chatLeave: TextButton
local dockBadges: { [string]: TextLabel } = {}

----------------------------------------------------------------------------
-- Small builders
----------------------------------------------------------------------------

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function frame(parent: Instance, color: Color3, transparency: number?): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = color
	f.BackgroundTransparency = transparency or 0
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

local function label(parent: Instance, font: Font, size: number, color: Color3, value: string): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = font
	t.TextSize = size
	t.TextColor3 = color
	t.Text = value
	t.Parent = parent
	return t
end

local function button(parent: Instance, color: Color3, transparency: number?): TextButton
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = color
	b.BackgroundTransparency = transparency or 0
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Text = ""
	b.Parent = parent
	return b
end

local function gradient(parent: Instance, top: Color3, bottom: Color3, rotation: number?)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, bottom)
	g.Rotation = rotation or 90
	g.Parent = parent
end

-- A coloured shape inside an app icon.
local function shape(parent: Instance, x: number, y: number, w: number, h: number, radius: number, color: Color3?, rotation: number?): Frame
	local f = frame(parent, color or WHITE)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.Rotation = rotation or 0
	corner(f, radius)
	return f
end

local function nameOf(userId: number): string
	local player = Players:GetPlayerByUserId(userId)
	return if player then player.DisplayName else Text.get("phone.someone")
end

local function face(parent: Instance, userId: number, size: number): ImageLabel
	local image = Instance.new("ImageLabel")
	image.BackgroundColor3 = GREY
	image.BorderSizePixel = 0
	image.Size = UDim2.fromOffset(size, size)
	image.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId)
	corner(image, size)
	image.Parent = parent
	return image
end

----------------------------------------------------------------------------
-- Our own app icons (48 x 48), drawn from simple shapes
----------------------------------------------------------------------------

local ICONS: { [string]: { top: Color3, bottom: Color3, draw: (Frame) -> () } } = {
	hotel = {
		top = Color3.fromRGB(255, 176, 66),
		bottom = Color3.fromRGB(240, 110, 40),
		draw = function(f)
			-- A megaphone-ish bubble: one big speech bubble with three dots.
			shape(f, 24, 22, 30, 22, 9)
			shape(f, 16, 33, 9, 9, 2, nil, 45)
			for i = -1, 1 do
				shape(f, 24 + i * 7, 22, 4, 4, 2, Color3.fromRGB(240, 110, 40))
			end
		end,
	},
	chats = {
		top = Color3.fromRGB(92, 222, 190),
		bottom = Color3.fromRGB(28, 160, 150),
		draw = function(f)
			-- Two bubbles talking to each other.
			shape(f, 20, 19, 24, 16, 7)
			shape(f, 13, 28, 7, 7, 2, nil, 45)
			shape(f, 30, 30, 20, 13, 6, Color3.fromRGB(214, 255, 246))
			shape(f, 36, 37, 6, 6, 2, Color3.fromRGB(214, 255, 246), 45)
		end,
	},
	groups = {
		top = Color3.fromRGB(170, 130, 255),
		bottom = Color3.fromRGB(108, 72, 220),
		draw = function(f)
			-- Three people.
			shape(f, 13, 20, 9, 9, 5, Color3.fromRGB(226, 214, 255))
			shape(f, 35, 20, 9, 9, 5, Color3.fromRGB(226, 214, 255))
			shape(f, 13, 33, 14, 10, 5, Color3.fromRGB(226, 214, 255))
			shape(f, 35, 33, 14, 10, 5, Color3.fromRGB(226, 214, 255))
			shape(f, 24, 18, 11, 11, 6)
			shape(f, 24, 33, 18, 14, 6)
		end,
	},
	shop = {
		top = Color3.fromRGB(255, 120, 170),
		bottom = Color3.fromRGB(226, 60, 120),
		draw = function(f)
			-- A shopping bag.
			local handle = shape(f, 24, 16, 14, 14, 7, Color3.fromRGB(226, 60, 120))
			local ring = Instance.new("UIStroke")
			ring.Thickness = 3
			ring.Color = WHITE
			ring.Parent = handle
			handle.BackgroundTransparency = 1
			shape(f, 24, 29, 26, 20, 5)
		end,
	},
	suite = {
		top = Color3.fromRGB(110, 180, 255),
		bottom = Color3.fromRGB(48, 110, 230),
		draw = function(f)
			-- A little house.
			shape(f, 24, 19, 20, 20, 3, nil, 45)
			shape(f, 24, 30, 24, 16, 3)
			shape(f, 24, 33, 7, 10, 2, Color3.fromRGB(48, 110, 230))
		end,
	},
	places = {
		top = Color3.fromRGB(120, 128, 150),
		bottom = Color3.fromRGB(62, 68, 88),
		draw = function(f)
			-- Lift doors with an arrow light above.
			shape(f, 17, 28, 12, 22, 2)
			shape(f, 31, 28, 12, 22, 2)
			shape(f, 24, 11, 8, 4, 2, Color3.fromRGB(255, 214, 90))
		end,
	},
}

local function appIcon(parent: Instance, name: string, size: number): TextButton
	local info = ICONS[name]
	local b = button(parent, WHITE)
	b.Name = "App_" .. name
	b.Size = UDim2.fromOffset(size, size)
	corner(b, math.floor(size * 0.24))
	gradient(b, info.top, info.bottom)
	local art = frame(b, WHITE, 1)
	art.Size = UDim2.fromOffset(48, 48)
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Scale = size / 48
	scale.Parent = art
	info.draw(art)
	return b
end

local function makeBadge(parent: Instance): TextLabel
	local t = label(parent, BOLD, 12, WHITE, "")
	t.BackgroundTransparency = 0
	t.BackgroundColor3 = RED
	t.AnchorPoint = Vector2.new(1, 0)
	t.Position = UDim2.new(1, 5, 0, -5)
	t.Size = UDim2.fromOffset(18, 18)
	t.ZIndex = 5
	t.Visible = false
	corner(t, 9)
	return t
end

local function setBadge(t: TextLabel?, n: number)
	if t then
		t.Visible = n > 0
		t.Text = if n > 9 then "9+" else tostring(n)
	end
end

----------------------------------------------------------------------------
-- Conversations
----------------------------------------------------------------------------

local render: () -> ()

local function unreadOf(kind: string?): number
	local n = 0
	for _, conv in pairs(convs) do
		if not kind or conv.kind == kind then
			n += conv.unread
		end
	end
	if not kind or kind == "group" then
		for _ in pairs(invites) do
			n += 1
		end
	end
	return n
end

local function paintBadges()
	setBadge(badge, unreadOf(nil))
	setBadge(dockBadges.hotel, unreadOf("hotel"))
	setBadge(dockBadges.chats, unreadOf("dm"))
	setBadge(dockBadges.groups, unreadOf("group"))
end

local function groupTitle(members: { number }): string
	local names = {}
	for _, userId in ipairs(members) do
		if userId ~= me.UserId then
			table.insert(names, nameOf(userId))
		end
	end
	return if #names == 0 then Text.get("phone.justYou") else table.concat(names, ", ")
end

local function addBubble(message: Message)
	local mine = message.from == me.UserId
	local row = frame(chatScroll, WHITE, 1)
	row.Size = UDim2.new(1, 0, 0, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.LayoutOrder = #chatScroll:GetChildren()
	local column = Instance.new("UIListLayout")
	column.HorizontalAlignment = if mine then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	column.Padding = UDim.new(0, 1)
	column.SortOrder = Enum.SortOrder.LayoutOrder
	column.Parent = row
	if not mine and message.from then
		local who = label(row, MEDIUM, 11, SOFT, message.name)
		who.AutomaticSize = Enum.AutomaticSize.XY
		who.LayoutOrder = 1
	end
	local bubble = label(row, REGULAR, 14, if message.from then WHITE else SOFT, message.text)
	bubble.BackgroundTransparency = if message.from then 0 else 1
	bubble.BackgroundColor3 = if mine then BLUE else GREY
	bubble.AutomaticSize = Enum.AutomaticSize.XY
	bubble.TextWrapped = true
	bubble.TextXAlignment = Enum.TextXAlignment.Left
	bubble.LayoutOrder = 2
	corner(bubble, 12)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 9), UDim.new(0, 9)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	padding.Parent = bubble
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(170, math.huge)
	limit.Parent = bubble
	task.defer(function()
		chatScroll.CanvasPosition = Vector2.new(0, math.max(0, chatScroll.AbsoluteCanvasSize.Y))
	end)
end

local function push(conv: Conv, message: Message)
	table.insert(conv.messages, message)
	if #conv.messages > 80 then
		table.remove(conv.messages, 1)
	end
	if opened and page == "chat" and openKey == conv.key then
		addBubble(message)
	else
		if message.from and message.from ~= me.UserId then
			conv.unread += 1
		end
		paintBadges()
		if opened and (page == "chats" or page == "groups") then
			render()
		end
	end
end

-- Listens to a conversation's channel. Roblox hands us the filtered words.
local function listen(conv: Conv, channelName: string)
	task.spawn(function()
		local folder = TextChatService:WaitForChild("TextChannels", 10)
		local channel = folder and folder:WaitForChild(channelName, 10)
		if not channel or not channel:IsA("TextChannel") or convs[conv.key] ~= conv then
			return
		end
		conv.channel = channel
		channel.MessageReceived:Connect(function(message: TextChatMessage)
			local source = message.TextSource
			if not source or message.Status ~= Enum.TextChatMessageStatus.Success or seen[message.MessageId] then
				return
			end
			seen[message.MessageId] = true
			push(conv, { from = source.UserId, name = nameOf(source.UserId), text = message.Text })
		end)
	end)
end

local function conversation(key: string, kind: string, title: string, channelName: string): Conv
	local conv = convs[key]
	if not conv then
		conv = { key = key, kind = kind, title = title, messages = {}, unread = 0 }
		convs[key] = conv
		listen(conv, channelName)
	end
	conv.title = title
	return conv
end

----------------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------------

local function show(name: string)
	page = name
	for id, p in pairs(pages) do
		p.Visible = id == (if name == "chats" or name == "groups" or name == "invite" then "list" else name)
	end
	render()
end

local function openChat(key: string)
	local conv = convs[key]
	if not conv then
		return
	end
	openKey = key
	conv.unread = 0
	paintBadges()
	show("chat")
end

-- One line in a list: a face or an icon, a name, a small note, a badge.
local function row(order: number, userId: number?, title: string, note: string, unread: number, onClick: () -> ()): TextButton
	local b = button(listHolder, GREY, 0.35)
	b.Size = UDim2.new(1, 0, 0, 50)
	b.LayoutOrder = order
	corner(b, 14)
	if userId then
		local image = face(b, userId, 36)
		image.Position = UDim2.fromOffset(8, 7)
	else
		local icon = appIcon(b, "groups", 36)
		icon.Position = UDim2.fromOffset(8, 7)
		icon.Active = false
	end
	local name = label(b, MEDIUM, 15, WHITE, title)
	name.Position = UDim2.fromOffset(54, 7)
	name.Size = UDim2.new(1, -90, 0, 18)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextTruncate = Enum.TextTruncate.AtEnd
	local small = label(b, REGULAR, 12, SOFT, note)
	small.Position = UDim2.fromOffset(54, 26)
	small.Size = UDim2.new(1, -90, 0, 16)
	small.TextXAlignment = Enum.TextXAlignment.Left
	small.TextTruncate = Enum.TextTruncate.AtEnd
	if unread > 0 then
		local dot = makeBadge(b)
		dot.AnchorPoint = Vector2.new(1, 0.5)
		dot.Position = UDim2.new(1, -10, 0.5, 0)
		setBadge(dot, unread)
	end
	b.Activated:Connect(onClick)
	return b
end

local function lastLine(conv: Conv?, empty: string): string
	local last = conv and conv.messages[#conv.messages]
	return if last then last.text else empty
end

local function emptyNote(text: string)
	local t = label(listHolder, REGULAR, 13, SOFT, text)
	t.Size = UDim2.new(1, 0, 0, 60)
	t.TextWrapped = true
end

render = function()
	if not body then
		return
	end
	if page == "chats" or page == "groups" or page == "invite" then
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		listAction.Visible = page == "groups"
		if page == "chats" then
			listTitle.Text = Text.get("phone.chats")
			local n = 0
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= me then
					n += 1
					local conv = convs["dm:" .. player.UserId]
					row(n, player.UserId, player.DisplayName, lastLine(conv, Text.get("phone.sayHi")), if conv then conv.unread else 0, function()
						if conv then
							openChat(conv.key)
						else
							remote:FireServer("phoneDm", { userId = player.UserId })
						end
					end)
				end
			end
			if n == 0 then
				emptyNote(Text.get("phone.nobody"))
			end
		elseif page == "groups" then
			listTitle.Text = Text.get("phone.groups")
			local n = 0
			for id, invite in pairs(invites) do
				n += 1
				local b = row(n, invite.from, Text.get("phone.inviteFrom", { name = nameOf(invite.from) }), groupTitle(invite.members), 0, function() end)
				for i, answer in ipairs({ true, false }) do
					local pick = button(b, if answer then BLUE else GREY)
					pick.AnchorPoint = Vector2.new(1, 0.5)
					pick.Position = UDim2.new(1, -8 - (i - 1) * 38, 0.5, 0)
					pick.Size = UDim2.fromOffset(32, 32)
					pick.FontFace = BOLD
					pick.TextSize = 16
					pick.TextColor3 = WHITE
					pick.Text = if answer then "✓" else "✕"
					corner(pick, 16)
					pick.Activated:Connect(function()
						invites[id] = nil
						remote:FireServer("phoneAnswer", { id = id, yes = answer })
						paintBadges()
						render()
					end)
				end
			end
			for _, conv in pairs(convs) do
				if conv.kind == "group" then
					n += 1
					row(n + 100, nil, conv.title, lastLine(conv, Text.get("phone.people", { n = #(conv.members or {}) })), conv.unread, function()
						openChat(conv.key)
					end)
				end
			end
			if n == 0 then
				emptyNote(Text.get("phone.noGroups"))
			end
		else
			-- Who to ask into the open group.
			listTitle.Text = Text.get("phone.invite")
			local conv = openKey and convs[openKey]
			local n = 0
			for _, player in ipairs(Players:GetPlayers()) do
				if player ~= me and conv and not table.find(conv.members or {}, player.UserId) then
					n += 1
					row(n, player.UserId, player.DisplayName, Text.get("phone.tapInvite"), 0, function()
						remote:FireServer("phoneInvite", { id = conv.id, userId = player.UserId })
						show("chat")
					end)
				end
			end
			if n == 0 then
				emptyNote(Text.get("phone.nobodyToInvite"))
			end
		end
	elseif page == "chat" then
		local conv = openKey and convs[openKey]
		if not conv then
			show("home")
			return
		end
		chatTitle.Text = conv.title
		chatAction.Visible = conv.kind == "group"
		chatLeave.Visible = conv.kind == "group"
		for _, child in ipairs(chatScroll:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if #conv.messages == 0 then
			addBubble({ name = "", text = Text.get(if conv.kind == "hotel" then "phone.hotelHint" else "phone.empty") })
		end
		for _, message in ipairs(conv.messages) do
			addBubble(message)
		end
	end
end

local function back()
	local conv = openKey and convs[openKey]
	if page == "chat" and conv and conv.kind == "dm" then
		show("chats")
	elseif page == "chat" and conv and conv.kind == "group" then
		show("groups")
	elseif page == "invite" then
		show("chat")
	else
		show("home")
	end
end

local function sendNow()
	local conv = openKey and convs[openKey]
	local text = chatBox.Text
	chatBox.Text = ""
	if not conv or not text:match("%S") then
		return
	end
	local channel = conv.channel
	task.spawn(function()
		local ok, result = pcall(function()
			return channel and channel:SendAsync(string.sub(text, 1, 200))
		end)
		if not ok or not result then
			push(conv, { name = "", text = Text.get("phone.notSent") })
		end
	end)
end

----------------------------------------------------------------------------
-- Building it
----------------------------------------------------------------------------

-- A header with a back arrow and a title; returns the title and a holder
-- for buttons on the right.
local function header(parent: Frame): (TextLabel, Frame)
	local bar = frame(parent, WHITE, 1)
	bar.Size = UDim2.new(1, 0, 0, 40)
	local arrow = button(bar, WHITE, 1)
	arrow.Name = "Back"
	arrow.Size = UDim2.fromOffset(40, 40)
	arrow.FontFace = MEDIUM
	arrow.TextSize = 30
	arrow.TextColor3 = BLUE
	arrow.Text = "‹"
	arrow.Activated:Connect(back)
	local title = label(bar, BOLD, 17, WHITE, "")
	title.Position = UDim2.fromOffset(40, 0)
	title.Size = UDim2.new(1, -120, 1, 0)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local right = frame(bar, WHITE, 1)
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.new(1, -4, 0, 5)
	right.Size = UDim2.fromOffset(76, 30)
	local line = Instance.new("UIListLayout")
	line.FillDirection = Enum.FillDirection.Horizontal
	line.HorizontalAlignment = Enum.HorizontalAlignment.Right
	line.Padding = UDim.new(0, 4)
	line.SortOrder = Enum.SortOrder.LayoutOrder
	line.Parent = right
	return title, right
end

local function pill(parent: Instance, text: string, color: Color3, width: number): TextButton
	local b = button(parent, color)
	b.Size = UDim2.fromOffset(width, 30)
	b.FontFace = BOLD
	b.TextSize = 13
	b.TextColor3 = WHITE
	b.Text = text
	corner(b, 15)
	return b
end

-- callbacks: onShop, onHome, onPlaces (the shortcut apps).
function Phone.build(gui: ScreenGui, callbacks: { [string]: () -> () })
	-- The button that takes the phone out, bottom right.
	local toggle = button(gui, INK)
	toggle.Name = "PhoneButton"
	toggle.AnchorPoint = Vector2.new(1, 1)
	toggle.Position = UDim2.new(1, -12, 1, -12)
	toggle.Size = UDim2.fromOffset(54, 54)
	corner(toggle, 16)
	local rim = Instance.new("UIStroke")
	rim.Color = Color3.fromRGB(90, 96, 116)
	rim.Thickness = 2
	rim.Parent = toggle
	local mini = frame(toggle, Color3.fromRGB(70, 110, 220))
	mini.AnchorPoint = Vector2.new(0.5, 0.5)
	mini.Position = UDim2.fromScale(0.5, 0.5)
	mini.Size = UDim2.fromOffset(22, 36)
	corner(mini, 6)
	gradient(mini, Color3.fromRGB(120, 170, 255), Color3.fromRGB(150, 80, 200), 60)
	local miniRim = Instance.new("UIStroke")
	miniRim.Color = Color3.fromRGB(8, 8, 12)
	miniRim.Thickness = 2
	miniRim.Parent = mini
	shape(mini, 11, 5, 8, 3, 2, Color3.fromRGB(8, 8, 12))
	badge = makeBadge(toggle)

	-- The handset.
	body = frame(gui, Color3.fromRGB(8, 8, 12))
	body.Name = "Phone"
	body.AnchorPoint = Vector2.new(1, 1)
	body.Position = UDim2.new(1, -12, 1, 700)
	body.Size = UDim2.fromOffset(W, H)
	body.Visible = false
	body.Active = true
	body.ZIndex = 25
	corner(body, 42)
	local edge = Instance.new("UIStroke")
	edge.Color = Color3.fromRGB(70, 74, 90)
	edge.Thickness = 2
	edge.Parent = body
	local fit = Instance.new("UIScale")
	fit.Parent = body
	local function refit()
		fit.Scale = math.clamp((gui.AbsoluteSize.Y - 90) / H, 0.5, 1.15)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	refit()

	local glass = frame(body, WHITE) -- white, so the wallpaper keeps its colours
	glass.Name = "Screen"
	glass.Position = UDim2.fromOffset(8, 8)
	glass.Size = UDim2.new(1, -16, 1, -16)
	glass.ClipsDescendants = true
	corner(glass, 35)
	-- Wallpaper: a soft dusk sky with two big rounded hills.
	local paper = Instance.new("UIGradient")
	paper.Rotation = 70
	paper.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 170, 235)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(196, 110, 120)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 44, 90)),
	})
	paper.Parent = glass
	local hill = frame(glass, Color3.fromRGB(22, 26, 56), 0.1)
	hill.Position = UDim2.new(-0.5, 0, 0.68, 0)
	hill.Size = UDim2.new(1.7, 0, 0.9, 0)
	corner(hill, 400)
	local hill2 = frame(glass, Color3.fromRGB(240, 200, 190), 0.75)
	hill2.Position = UDim2.new(0.25, 0, 0.3, 0)
	hill2.Size = UDim2.new(1.4, 0, 0.8, 0)
	hill2.ZIndex = 0
	corner(hill2, 400)

	-- Status bar: the time, the island, signal and battery.
	local clock = label(glass, BOLD, 13, WHITE, "")
	clock.Position = UDim2.fromOffset(22, 10)
	clock.Size = UDim2.fromOffset(50, 18)
	clock.TextXAlignment = Enum.TextXAlignment.Left
	clock.ZIndex = 9
	local island = frame(glass, Color3.fromRGB(8, 8, 12))
	island.AnchorPoint = Vector2.new(0.5, 0)
	island.Position = UDim2.new(0.5, 0, 0, 8)
	island.Size = UDim2.fromOffset(78, 22)
	island.ZIndex = 9
	corner(island, 11)
	for i = 1, 4 do
		local bar = frame(glass, WHITE)
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.new(1, -62 + i * 5, 0, 25)
		bar.Size = UDim2.fromOffset(3, 3 + i * 2)
		bar.ZIndex = 9
		corner(bar, 1)
	end
	local battery = frame(glass, WHITE)
	battery.Position = UDim2.new(1, -34, 0, 14)
	battery.Size = UDim2.fromOffset(20, 10)
	battery.ZIndex = 9
	corner(battery, 3)

	local function makePage(name: string, dark: boolean): Frame
		local p = frame(glass, SHEET, if dark then 0.04 else 1)
		p.Name = name
		p.Size = UDim2.fromScale(1, 1)
		p.Visible = false
		if dark then
			corner(p, 35)
		end
		local inner = frame(p, WHITE, 1)
		inner.Name = "Inner"
		inner.Position = UDim2.fromOffset(10, 38)
		inner.Size = UDim2.new(1, -20, 1, -50)
		pages[name] = p
		return inner
	end

	-- Home: a widget, the shortcut apps, and the chats in the dock.
	local home = makePage("home", false)
	local widget = frame(home, Color3.fromRGB(70, 130, 210), 0.25)
	widget.Size = UDim2.new(1, 0, 0, 92)
	corner(widget, 20)
	local hello = label(widget, MEDIUM, 15, WHITE, Text.get("phone.hello", { name = me.DisplayName }))
	hello.Position = UDim2.fromOffset(14, 10)
	hello.Size = UDim2.new(1, -28, 0, 18)
	hello.TextXAlignment = Enum.TextXAlignment.Left
	hello.TextTruncate = Enum.TextTruncate.AtEnd
	local bigClock = label(widget, REGULAR, 38, WHITE, "")
	bigClock.Position = UDim2.fromOffset(14, 30)
	bigClock.Size = UDim2.fromOffset(120, 44)
	bigClock.TextXAlignment = Enum.TextXAlignment.Left
	local guests = label(widget, MEDIUM, 13, WHITE, "")
	guests.AnchorPoint = Vector2.new(1, 1)
	guests.Position = UDim2.new(1, -14, 1, -12)
	guests.Size = UDim2.fromOffset(120, 16)
	guests.TextXAlignment = Enum.TextXAlignment.Right
	local function app(parent: Instance, name: string, x: number, y: number, onClick: () -> ()): TextButton
		local b = appIcon(parent, name, 48)
		b.Position = UDim2.fromOffset(x, y)
		local caption = label(b, MEDIUM, 11, WHITE, Text.get("phone.app." .. name))
		caption.AnchorPoint = Vector2.new(0.5, 0)
		caption.Position = UDim2.new(0.5, 0, 1, 3)
		caption.Size = UDim2.fromOffset(64, 14)
		b.Activated:Connect(onClick)
		return b
	end
	local function closeThen(action: () -> ()): () -> ()
		return function()
			Phone.show(false)
			action()
		end
	end
	app(home, "shop", 6, 116, closeThen(callbacks.onShop))
	app(home, "suite", 67, 116, closeThen(callbacks.onHome))
	app(home, "places", 128, 116, closeThen(callbacks.onPlaces))
	local dock = frame(home, WHITE, 0.72)
	dock.AnchorPoint = Vector2.new(0.5, 1)
	dock.Position = UDim2.new(0.5, 0, 1, 0)
	dock.Size = UDim2.new(1, 0, 0, 84)
	corner(dock, 26)
	local function dockApp(name: string, x: number, onClick: () -> ())
		local b = app(dock, name, x, 10, onClick)
		dockBadges[name] = makeBadge(b)
	end
	dockApp("hotel", 22, function()
		openChat("hotel")
	end)
	dockApp("chats", 92, function()
		show("chats")
	end)
	dockApp("groups", 162, function()
		show("groups")
	end)

	-- A list: private chats, groups, or who to invite.
	local list = makePage("list", true)
	local right
	listTitle, right = header(list)
	listAction = pill(right, Text.get("phone.newGroup"), BLUE, 64)
	listAction.Activated:Connect(function()
		remote:FireServer("phoneGroup")
	end)
	listHolder = Instance.new("ScrollingFrame")
	listHolder.BackgroundTransparency = 1
	listHolder.BorderSizePixel = 0
	listHolder.Position = UDim2.fromOffset(0, 44)
	listHolder.Size = UDim2.new(1, 0, 1, -44)
	listHolder.ScrollBarThickness = 2
	listHolder.CanvasSize = UDim2.new()
	listHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
	listHolder.Parent = list
	local rows = Instance.new("UIListLayout")
	rows.Padding = UDim.new(0, 6)
	rows.SortOrder = Enum.SortOrder.LayoutOrder
	rows.Parent = listHolder

	-- A conversation.
	local chat = makePage("chat", true)
	local chatRight
	chatTitle, chatRight = header(chat)
	chatAction = pill(chatRight, "+", BLUE, 30)
	chatAction.TextSize = 20
	chatAction.LayoutOrder = 1
	chatAction.Activated:Connect(function()
		show("invite")
	end)
	chatLeave = pill(chatRight, Text.get("phone.leave"), GREY, 42)
	chatLeave.LayoutOrder = 2
	chatLeave.Activated:Connect(function()
		local conv = openKey and convs[openKey]
		if conv and conv.id then
			remote:FireServer("phoneLeave", { id = conv.id })
		end
	end)
	chatScroll = Instance.new("ScrollingFrame")
	chatScroll.BackgroundTransparency = 1
	chatScroll.BorderSizePixel = 0
	chatScroll.Position = UDim2.fromOffset(0, 44)
	chatScroll.Size = UDim2.new(1, 0, 1, -92)
	chatScroll.ScrollBarThickness = 2
	chatScroll.CanvasSize = UDim2.new()
	chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	chatScroll.Parent = chat
	local bubbles = Instance.new("UIListLayout")
	bubbles.Padding = UDim.new(0, 6)
	bubbles.SortOrder = Enum.SortOrder.LayoutOrder
	bubbles.Parent = chatScroll
	chatBox = Instance.new("TextBox")
	chatBox.Name = "Write"
	chatBox.AnchorPoint = Vector2.new(0, 1)
	chatBox.Position = UDim2.new(0, 0, 1, -4)
	chatBox.Size = UDim2.new(1, -42, 0, 36)
	chatBox.BackgroundColor3 = GREY
	chatBox.BorderSizePixel = 0
	chatBox.FontFace = REGULAR
	chatBox.TextSize = 14
	chatBox.TextColor3 = WHITE
	chatBox.PlaceholderText = Text.get("phone.write")
	chatBox.PlaceholderColor3 = SOFT
	chatBox.TextXAlignment = Enum.TextXAlignment.Left
	chatBox.ClearTextOnFocus = false
	chatBox.Text = ""
	corner(chatBox, 18)
	local boxPad = Instance.new("UIPadding")
	boxPad.PaddingLeft, boxPad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	boxPad.Parent = chatBox
	chatBox.Parent = chat
	chatBox.FocusLost:Connect(function(enter)
		if enter then
			sendNow()
			task.defer(function()
				chatBox:CaptureFocus()
			end)
		end
	end)
	local send = button(chat, BLUE)
	send.Name = "Send"
	send.AnchorPoint = Vector2.new(1, 1)
	send.Position = UDim2.new(1, 0, 1, -4)
	send.Size = UDim2.fromOffset(36, 36)
	send.FontFace = BOLD
	send.TextSize = 18
	send.TextColor3 = WHITE
	send.Text = "↑"
	corner(send, 18)
	send.Activated:Connect(sendNow)

	-- The bar at the bottom of the screen: tap it to go to the home screen.
	local bar = button(glass, WHITE, 0.2)
	bar.Name = "HomeBar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -5)
	bar.Size = UDim2.fromOffset(96, 5)
	bar.ZIndex = 9
	corner(bar, 3)
	bar.Activated:Connect(function()
		show("home")
	end)

	toggle.Activated:Connect(function()
		Phone.show(not opened)
	end)

	task.spawn(function()
		while true do
			local now = os.date("*t")
			local time = string.format("%d:%02d", now.hour, now.min)
			clock.Text = time
			bigClock.Text = time
			guests.Text = Text.get("phone.guests", { n = #Players:GetPlayers() })
			task.wait(5)
		end
	end)

	conversation("hotel", "hotel", Text.get("phone.app.hotel"), "HabloxHotel")
	show("home")
	paintBadges()

	Players.PlayerRemoving:Connect(function()
		task.defer(render)
	end)
	Players.PlayerAdded:Connect(function()
		task.defer(render)
	end)

	-- News from the server about our conversations.
	remote.OnClientEvent:Connect(function(kind, data)
		if kind ~= "phone" or type(data) ~= "table" then
			return
		end
		if data.kind == "dm" then
			local conv = conversation("dm:" .. data.with, "dm", nameOf(data.with), data.channel)
			conv.with = data.with
			if data.open then
				openChat(conv.key)
			end
		elseif data.kind == "dmGone" then
			local key = "dm:" .. data.with
			convs[key] = nil
			if openKey == key and page == "chat" then
				show("chats")
			end
		elseif data.kind == "group" then
			local conv = conversation("g:" .. data.id, "group", groupTitle(data.members), data.channel)
			conv.id, conv.members = data.id, data.members
			invites[data.id] = nil
			if data.open then
				openChat(conv.key)
			end
		elseif data.kind == "groupGone" then
			local key = "g:" .. data.id
			convs[key] = nil
			if openKey == key and (page == "chat" or page == "invite") then
				show("groups")
			end
		elseif data.kind == "invite" then
			invites[data.id] = { from = data.from, members = data.members }
		elseif data.kind == "inviteGone" then
			invites[data.id] = nil
		end
		paintBadges()
		render()
	end)
end

-- Slides the phone up, or away.
function Phone.show(on: boolean)
	if not body or opened == on then
		return
	end
	opened = on
	if on then
		body.Visible = true
		local conv = if page == "chat" and openKey then convs[openKey] else nil
		if conv then
			conv.unread = 0
		end
		render()
		paintBadges()
	else
		chatBox:ReleaseFocus()
	end
	local tween = TweenService:Create(body, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -12, 1, if on then -76 else 700),
	})
	tween:Play()
	if not on then
		tween.Completed:Once(function()
			if not opened then
				body.Visible = false
			end
		end)
	end
end

function Phone.isOpen(): boolean
	return opened
end

return Phone
