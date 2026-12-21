-- The arcade's three games, played on the screen of a machine:
--   Tower     stop each swinging floor on top of the last one
--   Beat      hit the arrows when they cross the line, in time with a song
--   Bag Dash  grab the suitcases, leave the cats
-- The server pays (server/Arcade). Also the score board on the wall.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Games = require(Shared.Games)
local Looks = require(Shared.Looks)
local Meshes = require(Shared.Meshes)
local Text = require(Shared.Text)
local World3D = require(Shared.World3D)
local Feel = require(script.Parent.Feel)
local Music = require(script.Parent.Music)

local Arcade = {}

local rgb = Color3.fromRGB
local DARK, INK, LIGHT, GOLD = rgb(22, 18, 34), rgb(12, 12, 26), rgb(240, 232, 214), rgb(255, 196, 61)
local HOT, ICE, RED, LIME = rgb(255, 79, 168), rgb(70, 220, 255), rgb(226, 78, 66), rgb(140, 230, 110)
local CASE = { tower = rgb(47, 184, 168), beat = rgb(96, 70, 190), bags = rgb(210, 70, 60) }
local W, H = 400, 400 -- the screen of a machine

local player = Players.LocalPlayer
local send: (string, any?) -> () = function() end
local callbacks: { [string]: any } = {}

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxArcade"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Enabled = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local function round(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function box(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, z: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.ZIndex = z or 1
	f.Parent = parent
	return f
end

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?, z: number?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = align or Enum.TextXAlignment.Center
	t.TextWrapped = true
	t.Text = text
	t.ZIndex = z or 1
	t.Parent = parent
	return t
end

