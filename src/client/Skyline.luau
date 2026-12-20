-- What lies beyond the rooftop: the city at night, with lit windows, a moon
-- and now and then some fireworks. And a look through the telescope.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local World3D = require(Shared.World3D)
local Weather = require(Shared.Weather)
local Falling = require(script.Parent.Falling)

local Skyline = {}

local HAZE = Color3.fromRGB(46, 38, 84) -- the sky at the edge of town
local STREET = 52 -- studs down to the street
local BLOCK = 27 -- from one building to the next
local REACH = 6 -- buildings each way
local KINDS = { { name = "A", high = 68, half = 8 }, { name = "B", high = 52, half = 10 }, { name = "C", high = 40, half = 9 }, { name = "D", high = 74, half = 5 } }
local WALLS = { Color3.fromRGB(58, 62, 106), Color3.fromRGB(74, 58, 104), Color3.fromRGB(52, 72, 110), Color3.fromRGB(86, 62, 98), Color3.fromRGB(64, 54, 92) }
-- (soft, so the roof stays the brightest thing on the screen)
local LIT = { Color3.fromRGB(196, 150, 78), Color3.fromRGB(186, 124, 66), Color3.fromRGB(188, 164, 120), Color3.fromRGB(96, 140, 176) }
local LOOK_TIME = 14
local SHOW_EVERY, SHOW_LASTS = 120, 16 -- fireworks, by the server's clock

local player = Players.LocalPlayer
local folder = Instance.new("Folder")
folder.Name = "HabloxSkyline"
folder.Parent = Workspace

local SKY = Color3.fromRGB(88, 116, 128) -- daylight round the garden cafe
local on, day = false, false
local room = 0
local middle = Vector3.zero
local bursts: { ParticleEmitter } = {}
local looking: number? = nil -- when we put an eye to the telescope
local scope: ScreenGui? = nil

