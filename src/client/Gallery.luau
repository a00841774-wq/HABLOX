-- The gallery: hangs the week's best lounges in the golden frames, and shows
-- one up close with a button to go and visit it.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local Fit = require(script.Parent.Fit)
local Feel = require(script.Parent.Feel)
local Mini = require(script.Parent.Mini)

local Gallery = {}

local INK, PANEL = Color3.fromRGB(32, 24, 26), Color3.fromRGB(38, 29, 31)
local LIGHT, GOLD = Color3.fromRGB(250, 240, 222), Color3.fromRGB(255, 196, 61)
local MEDAL = { GOLD, Color3.fromRGB(214, 222, 236), Color3.fromRGB(226, 150, 92) }

local player = Players.LocalPlayer
local send: (string, any?) -> () = function() end
local folder = Instance.new("Folder")
folder.Name = "HabloxGallery"
folder.Parent = Workspace

local room = 0 -- goes up when we change rooms, so old pictures stop building
local spots: { { id: number, at: CFrame } } = {}
local shown: { [number]: any } = {} -- item id -> { entry, mini? }
local waiting: any = nil

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxGalleryGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 6
Fit.attach(gui)
gui.Parent = player:WaitForChild("PlayerGui")

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = align or Enum.TextXAlignment.Center
	t.TextWrapped = true
	t.Text = text
	t.Parent = parent
	return t
end

local function likesText(entry: any): string
	if entry.venue then
		return Text.get("card." .. entry.venue.key)
	end
	if not entry.rank then
		return Text.get("gallery.here")
	end
	return if entry.likes == 1 then Text.get("gallery.like1") else Text.get("gallery.likes", { n = entry.likes })
end

-- What hangs in one frame: the picture, and under it whose it is.
local W, H, FOOT = 660, 530, 96
local function hang(spot: { id: number, at: CFrame }, entry: any?, mine: number)
	local face = Mini.sheet(folder, spot.at * CFrame.new(0.2, 7.25, 4), W / 100, H / 100, 100)
	face.Brightness = 1.15
	local back = Instance.new("Frame")
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Color3.fromRGB(46, 34, 44)
	back.Size = UDim2.fromScale(1, 1)
	back.Parent = face
	if not entry then
		label(back, Text.get("gallery.empty"), 30, 150, W - 60, 120, 60, GOLD)
		label(back, Text.get("gallery.how"), 60, 290, W - 120, 120, 36, LIGHT)
		shown[spot.id] = {}
		return
	end
	local foot = Instance.new("Frame")
	foot.BorderSizePixel = 0
	foot.BackgroundColor3 = INK
	foot.Position, foot.Size = UDim2.fromOffset(0, H - FOOT), UDim2.fromOffset(W, FOOT)
	foot.ZIndex = 3
	foot.Parent = back
	local name = label(foot, entry.name, 20, 6, W - 40, 48, 48, LIGHT)
	name.TextScaled = true
	name.ZIndex = 3
	label(foot, likesText(entry), 20, 56, W - 40, 34, 34, GOLD).ZIndex = 3
	if entry.rank then
		local medal = Instance.new("TextLabel")
		medal.BackgroundColor3 = MEDAL[entry.rank] or LIGHT
		medal.BorderSizePixel = 0
		medal.Position, medal.Size = UDim2.fromOffset(16, 16), UDim2.fromOffset(84, 84)
		medal.Font, medal.TextSize, medal.TextColor3 = Enum.Font.Arcade, 60, INK
		medal.Text = tostring(entry.rank)
		medal.ZIndex = 4
		round(medal, 42)
		medal.Parent = back
	end
	shown[spot.id] = { entry = entry }
	if not entry.layout then
		label(back, Text.get("gallery.noPicture"), 30, 160, W - 60, 90, 44, LIGHT)
		return
	end
	local mini = Mini.build(entry.layout, entry.items, function()
		return room == mine
	end)
	if mini and room == mine then
		shown[spot.id].mini = mini
		local view = Mini.view(back, mini, W / (H - FOOT))
		view.Size = UDim2.fromOffset(W, H - FOOT)
		view.BackgroundColor3 = Color3.fromRGB(236, 222, 196) -- on cream paper, like a print
		view.Ambient = Color3.fromRGB(206, 198, 190)
	end
end