local function button(parent: Instance, name: string, text: string, x: number, y: number, w: number, h: number, color: Color3, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.BorderSizePixel = 0
	b.BackgroundColor3 = color
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.Font = Enum.Font.Arcade
	b.TextSize = 18
	b.TextColor3 = DARK
	b.Text = text
	b.ZIndex = 30
	round(b, 9)
	b.Activated:Connect(onClick)
	b.Parent = parent
	return b
end

-- The machine: coloured case, dark screen, score on top.
local case = box(gui, 0, 0, W + 48, H + 132, CASE.tower)
case.Name = "Case"
case.Active = true
case.AnchorPoint = Vector2.new(0.5, 0.5)
case.Position = UDim2.fromScale(0.5, 0.5)
round(case, 22)
local caseEdge = Instance.new("UIStroke")
caseEdge.Color, caseEdge.Thickness = GOLD, 4
caseEdge.Parent = case
local scale = Instance.new("UIScale")
scale.Parent = case
local title = label(case, "", 24, 12, 240, 34, 26, LIGHT, Enum.TextXAlignment.Left)
local scoreText = label(case, "0", W - 106, 12, 130, 34, 28, rgb(255, 240, 180), Enum.TextXAlignment.Right)
local screen = box(case, 24, 52, W, H, INK)
screen.Name = "Screen"
screen.ClipsDescendants = true
local world = box(screen, 0, 0, W, H, INK)
world.BackgroundTransparency = 1
world.Name = "World"
local cover = box(screen, 0, 0, W, H, INK, 20) -- the title and result card
cover.Name = "Cover"
cover.BackgroundTransparency = 0.25
for y = 0, H - 1, 4 do
	local line = box(screen, 0, y, W, 1, Color3.new(), 25)
	line.BackgroundTransparency = 0.82
end
local foot = label(case, "", 24, H + 64, W - 120, 48, 15, LIGHT, Enum.TextXAlignment.Left)

-- The game that is on: step(dt) every frame, press(what) for a key or tap.
type Run = { step: (number) -> (), press: ((string) -> ())?, stop: (() -> ())? }
local current: any = nil
local run: Run? = nil
local score = 0
local clock = 0

local function setScore(n: number)
	score = n
	scoreText.Text = tostring(n)
end

local function clearWorld()
	world:ClearAllChildren()
	world.Position = UDim2.fromOffset(0, 0)
end

local function floatText(text: string, x: number, y: number, color: Color3, parent: Instance?)
	local t = label(parent or world, text, x - 60, y - 14, 120, 28, 24, color, nil, 12)
	TweenService:Create(t, TweenInfo.new(0.6), { Position = UDim2.fromOffset(x - 60, y - 58), TextTransparency = 1 }):Play()
	task.delay(0.6, function()
		t:Destroy()
	end)
end

local showCard: (result: any?) -> ()

local function over()
	local ended = run
	run = nil
	if ended and ended.stop then
		ended.stop()
	end
	callbacks.onPlaying(nil)
	-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
	send("arcadeDone", { score = score })
	task.delay(0.9, function()
		if not run and gui.Enabled then
			showCard({ score = score })
		end
	end)
end

----------------------------------------------------------------------------
-- Tower
----------------------------------------------------------------------------

local FLOOR_H = 28
local FLOOR_COLORS = { rgb(236, 120, 86), rgb(244, 178, 74), rgb(98, 190, 170), rgb(110, 150, 230), rgb(196, 110, 200) }

local function towerFloor(x: number, w: number, level: number, lit: boolean): Frame
	local f = box(world, x, H - 46 - (level + 1) * FLOOR_H, w, FLOOR_H - 2, FLOOR_COLORS[level % #FLOOR_COLORS + 1], 3)
	box(f, 0, 0, 0, 4, LIGHT, 4).Size = UDim2.new(1, 0, 0, 4)
	for k = 0, math.floor((w - 24) / 22) do
		box(f, 8 + k * 22, 10, 10, 11, if lit and (k * 7 + level * 5) % 3 ~= 0 then rgb(255, 226, 130) else rgb(70, 58, 84), 4)
	end
	return f
end

local function startTower(): Run
	for i = 1, 46 do -- stars, further up there are more of them
		local s = box(world, math.random(0, W), H - math.random(120, 1900), 3, 3, LIGHT)
		s.BackgroundTransparency = math.random() * 0.6
	end
	box(world, -20, H - 46, W + 40, 60, rgb(58, 48, 72), 2)
	for i = 0, 8 do -- the city behind it
		local tall = 40 + (i * 53) % 90
		box(world, i * 48 - 10, H - 46 - tall, 40, tall, rgb(34, 30, 62))
	end
	local x, w, level = W / 2 - 80, 160, 0
	towerFloor(x, w, 0, true)
	local at, side, combo = 0, 1, 0
	local moving = towerFloor(0, w, 1, false)
	local function speed(): number
		return math.min(150 + level * 9, 420)
	end
	local function lift()
		TweenService:Create(world, TweenInfo.new(0.25), { Position = UDim2.fromOffset(0, math.max(0, (level - 5) * FLOOR_H)) }):Play()
	end
	local function fall(from: number, wide: number, on: number)
		local bit = towerFloor(from, wide, on, false)
		TweenService:Create(bit, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = bit.Position + UDim2.fromOffset(if from < x then -40 else 40, 420), Rotation = if from < x then -50 else 50, BackgroundTransparency = 0.6 }):Play()
		task.delay(0.7, function()
			bit:Destroy()
		end)
	end
	return {
		step = function(dt)
			at += side * speed() * dt
			if at + w > W + 30 then
				side = -1
			elseif at < -30 then
				side = 1
			end
			moving.Position = UDim2.fromOffset(at, moving.Position.Y.Offset)
		end,
		press = function()
			local off = at - x
			moving:Destroy()
			if math.abs(off) >= w then
				fall(at, w, level + 1)
				Feel.play("pickup", nil, 0.6)
				over()
				return
			end
			level += 1
			if math.abs(off) <= 6 then
				combo += 1
				Feel.play("ui", nil, 1 + math.min(combo, 8) * 0.12)
				floatText(if combo > 1 then Text.get("game.perfectN", { n = combo }) else Text.get("game.perfect"), x + w / 2, H - 46 - (level + 1) * FLOOR_H, GOLD)
				if combo >= 3 and w < 160 then
					local more = math.min(12, 160 - w) -- three in a row win some width back
					x, w = x - more / 2, w + more
				end
			else
				combo = 0
				Feel.play("place", nil, 1 + level * 0.01)
				if off > 0 then
					fall(x + w, off, level)
					x, w = x + off, w - off
				else
					fall(x + off, -off, level)
					w += off
				end
			end
			local f = towerFloor(x, w, level, true)
			f.BackgroundColor3 = Color3.new(1, 1, 1)
			TweenService:Create(f, TweenInfo.new(0.25), { BackgroundColor3 = FLOOR_COLORS[level % #FLOOR_COLORS + 1] }):Play()
			setScore(level)
			lift()
			side = if level % 2 == 0 then 1 else -1
			at = if side == 1 then -30 else W + 30 - w
			moving = towerFloor(at, w, level + 1, false)
		end,
	}
end

----------------------------------------------------------------------------
-- Beat
----------------------------------------------------------------------------

local BEAT_SONGS = { "groove", "eiffel", "housemix", "playful", "stab" }
local BEAT_KEYS: { [Enum.KeyCode]: number } = {
	[Enum.KeyCode.Left] = 1, [Enum.KeyCode.Down] = 2, [Enum.KeyCode.Up] = 3, [Enum.KeyCode.Right] = 4,
	[Enum.KeyCode.A] = 1, [Enum.KeyCode.S] = 2, [Enum.KeyCode.W] = 3, [Enum.KeyCode.D] = 4,
}
local LANE_COLORS = { HOT, ICE, GOLD, LIME }
local TURN = { 180, 90, 270, 0 }
local LANE, LINE, AHEAD = 88, 330, 1.5 -- lane width, the line's height, seconds a note falls
local BEAT_TIME = 40

-- An arrow made of two blocks and a diamond tip.
local function arrow(parent: Instance, lane: number, color: Color3, z: number): Frame
	local f = box(parent, 0, 0, 56, 56, color, z)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundTransparency = 1
	f.Rotation = TURN[lane]
	box(f, 6, 21, 26, 14, color, z)
	for k = 0, 6 do
		box(f, 28 + k * 4, 6 + k * 3.4, 4, 44 - k * 6.8, color, z)
	end
	return f
end

local function startBeat(): Run
	local id = BEAT_SONGS[math.random(#BEAT_SONGS)]
	local song = Looks.song(id) :: any
	local beat = Looks.BEATS[id]
	local per = 60 / beat[1]
	local left = (W - LANE * 4) / 2
	local targets = {}
	for lane = 1, 4 do
		local strip = box(world, left + (lane - 1) * LANE + 2, 0, LANE - 4, H, LANE_COLORS[lane])
		strip.BackgroundTransparency = 0.9
		local t = arrow(world, lane, rgb(90, 84, 120), 2)
		t.Position = UDim2.fromOffset(left + (lane - 0.5) * LANE, LINE)
		targets[lane] = t
	end
	local comboText = label(world, "", 0, 150, W, 60, 40, LIGHT, nil, 6)
	-- The steps: one on most beats, some halves, hardly ever the same lane twice.
	local first = math.ceil(8 / per) -- (beats into the song, past the intro)
	local from = beat[2] + first * per - 2.4
	local notes: { any } = {}
	local last = 0
	local function add(at: number)
		local lane = math.random(4)
		if lane == last then
			lane = lane % 4 + 1
		end
		last = lane
		table.insert(notes, { at = beat[2] + at * per, lane = lane })
	end
	for k = 0, math.floor((BEAT_TIME - 4) / per) do
		local hard = k / ((BEAT_TIME - 4) / per)
		if k % 4 == 0 or math.random() < 0.6 + 0.35 * hard then
			add(first + k)
		end
		if k > 12 and math.random() < 0.28 * hard then
			add(first + k + 0.5)
		end
	end
	local sound = Instance.new("Sound")
	sound.Name = "HabloxBeat"
	sound.SoundId = song.asset
	sound.Volume = song.volume
	sound.TimePosition = from
	sound.Parent = game:GetService("SoundService")
	Music.hush(true)
	sound:Play()
	sound.TimePosition = from
	local t, points, combo = from, 0, 0
	local drawn: { [any]: Frame } = {}
	local judge = label(world, "", 0, 196, W, 34, 22, GOLD, nil, 6)
	local function say(text: string, color: Color3)
		judge.Text, judge.TextColor3 = text, color
		judge.TextTransparency = 0
		TweenService:Create(judge, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		comboText.Text = if combo >= 4 then tostring(combo) else ""
	end
	local function drop(note: any)
		note.gone = true
		if drawn[note] then
			drawn[note]:Destroy()
			drawn[note] = nil
		end
	end
	return {
		step = function(dt)
			t += dt
			if sound.IsPlaying and sound.IsLoaded then
				-- Follow the song itself; small steps, so the arrows never jump.
				local off = sound.TimePosition - t
				t += if math.abs(off) > 0.25 then off else off * 0.15
			elseif not sound.IsLoaded then
				t = from
			end
			local open = 0
			for _, note in ipairs(notes) do
				if not note.gone then
					open += 1
					local away = note.at - t
					if away < -0.16 then
						drop(note)
						combo = 0
						say(Text.get("game.miss"), RED)
					elseif away < AHEAD then
						local a = drawn[note]
						if not a then
							a = arrow(world, note.lane, LANE_COLORS[note.lane], 4)
							drawn[note] = a
						end
						a.Position = UDim2.fromOffset(left + (note.lane - 0.5) * LANE, LINE - away / AHEAD * (LINE + 40))
					end
				end
			end
			if open == 0 then
				over()
			end
		end,
		press = function(what)
			local lane = tonumber(what)
			if not lane then
				return
			end
			local target = targets[lane]
			target.Size = UDim2.fromOffset(64, 64)
			TweenService:Create(target, TweenInfo.new(0.15), { Size = UDim2.fromOffset(56, 56) }):Play()
			local best, near = nil, 0.16
			for _, note in ipairs(notes) do
				local away = math.abs(note.at - t)
				if not note.gone and note.lane == lane and away < near then
					best, near = note, away
				end
			end
			if not best then
				return
			end
			drop(best)
			combo += 1
			local great = near < 0.075
			points += if great then 1 else 0.6
			say(Text.get(if great then "game.perfect" else "game.good"), if great then GOLD else ICE)
			local flash = box(world, left + (lane - 1) * LANE + 2, LINE - 34, LANE - 4, 68, LANE_COLORS[lane], 3)
			round(flash, 12)
			flash.BackgroundTransparency = 0.3
			TweenService:Create(flash, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
			task.delay(0.25, function()
				flash:Destroy()
			end)
			setScore(math.floor(points / #notes * 100 + 0.5))
		end,
		stop = function()
			TweenService:Create(sound, TweenInfo.new(0.5), { Volume = 0 }):Play()
			task.delay(0.6, function()
				sound:Destroy()
				Music.hush(false)
			end)
		end,
	}
end

----------------------------------------------------------------------------
-- Bag Dash
----------------------------------------------------------------------------

local BAG_TIME = 30
local BAG_COLORS = { rgb(47, 184, 168), rgb(160, 104, 62), rgb(110, 150, 230), rgb(196, 110, 200) }
local CAT_COLORS = { rgb(250, 170, 96), rgb(236, 236, 240), rgb(130, 126, 150) }

local function picture(parent: Instance, kind: string): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient, view.LightColor, view.LightDirection = rgb(170, 166, 176), rgb(170, 160, 150), Vector3.new(-1, -1, -0.4)
	local function part(mesh: string, color: Color3)
		local p = Meshes.place(view, mesh, CFrame.new())
		if p then
			p.Color, p.Material = color, Enum.Material.SmoothPlastic
		end
	end
	if kind == "cat" then
		part("vcatBody", CAT_COLORS[math.random(#CAT_COLORS)])
		part("vcatFace", rgb(30, 26, 34))
	else
		part("vbagCase", if kind == "gold" then rgb(255, 200, 50) else BAG_COLORS[math.random(#BAG_COLORS)])
		part("vbagTrim", if kind == "gold" then rgb(255, 250, 220) else rgb(92, 58, 40))
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	camera.CFrame = CFrame.lookAt(Vector3.new(6, 2, 2.2), Vector3.new(0, 0.02, 0))
	camera.Parent = view
	view.CurrentCamera = camera
	view.ZIndex = 4
	view.Parent = parent
	return view
end

local function startBags(): Run
	local COLS, ROWS, CW, RH = 4, 3, 96, 112
	local holes: { any } = {}
	box(world, 0, 0, W, H, rgb(64, 40, 58))
	for r = 1, ROWS do
		for c = 1, COLS do
			local x, y = 8 + (c - 1) * CW, 46 + (r - 1) * RH
			local pit = box(world, x + 8, y + RH - 34, CW - 16, 26, rgb(24, 16, 26), 2)
			round(pit, 13)
			local window = box(world, x, y - 8, CW, RH - 12, Color3.new(), 3)
			window.BackgroundTransparency = 1
			window.ClipsDescendants = true
			window.Name = "Hole" .. (#holes + 1)
			table.insert(holes, { window = window, x = x + CW / 2, y = y + RH / 2 })
		end
	end
	local bar = box(world, 12, 14, W - 24, 12, rgb(30, 20, 34), 3)
	round(bar, 6)
	local fill = box(bar, 0, 0, 0, 12, GOLD, 4)
	round(fill, 6)
	local left, nextPop = BAG_TIME, 0.4
	local function pop()
		local free = {}
		for _, hole in ipairs(holes) do
			if not hole.thing then
				table.insert(free, hole)
			end
		end
		if #free == 0 then
			return
		end
		local hole = free[math.random(#free)]
		local dice = math.random()
		local kind = if dice < 0.1 then "gold" elseif dice < 0.28 then "cat" else "bag"
		local b = Instance.new("TextButton")
		b.Name = kind
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Size = UDim2.fromScale(1, 1)
		b.Position = UDim2.fromScale(0, 1)
		b.ZIndex = 4
		picture(b, kind)
		b.Parent = hole.window
		hole.thing = b
		local function leave(fast: number)
			TweenService:Create(b, TweenInfo.new(fast, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(0, 1) }):Play()
			task.delay(fast, function()
				b:Destroy()
				hole.thing = nil
			end)
		end
		TweenService:Create(b, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0, 0) }):Play()
		local taken = false
		b.MouseButton1Down:Connect(function()
			if taken or left <= 0 then
				return
			end
			taken = true
			local worth = if kind == "gold" then 3 elseif kind == "cat" then -3 else 1
			setScore(math.max(0, score + worth))
			Feel.play(if kind == "cat" then "pickup" else "ui", nil, if kind == "gold" then 1.6 elseif kind == "cat" then 0.6 else 1 + math.random() * 0.2)
			floatText(if kind == "cat" then Text.get("game.meow") else "+" .. worth, hole.x, hole.y, if kind == "cat" then RED elseif kind == "gold" then GOLD else LIGHT)
			leave(0.1)
		end)
		local stay = 1.25 - 0.55 * (1 - left / BAG_TIME)
		task.delay(stay, function()
			if not taken and b.Parent then
				taken = true
				leave(0.14)
			end
		end)
	end
	return {
		step = function(dt)
			left -= dt
			fill.Size = UDim2.new(math.max(0, left) / BAG_TIME, 0, 1, 0)
			nextPop -= dt
			if nextPop <= 0 then
				nextPop = 0.62 - 0.32 * (1 - left / BAG_TIME)
				pop()
			end
			if left <= 0 then
				over()
			end
		end,
	}
end

----------------------------------------------------------------------------
-- The cards before and after a game
----------------------------------------------------------------------------

local START = { tower = startTower, beat = startBeat, bags = startBags }

local function begin()
	Feel.play("toggle")
	cover.Visible = false
	clearWorld()
	setScore(0)
	clock = 0
	-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
	send("arcadeStart", { game = current.game })
	callbacks.onPlaying(current.game)
	run = START[current.game]()
end

local function list(parent: Instance, top: { any }, x: number, y: number, w: number, size: number, rows: number)
	for i = 1, rows do
		local entry = top[i]
		local color = if i == 1 then GOLD elseif entry then LIGHT else rgb(120, 112, 140)
		local line = label(parent, i .. ". " .. (if entry then entry.name else "---"), x, y + (i - 1) * (size + 8), w - 110, size + 6, size, color, Enum.TextXAlignment.Left, 21)
		line.TextWrapped = false
		line.TextTruncate = Enum.TextTruncate.AtEnd
		label(parent, if entry then tostring(entry.score) else "", x + w - 110, y + (i - 1) * (size + 8), 110, size + 6, size, color, Enum.TextXAlignment.Right, 21)
	end
end

showCard = function(result: any?)
	cover:ClearAllChildren()
	cover.Visible = true
	if result then
		label(cover, Text.get(if result.isBest then "game.best" else "game.over"), 0, 26, W, 40, 30, if result.isBest then GOLD else LIGHT, nil, 21)
		label(cover, tostring(result.score), 0, 66, W, 60, 54, rgb(255, 240, 180), nil, 21)
		label(cover, if not result.pay then "" elseif result.pay > 0 then Text.get("game.pay", { n = result.pay }) elseif current.left <= 0 then Text.get("game.noPay") else Text.get("game.tryMore"), 20, 124, W - 40, 26, 16, LIME, nil, 21)
	else
		label(cover, Text.get("game." .. current.game), 0, 26, W, 44, 34, GOLD, nil, 21)
		label(cover, Text.get("game.help." .. current.game), 30, 74, W - 60, 72, 16, LIGHT, nil, 21)
	end
	label(cover, Text.get("game.week"), 0, 162, W, 22, 16, ICE, nil, 21)
	list(cover, current.top or {}, 70, 190, W - 140, 16, 5)
	button(cover, "Play", Text.get(if result then "game.again" else "game.play"), W / 2 - 90, 326, 180, 46, GOLD, begin)
	foot.Text = Text.get("game.foot", { best = current.best, n = math.max(0, current.left) })
end

local function close()
	local ended = run
	run = nil
	if ended then
		if ended.stop then
			ended.stop()
		end
		callbacks.onPlaying(nil)
	end
	clearWorld()
	gui.Enabled = false
	current = nil
end
Arcade.close = close

local function shrink()
	local view = Workspace.CurrentCamera.ViewportSize
	scale.Scale = math.clamp(view.Y / (H + 190), 0.55, 1.35)
end

function Arcade.open(data: any)
	close()
	current = data
	title.Text = Text.get("game." .. data.game)
	case.BackgroundColor3 = CASE[data.game]
	setScore(0)
	shrink()
	gui.Enabled = true
	showCard(nil)
end

function Arcade.result(data: any)
	if not current or current.game ~= data.game then
		return
	end
	current.best, current.left, current.top = data.best, data.left, data.top
	if data.isBest then
		Feel.play("rare", nil, 1.2)
	end
	if not run then
		task.delay(0.9, function()
			if current and current.game == data.game and not run and gui.Enabled then
				showCard(data)
			end
		end)
	end
end

function Arcade.isOpen(): boolean
	return gui.Enabled
end

button(case, "Close", Text.get("game.leave"), W - 72, H + 70, 96, 38, LIGHT, function()
	Feel.play("ui")
	close()
end)

local function press(what: string)
	if run and run.press then
		run.press(what)
	end
end

UserInputService.InputBegan:Connect(function(input)
	if not gui.Enabled then
		return
	end
	local t = input.UserInputType
	if t == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.Escape then
			close()
		elseif current.game == "beat" and BEAT_KEYS[input.KeyCode] then
			press(tostring(BEAT_KEYS[input.KeyCode]))
		elseif input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return then
			if run then
				if current.game == "tower" then
					press("go")
				end
			elseif cover.Visible then
				begin()
			end
		end
	elseif (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and run then
		local at, size = screen.AbsolutePosition, screen.AbsoluteSize
		local x, y = (input.Position.X - at.X) / size.X, (input.Position.Y - at.Y) / size.Y
		if x >= 0 and x <= 1 and y >= 0 and y <= 1.1 then
			if current.game == "tower" then
				press("go")
			elseif current.game == "beat" then
				press(tostring(math.clamp(math.floor((x * W - (W - LANE * 4) / 2) / LANE) + 1, 1, 4)))
			end
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if run then
		clock += dt
		run.step(math.min(dt, 0.1))
	end
end)

----------------------------------------------------------------------------
-- The board on the arcade's wall
----------------------------------------------------------------------------

local folder = Instance.new("Folder")
folder.Name = "HabloxScores"
folder.Parent = Workspace
local scores: any = nil
local wallScreen: Frame? = nil
local page = 1

local function paintWall()
	local wall = wallScreen
	if not wall or not scores then
		return
	end
	wall:ClearAllChildren()
	local info = Games.LIST[page]
	label(wall, Text.get("game." .. info.id), 0, 14, 720, 84, 84, GOLD)
	label(wall, Text.get("game.week"), 0, 104, 720, 44, 40, ICE)
	list(wall, scores[info.id] or {}, 40, 170, 640, 66, 4)
end

function Arcade.setRoom(grid: any, items: { any })
	close()
	folder:ClearAllChildren()
	wallScreen = nil
	for _, item in ipairs(items) do
		if item.type == "vscores" then
			local at = World3D.tileCenter(grid, item.x, item.y + 1)
			local p = Instance.new("Part")
			p.Name = "Board"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Transparency = 1
			p.Size = Vector3.new(0.05, 7.2, 10.3)
			p.Position = at + Vector3.new(-World3D.TILE / 2 + 0.64, 7.8, 0)
			local face = Instance.new("SurfaceGui")
			face.Face = Enum.NormalId.Right
			face.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			face.CanvasSize = Vector2.new(720, 503)
			face.LightInfluence = 0
			face.Brightness = 1.6
			face.Parent = p
			local f = box(face, 0, 0, 720, 503, INK)
			f.BackgroundTransparency = 1
			wallScreen = f
			p.Parent = folder
		end
	end
	paintWall()
end

function Arcade.setScores(data: any)
	scores = data
	paintWall()
end

task.spawn(function()
	while true do
		task.wait(6)
		if wallScreen then
			page = page % #Games.LIST + 1
			paintWall()
		end
	end
end)

function Arcade.init(sendFn: (string, any?) -> (), given: { [string]: any })
	send, callbacks = sendFn, given
end

return Arcade
