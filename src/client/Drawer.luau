-- The edit drawer: everything an owner uses to make the room their own.
-- Three tabs: Furniture (pieces to place), Walls & floor (materials and
-- colours) and Vibe (music, lighting, party effects). It sits just above the
-- dock and only shows in edit mode.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Looks = require(Shared.Looks)
local Text = require(Shared.Text)
local Rarity = require(Shared.Rarity)
local Sets = require(Shared.Sets)
local Fit = require(script.Parent.Fit)
local Glyphs = require(script.Parent.Glyphs)
local Perks = require(script.Parent.Perks)

local Drawer = {}

local kit: any
local callbacks: any
local look = Looks.defaultLook()
local vibe = Looks.defaultVibe()
local target = "wall" -- what the colours paint: "wall", "floor" or "trim"
local category = "all"
local placingType: string? = nil -- the code of the piece in hand
local bag: { string } = {}
local fillShelf: ({ string }) -> () = function() end
local undoButton: TextButton? = nil
local redoButton: TextButton? = nil
local floorMode: string? = nil -- "add", "remove" or no floor tool
local floorLevel = 0
local refreshers: { () -> () } = {} -- redraw what is chosen

-- Nothing is drawn while the drawer is closed: most visits never open it, and
-- a full bag is thousands of small pieces. Opening it draws what is needed.
local drawer: Frame? = nil
local shelfStale = false

local function refresh()
	if not drawer or not drawer.Visible then
		return
	end
	for _, fn in ipairs(refreshers) do
		fn()
	end
end

-- A small word button; lit when chosen.
local function chip(parent: Instance, order: number, text: string, isOn: () -> boolean, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = "Chip_" .. text
	b.LayoutOrder = order
	b.AutoButtonColor = true
	b.AutomaticSize = Enum.AutomaticSize.X
	b.Size = UDim2.fromOffset(0, 24)
	b.BorderSizePixel = 0
	b.Font = Enum.Font.Arcade
	b.TextSize = 14
	b.Text = text
	kit.pad(b, 8, 0)
	kit.round(b, 6)
	b.Parent = parent
	local function paint()
		local on = isOn()
		b.BackgroundColor3 = if on then kit.ACCENT else kit.TILE
		b.TextColor3 = if on then kit.DARK else kit.LIGHT
	end
	paint()
	table.insert(refreshers, paint)
	b.Activated:Connect(function()
		onClick()
		refresh()
	end)
	return b
end

-- A picture button. Its name shows when the pointer is on it, and for a
-- moment after it is pressed (so it also shows on a phone). `content` is the
-- name of a Glyphs picture, or something already made to put inside.
local function picture(parent: Instance, order: number, content: string | GuiObject, name: string, isOn: () -> boolean, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = "Chip_" .. name
	b.LayoutOrder = order
	b.AutoButtonColor = true
	b.Size = UDim2.fromOffset(44, 40)
	b.BorderSizePixel = 0
	b.Text = ""
	b.BackgroundColor3 = kit.TILE
	kit.round(b, 6)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = kit.ACCENT
	stroke.Parent = b
	if type(content) == "string" then
		Glyphs.make(content, 1).Parent = b
	else
		content.Parent = b
	end
	b:SetAttribute("Tip", name)
	b.Parent = parent
	local function paint()
		local on = isOn()
		stroke.Thickness = if on then 3 else 0
		b.BackgroundColor3 = if on then kit.DARK else kit.TILE
	end
	paint()
	table.insert(refreshers, paint)
	local shown = 0
	b.MouseEnter:Connect(function()
		kit.showTip(b, "above")
	end)
	b.MouseLeave:Connect(function()
		kit.hideTip(b)
	end)
	b.Activated:Connect(function()
		onClick()
		refresh()
		kit.showTip(b, "above")
		shown += 1
		local mine = shown
		task.delay(1.4, function()
			if mine == shown then
				kit.hideTip(b)
			end
		end)
	end)
	return b
end

-- A little block of a real material, to pick it by eye.
-- The main tools also carry a plain word under their picture, so nobody
-- has to guess what a tool is for.
local function worded(b: TextButton, word: string)
	b.Size = UDim2.fromOffset(92, 56)
	local glyph = b:FindFirstChild("Glyph")
	if glyph and glyph:IsA("GuiObject") then
		glyph.Position = UDim2.new(0.5, 0, 0.5, -8)
	end
	local t = Instance.new("TextLabel")
	t.Name = "Word"
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 1)
	t.Position = UDim2.new(0.5, 0, 1, -2)
	t.Size = UDim2.new(1, 0, 0, 14)
	t.Font = Enum.Font.Arcade
	t.TextSize = 13
	t.TextColor3 = kit.LIGHT
	t.Text = word
	t.Parent = b
end

local function swatch(material: Enum.Material): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.AnchorPoint = Vector2.new(0.5, 0.5)
	view.Position = UDim2.fromScale(0.5, 0.5)
	view.Size = UDim2.fromOffset(36, 32)
	view.Ambient = Color3.fromRGB(200, 200, 200)
	view.LightColor = Color3.fromRGB(255, 255, 255)
	view.Active = false
	local block = Instance.new("Part")
	block.Anchored = true
	block.Size = Vector3.new(7.3, 6.5, 1)
	block.Material = material
	block.Color = Color3.fromRGB(214, 190, 160)
	block.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 0, 13), Vector3.zero)
	camera.Parent = view
	view.CurrentCamera = camera
	return view
