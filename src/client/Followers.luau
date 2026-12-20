--!strict
-- The critters that walk behind everybody in the room. Each player carries an
-- attribute that says who comes along (server/Critters); every screen walks
-- them along the same way their person took, so they never cross furniture.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rarity = require(Shared.Rarity)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Rules = require(Shared.Critters)
local World3D = require(Shared.World3D)
local Critter = require(script.Parent.Critter)
local Feel = require(script.Parent.Feel)

local Followers = {}
Followers.send = (function() end) :: (string, any?) -> ()

local GAP = 3.8 -- studs between one and the next
local FAR = 130
local BIG = 1.3 -- our camera is far away, so they are a little larger than life

type Pet = { body: any, pos: Vector3, facing: number, label: TextLabel, slot: number, scale: number }
type Herd = { words: string, pets: { Pet }, trail: { Vector3 }, room: Folder }
local herds: { [Player]: Herd } = {}
local state: RoomRules.State? = nil
local labels = true

local folder = Instance.new("Folder")
folder.Name = "HabloxCritters"
folder.Parent = Workspace
local tags = Instance.new("ScreenGui") -- their names
tags.Name = "HabloxCritterNames"
tags.ResetOnSpawn = false
tags.IgnoreGuiInset = true
tags.DisplayOrder = -4
tags.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function tag(body: any): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AnchorPoint = Vector2.new(0.5, 1)
	t.Size = UDim2.fromOffset(240, 16)
	t.Font = Enum.Font.Arcade
	t.TextSize = 13
	t.Text = Rules.title(body.code)
	t.TextColor3 = if body.coat then Color3.fromHex(string.format("%06x", Rules.COAT[body.coat].color)) else Rarity.TIER[body.kind.tier].color
	t.Visible = false
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Color = Color3.fromRGB(29, 20, 36)
	edge.Parent = t
	t.Parent = tags
	return t
end

local function clear(player: Player)
	local herd = herds[player]
	if herd then
		for _, pet in ipairs(herd.pets) do
			pet.label:Destroy()
		end
		herd.room:Destroy()
		herds[player] = nil
	end
end

