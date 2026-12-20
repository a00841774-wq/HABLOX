--!strict
-- The Styles page of the shop: every style as a whole, three on sale each
-- day, and a show room to walk your eyes through before you buy anything.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Decorate = require(Shared.Decorate)
local Furniture = require(Shared.Furniture)
local Layouts = require(Shared.Layouts)
local Rarity = require(Shared.Rarity)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Sets = require(Shared.Sets)
local Signature = require(Shared.Signature)
local Text = require(Shared.Text)
local World3D = require(Shared.World3D)

local Styles = {}

local GOLD = Color3.fromRGB(255, 200, 70)
local LIGHT = Color3.fromRGB(255, 244, 224)
local DARK = Color3.fromRGB(34, 24, 30)
local TILE = Color3.fromRGB(74, 58, 62)
local ORIGIN = Vector3.new(4000, 0, 4000) -- the show room stands far from the hotel

-- Walls and floor that suit a style in its show room (shared/Looks).
local LOOK: { [string]: { any } } = {
	diner = { "paint", 24, "smooth", 2, 10 }, morocco = { "paint", 3, "stone", 12, 17 }, castle = { "stone", 7, "stone", 8, 5 },
	zen = { "planks", 1, "planks", 4, 6 }, sea = { "planks", 18, "planks", 3, 2 }, candy = { "paint", 24, "smooth", 2, 23 },
	fairy = { "wood", 16, "grass", 15, 5 }, studio = { "concrete", 20, "wood", 6, 21 }, lodge = { "planks", 4, "planks", 5, 6 },
	museum = { "marble", 1, "marble", 2, 13 }, tropical = { "planks", 3, "sand", 1, 4 }, cottage = { "paint", 1, "planks", 3, 14 },
	greenhouse = { "brick", 2, "stone", 7, 16 }, neon = { "concrete", 9, "smooth", 20, 23 }, snow = { "planks", 18, "planks", 2, 10 },
	cafe = { "brick", 12, "planks", 5, 6 }, play = { "paint", 20, "carpet", 21, 18 }, games = { "paint", 16, "carpet", 20, 13 },
	dino = { "stone", 3, "grass", 15, 5 }, popstar = { "paint", 22, "smooth", 20, 23 }, grand = { "paint", 1, "planks", 5, 13 }, movie = { "fabric", 20, "carpet", 8, 13 }, wizard = { "stone", 22, "planks", 5, 20 }, carnival = { "paint", 18, "planks", 3, 10 }, cloud = { "paint", 22, "carpet", 18, 2 }, toys = { "paint", 13, "planks", 3, 10 }, bakery = { "paint", 24, "smooth", 1, 5 }, library = { "wood", 16, "wood", 5, 6 }, space = { "metal", 8, "smooth", 20, 18 }, arch = { "paint", 1, "marble", 2, 3 },
	velvet = { "fabric", 16, "wood", 6, 13 }, terrace = { "brick", 1, "stone", 3, 2 }, music = { "fabric", 10, "wood", 5, 13 },
	indus = { "brick", 12, "concrete", 7, 9 }, deco = { "paint", 16, "marble", 1, 13 }, trad = { "paint", 16, "wood", 5, 4 },
	bau = { "paint", 2, "smooth", 7, 10 }, japandi = { "paint", 1, "wood", 3, 5 }, scandi = { "paint", 2, "planks", 3, 2 },
	mcm = { "paint", 17, "wood", 4, 5 }, modern = { "paint", 2, "wood", 3, 8 }, contemp = { "paint", 1, "wood", 3, 2 }, mini = { "paint", 2, "concrete", 7, 2 },
}

local kit: any
local callbacks: any
local packButton: TextButton
local page: Frame
local list: ScrollingFrame
local grid: Frame
local title: TextLabel
local clockLabel: TextLabel
local restButton: TextButton
local tryButton: TextButton
local rows: { [string]: TextButton } = {}
local found: { [string]: boolean } = {}
local current = "modern"
local signed: { [string]: number } = {} -- our medal for each style: 1 bronze, 2 silver, 3 gold
local inRoom: { [string]: number } = {} -- the most pieces in one room that count for the next
local MEDAL = { Color3.fromRGB(205, 128, 68), Color3.fromRGB(206, 214, 226), Color3.fromRGB(255, 208, 70) }
local signLabel: TextLabel
local drawn = 0
local showing = false

local function nowTime(): number
	return math.floor(Workspace:GetServerTimeNow())
end

local function setOf(id: string): any
	for _, set in ipairs(Sets.LIST) do
		if set.id == id then
			return set
		end
	end
	return Sets.LIST[1]