local function quiet(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
end

local function tower(kind: any, at: CFrame, scale: Vector3, wall: Color3, lit: Color3)
	local body = Meshes.place(folder, "sTower" .. kind.name, at, scale)
	local windows = Meshes.place(folder, "sTower" .. kind.name .. "Lit", at, scale)
	if body and windows then
		quiet(body)
		quiet(windows)
		body.Color, body.Material = wall, Enum.Material.SmoothPlastic
		windows.Color, windows.Material = lit, Enum.Material.Neon
	end
end

local function build(grid: any, mine: number)
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local w, d = grid.width * T, grid.depth * T
	middle = O + Vector3.new(w / 2, 0, d / 2)
	local random = Random.new(7)
	-- Our own hotel, under our feet.
	local across, along = 5, 3
	for i = 0, across - 1 do
		for j = 0, along - 1 do
			local scale = Vector3.new(w / across / 12, 1, d / along / 20)
			tower(KINDS[2], CFrame.new(O.X + (i + 0.5) * w / across, O.Y - 1.9 - 52, O.Z + (j + 0.5) * d / along), scale, Color3.fromRGB(140, 78, 64), LIT[1])
		end
	end
	-- The streets: dark, with a warm glow of cars and shops.
	local ground = Instance.new("Part")
	ground.Name = "Street"
	quiet(ground)
	ground.Size = Vector3.new(900, 1, 900)
	ground.Position = middle - Vector3.new(0, STREET + 0.5, 0)
	ground.Color, ground.Material = Color3.fromRGB(58, 46, 84), Enum.Material.SmoothPlastic
	ground.Parent = folder
	for i = -REACH, REACH do
		if i % 2 == 0 then
			for _, turned in ipairs({ false, true }) do
				for lane = -1, 1, 2 do
					local line = Instance.new("Part")
					line.Name = "Cars"
					quiet(line)
					line.Size = if turned then Vector3.new(700, 0.1, 0.5) else Vector3.new(0.5, 0.1, 700)
					local off = (i + 0.5) * BLOCK + lane * 1.2
					line.Position = middle + Vector3.new(if turned then 0 else off, -STREET + 0.1, if turned then off else 0)
					line.Color = if lane > 0 then Color3.fromRGB(255, 206, 130) else Color3.fromRGB(255, 96, 80)
					line.Material = Enum.Material.Neon
					line.Parent = folder
				end
			end
		end
	end
	for i = -REACH, REACH do
		for j = -REACH, REACH do
			local x, z = i * BLOCK, j * BLOCK
			-- How far this one stands from the edge of our roof.
			local gap = math.max(math.abs(x) - w / 2, math.abs(z) - d / 2)
			local kind = KINDS[random:NextInteger(1, #KINDS)]
			local wall, lit = WALLS[random:NextInteger(1, #WALLS)], LIT[random:NextInteger(1, #LIT)]
			local turned = random:NextInteger(0, 3)
			local tall = random:NextNumber(0.75, 1.15)
			if gap > kind.half + 4 then
				-- Never so high that it hides the roof from the camera.
				local most = math.min(34, (gap - kind.half) * 0.55 - 6)
				local top = math.min(kind.high * tall - STREET, most)
				tower(kind, CFrame.new(middle + Vector3.new(x, top - kind.high * tall, z)) * CFrame.Angles(0, turned * math.pi / 2, 0), Vector3.new(1, tall, 1), wall, lit)
			end
		end
		task.wait()
		if room ~= mine then
			return
		end
	end
	-- Moon and stars, for the telescope.
	local moonAt = middle + Vector3.new(-420, 105, -130)
	local moon = Meshes.place(folder, "cPosterMoon", CFrame.new(), Vector3.one * 30)
	if moon then
		quiet(moon)
		moon.PivotOffset = CFrame.new()
		moon.CFrame = CFrame.lookAt(moonAt, middle) * CFrame.Angles(0, math.pi / 2, 0)
		moon.Color, moon.Material = Color3.fromRGB(255, 244, 206), Enum.Material.Neon
	end
	-- Somebody is sitting up there.
	local cat = Meshes.place(folder, "cPosterCat", CFrame.new(), Vector3.one * 9)
	if cat then
		quiet(cat)
		cat.PivotOffset = CFrame.new()
		local face = CFrame.lookAt(moonAt, middle)
		cat.CFrame = (face + face.LookVector * 24 - Vector3.new(0, 3, 0)) * CFrame.Angles(0, math.pi / 2, 0)
		cat.Color, cat.Material = Color3.fromRGB(40, 32, 66), Enum.Material.SmoothPlastic
	end
	for _ = 1, 90 do
		local a, up = random:NextNumber(math.rad(130), math.rad(260)), random:NextNumber(0.1, 0.55)
		local star = Meshes.place(folder, "vbeatArrowsA", CFrame.new()) or Instance.new("Part")
		star.Name = "Star"
		quiet(star)
		star.PivotOffset = CFrame.new()
		star.Size = Vector3.one * random:NextNumber(0.7, 1.9)
		star.Position = middle + Vector3.new(math.cos(a) * 440, up * 440, math.sin(a) * 440)
		star.Color, star.Material = Color3.fromRGB(255, 250, 236), Enum.Material.Neon
		star.Parent = folder
	end
	-- Fireworks go up from four places behind the first houses.
	for i, at in ipairs({ Vector3.new(-78, 14, -30), Vector3.new(-40, 18, -84), Vector3.new(30, 12, -88), Vector3.new(-90, 10, 40), Vector3.new(84, 6, 60) }) do
		local p = Instance.new("Part")
		p.Name = "Firework"
		quiet(p)
		p.Transparency, p.Size = 1, Vector3.one
		p.Position = middle + at
		p.Parent = folder
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.LightEmission, e.LightInfluence = 1, 0
		e.Speed = NumberRange.new(13, 17)
		e.Drag = 1.6
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, -4, 0)
		e.Lifetime = NumberRange.new(1.4, 2.2)
		e.Size = NumberSequence.new(1.5, 0.2)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = p
		bursts[i] = e
	end
end

local FIRE = { Color3.fromRGB(255, 95, 150), Color3.fromRGB(255, 206, 80), Color3.fromRGB(90, 220, 255), Color3.fromRGB(160, 255, 150), Color3.fromRGB(190, 140, 255) }
task.spawn(function()
	local random = Random.new()
	while true do
		task.wait(random:NextNumber(0.5, 1.1))
		if on and #bursts > 0 and Workspace:GetServerTimeNow() % SHOW_EVERY < SHOW_LASTS then
			local e = bursts[random:NextInteger(1, #bursts)]
			local color = FIRE[random:NextInteger(1, #FIRE)]
			e.Color = ColorSequence.new(Color3.new(1, 1, 1):Lerp(color, 0.6), color)
			e:Emit(70)
		end
	end
end)

-- The colour behind everything, while we are on the roof.
function Skyline.haze(): Color3?
	if not on and not day then
		return nil
	end
	local now = Weather.now()
	local grey = math.max(now.cloud * 0.6, now.fog * 0.85)
	if on then
		return HAZE:Lerp(Color3.fromRGB(62, 62, 78), grey):Lerp(Color3.fromRGB(22, 22, 32), now.storm * 0.4)
	end
	return SKY:Lerp(Color3.fromRGB(132, 142, 148), grey):Lerp(Color3.fromRGB(52, 62, 74), now.storm * 0.5)
end

local function stopLooking()
	looking = nil
	if scope then
		scope:Destroy()
		scope = nil
	end
end

function Skyline.isLooking(): boolean
	return looking ~= nil
end

Skyline.stop = stopLooking

-- Through the telescope: along the rooftops, and up to the moon.
function Skyline.look()
	if not on or looking then
		return
	end
	looking = os.clock()
	local g = Instance.new("ScreenGui")
	g.Name = "HabloxTelescope"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 20
	local eye = Instance.new("Frame")
	eye.AnchorPoint, eye.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	eye.Size = UDim2.fromScale(0.86, 0.86)
	eye.SizeConstraint = Enum.SizeConstraint.RelativeYY
	eye.BackgroundTransparency = 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = eye
	-- Two rings: brass, and then black as wide as the screen.
	local dark = Instance.new("UIStroke")
	dark.Thickness, dark.Color = 1600, Color3.fromRGB(10, 8, 14)
	dark.Parent = eye
	local brass = eye:Clone()
	local ring = brass:FindFirstChildOfClass("UIStroke") :: UIStroke
	ring.Thickness, ring.Color = 14, Color3.fromRGB(224, 176, 66)
	brass.ZIndex = 2
	eye.Parent, brass.Parent = g, g
	local hint = Instance.new("TextButton")
	hint.AnchorPoint, hint.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -18)
	hint.Size = UDim2.fromOffset(240, 34)
	hint.BackgroundTransparency = 1
	hint.Font, hint.TextSize, hint.TextColor3 = Enum.Font.Arcade, 18, Color3.fromRGB(250, 240, 222)
	hint.ZIndex = 3
	hint.Text = Text.get("roof.back")
	hint.Parent = g
	g.Parent = player:WaitForChild("PlayerGui")
	scope = g
end

-- Where the camera should be while we look (nil = where it always is).
function Skyline.view(): (CFrame?, number)
	local since = looking
	if not since then
		return nil, 0
	end
	local t = os.clock() - since
	if t > LOOK_TIME then
		stopLooking()
		return nil, 0
	end
	local k = t / LOOK_TIME
	k = k * k * (3 - 2 * k)
	local from = middle + Vector3.new(-38, 16, 0)
	local a = math.rad(238 - 41 * k)
	local up = -0.1 + 0.33 * k * k
	return CFrame.lookAt(from, from + Vector3.new(math.cos(a), up, math.sin(a))), 34 - 18 * k
end

function Skyline.setRoom(grid: any)
	room += 1
	stopLooking()
	folder:ClearAllChildren()
	bursts = {}
	local style = Venues.STYLES[grid.style or ""]
	on = style ~= nil and style.outdoors == true
	day = grid.style == "garden"
	if on or day then
		-- Out on the roof you stand in it; the garden has its glass.
		local O = World3D.originOf(grid)
		local far = Vector3.new(grid.width * World3D.TILE, 0, grid.depth * World3D.TILE)
		local edge = Vector3.new(90, 0, 90)
		Falling.set("sky", { low = O - edge - Vector3.new(0, 24, 0), high = O + far + edge + Vector3.new(0, 56, 0), roomLow = O, roomHigh = O + far, roofed = day, loud = if day then 0.8 else 1 })
	else
		Falling.set("sky", nil)
	end
	if on then
		task.spawn(build, grid, room)
	end
end

return Skyline