local function rebuild(player: Player)
	local words = player:GetAttribute("Critters")
	if type(words) ~= "string" then
		clear(player)
		return
	end
	local old = herds[player]
	if old and old.words == words then
		return
	end
	local trail = if old then old.trail else {}
	local places = if old then old.pets else {}
	local room = Instance.new("Folder")
	room.Name = player.Name
	local pets = {}
	for entry in string.gmatch(words, "[^,]+") do
		local code, stage = string.match(entry, "^([%a~]+):(%d)$")
		local scale = Rules.SCALE[tonumber(stage) or 1]
		if code and scale and Rules.parse(code) and #pets < Rules.FOLLOW[2] then
			scale *= if string.find(code, "drake") then BIG * 1.12 else BIG
			local body = Critter.new(code, scale, room, true)
			local before = places[#pets + 1]
			table.insert(pets, { body = body, pos = if before then before.pos else Vector3.new(0, -1e4, 0), facing = if before then before.facing else 0, label = tag(body), slot = #pets + 1, scale = scale })
		end
	end
	if old then
		for _, pet in ipairs(old.pets) do
			pet.label:Destroy()
		end
		old.room:Destroy()
	end
	herds[player] = { words = words, pets = pets, trail = trail, room = room }
	room.Parent = folder
end

local function added(player: Player)
	player:GetAttributeChangedSignal("Critters"):Connect(function()
		rebuild(player)
	end)
	rebuild(player)
end
Players.PlayerAdded:Connect(added)
for _, player in ipairs(Players:GetPlayers()) do
	added(player)
end
Players.PlayerRemoving:Connect(clear)

-- A new room: everybody starts beside their person again.
function Followers.setRoom(new: RoomRules.State)
	state = new
	for _, herd in pairs(herds) do
		table.clear(herd.trail)
	end
end

function Followers.setLabels(on: boolean)
	labels = on
end

local function floorAt(pos: Vector3): number?
	local grid = state and state.grid
	if not grid then
		return nil
	end
	local O, T = World3D.originOf(grid), World3D.TILE
	local x, y = math.floor((pos.X - O.X) / T), math.floor((pos.Z - O.Z) / T)
	return if RoomGrid.exists(grid, x, y) then World3D.tileTop(grid, x, y) else nil
end

-- Free tiles round somebody who just came in, one for each critter.
local function beside(pos: Vector3, slot: number): Vector3
	local here = state
	if here then
		local O, T = World3D.originOf(here.grid), World3D.TILE
		local x, y = math.floor((pos.X - O.X) / T), math.floor((pos.Z - O.Z) / T)
		local found = 0
		for _, d in ipairs({ { 0, 1 }, { 1, 0 }, { 0, -1 }, { -1, 0 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 0, 2 }, { 2, 0 } }) do
			if RoomRules.isWalkable(here, x + d[1], y + d[2]) then
				found += 1
				if found == slot then
					return World3D.tileCenter(here.grid, x + d[1], y + d[2])
				end
			end
		end
	end
	return pos
end

-- The point `back` studs along the way somebody came.
local function along(trail: { Vector3 }, back: number): Vector3?
	for i = #trail, 2, -1 do
		local a, b = trail[i], trail[i - 1]
		local d = (a - b).Magnitude
		if back <= d then
			return a:Lerp(b, back / math.max(d, 1e-3))
		end
		back -= d
	end
	return nil
end

local flat = Vector3.new(1, 0, 1)
RunService.RenderStepped:Connect(function(dt)
	local me = Players.LocalPlayer.Character
	local mine = me and me:FindFirstChild("HumanoidRootPart")
	local camera = Workspace.CurrentCamera
	if not mine or not mine:IsA("BasePart") or not camera then
		return
	end
	local t = os.clock()
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for player, herd in pairs(herds) do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local near = root ~= nil and (root :: BasePart).Position.Y > -5000 and ((root :: BasePart).Position - mine.Position).Magnitude < FAR and math.abs((root :: BasePart).Position.Y - mine.Position.Y) < 25
		if (herd.room.Parent == folder) ~= near then
			herd.room.Parent = if near then folder else nil :: any
			table.clear(herd.trail)
			for _, pet in ipairs(herd.pets) do
				pet.label.Visible = false
			end
		end
		if near then
			local at = (root :: BasePart).Position
			local trail = herd.trail
			local last = trail[#trail]
			if last and ((last - at) * flat).Magnitude > 14 then
				table.clear(trail) -- (a new place, not a walk)
				last = nil :: any
			end
			if not last then
				for _, pet in ipairs(herd.pets) do
					pet.pos = beside(at, pet.slot)
				end
				table.insert(trail, at)
			elseif ((last - at) * flat).Magnitude > 0.35 then
				table.insert(trail, at)
				if #trail > 70 then
					table.remove(trail, 1)
				end
			end
			for _, pet in ipairs(herd.pets) do
				if pet.pos.Y < -5000 then
					pet.pos = beside(at, pet.slot)
				end
				local goal = along(trail, GAP * pet.slot)
				if goal then
					goal += Vector3.new(0.99, 0, -0.99) * (if pet.slot % 2 == 1 then 1.1 else -1.1) -- (a step aside, so nobody hides it)
				end
				local way = if goal then (goal - pet.pos) * flat else Vector3.zero
				local far = way.Magnitude
				local speed = if far > 0.15 then math.min(far * 5, 8 + far * 4) else 0
				if speed > 0 then
					pet.pos += way.Unit * math.min(far, speed * dt)
					local want = math.atan2(-way.Z, way.X)
					pet.facing += ((want - pet.facing + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 12)
				else
					-- Standing still it looks our way, a little to the side.
					local to = camera.CFrame.Position - pet.pos
					pet.facing += ((math.atan2(-to.Z, to.X) + 0.4 - pet.facing + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 4)
				end
				local floor = floorAt(pet.pos) or (at.Y - 3)
				local y = pet.pos.Y + (floor - pet.pos.Y) * math.min(1, dt * 14)
				if math.abs(floor - y) > 6 then
					y = floor
				end
				pet.pos = Vector3.new(pet.pos.X, y, pet.pos.Z)
				pet.body.floor = floor
				-- One critter wears its name; a whole parade only when pressed.
				local named = labels and (#herd.pets == 1 or t - pet.body.trickAt < 3)
				if named then
					local kind = pet.body.kind
					local high = if kind.id == "disco" then 5.4 elseif kind.move == "fly" then 5 else 4
					local spot, seen = camera:WorldToViewportPoint(pet.pos + Vector3.new(0, high * pet.scale, 0))
					named = seen
					pet.label.Position = UDim2.fromOffset(spot.X, spot.Y)
				end
				pet.label.Visible = named
				pet.body:pose(CFrame.new(pet.pos) * CFrame.Angles(0, pet.facing, 0), t, math.clamp(speed / 6, 0, 1), dt, parts, places)
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

-- Somebody's critter does its trick.
function Followers.trick(userId: number, slot: number)
	local player = Players:GetPlayerByUserId(userId)
	local herd = player and herds[player]
	local pet = herd and herd.pets[slot]
	if pet and os.clock() - pet.body.trickAt > Critter.TRICK then
		pet.body:trick()
		if herd.room.Parent then
			Feel.play("place")
		end
	end
end

-- Was one pressed at this point of the screen?
function Followers.press(point: Vector2): boolean
	local camera = Workspace.CurrentCamera
	if not camera then
		return false
	end
	local ray = camera:ViewportPointToRay(point.X, point.Y)
	local best, bestAt, whose = nil :: Pet?, math.huge, nil :: Player?
	for player, herd in pairs(herds) do
		if herd.room.Parent then
			for _, pet in ipairs(herd.pets) do
				local middle = pet.pos + Vector3.new(0, (if pet.body.kind.move == "fly" then 2.6 else 1.6) * pet.scale, 0)
				local along = (middle - ray.Origin):Dot(ray.Direction)
				local miss = (ray.Origin + ray.Direction * along - middle).Magnitude
				if along > 0 and miss < 1.45 * pet.scale and along < bestAt then
					best, bestAt, whose = pet, along, player
				end
			end
		end
	end
	if best and whose then
		Followers.trick(whose.UserId, best.slot)
		Followers.send("critterTap", { userId = whose.UserId, slot = best.slot })
		return true
	end
	return false
end

return Followers
