--!strict
-- Draws everyone's walking and sitting smoothly on this screen.
--
-- The server decides which tile each person steps to and sends every step a
-- moment early. We line the steps up and glide through them at an even pace,
-- so there is no stop on each tile, straight or diagonal.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Body = require(Shared:WaitForChild("Body"))

local Walk = {}
Walk.onStart = nil :: (() -> ())? -- called when our own avatar sets off

export type Step = {
	userId: number,
	mode: string, -- "walk", "sit", "look" (turn on the spot) or "warp"
	spot: Vector3,
	look: Vector3,
	time: number,
}
type Leg = { mode: string, spot: Vector3, look: Vector3, time: number, t: number, from: Vector3?, fromSit: number }
type Walker = {
	queue: { Leg },
	pos: Vector3,
	look: Vector3,
	goalLook: Vector3,
	sit: number, -- 0 standing, 1 sitting, in between while moving
	still: number, -- seconds since the last step
}

local walkers: { [number]: Walker } = {}

function Walk.push(step: Step)
	local w = walkers[step.userId]
	if not w or step.mode == "warp" then
		walkers[step.userId] = { queue = {}, pos = step.spot, look = step.look, goalLook = step.look, sit = 0, still = 1 }
		return
	end
	table.insert(w.queue, { mode = step.mode, spot = step.spot, look = step.look, time = math.max(step.time, 0.05), t = 0, fromSit = w.sit })
end

-- Puts someone straight where they are (when we enter a room).
function Walk.set(avatar: any)
	if avatar.spot then
		walkers[avatar.userId] = { queue = {}, pos = avatar.spot, look = avatar.look, goalLook = avatar.look, sit = if avatar.sit then 1 else 0, still = 1 }
	end
end

function Walk.remove(userId: number)
	walkers[userId] = nil
end

function Walk.clear()
	walkers = {}
end

local function smooth(a: number, b: number, t: number): number
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end

-- Moves one person along their queue by dt seconds.
local function advance(w: Walker, dt: number)
	-- If we fall behind the server, hurry up a little instead of jumping.
	local left = dt * (1 + 0.3 * math.max(0, #w.queue - 2))
	while left > 0 and w.queue[1] do
		local leg = w.queue[1]
		if not leg.from then
			leg.from = w.pos
			leg.fromSit = w.sit
		end
		local from = leg.from :: Vector3
		local used = math.min(left, leg.time - leg.t)
		leg.t += used
		left -= used
		local p = leg.t / leg.time
		if leg.mode == "walk" or leg.mode == "sit" then
			w.still = 0
			local flat = (leg.spot - from) * Vector3.new(1, 0, 1)
			local hop = leg.mode == "sit" or leg.fromSit > 0.01
			w.goalLook = if leg.mode == "sit" and p > 0.35 then leg.look elseif flat.Magnitude > 0.1 then flat.Unit else leg.look
			local rise
			if hop then
				rise = smooth(0, 0.8, p)
			elseif leg.spot.Y > from.Y then
				rise = smooth(0.15, 0.5, p) -- foot up before the edge of the step
			else
				rise = smooth(0.5, 0.85, p) -- and down after it
			end
			local y = from.Y + (leg.spot.Y - from.Y) * rise + (if hop then math.sin(p * math.pi) * 0.5 else 0)
			w.pos = Vector3.new(from.X + flat.X * p, y, from.Z + flat.Z * p)
			local sitGoal = if leg.mode == "sit" then 1 else 0
			w.sit = leg.fromSit + (sitGoal - leg.fromSit) * smooth(0.2, 0.9, p)
		else
			w.goalLook = leg.look
		end
		if leg.t >= leg.time - 1e-4 then
			w.pos = if leg.mode == "look" then w.pos else leg.spot
			table.remove(w.queue, 1)
		end
	end
end

-- Walking and sitting animations. We only play our own: Roblox shows them
-- to everyone else.
local FALLBACK = {
	walk = { R15 = "rbxassetid://507777826", R6 = "rbxassetid://180426354" },
	sit = { R15 = "rbxassetid://2506281703", R6 = "rbxassetid://178130996" },
}
local tracks: { [string]: AnimationTrack } = {}
local tracksFor: Model? = nil

local function trackNamed(character: Model, name: string): AnimationTrack?
	if tracksFor ~= character then
		tracksFor = character
		tracks = {}
	end
	if tracks[name] then
		return tracks[name]
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not humanoid or not animator then
		return nil
	end
	-- Use the walk the player picked for their avatar, if they have one.
	local animate = character:FindFirstChild("Animate")
	local group = animate and animate:FindFirstChild(name)
	local animation = group and group:FindFirstChildOfClass("Animation")
	if not animation then
		animation = Instance.new("Animation")
		animation.AnimationId = FALLBACK[name][humanoid.RigType.Name]
	end
	local track = animator:LoadAnimation(animation :: Animation)
	track.Priority = Enum.AnimationPriority.Movement
	track.Looped = true
	tracks[name] = track
	return track
end

local function animate(character: Model, name: string, on: boolean)
	local track = trackNamed(character, name)
	if track and track.IsPlaying ~= on then
		if on then
			track:Play(0.15)
		else
			track:Stop(0.2)
		end
	end
end

local wasWalking = false
RunService:BindToRenderStep("HabloxWalk", Enum.RenderPriority.Character.Value, function(dt)
	for userId, w in pairs(walkers) do
		w.still += dt
		advance(w, dt)
		local turn = w.look:Lerp(w.goalLook, 1 - math.exp(-dt * 14))
		if turn.Magnitude < 0.05 then
			turn = w.look + w.look:Cross(Vector3.yAxis) * 0.3 -- turning right round
		end
		w.look = turn.Unit
		local player = Players:GetPlayerByUserId(userId)
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if character and root and root:IsA("BasePart") then
			local stand, seated = Body.height(character, false), Body.height(character, true)
			root.CFrame = Body.frame(w.pos, w.look, stand + (seated - stand) * w.sit)
			local leg = w.queue[1]
			local walking = w.still < 0.1 and w.sit < 0.5 and not (leg and leg.mode == "sit" and leg.t / leg.time > 0.5)
			if character:GetAttribute("Walking") ~= walking then
				character:SetAttribute("Walking", walking) -- for the dust puffs
			end
			if player == Players.LocalPlayer then
				animate(character, "walk", walking)
				animate(character, "sit", w.sit >= 0.5)
				if walking and not wasWalking and Walk.onStart then
					Walk.onStart()
				end
				wasWalking = walking
			end
		end
	end
end)

return Walk
