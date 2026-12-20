-- What lies beyond the rooftop: the city at night, with lit windows, a moon
-- and now and then some fireworks. And a look through the telescope.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local World3D = require(Shared.World3D)
local Weather = require(Shared.Weather)
local Falling = require(script.Parent.Falling)

local Skyline = {}

local HAZE = Color3.fromRGB(34, 36, 66) -- the sky at the edge of town
local STREET = 52 -- studs down to the street
local BLOCK = 27 -- from one building to the next
local REACH = 6 -- buildings each way
-- The buildings (tools/blender/city_set4.py): how tall and how wide (from the
-- middle) they were drawn, and how big they look from up here.
local KINDS: { [string]: any } = {
	nyBlockA = { high = 56, half = 20, scale = 0.58, tank = true },
	nyBlockB = { high = 48, half = 21, scale = 0.56, tank = true },
	nyDecoA = { high = 147, half = 21, scale = 0.46, crown = Color3.fromRGB(128, 136, 148) },
	nyDecoB = { high = 119, half = 21, scale = 0.5, crown = Color3.fromRGB(168, 130, 66) },
	nyDecoC = { high = 115, half = 20, scale = 0.5, crown = Color3.fromRGB(66, 112, 98) },
	nyGlassA = { high = 150, half = 18, scale = 0.44, glass = true },
	nyGlassB = { high = 190, half = 8, scale = 0.46, glass = true },
}
local LOW = { "nyBlockA", "nyBlockB" }
local TALL = { "nyDecoA", "nyDecoB", "nyDecoC", "nyGlassA", "nyDecoA", "nyGlassB" }
local BRICK = { Color3.fromRGB(104, 52, 44), Color3.fromRGB(88, 48, 42), Color3.fromRGB(116, 76, 56), Color3.fromRGB(80, 56, 50), Color3.fromRGB(122, 64, 48) }
local ROOFS = { Color3.fromRGB(84, 76, 84), Color3.fromRGB(100, 88, 84), Color3.fromRGB(122, 122, 134), Color3.fromRGB(92, 66, 62), Color3.fromRGB(74, 72, 88) }
local LIME = { Color3.fromRGB(124, 110, 92), Color3.fromRGB(108, 98, 90), Color3.fromRGB(132, 120, 106) }
-- (soft, so the roof stays the brightest thing on the screen)
local LIT = { Color3.fromRGB(172, 128, 66), Color3.fromRGB(164, 108, 58), Color3.fromRGB(164, 140, 100), Color3.fromRGB(104, 124, 150) }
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

local function piece(name: string, at: CFrame, scale: Vector3, color: Color3, glows: boolean?): BasePart?
	local models = ReplicatedStorage:FindFirstChild("CityModels")
	local source = models and models:FindFirstChild(name)
	if not (source and source:IsA("MeshPart")) then
		return nil
	end
	local p = source:Clone()
	p.Size *= scale
	p.PivotOffset = p.PivotOffset.Rotation + p.PivotOffset.Position * scale
	p.Color = color
	p.Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p:PivotTo(at)
	p.Parent = folder
	return p
end