end

-- A row that scrolls sideways when it is too long for the drawer.
local function strip(parent: Instance, order: number, height: number): ScrollingFrame
	local s = Instance.new("ScrollingFrame")
	s.LayoutOrder = order
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.ScrollBarThickness = 4
	s.ScrollBarImageColor3 = kit.ACCENT
	s.ScrollingDirection = Enum.ScrollingDirection.X
	s.AutomaticCanvasSize = Enum.AutomaticSize.X
	s.CanvasSize = UDim2.new()
	s.Size = UDim2.new(1, 0, 0, height)
	kit.makeRow(s, 6).VerticalAlignment = Enum.VerticalAlignment.Top
	kit.pad(s, 3, 3) -- room for the ring around the chosen one
	s.Parent = parent
	return s
end

-- A named row: a short label, then a strip of choices.
local function namedStrip(parent: Instance, order: number, name: string): ScrollingFrame
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 46)
	row.Parent = parent
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromOffset(76, 46)
	label.Font = Enum.Font.Arcade
	label.TextSize = 14
	label.TextColor3 = kit.ACCENT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = name
	label.Parent = row
	local s = strip(row, 1, 46)
	s.Position = UDim2.fromOffset(80, 0)
	s.Size = UDim2.new(1, -80, 0, 46)
	return s
end

local function page(parent: Instance): Frame
	local p = Instance.new("Frame")
	p.BackgroundTransparency = 1
	p.Size = UDim2.fromScale(1, 1)
	p.Visible = false
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = p
	p.Parent = parent
	return p
end

----------------------------------------------------------------------------
-- The three pages
----------------------------------------------------------------------------

