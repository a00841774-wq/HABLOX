--!strict
-- The stay card: one stamp for every day somebody visits, and a free crate
-- at the end of each row. Days away cost nothing: the card simply waits.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Levels = require(Shared.Levels)
local Rarity = require(Shared.Rarity)
local Text = require(Shared.Text)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Glyphs = require(script.Parent.Glyphs)
local Hud = require(script.Parent.Hud)

local StayCard = {}

local PAPER, PAPER_DARK, INK = Color3.fromRGB(246, 234, 206), Color3.fromRGB(226, 208, 170), Color3.fromRGB(74, 46, 40)
local COVER, ACCENT, RED = Color3.fromRGB(44, 92, 88), Color3.fromRGB(255, 196, 61), Color3.fromRGB(206, 62, 62)
local CELL, GAP = 58, 6
local W = 7 * (CELL + GAP) + GAP + 24

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxStayCard"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 8
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local card: Frame? = nil

local function round(o: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function words(parent: Instance, text: string, size: number, color: Color3, x: number, y: number, w: number, h: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, size, color, text
	t.TextWrapped = true
	t.Parent = parent
	return t
end

function StayCard.close()
	if card then
		card:Destroy()
		card = nil
	end
end

-- days: how many days they have ever visited. monies: what today brought (nil
-- when they only want to look at the card).
function StayCard.show(days: number, monies: number?)
	StayCard.close()
	Hud.clearWindows()
	local filled = if days > 0 then (days - 1) % Levels.CARD + 1 else 0
	local rows = Levels.CARD // 7
	local grid = rows * (CELL + GAP) + GAP
	local c = Instance.new("Frame")
	c.Name = "Card"
	c.Active = true
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	c.Position = UDim2.fromScale(0.5, 0.46)
	c.Size = UDim2.fromOffset(W, grid + 148)
	c.BackgroundColor3 = COVER
	c.BorderSizePixel = 0
	round(c, 16)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.Transparency = ACCENT, 2, 0.2
	edge.Parent = c
	words(c, Text.get("stay.title"), 22, ACCENT, 12, 12, W - 24, 26)
	words(c, if monies then Text.get("stay.today", { d = days, m = monies }) else Text.get("stay.days", { d = days }), 14, PAPER, 12, 40, W - 24, 20)
	local paper = Instance.new("Frame")
	paper.Name = "Paper"
	paper.Position, paper.Size = UDim2.fromOffset(12, 66), UDim2.fromOffset(W - 24, grid)
	paper.BackgroundColor3 = PAPER
	paper.BorderSizePixel = 0
	round(paper, 10)
	paper.Parent = c
	for i = 1, Levels.CARD do
		local x, y = (i - 1) % 7, (i - 1) // 7
		local prize = i % 7 == 0
		local cell = Instance.new("Frame")
		cell.Name = "Day_" .. i
		cell.Position = UDim2.fromOffset(GAP + x * (CELL + GAP), GAP + y * (CELL + GAP))
		cell.Size = UDim2.fromOffset(CELL, CELL)
		cell.BackgroundColor3 = if prize then Color3.fromRGB(252, 220, 140) else PAPER_DARK
		cell.BorderSizePixel = 0
		round(cell, 8)
		cell.Parent = paper
		if prize then
			local art = Glyphs.make("crate_" .. Levels.WEEK_CRATE, 1)
			art.AnchorPoint = Vector2.new(0.5, 0.5)
			art.Position = UDim2.fromScale(0.5, 0.5)
			art.Parent = cell
		elseif i > filled or (i == filled and monies) then
			words(cell, tostring(i), 14, Color3.fromRGB(168, 142, 104), 0, 0, CELL, CELL)
		end
		if i <= filled then
			local stamp = Instance.new("Frame")
			stamp.Name = "Stamp"
			stamp.AnchorPoint = Vector2.new(0.5, 0.5)
			stamp.Position = UDim2.fromScale(0.5, 0.5)
			stamp.Size = UDim2.fromOffset(44, 44)
			stamp.BackgroundTransparency = 1
			stamp.Rotation = (i * 37) % 25 - 12
			round(stamp, 22)
			local ring = Instance.new("UIStroke")
			ring.Color, ring.Thickness = RED, 3
			ring.Parent = stamp
			words(stamp, "H", 24, RED, 0, 0, 44, 44)
			stamp.Parent = cell
			if i == filled and monies then
				-- Today's stamp comes down.
				local scale = Instance.new("UIScale")
				scale.Scale = 3
				scale.Parent = stamp
				stamp.Visible = false
				task.delay(0.45, function()
					if not stamp.Parent then
						return
					end
					stamp.Visible = true
					local number = cell:FindFirstChildOfClass("TextLabel")
					if number then
						number:Destroy()
					end
					TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 }):Play()
					task.wait(0.28)
					Feel.play("place")
				end)
			end
		end
	end
	local left = 7 - filled % 7
	local crate = Rarity.CRATE[Levels.WEEK_CRATE].name
	words(c, Text.get(if monies and filled % 7 == 0 then "stay.crate" elseif left == 1 then "stay.next" else "stay.left", { n = left, name = crate }), 14, ACCENT, 12, 72 + grid, W - 24, 18)
	words(c, Text.get("stay.keep"), 12, PAPER, 12, 91 + grid, W - 24, 16)
	local ok = Instance.new("TextButton")
	ok.Name = "Ok"
	ok.AnchorPoint = Vector2.new(0.5, 0)
	ok.Position, ok.Size = UDim2.new(0.5, 0, 0, 112 + grid), UDim2.fromOffset(150, 28)
	ok.BackgroundColor3 = ACCENT
	ok.BorderSizePixel = 0
	ok.Font, ok.TextSize, ok.TextColor3, ok.Text = Enum.Font.Arcade, 15, INK, Text.get("stay.ok")
	round(ok, 8)
	ok.Parent = c
	ok.Activated:Connect(function()
		Feel.play("ui")
		StayCard.close()
	end)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.8
	scale.Parent = c
	c.Parent = gui
	card = c
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

return StayCard
