--!strict
-- Hotel guests: a few made-up people who sit, walk about and dance in the
-- lobby and on the public floors, so the hotel feels lived in before friends
-- arrive. They live only on this screen, but everybody works out the same
-- people and the same walks from the hotel's clock (like the cat). There are
-- fewer of them the more real people are here, they give up their seat or
-- tile to a real person, and they say something useful when pressed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Body = require(Shared.Body)
local Furniture = require(Shared.Furniture)
local Meshes = require(Shared.Meshes)
local Pathfinder = require(Shared.Pathfinder)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Text = require(Shared.Text)
local Venues = require(Shared.Venues)
local World3D = require(Shared.World3D)
local Feel = require(script.Parent.Feel)

local Guests = {}

local TRIP = 48 -- seconds between one place and the next
local SPEED = 2.3 -- tiles a second
local HOW_MANY = { lobby = 5, dance = 4, juice = 4, arcade = 2, garden = 3, gallery = 3, cinema = 3, roof = 3 }
local TIPS = 4 -- per place, and as many that fit anywhere ("guest.any.1")
local ANIMS = { idle = 507766388, walk = 507777826, sit = 2506281703, wave = 507770239, laugh = 507770818 }
local DANCES = { 507771019, 507776043, 507777268 }

local rgb = Color3.fromRGB
local SKINS = { rgb(244, 204, 170), rgb(214, 160, 120), rgb(160, 110, 80), rgb(110, 76, 56), rgb(250, 222, 196) }
local HAIRS = { rgb(48, 34, 30), rgb(104, 64, 38), rgb(214, 170, 84), rgb(160, 160, 168), rgb(184, 66, 44), rgb(44, 78, 140) }
local TOPS = { rgb(214, 76, 76), rgb(70, 124, 206), rgb(240, 196, 72), rgb(88, 170, 112), rgb(240, 236, 226), rgb(206, 120, 182), rgb(240, 140, 64), rgb(116, 96, 176), rgb(64, 176, 176) }
local HATS = { rgb(64, 64, 76), rgb(128, 78, 48), rgb(176, 48, 58), rgb(40, 92, 112) }
local LEGS = { rgb(48, 56, 86), rgb(66, 94, 142), rgb(70, 62, 58), rgb(40, 40, 48), rgb(160, 136, 98), rgb(118, 48, 58) }

type Guest = {
	index: number,
	rig: Model,
	root: BasePart,
	head: BasePart,
	tracks: { [string]: AnimationTrack },

	playing: string,
	spots: { { any } }, -- { x, y, kind, item? }
	trip: number,
	roll: number, -- goes up when a real person took their place
	path: { { number } },
	leg: number,
	goal: { any },
	here: { number },
	pos: Vector3,
	look: Vector3,
	sit: number,
	busyUntil: number,
	tip: number,
}

local state: RoomRules.State? = nil
local place = "" -- "lobby", or the key of a public floor
local guests: { Guest } = {}
local visit = 0 -- goes up with every room, so late bodies know they are late

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function tripNow(index: number): number
	return math.floor((now() + index * 11) / TRIP) -- (not all at the same moment)
end