end

-- What is still missing from a style, as far as it can be bought.
local function missing(set: any): (number, number)
	local n, price = 0, 0
	for _, id in ipairs(set.pieces) do
		if not found[id] and Rarity.styleSells(id) then
			n += 1
			price += Rarity.of(id).price
		end
	end
	return n, price
end

-- The style that arrives next Friday: to look at, not to buy yet.
local function coming(set: any, now: number): boolean
	return not Sets.out(set.pieces[1], now)
end

local function waitText(days: number): string
	return if days == 0 then Text.get("style.today") elseif days == 1 then Text.get("style.tomorrow") else Text.get("style.wait", { n = days })
end

local selected: string? = nil
local function paintButton()
	local set = setOf(current)
	local days = Rarity.styleWait(current, nowTime())
	local n, price = missing(set)
	local short = 0
	if coming(set, nowTime()) then
		restButton.Text = Text.get("style.arrives")
	elseif days > 0 then
		restButton.Text = if days == 1 then Text.get("style.laterOne") else Text.get("style.later", { n = days })
	elseif selected then
		price = Rarity.of(selected).price
		short = price - kit.monies()
		restButton.Text = Text.get("store.buy", { name = Furniture.defs[selected].name, n = kit.grouped(price) })
	elseif n == 0 then
		restButton.Text = Text.get("style.done")
	else
		short = price - kit.monies()
		restButton.Text = Text.get("style.rest", { n = n, m = kit.grouped(price) })
	end
	if short > 0 then
		restButton.Text = Text.get("store.short", { n = kit.grouped(short) })
	end
	local on = days == 0 and short <= 0 and (selected ~= nil or n > 0)
	restButton.BackgroundColor3 = if on then GOLD else LIGHT
	restButton.BackgroundTransparency = if on then 0 else 0.35
	packButton.Visible = not coming(set, nowTime())
	local Perks = require(script.Parent.Perks)
	packButton.Text = Text.get("ticket.button", { price = if Perks.state.tickets > 0 then Text.get("ticket.have", { n = Perks.state.tickets }) else Perks.priceText("style") })
	title.Text = Text.get("style.title", { name = set.name, n = Sets.have(set, found), all = #set.pieces })
	signLabel.Visible = not coming(set, nowTime())
	local medal = signed[current] or 0
	local after = Signature.MEDALS[medal + 1]
	signLabel.TextColor3 = if after then LIGHT else MEDAL[3]
	if after then
		local need = Signature.need(set, medal + 1)
		signLabel.Text = Text.get("signature.count." .. after.id, { n = math.min(inRoom[current] or 0, need), m = need })
	else
		signLabel.Text = Text.get("signature.mark")
	end
end

local function paintRows()
	local now = nowTime()
	for id, row in pairs(rows) do
		local set = setOf(id)
		local days = Rarity.styleWait(id, now)
		local have = Sets.have(set, found)
		row.BackgroundColor3 = if id == current then GOLD else TILE
		local ink = if id == current then DARK else LIGHT
		row.LayoutOrder = (if Sets.isNew(set, now) then -2 elseif coming(set, now) then -1 else days) * 100 + (table.find(Sets.LIST, set) or 0)
		local name, when, bar = row:FindFirstChild("Name_") :: TextLabel, row:FindFirstChild("When") :: TextLabel, row:FindFirstChild("Bar") :: Frame
		name.TextColor3 = ink
		when.TextColor3 = if id == current then DARK elseif days == 0 then GOLD else LIGHT
		when.TextTransparency = if days == 0 or id == current then 0 else 0.35
		when.Text = if Sets.isNew(set, now) then Text.get("style.new") elseif coming(set, now) then Text.get("style.coming") else waitText(days);
		local mark = bar:FindFirstChild("Mark") :: Frame
		mark.Visible = signed[id] ~= nil
		mark.BackgroundColor3 = MEDAL[signed[id] or 1];
		(bar:FindFirstChild("Fill") :: Frame).Size = UDim2.fromScale(have / #set.pieces, 1)
	end
end

local function paintCards()
	drawn += 1
	local run = drawn
	local set = setOf(current)
	selected = nil
	kit.choose(nil)
	for _, child in ipairs(grid:GetChildren()) do
		child:Destroy()
	end
	paintButton()
	local today = Rarity.styleWait(current, nowTime()) == 0
	local pieces = table.clone(set.pieces)
	table.sort(pieces, function(a, b)
		local ra, rb = Rarity.RANK[Rarity.of(a).id], Rarity.RANK[Rarity.of(b).id]
		return if ra ~= rb then ra > rb else a < b
	end)
	local W, H = 154, 136
	task.spawn(function()
		for i, id in ipairs(pieces) do
			if run ~= drawn then
				return
			end
			local tier = Rarity.of(id)
			local col, line = (i - 1) % 5, (i - 1) // 5
			local b, band = kit.card(grid, col * (W + 9) + 3, line * (H + 9) + 3, W, H, tier.color:Lerp(Color3.new(), 0.3))
			b.Name = id
			band.Size = UDim2.new(1, 0, 0, 44)
			local picture = callbacks.preview(id, 84)
			picture.AnchorPoint = Vector2.new(0.5, 0.5)
			picture.Position = UDim2.new(0.5, 0, 0.5, -22)
			picture.Parent = b
			local name = kit.text(band, 13, LIGHT, Furniture.defs[id].name)
			name.Position = UDim2.fromOffset(4, 3)
			name.Size = UDim2.new(1, -8, 0, 14)
			name.TextTruncate = Enum.TextTruncate.AtEnd
			local sells = Rarity.styleSells(id)
			if found[id] or not sells then
				local note = kit.text(band, 13, if found[id] then GOLD else tier.color, Text.get(if found[id] then "style.found" else "style.crate"))
				note.Position = UDim2.new(0, 4, 1, -22)
				note.Size = UDim2.new(1, -8, 0, 16)
			else
				kit.priceRow(band, "monies", kit.grouped(tier.price))
			end
			b.Activated:Connect(function()
				if not today or not sells then
					return
				end
				selected = if selected == id then nil else id
				kit.choose(if selected then b else nil)
				paintButton()
			end)
			if i % 3 == 0 then
				task.wait()
			end
		end
	end)
end

----------------------------------------------------------------------------
-- The show room
----------------------------------------------------------------------------

local function furnish(set: any): Folder
	local folder = Instance.new("Folder")
	folder.Name = "StyleRoom"
	local layout: any = table.clone(Layouts.home)
	layout.doors = {}
	layout.style = "plain"
	local look = LOOK[set.id]
	if look then
		layout.look = { wall = look[1], wallColor = look[2], floor = look[3], floorColor = look[4], trimColor = look[5] }
	end
	local room = RoomGrid.fromLayout(layout)
	room.origin = ORIGIN
	World3D.buildRoom(room).Parent = folder
	local state: any = { grid = room, items = {}, avatars = {} }
	local id = 0
	local standing: { [string]: boolean } = {}
	local function stand(typeId: string, x: number, y: number, rot: number)
		local ok, _, z = RoomRules.canPlace(state, Furniture.defs[typeId], x, y, rot)
		if ok then
			id += 1
			state.items[id] = { id = id, type = typeId, x = x, y = y, rot = rot, state = if Furniture.defs[typeId].toggle then 1 else 0, z = z }
			standing[typeId] = true
		end
		return ok
	end
	for _, step in ipairs(Decorate.plan(state, set.pieces, 11, 40)) do
		stand(step.code, step.x, step.y, step.rot)
	end
	-- Whatever is left goes along the walls, then wherever there is room.
	for _, typeId in ipairs(set.pieces) do
		local def = Furniture.defs[typeId]
		for pass = 1, 2 do
			for _, rot in ipairs(def.rotations) do
				local w, d = Furniture.footprint(def, rot)
				for k = 0, 7 do
					for j = 0, if pass == 1 then 0 else 7 do
						if standing[typeId] then
							break
						end
						local x, y = if rot % 2 == 0 then j else k, if rot % 2 == 0 then k else j
						if rot < 2 and x + w <= 8 and y + d <= 8 and not RoomRules.itemAt(state, x, y) then
							stand(typeId, x, y, rot)
						end
					end
				end
			end
		end
	end
	for _, item in pairs(state.items) do
		local ok, model = pcall(World3D.buildItem, room, item.type, item.x, item.y, item.rot, item.state, item.z)
		if ok then
			model.Parent = folder
		end
	end
	return folder
end

function Styles.showRoom(setId: string)
	if showing then
		return
	end
	showing = true
	local set = setOf(setId)
	local main = kit.gui :: ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "HabloxStyleRoom"
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 60
	screen.ResetOnSpawn = false
	local dark = Instance.new("Frame")
	dark.Size = UDim2.fromScale(1, 1)
	dark.BackgroundColor3 = Color3.new()
	dark.BackgroundTransparency = 1
	dark.BorderSizePixel = 0
	dark.ZIndex = 5
	dark.Parent = screen
	local name = kit.text(screen, 34, GOLD, Text.get("style.trying", { name = set.name }))
	name.AnchorPoint = Vector2.new(0.5, 0)
	name.Position = UDim2.new(0.5, 0, 0, 52)
	name.Size = UDim2.fromOffset(700, 40)
	name.TextStrokeTransparency = 0.3
	local back = kit.makeButton(Text.get("style.back"), 260)
	back.AnchorPoint = Vector2.new(0.5, 1)
	back.Position = UDim2.new(0.5, 0, 1, -34)
	back.Size = UDim2.fromOffset(260, 48)
	back.TextSize = 20
	back.BackgroundColor3 = GOLD
	back.Parent = screen
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local function fade(to: number)
		local t = TweenService:Create(dark, TweenInfo.new(0.25), { BackgroundTransparency = to })
		t:Play()
		t.Completed:Wait()
	end
	fade(0)
	local blur = game:GetService("Lighting"):FindFirstChild("StoreBlur") :: BlurEffect?
	main.Enabled = false
	local function cards(on: boolean)
		for _, id in ipairs({ "HabloxPassportCard", "HabloxGoals" }) do
			local card = (screen.Parent :: Instance):FindFirstChild(id)
			if card and card:IsA("ScreenGui") then
				card.Enabled = on and not (screen.Parent :: Instance):GetAttribute("StoreOpen")
			end
		end
	end
	cards(false)
	if blur then
		blur.Enabled = false
	end
	local folder = furnish(set)
	folder.Parent = Workspace
	-- The view sways slowly, so you see round the pieces.
	local started = os.clock()
	RunService:BindToRenderStep("HabloxStyleRoom", 5000, function()
		local camera = Workspace.CurrentCamera
		if camera then
			local turn = math.rad(45 + 9 * math.sin((os.clock() - started) * 0.35))
			local middle = ORIGIN + Vector3.new(15, 4, 15)
			camera.FieldOfView = 18
			camera.CFrame = CFrame.lookAt(middle + Vector3.new(math.sin(turn) * 92, 66, math.cos(turn) * 92), middle)
		end
	end)
	task.wait(0.3)
	fade(1)
	local done = false
	local keys: RBXScriptConnection
	local function leave()
		if done then
			return
		end
		done = true
		keys:Disconnect()
		fade(0)
		RunService:UnbindFromRenderStep("HabloxStyleRoom")
		folder:Destroy()
		main.Enabled = true
		cards(true)
		if blur then
			blur.Enabled = true
		end
		fade(1)
		screen:Destroy()
		showing = false
	end
	back.Activated:Connect(leave)
	keys = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonB then
			leave()
		end
	end)
end

----------------------------------------------------------------------------

function Styles.setFound(ids: { string })
	found = {}
	for _, id in ipairs(ids) do
		found[id] = true
	end
	if page then
		paintRows()
		paintCards()
	end
end

function Styles.setSignature(data: any)
	signed, inRoom = data.signed, data.rooms
	if page then
		paintRows()
		paintButton()
	end
end

-- theKit: the shop's own ways to draw cards, prices and buttons (client/Hud).
function Styles.build(thePage: Frame, theKit: any, theCallbacks: any)
	page, kit = thePage, theKit
	callbacks = { preview = theKit.preview, onBuy = theCallbacks.onBuy, onBuyStyle = theCallbacks.onBuyStyle }
	local now = nowTime()
	list = Instance.new("ScrollingFrame")
	list.Name = "Styles"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(0, 0)
	list.Size = UDim2.fromOffset(286, 540)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollBarThickness = 6
	list.ScrollBarImageColor3 = GOLD
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	local stack = Instance.new("UIListLayout")
	stack.Padding = UDim.new(0, 5)
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.Parent = list
	list.Parent = page
	for _, set in ipairs(Sets.shown(now)) do
		if Sets.isNew(set, now) or Rarity.styleWait(set.id, now) == 0 and Rarity.styleWait(current, now) ~= 0 then
			current = set.id
		end
		local row = Instance.new("TextButton")
		row.Name = set.id
		row.Size = UDim2.fromOffset(272, 42)
		row.BackgroundColor3 = TILE
		row.BackgroundTransparency = 0.1
		row.BorderSizePixel = 0
		row.Text = ""
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = row
		local name = kit.text(row, 16, LIGHT, set.name)
		name.Name = "Name_"
		name.Position = UDim2.fromOffset(12, 6)
		name.Size = UDim2.fromOffset(170, 18)
		name.TextXAlignment = Enum.TextXAlignment.Left
		local when = kit.text(row, 13, LIGHT, "")
		when.Name = "When"
		when.AnchorPoint = Vector2.new(1, 0)
		when.Position = UDim2.new(1, -10, 0, 7)
		when.Size = UDim2.fromOffset(90, 16)
		when.TextXAlignment = Enum.TextXAlignment.Right
		local bar = Instance.new("Frame")
		bar.Name = "Bar"
		bar.Position = UDim2.new(0, 12, 1, -12)
		bar.Size = UDim2.new(1, -24, 0, 5)
		bar.BackgroundColor3 = DARK
		bar.BorderSizePixel = 0
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BackgroundColor3 = Color3.fromRGB(120, 220, 130)
		fill.BorderSizePixel = 0
		fill.Size = UDim2.fromScale(0, 1)
		fill.Parent = bar
		-- The end of the bar: our medal for a room in this style.
		local mark = Instance.new("Frame")
		mark.Name = "Mark"
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(1, -3, 0.5, 0)
		mark.Size = UDim2.fromOffset(10, 10)
		mark.Rotation = 45
		mark.BackgroundColor3 = GOLD
		mark.BorderColor3 = DARK
		mark.BorderSizePixel = 2
		mark.Visible = false
		mark.ZIndex = 3
		mark.Parent = bar
		bar.Parent = row
		row.Activated:Connect(function()
			current = set.id
			paintRows()
			paintCards()
		end)
		row.Parent = list
		rows[set.id] = row
	end
	clockLabel = kit.banner(page, 304, 816, "")
	title = (clockLabel.Parent :: Frame):FindFirstChildOfClass("TextLabel") :: TextLabel
	signLabel = kit.text(clockLabel.Parent, 14, LIGHT, "")
	signLabel.Name = "Signature"
	signLabel.Position = UDim2.fromOffset(330, 0)
	signLabel.Size = UDim2.new(0, 250, 1, 0)
	grid = Instance.new("Frame")
	grid.Name = "Pieces"
	grid.Position = UDim2.fromOffset(304, 42)
	grid.Size = UDim2.fromOffset(816, 440)
	grid.BackgroundTransparency = 1
	grid.Parent = page
	tryButton = kit.makeButton(Text.get("style.try"), 250)
	tryButton.Name = "Try"
	tryButton.Position = UDim2.fromOffset(307, 490)
	tryButton.Size = UDim2.fromOffset(212, 50)
	tryButton.TextSize = 16
	tryButton.Parent = page
	tryButton.Activated:Connect(function()
		Styles.showRoom(current)
	end)
	restButton = kit.makeButton("", 540)
	restButton.Name = "Buy"
	restButton.Position = UDim2.fromOffset(527, 490)
	restButton.Size = UDim2.fromOffset(370, 50)
	restButton.TextSize = 16
	restButton.TextWrapped = true
	restButton.Parent = page
	-- The whole style in gold: the Golden Style Ticket (client/Vip).
	local pack = Instance.new("TextButton")
	packButton = pack
	pack.Name = "Pack"
	pack.Position = UDim2.fromOffset(905, 490)
	pack.Size = UDim2.fromOffset(212, 50)
	pack.BackgroundColor3 = Color3.fromRGB(132, 92, 26)
	pack.BorderSizePixel = 0
	pack.Font = Enum.Font.Arcade
	pack.TextSize = 13
	pack.TextColor3 = LIGHT
	pack.TextWrapped = true
	pack.Activated:Connect(function()
		require(script.Parent.Vip).ticket(current)
	end)
	local packCorner = Instance.new("UICorner")
	packCorner.CornerRadius = UDim.new(0, 8)
	packCorner.Parent = pack
	pack.Parent = page
	restButton.Activated:Connect(function()
		if Rarity.styleWait(current, nowTime()) ~= 0 then
			return
		end
		if selected then
			callbacks.onBuy(selected)
			task.delay(0.6, theCallbacks.onFound)
		elseif missing(setOf(current)) > 0 then
			callbacks.onBuyStyle(current)
		end
	end)
	paintRows()
	paintCards()
	require(script.Parent.Perks).watch(paintButton)
	local day = now // 86400
	task.spawn(function()
		while page.Parent do
			if page.Visible then
				local t = nowTime()
				local left = 86400 - t % 86400
				clockLabel.Text = Text.get("style.change", { time = string.format("%d:%02d:%02d", left // 3600, left % 3600 // 60, left % 60) })
				if t // 86400 ~= day then
					day = t // 86400
					paintRows()
					paintCards()
				end
			end
			task.wait(0.5)
		end
	end)
end

return Styles
