-- The elevator ride between floors: two brass doors close over the screen,
-- the song of the floor you are going to already thumps behind them, and the
-- doors open on it.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Looks = require(Shared.Looks)
local Text = require(Shared.Text)
local Music = require(script.Parent.Music)

local Ride = {}

local CLOSE, STAY, OPEN = 0.4, 0.9, 0.55 -- seconds
local GIVE_UP = 5 -- if the floor never comes, the doors open again anyway

local gui: ScreenGui? = nil
local left: Frame, right: Frame, dial: TextLabel
local token = 0
local riding = false
local arrived = false
local earliest = 0

local function build()
	local g = Instance.new("ScreenGui")
	g.Name = "HabloxRide"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 40
	g.Enabled = false
	local function door(name: string, anchor: number): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.Active = true -- no clicks on the room behind it
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		f.AnchorPoint = Vector2.new(anchor, 0)
		f.Size = UDim2.new(0.5, 1, 1, 0)
		local shine = Instance.new("UIGradient")
		shine.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(116, 82, 46)),
			ColorSequenceKeypoint.new(0.35, Color3.fromRGB(190, 146, 82)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(158, 116, 62)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(104, 72, 40)),
		})
		shine.Rotation = if anchor == 0 then 12 else -12
		shine.Parent = f
		-- a sunburst of thin lines from the middle of the doors
		for i = -3, 3 do
			local ray = Instance.new("Frame")
			ray.BorderSizePixel = 0
			ray.BackgroundColor3 = Color3.fromRGB(92, 62, 34)
			ray.BackgroundTransparency = 0.35
			ray.AnchorPoint = Vector2.new(0.5, 0.5)
			ray.Size = UDim2.new(2.2, 0, 0, 4)
			ray.Position = UDim2.fromScale(if anchor == 0 then 1 else 0, 0.5)
			ray.Rotation = i * 24
			ray.Parent = f
		end
		local edge = Instance.new("Frame")
		edge.BorderSizePixel = 0
		edge.BackgroundColor3 = Color3.fromRGB(56, 38, 24)
		edge.Size = UDim2.new(0, 5, 1, 0)
		edge.AnchorPoint = Vector2.new(if anchor == 0 then 1 else 0, 0)
		edge.Position = UDim2.fromScale(if anchor == 0 then 1 else 0, 0)
		edge.Parent = f
		f.ClipsDescendants = true
		f.Parent = g
		return f
	end
	left, right = door("Left", 0), door("Right", 1)
	dial = Instance.new("TextLabel")
	dial.AnchorPoint = Vector2.new(0.5, 0.5)
	dial.Position = UDim2.fromScale(0.5, 0.5)
	dial.Size = UDim2.fromOffset(360, 64)
	dial.BackgroundColor3 = Color3.fromRGB(30, 20, 18)
	dial.BorderSizePixel = 0
	dial.Font = Enum.Font.Arcade
	dial.TextSize = 28
	dial.TextColor3 = Color3.fromRGB(255, 196, 92)
	dial.ZIndex = 5
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = dial
	local ring = Instance.new("UIStroke")
	ring.Color = Color3.fromRGB(224, 176, 66)
	ring.Thickness = 4
	ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ring.Parent = dial
	dial.Parent = g
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = g
end

local function slide(open: boolean, seconds: number)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, if open then Enum.EasingDirection.In else Enum.EasingDirection.Out)
	TweenService:Create(left, info, { Position = UDim2.fromScale(if open then -0.52 else 0, 0) }):Play()
	TweenService:Create(right, info, { Position = UDim2.fromScale(if open then 1.52 else 1, 0) }):Play()
end

local function openDoors(mine: number)
	dial.Visible = false
	slide(true, OPEN)
	Music.muffle(0, OPEN + 0.3)
	task.delay(OPEN + 0.05, function()
		if token == mine then
			riding = false
			if gui then
				gui.Enabled = false
			end
		end
	end)
end

-- Rides to a floor: `go` asks the server for it once the doors are shut.
-- song, since = what plays there (nil = quiet).
function Ride.to(name: string, song: string?, since: number?, go: () -> ())
	if riding then
		return
	end
	if not gui then
		build()
	end
	riding, arrived = true, false
	token += 1
	local mine = token
	left.Position, right.Position = UDim2.fromScale(-0.52, 0), UDim2.fromScale(1.52, 0)
	dial.Text = name
	dial.Visible = false
	;(gui :: ScreenGui).Enabled = true
	slide(false, CLOSE)
	task.delay(CLOSE, function()
		dial.Visible = true
		Music.muffle(1, 0)
		if song then
			Music.setHere(false)
			Music.setRoom(Looks.track(song, since, workspace:GetServerTimeNow()))
		end
		earliest = os.clock() + STAY
		go()
		local deadline = os.clock() + GIVE_UP
		while (not arrived or os.clock() < earliest) and os.clock() < deadline do
			task.wait(0.05)
		end
		openDoors(mine)
	end)
end

-- The new floor is here: the doors may open.
function Ride.arrived()
	arrived = true
end

function Ride.name(floor: any): string
	return if type(floor) == "string" then Text.get("room." .. floor) elseif floor == 0 then Text.get("room.lobby") else Text.get("room.hall", { n = floor })
end

return Ride
