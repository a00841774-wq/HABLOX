--!strict
-- The title card: shown the moment the game starts, while the hotel is
-- being built, then it lifts away like a curtain.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Text = require(Shared.Text)

local Intro = {}

local BACK = Color3.fromRGB(38, 29, 31)
local GOLD = Color3.fromRGB(255, 196, 92)
local CREAM = Color3.fromRGB(250, 240, 222)
local TIPS = 6
local SHORTEST = 2.6 -- seconds the card always stays, so it never just flashes

local gui: ScreenGui? = nil
local began = 0
local leaving = false

local function label(parent: Instance, text: string, size: number, color: Color3, y: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.new(0.5, 0, 0.5, y)
	l.Size = UDim2.fromOffset(900, size + 10)
	l.Font = Enum.Font.Arcade
	l.TextSize = size
	l.TextColor3 = color
	l.Text = text
	l.Parent = parent
	return l
end

function Intro.show()
	if gui then
		return
	end
	began = os.clock()
	local g = Instance.new("ScreenGui")
	g.Name = "HabloxIntro"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	g.DisplayOrder = 100
	gui = g
	local back = Instance.new("Frame")
	back.Name = "Back"
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = BACK
	back.BorderSizePixel = 0
	back.Parent = g
	-- A soft glow behind the name, like a lamp in a window.
	local glow = Instance.new("Frame")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0.5, -40)
	glow.Size = UDim2.new(1, 0, 0, 380)
	glow.BackgroundColor3 = Color3.fromRGB(120, 66, 40)
	glow.BackgroundTransparency = 0.5
	glow.BorderSizePixel = 0
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
	fade.Parent = glow
	glow.Parent = back
	local shadow = label(back, Text.get("intro.title"), 120, Color3.fromRGB(20, 12, 12), -36)
	shadow.Position = UDim2.new(0.5, 6, 0.5, -30)
	local title = label(back, Text.get("intro.title"), 120, GOLD, -36)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.7
	scale.Parent = title
	TweenService:Create(scale, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local beta = label(back, Text.get("intro.beta"), 22, BACK, -110)
	beta.Size = UDim2.fromOffset(86, 30)
	beta.Position = UDim2.new(0.5, 232, 0.5, -98)
	beta.BackgroundTransparency = 0
	beta.BackgroundColor3 = Color3.fromRGB(246, 108, 196)
	beta.Rotation = 8
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 8)
	round.Parent = beta
	label(back, Text.get("intro.line"), 24, CREAM, 54)
	-- A row of lit windows under the words: the hotel at night.
	for i = -5, 5 do
		local window = Instance.new("Frame")
		window.AnchorPoint = Vector2.new(0.5, 0.5)
		window.Position = UDim2.new(0.5, i * 34, 0.5, 92)
		window.Size = UDim2.fromOffset(14, 18)
		window.BorderSizePixel = 0
		window.BackgroundColor3 = if (i * 7) % 3 == 0 then Color3.fromRGB(90, 70, 70) else GOLD
		window.BackgroundTransparency = if (i * 7) % 3 == 0 then 0.3 else 0.1
		window.Parent = back
	end
	local wait = label(back, Text.get("intro.wait"), 18, Color3.fromRGB(190, 176, 170), 140)
	local tip = label(back, Text.get("intro.tip." .. Random.new():NextInteger(1, TIPS)), 16, GOLD, 0)
	tip.AnchorPoint = Vector2.new(0.5, 1)
	tip.Position = UDim2.new(0.5, 0, 1, -40)
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- "Getting your key ready" with dots that come and go.
	task.spawn(function()
		local n = 0
		while g.Parent and not leaving do
			n = n % 3 + 1
			wait.Text = Text.get("intro.wait") .. string.rep(".", n) .. string.rep(" ", 3 - n)
			task.wait(0.35)
		end
	end)
end

-- The hotel is ready: the card lifts away.
function Intro.done()
	local g = gui
	if not g or leaving then
		return
	end
	leaving = true
	task.delay(math.max(0, SHORTEST - (os.clock() - began)), function()
		local back = g:FindFirstChild("Back") :: Frame
		local info = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(back, info, { Position = UDim2.fromScale(0, -1.05) }):Play()
		task.wait(0.75)
		g:Destroy()
	end)
end

return Intro
