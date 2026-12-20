-- The hotel's staff: the people behind a desk, a counter or the decks. Each is
-- a character in their own uniform who idles, looks at whoever is nearest and
-- now and then does something.

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Body = require(Shared.Body)
local Meshes = require(Shared.Meshes)

local Crew = {}

type Wear = { limb: string, mesh: string, color: Color3, material: Enum.Material?, scale: number?, at: Vector3? }
type Look = {
	skin: Color3,
	top: Color3,
	legs: Color3,
	sleeves: Color3?,
	sit: boolean?,
	loop: number?, -- what they do all the time (nil = stand and breathe)
	plays: boolean?, -- their hands move over a keyboard (client/Alive)
	wear: { Wear },
	between: { string }, -- what they do now and then, while somebody is there
}

local rgb = Color3.fromRGB
local GOLD = rgb(224, 176, 66)
local LOOKS: { [string]: Look } = {
	concierge = {
		skin = rgb(234, 184, 146), top = rgb(176, 48, 58), legs = rgb(46, 48, 78),
		wear = {}, between = { "point", "point", "laugh" },
	},
	vdj = {
		skin = rgb(150, 98, 70), top = rgb(255, 196, 61), legs = rgb(64, 58, 96), sleeves = rgb(250, 246, 236), loop = 507776043,
		wear = {
			{ limb = "Head", mesh = "npcPhonesBand", color = rgb(30, 28, 36) },
			{ limb = "Head", mesh = "npcPhonesCups", color = rgb(255, 79, 168), material = Enum.Material.Neon },
			{ limb = "Head", mesh = "npcShades", color = rgb(18, 18, 24) },
		},
		between = { "cheer", "point" },
	},
	vserver = {
		skin = rgb(234, 184, 146), top = rgb(250, 246, 236), legs = rgb(46, 48, 78),
		wear = {
			{ limb = "UpperTorso", mesh = "npcApron", color = rgb(63, 184, 173), material = Enum.Material.Fabric },
			{ limb = "UpperTorso", mesh = "npcBow", color = rgb(210, 70, 60), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcDinerHat", color = rgb(255, 250, 240), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcDinerBand", color = rgb(210, 70, 60), material = Enum.Material.Fabric },
		},
		between = { "wave", "laugh" },
	},
	vkeeper = {
		skin = rgb(204, 146, 108), top = rgb(70, 200, 220), legs = rgb(46, 48, 78),
		wear = { { limb = "Head", mesh = "npcCap", color = rgb(255, 79, 168), material = Enum.Material.Fabric } },
		between = { "wave", "cheer", "laugh" },
	},
	gserver = {
		skin = rgb(204, 146, 108), top = rgb(250, 246, 236), legs = rgb(92, 122, 170),
		wear = {
			{ limb = "UpperTorso", mesh = "npcApron", color = rgb(90, 166, 83), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcStraw", color = rgb(240, 208, 130), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcStrawBand", color = rgb(255, 95, 138), material = Enum.Material.Fabric },
		},
		between = { "wave", "laugh" },
	},
	csnackman = {
		skin = rgb(150, 98, 70), top = rgb(250, 246, 236), legs = rgb(46, 48, 78),
		wear = {
			{ limb = "UpperTorso", mesh = "npcApron", color = rgb(210, 52, 74), material = Enum.Material.Fabric },
			{ limb = "UpperTorso", mesh = "npcBow", color = rgb(30, 28, 36), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcDinerHat", color = rgb(210, 52, 74), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcDinerBand", color = rgb(255, 250, 240), material = Enum.Material.Fabric },
		},
		between = { "wave", "cheer" },
	},
	gguide = {
		skin = rgb(234, 184, 146), top = rgb(46, 48, 78), legs = rgb(46, 48, 78),
		wear = {
			{ limb = "UpperTorso", mesh = "npcBow", color = rgb(224, 176, 66), material = Enum.Material.Fabric },
			{ limb = "Head", mesh = "npcCap", color = rgb(46, 48, 78), material = Enum.Material.Fabric },
		},
		between = { "point", "point", "wave" },
	},
	vpianist = {
		skin = rgb(120, 78, 56), top = rgb(58, 86, 140), legs = rgb(46, 48, 78), sleeves = rgb(250, 246, 236), sit = true, plays = true,
		wear = {
			{ limb = "UpperTorso", mesh = "npcBow", color = rgb(210, 70, 60), material = Enum.Material.Fabric },
		},
		between = {},
	},
}

local MOVES = { wave = 507770239, cheer = 507770677, point = 507770453, laugh = 507770818 }

function Crew.has(kind: string): boolean
	return LOOKS[kind] ~= nil
end

-- The concierge's pillbox hat and buttons, from before the Blender uniforms.
local function bellhop(rig: Model)
	local function wear(onto: string, size: Vector3, offset: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?)
		local limb = rig:FindFirstChild(onto)
		if limb and limb:IsA("BasePart") then
			local p = Instance.new("Part")
			p.Name = "Uniform"
			p.CanCollide, p.CanTouch, p.Massless = false, false, true
			p.Size, p.Color, p.Material = size, color, material or Enum.Material.Fabric
			p.Shape = shape or Enum.PartType.Block
			local weld = Instance.new("Weld") -- (follows the limb when the body is moved into place)
			weld.Part0, weld.Part1, weld.C0 = limb, p, offset
			weld.Parent = p
			p.Parent = rig
		end
	end
	local upright = CFrame.Angles(0, 0, math.pi / 2)
	wear("Head", Vector3.new(0.5, 1.05, 1.05), CFrame.new(0, 0.75, 0) * upright, LOOKS.concierge.top, nil, Enum.PartType.Cylinder)
	wear("Head", Vector3.new(0.12, 1.1, 1.1), CFrame.new(0, 0.52, 0) * upright, GOLD, Enum.Material.Metal, Enum.PartType.Cylinder)
	for _, x in ipairs({ -0.35, 0.35 }) do
		for _, y in ipairs({ -0.35, 0.05, 0.45 }) do
			wear("UpperTorso", Vector3.new(0.16, 0.16, 0.16), CFrame.new(x, y, -0.52), GOLD, Enum.Material.Metal, Enum.PartType.Ball)
		end
	end