-- Frames nobody has earned yet show the hotel itself, so the walls are never
-- bare; one stays empty, for whoever comes next.
local function fill(frames: { any }): { any }
	local all = table.clone(frames)
	local n = #frames + 2
	for _, venue in ipairs(Venues.LIST) do
		if n > #spots then
			break
		end
		if venue.key ~= "gallery" then
			local items = {}
			for _, f in ipairs(venue.furniture) do
				table.insert(items, { type = f[1], x = f[2], y = f[3], rot = f[4], state = f[5] })
			end
			all[n] = { venue = venue, name = Text.get("room." .. venue.key), here = true, layout = venue.layout, items = items }
			n += 1
		end
	end
	return all
end

local function hangAll()
	local data = waiting
	if not data or #spots == 0 then
		return
	end
	waiting = nil
	local mine = room
	folder:ClearAllChildren()
	shown = {}
	local frames = fill(data.frames)
	task.spawn(function()
		for i, spot in ipairs(spots) do
			if room ~= mine then
				return
			end
			hang(spot, frames[i], mine)
			task.wait()
		end
	end)
end

local close: () -> ()
local window: Frame? = nil
close = function()
	if window then
		window:Destroy()
		window = nil
	end
end

local function button(parent: Instance, text: string, x: number, color: Color3, go: () -> ())
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position, b.Size = UDim2.fromOffset(x, 478), UDim2.fromOffset(130, 42)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font, b.TextSize, b.TextColor3 = Enum.Font.Arcade, 20, INK
	b.Text = text
	round(b, 10)
	b.Parent = parent
	b.Activated:Connect(function()
		Feel.play("ui")
		close()
		go()
	end)
	return b
end

-- Somebody looks at one frame.
function Gallery.look(itemId: number)
	local what = shown[itemId]
	close()
	if not what then
		return
	end
	Feel.play("ui")
	local entry = what.entry
	local w = Instance.new("Frame")
	w.Name = "Picture"
	w.Active = true
	w.AnchorPoint, w.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.47)
	w.Size = UDim2.fromOffset(700, 536)
	w.BackgroundColor3 = PANEL
	w.BorderSizePixel = 0
	round(w, 16)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = GOLD, 6
	edge.Parent = w
	local art = Instance.new("Frame")
	art.BackgroundColor3 = INK
	art.BorderSizePixel = 0
	art.Position, art.Size = UDim2.fromOffset(16, 16), UDim2.fromOffset(668, 446)
	art.Parent = w
	if what.mini then
		Mini.view(art, what.mini, 668 / 446)
	else
		label(art, if entry then Text.get("gallery.noPicture") else Text.get("gallery.empty"), 40, 150, 588, 60, 36, GOLD)
		label(art, Text.get("gallery.how"), 40, 220, 588, 60, 20, LIGHT)
	end
	if entry then
		label(w, entry.name, 20, 470, 380, 30, 26, LIGHT, Enum.TextXAlignment.Left).TextTruncate = Enum.TextTruncate.AtEnd
		local line = likesText(entry)
		if entry.rank then
			line = Text.get("gallery.rank", { n = entry.rank }) .. "   " .. line
		end
		if not entry.here then
			line = Text.get("gallery.out", { name = entry.name })
		end
		label(w, line, 20, 500, 380, 24, 16, GOLD, Enum.TextXAlignment.Left)
		if entry.here then
			button(w, Text.get("go.visit"), 544, GOLD, function()
				-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
				send("enter", { id = if entry.venue then entry.venue.id else "home:" .. entry.userId })
			end).Name = "Visit"
		end
	end
	button(w, Text.get("gallery.close"), 684, LIGHT, function() end).Name = "Close"
	w.Parent = gui
	window = w
end

-- The pictures, from the server. (They can come before the room does.)
function Gallery.set(data: any)
	waiting = data
	hangAll()
end

function Gallery.setRoom(id: string, grid: any, items: { any })
	room += 1
	close()
	folder:ClearAllChildren()
	spots, shown = {}, {}
	if id ~= "venue:gallery" then
		waiting = nil
		return
	end
	for _, item in ipairs(items) do
		if item.type == "gframe" then
			table.insert(spots, { id = item.id, at = Mini.frame(grid, item) })
		end
	end
	-- (in the order they were hung: first place first)
	table.sort(spots, function(a, b)
		return a.id < b.id
	end)
	hangAll()
end

function Gallery.init(sendFn: (string, any?) -> ())
	send = sendFn
end

return Gallery