local function furniturePage(parent: Instance): Frame
	local p = page(parent)
	local cats = strip(p, 1, 46)
	local shelf = strip(p, 2, 68)
	local tiles: { [string]: TextButton } = {}
	local function typeOf(code: string): string
		return (string.match(code, "^%w+")) :: string
	end
	-- What is typed in the search box: part of a piece's name, its style
	-- ("scandi", "deco") or its rarity ("rare").
	local wanted = ""
	local nothing: TextLabel
	local function matches(code: string): boolean
		if wanted == "" then
			return true
		end
		local typeId = typeOf(code)
		local set = Sets.of(typeId)
		local words = string.lower(Furniture.defs[typeId].name .. " " .. (if set then set.name else "") .. " " .. Rarity.of(typeId).name)
		return string.find(words, wanted, 1, true) ~= nil
	end
	local lastPlacing: string? = nil
	local function filter()
		local shown = 0
		-- Goes with this: while a piece is in hand, the rest of its style
		-- comes to the front of the shelf with a small mark.
		local hand = if placingType then Sets.of(typeOf(placingType)) else nil
		if placingType ~= lastPlacing then
			lastPlacing = placingType
			if hand then
				shelf.CanvasPosition = Vector2.zero
			end
		end
		for code, tile in pairs(tiles) do
			tile.Visible = (category == "all" or Furniture.defs[typeOf(code)].category == category) and matches(code)
			tile.BackgroundColor3 = if placingType == code then kit.ACCENT else kit.TILE
			local goes = hand ~= nil and code ~= "door" and Sets.of(typeOf(code)) == hand
			local base = tile:GetAttribute("Order") or 0
			tile.LayoutOrder = if placingType == code then -30000 elseif goes then base - 20000 else base
			local mark = tile:FindFirstChild("Goes")
			if mark and mark:IsA("GuiObject") then
				mark.Visible = goes and placingType ~= code
			end
			if tile.Visible then
				shown += 1
			end
		end
		if nothing then
			nothing.Visible = shown == 0 and next(tiles) ~= nil and wanted ~= ""
		end
	end
	table.insert(refreshers, filter)
	local names = { "all", table.unpack(Furniture.CATEGORIES) }
	for i, name in ipairs(names) do
		picture(cats, i, name, Text.get("cat." .. name), function()
			return category == name
		end, function()
			category = name
			shelf.CanvasPosition = Vector2.zero
		end)
	end
	-- Search: last in the row, so the pictures stay where they were.
	local search = Instance.new("TextBox")
	search.Name = "Search"
	search.LayoutOrder = 99
	search.Size = UDim2.fromOffset(132, 30)
	search.BackgroundColor3 = kit.TILE
	search.BorderSizePixel = 0
	search.Font = Enum.Font.Arcade
	search.TextSize = 14
	search.TextColor3 = kit.LIGHT
	search.PlaceholderColor3 = kit.LIGHT:Lerp(kit.TILE, 0.5)
	search.PlaceholderText = Text.get("bag.search")
	search.Text = ""
	search.ClearTextOnFocus = false
	search.TextXAlignment = Enum.TextXAlignment.Left
	search.ClipsDescendants = true
	kit.pad(search, 8, 0)
	kit.round(search, 6)
	search.Parent = cats
	search:GetPropertyChangedSignal("Text"):Connect(function()
		wanted = string.lower(string.sub(search.Text, 1, 24))
		shelf.CanvasPosition = Vector2.zero
		filter()
	end)
	-- One press stands pieces from the bag in good places.
	local magic = Instance.new("TextButton")
	magic.Name = "Decorate"
	magic.LayoutOrder = 100
	magic.Size = UDim2.fromOffset(134, 30)
	magic.BackgroundColor3 = kit.ACCENT
	magic.BorderSizePixel = 0
	magic.Font = Enum.Font.Arcade
	magic.TextSize = 13
	magic.TextColor3 = kit.DARK
	magic.Text = Text.get("decorate.button")
	magic:SetAttribute("Tip", Text.get("decorate.tip"))
	kit.round(magic, 8)
	magic.MouseEnter:Connect(function()
		kit.showTip(magic, "above")
	end)
	magic.MouseLeave:Connect(function()
		kit.hideTip(magic)
	end)
	magic.Activated:Connect(function()
		callbacks.onLayout("decorate")
	end)
	magic.Parent = cats
	nothing = Instance.new("TextLabel")
	nothing.BackgroundTransparency = 1
	nothing.AutomaticSize = Enum.AutomaticSize.X
	nothing.Size = UDim2.fromOffset(0, 54)
	nothing.Font = Enum.Font.Arcade
	nothing.TextSize = 14
	nothing.TextColor3 = kit.LIGHT
	nothing.Text = "  " .. Text.get("bag.nothing")
	nothing.LayoutOrder = 9998
	nothing.Visible = false
	nothing.Parent = shelf
	local empty = Instance.new("TextLabel")
	empty.BackgroundTransparency = 1
	empty.AutomaticSize = Enum.AutomaticSize.X
	empty.Size = UDim2.fromOffset(0, 54)
	empty.Font = Enum.Font.Arcade
	empty.TextSize = 14
	empty.TextColor3 = kit.LIGHT
	empty.Text = "  " .. Text.get("bag.empty")
	empty.LayoutOrder = 9999
	empty.Parent = shelf
	-- One tile for every different piece in the bag, with how many there are.
	-- The door always comes first: it is bought as it is placed.
	fillShelf = function(codes: { string })
		for _, tile in pairs(tiles) do
			tile:Destroy()
		end
		table.clear(tiles)
		local counts: { [string]: number } = { door = 0 }
		local order = { "door" }
		for _, code in ipairs(codes) do
			if code == "door" then
				counts.door += 1
			elseif Rarity.parse(code) then
				if not counts[code] then
					table.insert(order, code)
				end
				counts[code] = (counts[code] or 0) + 1
			end
		end
		empty.Visible = #order == 1
		for _, code in ipairs(order) do
			local typeId, finish, serial, tint = Rarity.parse(code)
			typeId = typeId or "door"
			local b = Instance.new("TextButton")
			b.Name = code
			b.LayoutOrder = if code == "door" then 0 else (table.find(Furniture.order, typeId) or 0) * 10 - Rarity.RANK[Rarity.of(typeId).id] * 1000 + 8000
			b.Size = UDim2.fromOffset(54, 54)
			b.BackgroundColor3 = kit.TILE
			b.BorderSizePixel = 0
			b.Text = ""
			b.AutoButtonColor = true
			b:SetAttribute("Order", b.LayoutOrder)
			kit.round(b, 8)
			kit.preview(typeId, 54, finish, tint).Parent = b
			local goes = Instance.new("Frame")
			goes.Name = "Goes"
			goes.AnchorPoint = Vector2.new(0.5, 1)
			goes.Position = UDim2.new(0.5, 0, 1, -2)
			goes.Size = UDim2.fromOffset(22, 4)
			goes.BackgroundColor3 = kit.ACCENT
			goes.BorderSizePixel = 0
			goes.ZIndex = 5
			goes.Visible = false
			kit.round(goes, 2)
			goes.Parent = b
			if code ~= "door" then
				local tier = Rarity.of(typeId)
				kit.outline(b, if finish then Rarity.FINISH[finish].color else tier.color, 2, 0)
				local set = Sets.of(typeId)
				b:SetAttribute("Tip", tier.name .. " " .. Rarity.title(typeId, finish, serial) .. (if set then " (" .. set.name .. ")" else ""))
				if counts[code] > 1 then
					local n = Instance.new("TextLabel")
					n.BackgroundColor3 = kit.DARK
					n.BorderSizePixel = 0
					n.AnchorPoint = Vector2.new(1, 1)
					n.Position = UDim2.new(1, -2, 1, -2)
					n.AutomaticSize = Enum.AutomaticSize.X
					n.Size = UDim2.fromOffset(0, 14)
					n.Font = Enum.Font.Arcade
					n.TextSize = 13
					n.TextColor3 = kit.LIGHT
					n.Text = " x" .. counts[code] .. " "
					kit.round(n, 4)
					n.Parent = b
				end
				if finish then
					local dot = Instance.new("Frame")
					dot.Position = UDim2.fromOffset(4, 4)
					dot.Size = UDim2.fromOffset(10, 10)
					dot.BackgroundColor3 = Rarity.FINISH[finish].color
					dot.BorderSizePixel = 0
					kit.round(dot, 5)
					dot.Parent = b
				end
			else
				-- The door: how many are in the bag (none: it is bought in the shop).
				b:SetAttribute("Tip", Furniture.defs.door.name)
				b.BackgroundTransparency = if counts.door > 0 then 0 else 0.6
				local n = Instance.new("TextLabel")
				n.BackgroundColor3 = kit.DARK
				n.BorderSizePixel = 0
				n.AnchorPoint = Vector2.new(1, 1)
				n.Position = UDim2.new(1, -2, 1, -2)
				n.AutomaticSize = Enum.AutomaticSize.X
				n.Size = UDim2.fromOffset(0, 14)
				n.Font = Enum.Font.Arcade
				n.TextSize = 13
				n.TextColor3 = kit.LIGHT
				n.Text = " x" .. counts.door .. " "
				kit.round(n, 4)
				n.Parent = b
			end
			b.MouseEnter:Connect(function()
				kit.showTip(b, "above")
			end)
			b.MouseLeave:Connect(function()
				kit.hideTip(b)
			end)
			b.Activated:Connect(function()
				callbacks.onPickFurniture(code)
			end)
			b.Parent = shelf
			tiles[code] = b
		end
		filter()
	end
	fillShelf(bag)
	return p