end

-- Blender clothes: each mesh is drawn around the middle of its limb, facing +x.
local function dress(rig: Model, list: { Wear })
	for _, w in ipairs(list) do
		local limb = rig:FindFirstChild(w.limb)
		if limb and limb:IsA("BasePart") then
			local p = Meshes.place(rig, w.mesh, CFrame.new(), if w.scale then Vector3.one * w.scale else nil)
			if p then
				p.Name = "Uniform"
				p.Anchored, p.CanCollide, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
				p.Color, p.Material = w.color, w.material or Enum.Material.SmoothPlastic
				local weld = Instance.new("Weld")
				weld.Part0, weld.Part1 = limb, p
				weld.C0 = CFrame.new(w.at or Vector3.zero) * CFrame.Angles(0, math.pi / 2, 0)
				weld.C1 = p.PivotOffset
				weld.Parent = p
			end
		end
	end
end

-- Puts somebody on a spot. Returns a function that makes them do something
-- ("wave", "cheer", "point", "laugh"), or nil if they could not be made.
function Crew.add(model: Model, itemId: number, kind: string, spot: Vector3, facing: Vector3, watched: () -> boolean): ((name: string) -> ())?
	local look = LOOKS[kind]
	if not look then
		return nil
	end
	local description = Instance.new("HumanoidDescription")
	description.HeadColor = look.skin
	description.LeftArmColor, description.RightArmColor = look.sleeves or look.top, look.sleeves or look.top
	description.TorsoColor, description.LeftLegColor, description.RightLegColor = look.top, look.legs, look.legs
	local ok, rig = pcall(function()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model.Parent then
		return nil
	end
	rig.Name = if kind == "concierge" then "Concierge" else "Crew"
	rig:SetAttribute("ItemId", itemId)
	local humanoid = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	if kind == "concierge" then
		bellhop(rig)
	end
	dress(rig, look.wear)
	root.CFrame = Body.frame(spot, facing, Body.height(rig, look.sit == true))
	if look.plays then
		rig:AddTag("HabloxPlays")
	end
	rig.Parent = model
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local idle = Instance.new("Animation")
	idle.AnimationId = "rbxassetid://" .. (if look.sit then 2506281703 else look.loop or 507766388)
	pcall(function()
		local track = animator:LoadAnimation(idle)
		track.Looped = true
		track:Play()
	end)
	local moves = {}
	for name, id in pairs(MOVES) do
		local animation = Instance.new("Animation")
		animation.AnimationId = "rbxassetid://" .. id
		pcall(function()
			local track = animator:LoadAnimation(animation)
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = false
			moves[name] = track
		end)
	end
	-- Their head follows whoever is nearest, so guests feel seen.
	-- (new bodies hold the head with an AnimationConstraint between two
	-- attachments, older ones with a Motor6D; turn whichever is there)
	local neck = rig:FindFirstChild("Neck", true)
	local joint: Instance? = nil
	if neck and neck:IsA("Motor6D") then
		joint = neck
	elseif neck and neck:IsA("AnimationConstraint") then
		joint = neck.Attachment0
	end
	if joint then
		local rest: CFrame = if joint:IsA("Motor6D") then joint.C0 else (joint :: Attachment).CFrame
		task.spawn(function()
			local turn, nod = 0, 0
			while rig.Parent do
				local best, bestFar = nil, 90
				for _, player in ipairs(Players:GetPlayers()) do
					local character = player.Character
					local body = character and character:FindFirstChild("HumanoidRootPart")
					if body and body:IsA("BasePart") then
						local far = (body.Position - root.Position).Magnitude
						if far < bestFar then
							best, bestFar = body, far
						end
					end
				end
				local wantTurn, wantNod = 0, 0
				if best then
					local to = root.CFrame:PointToObjectSpace(best.Position)
					wantTurn = math.clamp(math.atan2(-to.X, -to.Z), -1.1, 1.1)
					wantNod = math.clamp(-0.02 * (bestFar - 12), -0.2, 0.12)
				end
				if math.abs(wantTurn - turn) > 0.01 or math.abs(wantNod - nod) > 0.01 then
					turn += (wantTurn - turn) * 0.3
					nod += (wantNod - nod) * 0.3
					local now = rest * CFrame.Angles(nod, turn, 0)
					if joint:IsA("Motor6D") then
						joint.C0 = now
					else
						(joint :: Attachment).CFrame = now
					end
				end
				task.wait(0.1)
			end
		end)
	end
	local last = 0
	local function does(name: string)
		local track = moves[name]
		if track and rig.Parent and os.clock() - last > 4 then
			last = os.clock()
			track:Play(0.2)
			task.delay(2.2, function()
				track:Stop(0.3)
			end)
		end
	end
	-- Between guests nobody stands frozen: now and then they point, wave or
	-- share a laugh, while somebody is there to see it.
	if #look.between > 0 then
		task.spawn(function()
			local random = Random.new()
			while rig.Parent do
				task.wait(random:NextNumber(16, 30))
				if rig.Parent and watched() then
					does(look.between[random:NextInteger(1, #look.between)])
				end
			end
		end)
	end
	return does
end

return Crew
