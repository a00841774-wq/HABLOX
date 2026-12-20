-- Life in the garden cafe: butterflies between the flowers, and petals that
-- fall from the blossom tree.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local Mini = require(script.Parent.Mini)

local Nature = {}

local WINGS = { Color3.fromRGB(255, 167, 66), Color3.fromRGB(110, 190, 255), Color3.fromRGB(255, 130, 190), Color3.fromRGB(255, 226, 110), Color3.fromRGB(190, 150, 255) }
local folder = Instance.new("Folder")
folder.Name = "HabloxNature"
folder.Parent = Workspace

type Fly = { left: BasePart, right: BasePart, n: number, from: Vector3, to: Vector3, since: number, lasts: number }
local flies: { Fly } = {}
local flowers: { Vector3 } = {}
local random = Random.new()

function Nature.setRoom(id: string, grid: any, items: { any })
	folder:ClearAllChildren()
	flies, flowers = {}, {}
	if id ~= "venue:garden" then
		return
	end
	for _, item in ipairs(items) do
		local at = Mini.frame(grid, item)
		if item.type == "gbed" then
			table.insert(flowers, (at * CFrame.new(2, 3.3, 2.2)).Position)
			table.insert(flowers, (at * CFrame.new(2, 3.3, 6)).Position)
		elseif item.type == "gpond" then
			table.insert(flowers, (at * CFrame.new(4, 2, 4)).Position)
		elseif item.type == "gtree" then
			local p = Instance.new("Part")
			p.Name = "Petals"
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
			p.Size = Vector3.new(8, 0.5, 8)
			p.CFrame = at * CFrame.new(4, 8, 4)
			local e = Instance.new("ParticleEmitter")
			e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			e.Color = ColorSequence.new(Color3.fromRGB(255, 176, 206))
			e.LightEmission, e.LightInfluence = 0, 1
			e.EmissionDirection = Enum.NormalId.Bottom
			e.Rate = 5
			e.Lifetime = NumberRange.new(5, 7)
			e.Speed = NumberRange.new(1, 1.6)
			e.SpreadAngle = Vector2.new(35, 35)
			e.Acceleration = Vector3.new(0.3, 0, 0.2)
			e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
			e.Size = NumberSequence.new(0.42)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0), NumberSequenceKeypoint.new(0.85, 0), NumberSequenceKeypoint.new(1, 1) })
			e.Parent = p
			p.Parent = folder
		end
	end
	if #flowers == 0 then
		return
	end
	for n, color in ipairs(WINGS) do
		local left, right = Meshes.place(folder, "gFlyWing", CFrame.new()), Meshes.place(folder, "gFlyWing", CFrame.new())
		if left and right then
			for _, p in ipairs({ left, right }) do
				p.Name = "Wing"
				p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
				p.Color = color
			end
			local at = flowers[random:NextInteger(1, #flowers)]
			table.insert(flies, { left = left, right = right, n = n, from = at, to = at, since = os.clock(), lasts = n })
		end
	end
end

RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for _, fly in ipairs(flies) do
		local k = (t - fly.since) / fly.lasts
		if k >= 1 then
			-- A rest on the flower, then on to another one.
			fly.from = fly.to
			local rest = (fly.from - fly.to).Magnitude < 0.1 and random:NextNumber() < 0.5
			if not rest then
				fly.to = flowers[random:NextInteger(1, #flowers)] + Vector3.new(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1))
			end
			fly.since = t
			fly.lasts = math.max(2.5, (fly.to - fly.from).Magnitude / 5)
			k = 0
		end
		local way = fly.to - fly.from
		local flying = way.Magnitude > 1
		local smooth = k * k * (3 - 2 * k)
		local at = fly.from + way * smooth
		if flying then
			local lift = math.sin(k * math.pi)
			at += Vector3.new(math.sin(t * 2.3 + fly.n) * lift, 3 * lift + math.sin(t * 5 + fly.n) * 0.4 * lift, math.cos(t * 1.9 + fly.n * 2) * lift)
		end
		local yaw = if flying then math.atan2(-way.Z, way.X) else fly.n
		local body = CFrame.new(at) * CFrame.Angles(0, yaw, 0.25)
		local flap = if flying then 0.5 + 0.8 * math.sin(t * 16 + fly.n) else 0.9 + 0.35 * math.sin(t * 2 + fly.n)
		fly.left:PivotTo(body * CFrame.Angles(-flap, 0, 0))
		fly.right:PivotTo(body * CFrame.Angles(math.pi + flap, 0, 0))
	end
end)

return Nature