end

local function lookPage(parent: Instance): Frame
	local p = page(parent)
	local targets = strip(p, 1, 46)
	for i, name in ipairs({ "wall", "floor", "trim" }) do
		picture(targets, i, if name == "floor" then "floorOnly" else name, Text.get("look." .. name), function()
			return target == name
		end, function()
			target = name
		end)
	end
	local function send()
		callbacks.onLook(table.clone(look))
	end
	-- Materials: one strip for the walls, one for the floor (trim is paint only).
	local materials: { [string]: ScrollingFrame } = {}
	for name, list in pairs({ wall = Looks.WALLS, floor = Looks.FLOORS }) do
		local s = strip(p, 2, 46)
		materials[name] = s
		for i, surface in ipairs(list) do
			picture(s, i, swatch((Enum.Material :: any)[surface.material]), Text.get("mat." .. surface.id), function()
				return (look :: any)[name] == surface.id
			end, function()
				(look :: any)[name] = surface.id
				send()
			end)
		end
	end
	local swatches = strip(p, 3, 30)
	local marks: { [number]: UIStroke } = {}
	for i in ipairs(Looks.COLORS) do
		local b = Instance.new("TextButton")
		b.LayoutOrder = i
		b.Text = ""
		b.AutoButtonColor = true
		b.BackgroundColor3 = Looks.color(i)
		b.BorderSizePixel = 0
		b.Size = UDim2.fromOffset(24, 24)
		kit.round(b, 6)
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = 2
		stroke.Parent = b
		marks[i] = stroke
		b.Activated:Connect(function()
			(look :: any)[target .. "Color"] = i
			send()
			refresh()
		end)
		b.Parent = swatches
	end
	table.insert(refreshers, function()
		for name, s in pairs(materials) do
			s.Visible = target == name
		end
		local chosen = (look :: any)[target .. "Color"]
		for i, stroke in pairs(marks) do
			stroke.Color = if i == chosen then kit.ACCENT else kit.DARK
			stroke.Thickness = if i == chosen then 3 else 1
		end
	end)
	return p