local function spotFor(g: Guest, trip: number): { any }
	return g.spots[Random.new(trip * 7919 + g.index * 101 + g.roll * 13):NextInteger(1, #g.spots)]
end

local function standing(x: number, y: number): Vector3
	local s = state :: RoomRules.State
	return World3D.tileCenter(s.grid, x, y) + Vector3.new(0, RoomRules.liftAt(s, x, y) * World3D.PIXEL, 0)
end

-- Where the body goes at the end of a walk, and which way it looks.
local function seatOf(goal: { any }): (Vector3, Vector3)
	local s = state :: RoomRules.State
	local item = goal[4]
	local look = World3D.seatLook(item, goal[1], goal[2])
	return World3D.seatSpot(s.grid, item.type, goal[1], goal[2], item.rot, item.z, look), look
end

local function realPersonOn(x: number, y: number): boolean
	return state ~= nil and RoomRules.avatarOn(state, x, y)
end

local function play(g: Guest, name: string)
	if g.playing == name then
		return
	end
	local before, after = g.tracks[g.playing], g.tracks[name]
	if before then
		before:Stop(0.25)
	end
	if after then
		after:Play(0.25)
	end
	g.playing = name
end

local function startTrip(g: Guest, trip: number)
	g.trip = trip
	local goal = spotFor(g, trip)
	for _ = 1, 6 do
		if not realPersonOn(goal[1], goal[2]) then
			break
		end
		g.roll += 1
		goal = spotFor(g, trip)
	end
	local steps = Pathfinder.find(state :: RoomRules.State, g.here[1], g.here[2], goal[1], goal[2])
	if not steps then
		return -- (stays where they are until the next trip)
	end
	g.goal = goal
	g.path = { { g.here[1], g.here[2] } }
	for _, step in ipairs(steps) do
		table.insert(g.path, { step[1], step[2] })
	end
	g.leg = 0
end

-- Puts hair or a hat on. City hair is drawn for a person 4.4 tall, feet at 0.
local function wear(rig: Model, head: BasePart, name: string, color: Color3, city: boolean)
	local k = head.Size.Y / 1.25
	local p: BasePart? = nil
	if city then
		local models = ReplicatedStorage:FindFirstChild("CityModels")
		local source = models and models:FindFirstChild(name)
		if source and source:IsA("MeshPart") then
			local copy = source:Clone()
			copy.Size *= 0.97 * k
			copy.PivotOffset = copy.PivotOffset.Rotation + copy.PivotOffset.Position * 0.97 * k
			copy:PivotTo(head.CFrame * CFrame.new(0, -4.87 * k, 0) * CFrame.Angles(0, math.pi / 2, 0))
			p = copy
		end
	else
		p = Meshes.place(rig, name, head.CFrame * CFrame.Angles(0, math.pi / 2, 0))
	end
	if p then
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = head, p
		weld.Parent = p
		p.Parent = rig
	end
end

local function remove(g: Guest)
	Feel.setSpeaker(-g.index, nil)
	g.rig:Destroy()
	local at = table.find(guests, g)
	if at then
		table.remove(guests, at)
	end
end

-- Makes guest number `index` (yields while Roblox builds the body).
local function add(index: number, spots: { { any } })
	local mine = visit
	local random = Random.new(index * 131 + #place * 17 + string.byte(place, 1) + math.floor(now() / 86400) * 7)
	local function pick(list: { Color3 }): Color3
		return list[random:NextInteger(1, #list)]
	end
	local skin, top, legs, hair = pick(SKINS), TOPS[(random:NextInteger(0, 2) * 3 + index) % #TOPS + 1], pick(LEGS), pick(HAIRS)
	local description = Instance.new("HumanoidDescription")
	description.HeadColor, description.TorsoColor = skin, top
	description.LeftArmColor = if random:NextNumber() < 0.65 then skin else top
	description.RightArmColor = description.LeftArmColor
	description.LeftLegColor, description.RightLegColor = legs, legs
	description.HeightScale = random:NextNumber(0.92, 1.05)
	local ok, rig = pcall(function()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if not ok or not rig then
		return
	end
	local humanoid = rig:FindFirstChildOfClass("Humanoid")
	local root, head = rig:FindFirstChild("HumanoidRootPart"), rig:FindFirstChild("Head")
	if visit ~= mine or not state or not humanoid or not (root and root:IsA("BasePart")) or not (head and head:IsA("BasePart")) then
		rig:Destroy()
		return
	end
	rig.Name = "Guest"
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false
	root.Anchored = true
	wear(rig, head, if random:NextNumber() < 0.5 then "pHairA" else "pHairB", hair, true)
	local extra = random:NextNumber()
	if extra < 0.2 then
		wear(rig, head, "npcShades", rgb(24, 24, 32), false)
	elseif extra < 0.35 then
		wear(rig, head, "pHat", pick(HATS), true)
	end
	for _, p in ipairs(rig:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false -- tiles behind stay pressable
		end
	end
	rig.Parent = Workspace
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local tracks = {}
	local function load(name: string, id: number, looped: boolean)
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://" .. id
		pcall(function()
			local track = animator:LoadAnimation(animation)
			track.Looped = looped
			track.Priority = if looped then Enum.AnimationPriority.Movement else Enum.AnimationPriority.Action
			tracks[name] = track
		end)
	end
	for name, id in pairs(ANIMS) do
		load(name, id, name ~= "wave" and name ~= "laugh")
	end
	load("dance", DANCES[index % #DANCES + 1], true)
	local g: Guest = {
		index = index, rig = rig, root = root, head = head, tracks = tracks, playing = "",
		spots = spots, trip = 0, roll = 0, path = {}, leg = 0, goal = spots[1], here = { 0, 0 },
		pos = Vector3.zero, look = Vector3.new(0, 0, 1), sit = 0, busyUntil = 0, tip = index,
	}
	-- They were already here when we came in: at the end of this trip's walk.
	local trip = tripNow(index)
	g.trip = trip
	for _ = 1, 8 do
		g.goal = spotFor(g, trip)
		if not realPersonOn(g.goal[1], g.goal[2]) then
			break
		end
		g.roll += 1
	end
	g.here = { g.goal[1], g.goal[2] }
	g.path = { g.here }
	g.pos = standing(g.here[1], g.here[2])
	g.look = Vector3.new(random:NextNumber(0.2, 1), 0, random:NextNumber(0.2, 1)).Unit
	if g.goal[3] == "sit" then
		g.pos, g.look = seatOf(g.goal)
		g.sit = 1
	end
	Feel.setSpeaker(-index, head)
	table.insert(guests, g)
end

-- How many there should be now: one fewer for every friend who comes in.
local function wanted(): number
	local real = 0
	for _ in pairs((state :: RoomRules.State).avatars) do
		real += 1
	end
	return math.max(0, ((HOW_MANY :: any)[place] or 0) - math.max(0, real - 1))
end

function Guests.hide()
	visit += 1
	state = nil
	while guests[1] do
		remove(guests[1])
	end
end

-- Fills this room with its guests (nobody in hallways and lounges).
function Guests.show(roomId: string, roomState: RoomRules.State)
	Guests.hide()
	local venue = Venues.get(roomId)
	place = if roomId == "lobby" then "lobby" elseif venue then venue.key else ""
	local most = (HOW_MANY :: any)[place]
	if not most then
		return
	end
	state = roomState
	-- Every place to be, in an order that is the same on every screen. Each
	-- guest gets their own share, so two never want the same one.
	local seats, dances, floor = {}, {}, {}
	RoomGrid.forEachTile(roomState.grid, function(x, y)
		local item = RoomRules.itemAt(roomState, x, y)
		if not RoomRules.isWalkable(roomState, x, y) or (place == "lobby" and require(Shared.Robux).inCorner(x, y)) then -- (the VIP corner is for real people)
			return
		elseif item then
			local def = Furniture.defs[item.type]
			if def and def.dance then
				table.insert(dances, { x, y, "dance" })
			elseif def and def.seat and def.use == "sit" and item.type ~= "gswing" then -- (swings are for the passport)
				table.insert(seats, { x, y, "sit", item })
			end
		elseif not RoomGrid.doorAt(roomState.grid, x, y) and RoomGrid.exists(roomState.grid, x - 2, y) and RoomGrid.exists(roomState.grid, x, y - 2) then
			table.insert(floor, { x, y, "stand" })
		end
	end)
	local mix = Random.new(#place * 31 + string.byte(place, 1))
	local shares: { { { any } } } = table.create(most)
	for i = 1, most do
		shares[i] = {}
	end
	local function deal(list: { { any } }, each: number)
		for i = #list, 2, -1 do
			local j = mix:NextInteger(1, i)
			list[i], list[j] = list[j], list[i]
		end
		for i = 1, math.min(#list, most * each) do
			table.insert(shares[(i - 1) % most + 1], list[i])
		end
	end
	deal(seats, if #dances > 0 then 1 else 4)
	deal(dances, 5)
	deal(floor, 2)
	local mine = visit
	task.spawn(function()
		for i = 1, wanted() do
			if visit ~= mine then
				return
			end
			if #shares[i] > 0 then
				add(i, shares[i])
			end
		end
		-- From here on, people come and go.
		while visit == mine do
			task.wait(5)
			if visit ~= mine or not state then
				return
			end
			local most2 = wanted()
			local have: { [number]: boolean } = {}
			for i = #guests, 1, -1 do
				if guests[i].index > most2 then
					remove(guests[i])
				else
					have[guests[i].index] = true
				end
			end
			for i = 1, most2 do
				if not have[i] and #shares[i] > 0 and visit == mine then
					add(i, shares[i])
				end
			end
		end
	end)
end

-- Was a guest pressed at this point of the screen? They wave and say a tip.
function Guests.press(point: Vector2): boolean
	local camera = Workspace.CurrentCamera
	if not camera then
		return false
	end
	local best: Guest?, bestFar = nil, math.huge
	for _, g in ipairs(guests) do
		local middle, onScreen = camera:WorldToViewportPoint(g.root.Position)
		local top = camera:WorldToViewportPoint(g.head.Position + Vector3.new(0, 0.8, 0))
		local tall = math.abs(middle.Y - top.Y)
		if onScreen and math.abs(point.X - middle.X) < tall * 0.6 and point.Y > top.Y - 2 and point.Y < middle.Y + tall and middle.Z < bestFar then
			best, bestFar = g, middle.Z
		end
	end
	if not best then
		return false
	end
	local g = best :: Guest
	g.tip += 1
	local here = g.tip % 2 == 0
	Feel.bubble(-g.index, Text.get("guest." .. (if here then place else "any") .. "." .. (g.tip // 2 % TIPS + 1)))
	Feel.play("click")
	g.busyUntil = os.clock() + 2.4
	local track = g.tracks[if g.tip % 3 == 0 then "laugh" else "wave"]
	if track then
		track:Play(0.2)
		task.delay(2.2, function()
			track:Stop(0.3)
		end)
	end
	return true
end

RunService.Heartbeat:Connect(function(dt)
	local s = state
	if not s then
		return
	end
	for _, g in ipairs(guests) do
		local arrived = g.leg >= #g.path - 1
		local busy = os.clock() < g.busyUntil
		if arrived and not busy then
			if realPersonOn(g.here[1], g.here[2]) then
				g.roll += 1
				startTrip(g, g.trip) -- a real person wants this place
			elseif tripNow(g.index) ~= g.trip then
				startTrip(g, tripNow(g.index))
			end
			arrived = g.leg >= #g.path - 1
		end
		if not arrived and not busy then
			-- Walking: up from the seat first, then along the tiles.
			g.sit = math.max(0, g.sit - dt * 4)
			g.leg = math.min(g.leg + dt * SPEED * (1 - g.sit), #g.path - 1)
			local i = math.min(math.floor(g.leg) + 1, #g.path - 1)
			local a, b = g.path[i], g.path[i + 1]
			local f = g.leg - (i - 1)
			local from, to = standing(a[1], a[2]), standing(b[1], b[2])
			-- The last step into a seat stops at its edge.
			local at = from:Lerp(to, f)
			local flat = (to - from) * Vector3.new(1, 0, 1)
			if flat.Magnitude > 0.1 then
				g.look = g.look:Lerp(flat.Unit, math.min(1, dt * 10))
			end
			g.pos = g.pos:Lerp(at, math.min(1, dt * 14))
			g.here = if f > 0.5 then { b[1], b[2] } else { a[1], a[2] }
			play(g, if g.sit > 0.5 then "sit" else "walk")
		elseif g.goal[3] == "sit" and g.here[1] == g.goal[1] and g.here[2] == g.goal[2] then
			local seat, look = seatOf(g.goal)
			g.sit = math.min(1, g.sit + dt * 4)
			g.pos = g.pos:Lerp(seat, math.min(1, dt * 10))
			g.look = g.look:Lerp(look, math.min(1, dt * 10))
			play(g, "sit")
		else
			g.pos = g.pos:Lerp(standing(g.here[1], g.here[2]), math.min(1, dt * 14))
			if busy then
				local camera = Workspace.CurrentCamera
				if camera then
					local to = (camera.CFrame.Position - g.pos) * Vector3.new(1, 0, 1)
					g.look = g.look:Lerp(to.Unit, math.min(1, dt * 6)) -- looks at who pressed them
				end
			end
			play(g, if g.goal[3] == "dance" and not busy then "dance" else "idle")
		end
		local flat = g.look * Vector3.new(1, 0, 1)
		if flat.Magnitude < 0.05 then
			flat = Vector3.new(1, 0, 0)
		end
		local stand, sat = Body.height(g.rig, false), Body.height(g.rig, true)
		g.root.CFrame = Body.frame(g.pos, flat.Unit, stand + (sat - stand) * g.sit)
	end
end)

return Guests