-- One building; `deep` (0 to 1) is how far off it stands in the night air.
local function tower(name: string, at: CFrame, tall: number, deep: number, random: Random)
	local kind = KINDS[name]
	local size = Vector3.new(1, tall, 1) * kind.scale
	local function far(color: Color3): Color3
		return color:Lerp(HAZE, deep * 0.6)
	end
	local wall = if kind.crown then LIME[random:NextInteger(1, #LIME)] elseif kind.glass then Color3.fromRGB(46, 58, 78) else BRICK[random:NextInteger(1, #BRICK)]
	piece(name .. "Body", at, size, far(wall))
	piece(name .. "Dark", at, size, far(Color3.fromRGB(42, 40, 50)))
	piece(name .. "Trim", at, size, far(if kind.glass then Color3.fromRGB(86, 98, 116) else Color3.fromRGB(148, 134, 114)))
	piece(name .. "Glass", at, size, far(Color3.fromRGB(26, 30, 50)))
	piece(name .. "Crown", at, size, far(kind.crown or wall))
	piece(name .. "Glow", at, size, Color3.fromRGB(196, 146, 76), true)
	local lit = LIT[random:NextInteger(1, #LIT)]
	piece(name .. "Lit", at, size, lit:Lerp(HAZE, deep * 0.35), true)
	if kind.tank then
		-- The roof: tar or silver paint, with everything that stands on one.
		local up = kind.high * kind.scale * tall
		local wide, long = (if name == "nyBlockB" then 32 else 40) * kind.scale, kind.half * 2 * kind.scale
		local tar = Instance.new("Part")
		tar.Name = "Roof"
		quiet(tar)
		tar.Size = Vector3.new(wide - 0.4, 0.4, long - 0.4)
		tar.CFrame = at * CFrame.new(0, up + 0.1, 0)
		tar.Color = far(ROOFS[random:NextInteger(1, #ROOFS)])
		tar.Material = Enum.Material.SmoothPlastic
		tar.Parent = folder
		local s1, s2 = if random:NextNumber() < 0.5 then 1 else -1, if random:NextNumber() < 0.5 then 1 else -1
		local function spot(a: number, b: number): CFrame
			return at * CFrame.new(a * wide / 2, up + 0.3, b * long / 2) * CFrame.Angles(0, random:NextInteger(0, 3) * math.pi / 2, 0)
		end
		local small = Vector3.one * 0.6
		local stairs = spot(0.4 * s1, 0.45 * s2)
		piece("stairHouse", stairs, small, far(wall:Lerp(Color3.fromRGB(148, 134, 114), 0.3)))
		piece("stairHouseDark", stairs, small, far(Color3.fromRGB(42, 40, 50)))
		local grey = far(Color3.fromRGB(128, 130, 142))
		piece("acBody", spot(-0.45 * s1, 0.5 * s2), small, grey)
		piece("roofVent", spot(0.1 * s1, -0.1 * s2), small, grey)
		piece("roofVent", spot(0.5 * s1, -0.3 * s2), small, grey)
		if random:NextNumber() < 0.5 then
			local tank = spot(-0.4 * s1, -0.42 * s2)
			piece("tankWood", tank, small, far(Color3.fromRGB(122, 80, 52)))
			piece("tankIron", tank, small, far(Color3.fromRGB(34, 34, 42)))
			piece("tankRoof", tank, small, far(Color3.fromRGB(78, 64, 62)))
		elseif random:NextNumber() < 0.5 then
			-- Somebody's roof garden.
			for k = 0, 2 do
				local tree = spot(-0.5 * s1 + k * 0.28 * s1, -0.55 * s2)
				piece("treeTrunk", tree, Vector3.one * 0.36, far(Color3.fromRGB(90, 62, 44)))
				piece("treeLeaves", tree, Vector3.one * 0.36, far(Color3.fromRGB(58, 110, 66)))
			end
		else
			piece("chimney", spot(-0.5 * s1, -0.5 * s2), small, far(wall))
		end
	end
end

local function build(grid: any, mine: number)
	local T = World3D.TILE
	local O = World3D.originOf(grid)
	local w, d = grid.width * T, grid.depth * T
	middle = O + Vector3.new(w / 2, 0, d / 2)
	local random = Random.new(7)
	-- Our own hotel, under our feet.
	local brick = Instance.new("Part")
	brick.Name = "Hotel"
	quiet(brick)
	brick.Size = Vector3.new(w - 1, STREET - 1.9, d - 1)
	brick.Position = middle - Vector3.new(0, 1.9 + brick.Size.Y / 2, 0)
	brick.Color, brick.Material = Color3.fromRGB(132, 62, 48), Enum.Material.Brick
	brick.Parent = folder
	for i, side in ipairs({ Vector3.xAxis, Vector3.zAxis, -Vector3.xAxis, -Vector3.zAxis }) do
		local out, long = if i % 2 == 1 then w / 2 - 0.5 else d / 2 - 0.5, if i % 2 == 1 then d - 1 else w - 1
		local n = math.max(1, math.floor(long / 15 + 0.5))
		for k = 1, n do
			local turned = CFrame.Angles(0, math.atan2(-side.Z, side.X), 0)
			local at = CFrame.new(middle - Vector3.new(0, STREET, 0)) * turned * CFrame.new(out, 0, (k - 0.5) * long / n - long / 2)
			local size = Vector3.new(0.6, (STREET - 1.9) / 96, long / n / 28)
			piece("nyFlatsGlass", at, size, Color3.fromRGB(30, 32, 50))
			piece("nyFlatsLit", at, size, LIT[(k + i) % 3 + 1], true)
			piece("nyFlatsFrame", at, size, Color3.fromRGB(176, 160, 136))
			piece("nyFlatsTrim", at, size, Color3.fromRGB(186, 168, 140))
		end
	end
	-- The streets: dark, with a warm glow of cars and shops.
	local ground = Instance.new("Part")
	ground.Name = "Street"
	quiet(ground)
	ground.Size = Vector3.new(900, 1, 900)
	ground.Position = middle - Vector3.new(0, STREET + 0.5, 0)
	ground.Color, ground.Material = Color3.fromRGB(44, 44, 60), Enum.Material.SmoothPlastic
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
			-- Mostly brick houses; the tall ones crowd together in two places.
			local near1, near2 = math.abs(i + 4) + math.abs(j + 3), math.abs(i - 1) + math.abs(j + 5)
			local high = random:NextNumber() < (if math.min(near1, near2) <= 2 then 0.8 else 0.16)
			local name = if high then TALL[random:NextInteger(1, #TALL)] else LOW[random:NextInteger(1, #LOW)]
			local kind = KINDS[name]
			local turned = random:NextInteger(0, 3)
			local tall = if high then random:NextNumber(0.85, 1.15) else random:NextNumber(0.85, 1.5)
			local half, real = kind.half * kind.scale, kind.high * kind.scale * tall
			if gap > half + 3 then
				-- Never so high that it hides the roof from the camera.
				local most = math.min(34, (gap - half) * 0.55 - 8)
				local top = math.min(real - STREET, most)
				tower(name, CFrame.new(middle + Vector3.new(x, top - real, z)) * CFrame.Angles(0, turned * math.pi / 2, 0), tall, math.clamp(gap / 190, 0, 1), random)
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