end

-- Music has a page of its own: pick a genre, then a song or the whole list.
local function musicPage(parent: Instance): Frame
	local p = page(parent)
	local function send()
		callbacks.onVibe({ song = vibe.song, mood = vibe.mood, fx = table.clone(vibe.fx) })
	end
	local showing = Looks.KINDS[1]
	local genres = namedStrip(p, 0, Text.get("music.genre"))
	chip(genres, 0, Text.get("vibe.off"), function()
		return vibe.song == ""
	end, function()
		vibe.song = ""
		send()
	end)
	local songs = namedStrip(p, 1, Text.get("music.songs"))
	local bySong: { { kind: string, chip: TextButton } } = {}
	local showKind: () -> ()
	function showKind()
		for _, entry in ipairs(bySong) do
			entry.chip.Visible = entry.kind == showing
		end
		songs.CanvasPosition = Vector2.zero
	end
	local order = 0
	for i, kind in ipairs(Looks.KINDS) do
		chip(genres, i, Text.get("kind." .. kind), function()
			return showing == kind
		end, function()
			showing = kind
			showKind()
		end)
		order += 1
		table.insert(bySong, { kind = kind, chip = chip(songs, order, Text.get("vibe.mix"), function()
			return vibe.song == "mix:" .. kind
		end, function()
			vibe.song = "mix:" .. kind
			send()
		end) })
		for _, song in ipairs(Looks.songsOf(kind)) do
			order += 1
			table.insert(bySong, { kind = kind, chip = chip(songs, order, song.name, function()
				return vibe.song == song.id
			end, function()
				vibe.song = song.id
				send()
			end) })
		end
	end
	-- What is playing now, so nobody has to hunt for it.
	local foot = Instance.new("Frame")
	foot.LayoutOrder = 2
	foot.BackgroundTransparency = 1
	foot.Size = UDim2.new(1, 0, 0, 24)
	foot.Parent = p
	local now = Instance.new("TextLabel")
	now.BackgroundTransparency = 1
	now.Size = UDim2.new(1, -190, 1, 0)
	now.TextTruncate = Enum.TextTruncate.AtEnd
	now.Font = Enum.Font.Arcade
	now.TextSize = 13
	now.TextXAlignment = Enum.TextXAlignment.Left
	now.TextColor3 = kit.LIGHT
	now.Parent = foot
	-- The DJ's own list (a pass): the songs in it, in their order. A press on
	-- one takes it out; the button below adds the song that is playing.
	local mine: { string } = {}
	local mineChips: { TextButton } = {}
	local function sendMine()
		vibe.song = if #mine > 0 then "my:" .. table.concat(mine, ",") else ""
		send()
	end
	local function fillMine()
		for _, b in ipairs(mineChips) do
			b:Destroy()
		end
		table.clear(mineChips)
		for i, id in ipairs(mine) do
			local song = Looks.song(id)
			local b = Instance.new("TextButton")
			b.Name = "Mine_" .. id
			b.LayoutOrder = 9000 + i
			b.AutomaticSize = Enum.AutomaticSize.X
			b.Size = UDim2.fromOffset(0, 24)
			b.BackgroundColor3 = kit.TILE
			b.BorderSizePixel = 0
			b.Font = Enum.Font.Arcade
			b.TextSize = 14
			b.TextColor3 = kit.LIGHT
			b.Text = i .. ". " .. (if song then song.name else id) .. "  x"
			kit.pad(b, 8, 0)
			kit.round(b, 6)
			b.Visible = showing == "my"
			b.Parent = songs
			mineChips[i] = b
			b.Activated:Connect(function()
				table.remove(mine, i)
				fillMine()
				if string.sub(vibe.song, 1, 3) == "my:" then
					sendMine()
				end
				refresh()
			end)
		end
	end
	chip(genres, 0, Text.get("music.mine"), function()
		return showing == "my"
	end, function()
		if not Perks.has("dj") then
			Perks.offer("dj")
			return
		end
		showing = "my"
		showKind()
		fillMine()
	end)
	table.insert(bySong, { kind = "my", chip = chip(songs, 8999, Text.get("music.playMine"), function()
		return string.sub(vibe.song, 1, 3) == "my:"
	end, function()
		if #mine > 0 then
			sendMine()
		end
	end) })
	local lastSong = "" -- the last single song that was picked: what "add" adds
	local add = chip(foot, 1, Text.get("music.add"), function()
		return false
	end, function()
		if not Perks.has("dj") then
			Perks.offer("dj")
		elseif lastSong ~= "" and not table.find(mine, lastSong) and #mine < Looks.PLAYLIST then
			table.insert(mine, lastSong)
			fillMine()
		end
	end)
	add.AnchorPoint = Vector2.new(1, 0)
	add.Position = UDim2.fromScale(1, 0)
	local plainShow = showKind
	showKind = function()
		plainShow()
		for _, b in ipairs(mineChips) do
			b.Visible = showing == "my"
		end
	end
	-- Open on the genre of the song that is on, whenever the song changes.
	local shownFor: string? = nil
	table.insert(refreshers, function()
		if vibe.song ~= shownFor then
			shownFor = vibe.song
			local on = Looks.song(vibe.song)
			local mix = string.match(vibe.song, "^mix:(%w+)$")
			local own = string.sub(vibe.song, 1, 3) == "my:"
			if own then
				mine = {}
				for _, song in ipairs(Looks.playlist(vibe.song)) do
					table.insert(mine, song.id)
				end
				showing = "my"
				fillMine()
			elseif on then
				lastSong = if on.mix then lastSong else on.id
				showing = on.kind
			elseif mix and table.find(Looks.KINDS, mix) then
				showing = mix
			end
			now.Text = if own
				then "  " .. Text.get("music.nowMine", { n = #mine })
				elseif on
				then "  " .. Text.get("music.now", { name = on.name, kind = Text.get("kind." .. on.kind) })
				elseif mix and table.find(Looks.KINDS, mix) then "  " .. Text.get("music.nowMix", { kind = Text.get("kind." .. mix) })
				else "  " .. Text.get("music.nowOff")
			showKind()
		end
		add.Visible = lastSong ~= "" and showing ~= "my" and not table.find(mine, lastSong) and #mine < Looks.PLAYLIST
	end)
	showKind()
	return p
end

local function vibePage(parent: Instance): Frame
	local p = page(parent)
	local function send()
		callbacks.onVibe({ song = vibe.song, mood = vibe.mood, fx = table.clone(vibe.fx) })
	end
	local themes = namedStrip(p, 0, Text.get("vibe.theme"))
	for i, theme in ipairs(Looks.THEMES) do
		chip(themes, i, Text.get("theme." .. theme.id), function()
			if vibe.song ~= theme.song or vibe.mood ~= theme.mood then
				return false
			end
			local n = 0
			for _ in pairs(vibe.fx) do
				n += 1
			end
			return n == #theme.fx
		end, function()
			vibe.song, vibe.mood, vibe.fx = theme.song, theme.mood, {}
			for _, name in ipairs(theme.fx) do
				vibe.fx[name] = true
			end
			send()
		end)
	end
	local moods = namedStrip(p, 1, Text.get("vibe.light"))
	for i, mood in ipairs(Looks.MOODS) do
		local dot = Instance.new("Frame")
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.Size = UDim2.fromOffset(26, 26)
		dot.BackgroundColor3 = mood.swatch
		dot.BorderSizePixel = 0
		kit.round(dot, 13)
		kit.outline(dot, kit.DARK, 1, 0.3)
		picture(moods, i, dot, Text.get("mood." .. mood.id), function()
			return vibe.mood == mood.id
		end, function()
			vibe.mood = mood.id
			send()
		end).Size = UDim2.fromOffset(40, 40)
	end
	local fx = namedStrip(p, 2, Text.get("vibe.fx"))
	for i, name in ipairs(Looks.EFFECTS) do
		picture(fx, i, name, Text.get("fx." .. name), function()
			return vibe.fx[name] == true
		end, function()
			if table.find(Looks.PASS_EFFECTS, name) and not vibe.fx[name] and not Perks.has("fx") then
				Perks.offer("fx")
				return
			end
			vibe.fx[name] = if vibe.fx[name] then nil else true
			send()
		end)
	end
	return p
end

----------------------------------------------------------------------------

-- Shaping the floor: two tools, and the height of new floor.
local function floorPage(parent: Instance): Frame
	local p = page(parent)
	local function send()
		callbacks.onFloorTool(floorMode, floorLevel)
	end
	local tools = namedStrip(p, 1, Text.get("floor.tool"))
	for i, mode in ipairs({ "add", "remove" }) do
		picture(tools, i, mode, Text.get("floor." .. mode), function()
			return floorMode == mode
		end, function()
			floorMode = if floorMode == mode then nil else mode
			send()
		end)
	end
	local heights = namedStrip(p, 2, Text.get("floor.height"))
	for i, level in ipairs({ -1, 0, 1 }) do
		picture(heights, i, ({ [-1] = "sunken", [0] = "normal", [1] = "raised" })[level], Text.get("floor.level" .. level), function()
			return floorLevel == level
		end, function()
			floorLevel = level
			floorMode = "add"
			send()
		end)
	end
	local hint = Instance.new("TextLabel")
	hint.LayoutOrder = 3
	hint.BackgroundTransparency = 1
	hint.Size = UDim2.new(1, 0, 0, 20)
	hint.Font = Enum.Font.Arcade
	hint.TextSize = 13
	hint.TextColor3 = kit.LIGHT
	hint.TextTransparency = 0.3
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.Text = Text.get("floor.pick")
	hint.Parent = p
	return p
end

-- Saved layouts: three slots for this room (six for a VIP), each with Use and
-- Save. They scroll when they don't all fit.
local layoutCounts: { number } = { 0, 0, 0 }
local function layoutsPage(parent: Instance): Frame
	local outer = page(parent)
	local p = Instance.new("ScrollingFrame")
	p.BackgroundTransparency, p.BorderSizePixel = 1, 0
	p.Size = UDim2.new(1, 0, 0, 122)
	p.CanvasSize, p.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.Y
	p.ScrollingDirection, p.ScrollBarThickness = Enum.ScrollingDirection.Y, 5
	local rows = Instance.new("UIListLayout")
	rows.Padding, rows.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
	rows.Parent = p
	p.Parent = outer
	local asked = 0 -- the slot whose Save was pressed once (press again to replace)
	for slot = 1, 6 do
		local row = Instance.new("Frame")
		row.LayoutOrder = slot
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 28)
		kit.makeRow(row, 8).VerticalAlignment = Enum.VerticalAlignment.Center
		row.Parent = p
		local name = Instance.new("TextLabel")
		name.LayoutOrder = 1
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromOffset(190, 24)
		name.Font = Enum.Font.Arcade
		name.TextSize = 14
		name.TextColor3 = kit.LIGHT
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.Parent = row
		local use = chip(row, 2, Text.get("layout.load"), function()
			return false
		end, function()
			asked = 0
			callbacks.onLayout("layoutLoad", slot)
		end)
		local save = chip(row, 3, Text.get("layout.save"), function()
			return asked == slot
		end, function()
			if (layoutCounts[slot] or 0) > 0 and asked ~= slot then
				asked = slot
			else
				asked = 0
				callbacks.onLayout("layoutSave", slot)
			end
		end)
		table.insert(refreshers, function()
			local n = layoutCounts[slot] or 0
			row.Visible = layoutCounts[slot] ~= nil
			name.Text = Text.get("layout.name", { n = slot }) .. ":  " .. (if n > 0 then Text.get("layout.count", { n = n }) else Text.get("layout.none"))
			name.TextTransparency = if n > 0 then 0 else 0.4
			use.Visible = n > 0
			save.Text = if asked == slot then Text.get("layout.sure") else Text.get("layout.save")
		end)
	end
	local hint = Instance.new("TextLabel")
	hint.LayoutOrder = 9
	hint.BackgroundTransparency = 1
	hint.Size = UDim2.new(1, 0, 0, 18)
	hint.Font = Enum.Font.Arcade
	hint.TextSize = 13
	hint.TextColor3 = kit.LIGHT
	hint.TextTransparency = 0.3
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.Text = Text.get("layout.hint")
	hint.Parent = p
	return outer
end

function Drawer.setLayouts(counts: { number })
	layoutCounts = counts
	if kit then
		refresh()
	end
end

function Drawer.build(gui: ScreenGui, hudKit: any, cb: any): Frame
	kit, callbacks = hudKit, cb
	local panel = kit.makePanel("Drawer", gui)
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.new(0.5, 0, 1, -kit.BAR_HEIGHT - 10)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	local function fit()
		panel.Size = UDim2.fromOffset(math.clamp(gui.AbsoluteSize.X / Fit.scale() - 150, 300, 826), 0) -- (room for the six tabs, Undo and Redo)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	Fit.watch(fit)

	local tabs = Instance.new("Frame")
	tabs.LayoutOrder = 1
	tabs.BackgroundTransparency = 1
	tabs.Size = UDim2.new(1, 0, 0, 58)
	kit.makeRow(tabs, 6)
	tabs.Parent = panel
	local body = Instance.new("Frame")
	body.LayoutOrder = 2
	body.BackgroundTransparency = 1
	body.Size = UDim2.new(1, 0, 0, 148)
	body.Parent = panel

	-- Each page is made the first time it is opened.
	local makers = { furniture = furniturePage, floor = floorPage, look = lookPage, music = musicPage, mood = vibePage, layouts = layoutsPage }
	local pages: { [string]: Frame } = {}
	local open = "furniture"
	for i, name in ipairs({ "furniture", "floor", "look", "music", "mood", "layouts" }) do
		local b = picture(tabs, i, if name == "music" then "vibe" else name, Text.get("tab." .. name), function()
			return open == name
		end, function()
			open = name
			if name == "layouts" then
				callbacks.onLayout("layouts")
			end
			if name ~= "furniture" then
				callbacks.onLeaveFurniture() -- stop placing while choosing colours or music
			end
			if name ~= "floor" and floorMode then
				floorMode = nil
				callbacks.onFloorTool(nil, floorLevel)
			end
		end)
		worded(b, Text.get("tabword." .. name))
	end
	local undo = picture(tabs, 9, "undo", Text.get("edit.undo.tip"), function()
		return false
	end, function()
		callbacks.onUndo()
	end)
	worded(undo, Text.get("edit.undo"))
	undo.Visible = false
	undoButton = undo
	local redo = picture(tabs, 10, "redo", Text.get("edit.redo.tip"), function()
		return false
	end, function()
		callbacks.onRedo()
	end)
	worded(redo, Text.get("edit.redo"))
	redo.Visible = false
	redoButton = redo
	table.insert(refreshers, function()
		if not pages[open] then
			pages[open] = makers[open](body) -- (what it adds to the refreshers runs right after this)
		end
		for name, p in pairs(pages) do
			p.Visible = open == name
		end
		-- Only as tall as the open page needs.
		body.Size = UDim2.new(1, 0, 0, ({ furniture = 122, floor = 122, look = 132, music = 130, mood = 150, layouts = 122 })[open])
	end)
	panel.Visible = false
	drawer = panel
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if panel.Visible then
			if shelfStale then
				shelfStale = false
				fillShelf(bag)
			end
			refresh()
		end
	end)
	return panel
