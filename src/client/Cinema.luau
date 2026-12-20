-- The cinema's show: trailers of the hotel's floors, the lounge of the week
-- and the hotel's news, one after another. Everybody in the cinema sees the
-- same thing at the same moment, because everybody goes by the server's clock.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local Mini = require(script.Parent.Mini)

local Cinema = {}

local W, H = 1220, 490 -- the screen, 50 pixels a stud
local TOP = 62 -- the curtain hangs over this much of it
local LIGHT, GOLD = Color3.fromRGB(250, 240, 222), Color3.fromRGB(255, 196, 61)
local NIGHT = Color3.fromRGB(20, 18, 34)
local GLOW = {
	dance = Color3.fromRGB(255, 120, 200), juice = Color3.fromRGB(255, 200, 130), arcade = Color3.fromRGB(110, 170, 255),
	garden = Color3.fromRGB(180, 240, 160), gallery = Color3.fromRGB(255, 170, 150), roof = Color3.fromRGB(190, 170, 255),
}
local TIPS = 4

-- One round of the show.
local PROGRAM = { { "leader", 4 }, { "trailer", 15 }, { "week", 10 }, { "trailer", 15 }, { "news", 10 } }
local ROUND = 0
for _, part in ipairs(PROGRAM) do
	ROUND += part[2] :: number
end

local trailers: { Venues.Venue } = {}
for _, venue in ipairs(Venues.LIST) do
	if venue.key ~= "cinema" then
		table.insert(trailers, venue)
	end
end

local folder = Instance.new("Folder")
folder.Name = "HabloxCinema"
folder.Parent = Workspace

local room = 0
local data: any = nil
local stage: Frame? = nil
local lamp: PointLight? = nil
local minis: { [string]: Mini.Mini | boolean } = {}
local step: ((t: number, length: number) -> ())? = nil
local nowShowing = ""

