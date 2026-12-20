--!strict
-- The founder's staff tools: who is here, the reports and bug notes players
-- sent, the switches that turn a feature off everywhere, and backups.
-- Nothing here has any power by itself: every button asks the server, and
-- the server checks who is asking (server/Founder).

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Text = require(Shared:WaitForChild("Text"))

local Staff = {}

local PANEL = Color3.fromRGB(38, 29, 31)
local TILE = Color3.fromRGB(70, 56, 58)
local LIGHT = Color3.fromRGB(245, 235, 220)
local DARK = Color3.fromRGB(42, 34, 48)
local ACCENT = Color3.fromRGB(255, 196, 70)
local DANGER = Color3.fromRGB(226, 82, 72)
local GOOD = Color3.fromRGB(120, 200, 120)
local FONT = Enum.Font.Arcade

local send: (what: string, data: { [string]: any }?) -> ()
local founder: (data: { [string]: any }) -> ()
local window: Frame
local body: ScrollingFrame
local tabButtons: { [string]: TextButton } = {}
local tab = "players"
local last: any = { players = {}, switches = {}, order = {} }

local function round(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function label(parent: Instance, text: string, size: number, color: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = FONT
	t.TextSize = size
	t.TextColor3 = color or LIGHT
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.AutomaticSize = Enum.AutomaticSize.Y
	t.Size = UDim2.new(1, 0, 0, 0)
	t.Text = text
	t.Parent = parent
	return t
end

local function button(parent: Instance, text: string, color: Color3?): TextButton
	local b = Instance.new("TextButton")
	b.Font = FONT
	b.TextSize = 13
	b.TextColor3 = DARK
	b.BackgroundColor3 = color or LIGHT
	b.BorderSizePixel = 0
	b.AutomaticSize = Enum.AutomaticSize.X
	b.Size = UDim2.fromOffset(0, 26)
	b.Text = text
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, 9), UDim.new(0, 9)
	p.Parent = b
	round(b, 7)
	b.Parent = parent
	return b
end

-- A button that must be pressed twice ("Sure?") before it does anything.
local function careful(parent: Instance, text: string, action: () -> ()): TextButton
	local b = button(parent, text, DANGER)
	local armed = 0
	b.Activated:Connect(function()
		if os.clock() - armed < 3 then
			armed = 0
			b.Text = text
			action()
		else
			armed = os.clock()
			b.Text = "Sure?"
			task.delay(3, function()
				if b.Parent and os.clock() - armed >= 3 then
					b.Text = text
				end
			end)
		end
	end)
	return b
end

local function row(): Frame
	local r = Instance.new("Frame")
	r.BackgroundColor3 = TILE
	r.BackgroundTransparency = 0.3
	r.BorderSizePixel = 0
	r.AutomaticSize = Enum.AutomaticSize.Y
	r.Size = UDim2.new(1, -8, 0, 0)
	round(r, 8)
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 8)
	p.Parent = r
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = r
	r.Parent = body
	return r
end

local function buttonRow(parent: Instance): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.Size = UDim2.new(1, 0, 0, 0)
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Wraps = true
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	f.Parent = parent
	return f
end