end

-- The room we're in: what it looks and sounds like now (nil keeps a part).
function Drawer.setRoom(newLook: any?, newVibe: any?)
	if newLook ~= nil then
		look = Looks.cleanLook(newLook)
	end
	if newVibe ~= nil then
		vibe = Looks.cleanVibe(newVibe)
	end
	if kit then
		refresh()
	end
end

-- The floor tool was put down some other way (Esc, leaving edit mode).
function Drawer.clearFloorTool()
	floorMode = nil
	if kit then
		refresh()
	end
end

-- What is in the bag now.
function Drawer.setBag(codes: { string })
	bag = codes
	-- Drawn once for a burst of changes, and not at all while it is closed.
	if shelfStale then
		return
	end
	shelfStale = true
	task.delay(0.05, function()
		if shelfStale and drawer and drawer.Visible then
			shelfStale = false
			fillShelf(bag)
		end
	end)
end

-- How many changes can be taken back.
function Drawer.setUndo(count: number, again: number?)
	if undoButton then
		undoButton.Visible = count > 0
	end
	if redoButton then
		redoButton.Visible = (again or 0) > 0
	end
end

-- Lights up the piece being placed (nil = none).
function Drawer.setPlacing(typeId: string?)
	placingType = typeId
	if kit then
		refresh()
	end
end

return Drawer