local function text(words: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = align or Enum.TextXAlignment.Center
	t.TextWrapped = true
	t.Text = words
	t.ZIndex = 4
	t.Parent = stage
	return t
end

local function box(x: number, y: number, w: number, h: number, color: Color3, see: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.BackgroundTransparency = see or 0
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.Parent = stage
	return f
end

-- Letters come up one by one, like a typewriter.
local function typed(t: TextLabel, since: number)
	t.MaxVisibleGraphemes = math.max(0, math.floor(since * 16))
end

local show: { [string]: (round: number, which: number) -> (t: number, length: number) -> () } = {}

-- 3, 2, 1, in a circle, like old film.
function show.leader()
	local paper = box(0, 0, W, H, Color3.fromRGB(232, 222, 200))
	local line = Color3.fromRGB(60, 50, 44)
	box(W / 2 - 2, 0, 4, H, line, 0.4)
	box(0, (H + TOP) / 2 - 2, W, 4, line, 0.4)
	for _, size in ipairs({ 360, 310 }) do
		local ring = box(W / 2 - size / 2, (H + TOP) / 2 - size / 2, size, size, paper.BackgroundColor3, 1)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring
		local stroke = Instance.new("UIStroke")
		stroke.Thickness, stroke.Color = 5, line
		stroke.Parent = ring
	end
	local hand = box(W / 2, (H + TOP) / 2, 5, 210, line, 0.2)
	hand.AnchorPoint = Vector2.new(0.5, 1)
	local n = text("3", W / 2 - 150, (H + TOP) / 2 - 120, 300, 240, 230, line)
	return function(t, length)
		local beat = t / length * 3
		n.Text = tostring(math.clamp(3 - math.floor(beat), 1, 3))
		-- (a frame turns round its middle, so move the middle along with it)
		local a = beat % 1 * math.pi * 2
		hand.AnchorPoint = Vector2.new(0.5, 0.5)
		hand.Position = UDim2.fromOffset(W / 2 + math.sin(a) * 88, (H + TOP) / 2 - math.cos(a) * 88)
		hand.Size = UDim2.fromOffset(5, 176)
		hand.Rotation = math.deg(a)
	end
end

-- A floor of the hotel, filmed in three shots.
function show.trailer(round, which)
	local venue = trailers[(round * 2 + which) % #trailers + 1]
	box(0, 0, W, H, NIGHT)
	local view = Instance.new("ViewportFrame")
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundColor3 = NIGHT
	view.BorderSizePixel = 0
	view.Ambient, view.LightColor = Color3.fromRGB(176, 166, 164), Color3.fromRGB(120, 112, 104)
	view.LightDirection = Vector3.new(-0.4, -1, -0.7)
	view.Parent = stage
	local camera = Instance.new("Camera")
	camera.FieldOfView = 32
	camera.Parent = view
	view.CurrentCamera = camera
	local placed = false
	local mine = room
	if minis[venue.key] == nil then
		minis[venue.key] = true -- being made
		task.spawn(function()
			local items = {}
			for _, f in ipairs(venue.furniture) do
				table.insert(items, { type = f[1], x = f[2], y = f[3], rot = f[4], state = f[5] })
			end
			local mini = Mini.build(venue.layout, items, function()
				return room == mine
			end)
			if room == mine then
				minis[venue.key] = mini or false
			end
		end)
	end
	box(0, H - 112, W, 112, Color3.new(0, 0, 0), 0.25).ZIndex = 3
	local top = text(Text.get("cinema.now"), 50, H - 104, 700, 30, 28, GOLD, Enum.TextXAlignment.Left)
	local name = text(Text.get("room." .. venue.key), 50, H - 78, 760, 64, 62, LIGHT, Enum.TextXAlignment.Left)
	local card = text(Text.get("card." .. venue.key), W - 520, H - 98, 470, 36, 28, LIGHT, Enum.TextXAlignment.Right)
	local go = text(Text.get("cinema.elevator"), W - 520, H - 58, 470, 36, 28, GOLD, Enum.TextXAlignment.Right)
	local cut = box(0, 0, W, H, Color3.new(0, 0, 0))
	cut.ZIndex = 6
	return function(t, length)
		local mini = minis[venue.key]
		if type(mini) == "table" and not placed then
			placed = true
			local copy = mini.model:Clone()
			copy.Parent = view
		end
		local shot = length / 3
		local k = math.clamp(t % shot / shot, 0, 1)
		local n = math.min(2, math.floor(t / shot))
		if type(mini) == "table" then
			local w, d = mini.width, mini.depth
			local from, to
			if n == 0 then -- past the back wall, low
				from = Vector3.new(w * (0.95 - 0.25 * k), 12, d * 0.98)
				to = Vector3.new(w * (0.62 - 0.25 * k), 3.5, d * 0.2)
			elseif n == 1 then -- along the other one
				from = Vector3.new(w * 1.02, 14, d * (0.35 + 0.35 * k))
				to = Vector3.new(w * 0.25, 3, d * (0.3 + 0.3 * k))
			else -- up and away
				local a = math.rad(38 + 16 * k)
				local far = (w + d) * (0.62 + 0.22 * k)
				to = Vector3.new(w / 2, 1, d / 2)
				from = to + Vector3.new(math.cos(a) * far, far * 0.62, math.sin(a) * far)
			end
			camera.CFrame = CFrame.lookAt(from, to)
		end
		typed(top, t - 0.6)
		typed(name, t - 1.2)
		typed(card, t - 3)
		typed(go, t - 5)
		-- Black for a moment between the shots.
		local dark = math.max(0, 1 - t % shot / 0.35, (t % shot - shot + 0.25) / 0.25)
		cut.BackgroundTransparency = 1 - math.clamp(dark, 0, 1)
	end
end

-- The race for lounge of the week.
function show.week()
	box(0, 0, W, H, Color3.fromRGB(92, 30, 46))
	for i = 0, 11 do -- sunbeams behind the cup
		local ray = box(310, 270, 46, 1300, Color3.fromRGB(255, 210, 120), 0.86)
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Rotation = i * 15
		ray.Name = "Ray"
	end
	local lead = data and data.frames and data.frames[1]
	local ranked = lead and lead.rank ~= nil
	local art = box(60, 92, 500, 350, NIGHT)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = GOLD, 8
	edge.Parent = art
	if not (lead and lead.layout) then
		text("?", 60, 92, 500, 350, 260, GOLD)
	else
		local mine = room
		task.spawn(function()
			local mini: any = minis.week
			if mini == nil then
				mini = Mini.build(lead.layout, lead.items, function()
					return room == mine
				end)
				if room == mine then
					minis.week = mini or false
				end
			end
			if mini and room == mine and art.Parent then
				Mini.view(art, mini, 500 / 350)
			end
		end)
	end
	local title = text(Text.get("cinema.week"), 600, 100, 570, 60, 50, GOLD)
	local line = text(if ranked then Text.get("cinema.lead", { name = lead.name, n = if lead.likes == 1 then Text.get("gallery.like1") else Text.get("gallery.likes", { n = lead.likes }) }) else Text.get("cinema.nobody"), 600, 180, 570, 90, 34, LIGHT)
	local days = math.max(1, math.ceil((data and data.left or 0) / 86400))
	local prize = text(if data and data.prize then Text.get(if days == 1 then "cinema.prize1" else "cinema.prize", { n = data.prize, d = days }) else "", 600, 290, 570, 70, 28, LIGHT)
	local last = text(if data and data.champion then Text.get("cinema.champion", { name = data.champion.name }) else Text.get("gallery.how"), 600, 380, 570, 60, 24, GOLD)
	local rays = {}
	for _, child in ipairs((stage :: Frame):GetChildren()) do
		if child.Name == "Ray" then
			table.insert(rays, child :: Frame)
		end
	end
	return function(t)
		for i, ray in ipairs(rays) do
			ray.Rotation = i * 15 + t * 6
		end
		typed(title, t - 0.3)
		typed(line, t - 1.4)
		typed(prize, t - 3)
		typed(last, t - 4.6)
	end
end

-- What a founder wrote, or else a tip.
function show.news(round)
	local news = data and data.news
	box(0, 0, W, H, if news then Color3.fromRGB(38, 92, 100) else Color3.fromRGB(66, 50, 112))
	for i = 0, 15 do
		box(i * 80, TOP, 40, 14, GOLD, if i % 2 == 0 then 0 else 0.4)
		box(i * 80 + 40, H - 20, 40, 14, GOLD, if i % 2 == 0 then 0 else 0.4)
	end
	local title = text(Text.get(if news then "cinema.news" else "cinema.tip"), 80, 110, W - 160, 60, 52, GOLD)
	local line = text(news or Text.get("cinema.tip" .. (round % TIPS + 1)), 120, 190, W - 240, 220, 58, LIGHT)
	return function(t)
		typed(title, t - 0.3)
		typed(line, t - 1.4)
	end
end

function Cinema.set(given: any)
	data = given
	minis.week = nil
end

function Cinema.setRoom(id: string, grid: any, items: { any })
	room += 1
	Cinema.stop()
	folder:ClearAllChildren()
	stage, lamp, step, nowShowing = nil, nil, nil, ""
	for _, mini in pairs(minis) do
		if type(mini) == "table" then
			mini.model:Destroy()
		end
	end
	minis = {}
	if id ~= "venue:cinema" then
		data = nil
		return
	end
	local lens: CFrame? = nil
	local sheet: Part? = nil
	for _, item in ipairs(items) do
		if item.type == "cscreen" then
			local face, p = Mini.sheet(folder, Mini.frame(grid, item) * CFrame.new(0.6, 7.8, 16), W / 50, H / 50, 50)
			face.Brightness = 1.4
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.new(0, 0, 0)
			f.Size = UDim2.fromScale(1, 1)
			f.ClipsDescendants = true
			f.Parent = face
			stage, sheet = f, p
			local at = Instance.new("Attachment")
			at.Position = Vector3.new(6, 0, 0)
			at.Parent = p
			local light = Instance.new("PointLight")
			light.Range, light.Brightness = 44, 0.9
			light.Parent = at
			lamp = light
		elseif item.type == "cprojector" then
			lens = Mini.frame(grid, item) * CFrame.new(4, 4.3, 2)
		end
	end
	if lens and sheet then
		-- The light of the projector, over everybody's heads.
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Parent, to.Parent = sheet, sheet
		from.WorldPosition = lens.Position
		to.Position = Vector3.new(0.3, 0, 0)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = from, to
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Width0, beam.Width1 = 0.5, 12
		beam.LightEmission, beam.LightInfluence = 1, 0
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 244, 214))
		beam.Transparency = NumberSequence.new(0.78, 0.95)
		beam.Parent = sheet
	end
end

----------------------------------------------------------------------------
-- Watching from close by: a click on the screen
----------------------------------------------------------------------------

local watching: number? = nil
local from: CFrame? = nil
local hint: ScreenGui? = nil

function Cinema.isWatching(): boolean
	return watching ~= nil
end

-- (the projector's light would lie right over the picture)
local function showBeam(on: boolean)
	local beam = folder:FindFirstChildWhichIsA("Beam", true)
	if beam then
		beam.Enabled = on
	end
end

function Cinema.stop()
	watching, from = nil, nil
	showBeam(true)
	if hint then
		hint:Destroy()
		hint = nil
	end
end

function Cinema.watch()
	if watching or not stage then
		return
	end
	watching = os.clock()
	showBeam(false)
	local g = Instance.new("ScreenGui")
	g.Name = "HabloxWatching"
	g.ResetOnSpawn = false
	local t = Instance.new("TextLabel")
	t.AnchorPoint, t.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -18)
	t.Size = UDim2.fromOffset(260, 36)
	t.BackgroundColor3, t.BackgroundTransparency = NIGHT, 0.25
	t.BorderSizePixel = 0
	t.Font, t.TextSize, t.TextColor3 = Enum.Font.Arcade, 18, LIGHT
	t.Text = Text.get("roof.back")
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = t
	t.Parent = g
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	hint = g
end

-- Where the camera should be (nil = where it always is).
function Cinema.view(now: CFrame, fov: number): (CFrame?, number)
	local sheet = folder:FindFirstChild("Sheet")
	if not watching or not sheet then
		return nil, 0
	end
	from = from or now
	local k = math.clamp((os.clock() - watching) / 1.4, 0, 1)
	k = k * k * (3 - 2 * k)
	local middle = (sheet :: BasePart).CFrame
	local seat = middle.Position + middle.RightVector * 34 + Vector3.new(0, 1.5, 0)
	local close = CFrame.lookAt(seat, middle.Position)
	return (from :: CFrame):Lerp(close, k), fov + (30 - fov) * k
end

local wait = 0
RunService.Heartbeat:Connect(function(dt)
	if not stage then
		return
	end
	wait += dt
	if wait < 1 / 30 then
		return
	end
	wait = 0
	local now = Workspace:GetServerTimeNow()
	local round = math.floor(now / ROUND)
	local t = now % ROUND
	for i, part in ipairs(PROGRAM) do
		local kind, length = part[1] :: string, part[2] :: number
		if t < length then
			local key = round .. "." .. i
			if key ~= nowShowing then
				nowShowing = key
				stage:ClearAllChildren()
				step = show[kind](round, i // 2)
				if lamp then
					local venue = trailers[(round * 2 + i // 2) % #trailers + 1]
					lamp.Color = if kind == "trailer" then GLOW[venue.key] or LIGHT elseif kind == "week" then Color3.fromRGB(255, 150, 130) elseif kind == "news" then Color3.fromRGB(170, 170, 255) else LIGHT
				end
			end
			if step then
				step(t, length)
			end
			return
		end
		t -= length
	end
end)

return Cinema