local function clear()
	for _, child in ipairs(body:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	body.CanvasPosition = Vector2.zero
end

local function note(text: string)
	label(row(), text, 14, ACCENT)
end

local function when(at: number): string
	return os.date("%d %b %H:%M", at)
end

-- Ban, unban and backups for one person (here or not).
local function personButtons(parent: Instance, userId: number, here: boolean)
	local buttons = buttonRow(parent)
	if here then
		careful(buttons, Text.get("staff.kick"), function()
			send("kick", { userId = userId })
		end)
	end
	for _, info in ipairs({ { "staff.ban1", 1 }, { "staff.ban7", 7 }, { "staff.banAll", -1 } } :: { { any } }) do
		careful(buttons, Text.get(info[1]), function()
			send("ban", { userId = userId, days = info[2] })
		end)
	end
	for _, info in ipairs({ { "staff.close1", 1 }, { "staff.closeAll", -1 } } :: { { any } }) do
		careful(buttons, Text.get(info[1]), function()
			send("close", { userId = userId, days = info[2] })
		end)
	end
	button(buttons, Text.get("staff.reopen")).Activated:Connect(function()
		send("close", { userId = userId, days = 0 })
	end)
	button(buttons, Text.get("staff.unban")).Activated:Connect(function()
		send("unban", { userId = userId })
	end)
	button(buttons, Text.get("staff.backups"), ACCENT).Activated:Connect(function()
		clear()
		note(Text.get("staff.loading"))
		founder({ power = "backups", userId = userId })
	end)
end

-- Where somebody is, as the server sends it: { key, args } for shared/Text.
local function place(where: any): string
	if type(where) == "table" and type(where.key) == "string" then
		return Text.get(where.key, where.args)
	end
	return if where then tostring(where) else ""
end

local paint: { [string]: () -> () } = {}

function paint.players()
	for _, info in ipairs(last.players) do
		local r = row()
		label(r, string.format("%s (@%s)   %s", info.display, info.name, place(info.where)), 15)
		personButtons(r, info.userId, true)
	end
	local r = row()
	careful(buttonRow(r), Text.get("staff.empty"), function()
		send("empty")
	end)
end

function paint.switches()
	for _, name in ipairs(last.order) do
		local r = row()
		local line = buttonRow(r)
		local on = last.switches[name] ~= false
		local b = button(line, Text.get(if on then "staff.on" else "staff.off"), if on then GOOD else DANGER)
		b.Size = UDim2.fromOffset(56, 26)
		b.AutomaticSize = Enum.AutomaticSize.None
		b.Activated:Connect(function()
			send("switch", { name = name, on = not on })
		end)
		local t = label(line, Text.get("switch." .. name), 15)
		t.Size = UDim2.fromOffset(360, 26)
		t.AutomaticSize = Enum.AutomaticSize.None
		t.LayoutOrder = 2
	end
end

function paint.person()
	local r = row()
	local line = buttonRow(r)
	local box = Instance.new("TextBox")
	box.Name = "Name"
	box.Font = FONT
	box.TextSize = 14
	box.TextColor3 = DARK
	box.BackgroundColor3 = LIGHT
	box.BorderSizePixel = 0
	box.Size = UDim2.fromOffset(220, 26)
	box.PlaceholderText = Text.get("staff.find")
	box.Text = ""
	box.ClearTextOnFocus = false
	round(box, 7)
	box.Parent = line
	local function go()
		if #box.Text >= 3 then
			send("find", { name = box.Text })
		end
	end
	button(line, Text.get("staff.search"), ACCENT).Activated:Connect(go)
	box.FocusLost:Connect(function(enter)
		if enter then
			go()
		end
	end)
end

-- The line of news on the cinema's screen.
function paint.news()
	local r = row()
	label(r, Text.get("staff.newsHelp"), 14)
	local line = buttonRow(r)
	local box = Instance.new("TextBox")
	box.Name = "News"
	box.Font = FONT
	box.TextSize = 14
	box.TextColor3 = DARK
	box.BackgroundColor3 = LIGHT
	box.BorderSizePixel = 0
	box.Size = UDim2.fromOffset(400, 26)
	box.TextTruncate = Enum.TextTruncate.AtEnd
	box.PlaceholderText = Text.get("staff.newsEmpty")
	box.Text = last.news or ""
	box.ClearTextOnFocus = false
	round(box, 7)
	box.Parent = line
	button(line, Text.get("staff.newsSave"), GOOD).Activated:Connect(function()
		last.news = box.Text
		send("news", { text = box.Text })
	end)
end

local function paintInbox(kind: string, list: { any })
	clear()
	if #list == 0 then
		note(Text.get("staff.none"))
	end
	for _, entry in ipairs(list) do
		local r = row()
		if kind == "report" then
			label(r, string.format("%s@%s: %s", if entry.room then Text.get("staff.loungeOf") .. " " else "", tostring(entry.aboutName), Text.get("report.reason." .. tostring(entry.reason))), 15, ACCENT)
			label(r, string.format("from @%s   %s   %s", tostring(entry.fromName), place(entry.where), when(entry.at or 0)), 12)
			personButtons(r, entry.about, false)
		else
			label(r, tostring(entry.text), 15)
			label(r, string.format("from @%s   %s   v%s   %s   %s", tostring(entry.fromName), place(entry.where), tostring(entry.version), tostring(entry.device or ""), when(entry.at or 0)), 12)
		end
		button(buttonRow(r), Text.get("staff.done"), GOOD).Activated:Connect(function()
			send("done", { key = entry.key })
		end)
	end
end

local function show(name: string)
	tab = name
	for id, b in pairs(tabButtons) do
		b.BackgroundColor3 = if id == name then ACCENT else LIGHT
	end
	clear()
	if name == "report" or name == "bug" then
		note(Text.get("staff.loading"))
		send("inbox", { box = name })
	elseif name == "players" or name == "switches" or name == "news" then
		send("open") -- fresh list; paints when it arrives
		paint[name]()
	else
		paint[name]()
	end
end

-- What the server answers.
function Staff.event(data: any)
	if not window or not window.Visible then
		return
	end
	if data.kind == "open" then
		last = data
		if tab == "players" or tab == "switches" or tab == "news" then
			clear()
			paint[tab]()
		end
	elseif data.kind == "switches" then
		last.switches = data.switches
		if tab == "switches" then
			clear()
			paint.switches()
		end
	elseif data.kind == "inbox" then
		if tab == data.box then
			paintInbox(data.box, data.list)
		end
	elseif data.kind == "found" and tab == "person" then
		clear()
		paint.person()
		local r = row()
		if data.userId then
			label(r, string.format("@%s   (%d)", data.name, data.userId), 15)
			personButtons(r, data.userId, false)
		else
			label(r, Text.get("staff.notFound"), 15)
		end
	end
end

-- The list of backups of somebody.
function Staff.backups(data: any)
	if not window or not window.Visible then
		return
	end
	clear()
	if #data.list == 0 then
		note(Text.get("staff.none"))
	end
	for _, backup in ipairs(data.list) do
		local r = row()
		label(r, string.format("%s%s   %d Monies   %d Habloxs   %d pieces", when(backup.at), if backup.slot == "undo" then "  (before the last put back)" else "", backup.coins, backup.credits, backup.pieces), 14)
		careful(buttonRow(r), Text.get("staff.restore"), function()
			clear()
			note(Text.get("staff.loading"))
			founder({ power = "restore", userId = data.userId, slot = backup.slot })
		end)
	end
end

function Staff.restored(data: any)
	if window and window.Visible then
		clear()
		note(Text.get("staff.restored." .. tostring(data.result)))
	end
end

function Staff.open()
	window.Visible = not window.Visible
	if window.Visible then
		show("players")
	end
end

function Staff.build(gui: ScreenGui, sendStaff: (what: string, data: { [string]: any }?) -> (), sendFounder: (data: { [string]: any }) -> ())
	send, founder = sendStaff, sendFounder
	window = Instance.new("Frame")
	window.Name = "Staff"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromOffset(620, 430)
	window.BackgroundColor3 = PANEL
	window.BackgroundTransparency = 0.04
	window.BorderSizePixel = 0
	window.Active = true
	window.Visible = false
	window.ZIndex = 60
	round(window, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = ACCENT
	stroke.Transparency = 0.5
	stroke.Parent = window
	window.Parent = gui

	local tabs = Instance.new("Frame")
	tabs.Name = "Tabs"
	tabs.BackgroundTransparency = 1
	tabs.Position = UDim2.fromOffset(14, 12)
	tabs.Size = UDim2.new(1, -28, 0, 28)
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 6)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = tabs
	tabs.Parent = window
	for i, id in ipairs({ "players", "report", "bug", "switches", "person", "news" }) do
		local b = button(tabs, Text.get("staff.tab." .. id))
		b.Name = id
		b.LayoutOrder = i
		tabButtons[id] = b
		b.Activated:Connect(function()
			show(id)
		end)
	end
	local close = button(window, "X", DANGER)
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -12, 0, 12)
	close.Activated:Connect(function()
		window.Visible = false
	end)

	body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.Position = UDim2.fromOffset(14, 50)
	body.Size = UDim2.new(1, -28, 1, -64)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 6
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.CanvasSize = UDim2.new()
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = body
	body.Parent = window
end

return Staff
