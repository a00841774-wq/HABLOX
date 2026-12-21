--!strict
-- "Next up", top left: the three goals this player is closest to, each with
-- a bar. Press one to go there, press the title to fold the card away.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Sets = require(Shared.Sets)
local Text = require(Shared.Text)
local Fit = require(script.Parent.Fit)
local Hud = require(script.Parent.Hud)

local Goals = {}

local kit = (Hud :: any).kit
local GREEN = Color3.fromRGB(120, 220, 130)
local WIDTH, ROW = 236, 34

local onPress: (any) -> () = function() end
local quiet, shown, folded = true, true, false
local few = false -- a new player: only the closest one shows
local last: { any } = {}
local bars: { [string]: number } = {} -- how full each bar was, so it grows from there

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxGoals"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -1 -- under the store and the windows
Fit.attach(gui)

local card = Instance.new("Frame")
card.Name = "Card"
card.Position = UDim2.fromOffset(8, 62)
card.BackgroundColor3 = kit.PANEL
card.BackgroundTransparency = 0.15
card.BorderSizePixel = 0
card.Visible = false
kit.round(card, 12)
kit.outline(card, Color3.fromRGB(255, 226, 180), 1, 0.8)
card.Parent = gui
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local title = Instance.new("TextButton")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position, title.Size = UDim2.fromOffset(12, 4), UDim2.fromOffset(WIDTH - 24, 22)
title.Font, title.TextSize, title.TextColor3 = Enum.Font.Arcade, 14, kit.ACCENT
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = card

local function nameOf(goal: any): string
	if goal.kind == "set" then
		for _, set in ipairs(Sets.LIST) do
			if set.id == goal.id then
				return Text.get("next.set", { name = set.name })
			end
		end
	elseif goal.kind == "polish" then
		return Text.get("next.polish", { name = Furniture.defs[goal.id].name })
	end
	if goal.kind == "designer" then
		return Text.get("next.designer", { name = Text.get("designer." .. goal.id) })
	end
	return Text.get("next." .. goal.kind, { n = goal.id })
end

local function paint()
	card.Visible = shown and not quiet and #last > 0
	-- (a phone has room for the closest goal only: the menu starts under it)
	-- (and a new player gets one thing to do at a time)
	local rows = if Fit.scale() < 0.8 or few then math.min(#last, 1) else #last
	title.Text = Text.get("next.title") .. (if folded then "  +" else "")
	card.Size = UDim2.fromOffset(if folded then 110 else WIDTH, 28 + (if folded then 0 else rows * ROW + 4))
	for _, child in ipairs(card:GetChildren()) do
		if child:IsA("TextButton") and child ~= title then
			child:Destroy()
		end
	end
	if folded then
		return
	end
	for i, goal in ipairs(last) do
		if i > rows then
			break
		end
		local full = goal.n >= goal.all
		local row = Instance.new("TextButton")
		row.Name = goal.kind
		row.BackgroundColor3 = kit.TILE
		row.BackgroundTransparency = 1
		row.BorderSizePixel = 0
		row.Text = ""
		row.Position, row.Size = UDim2.fromOffset(6, 26 + (i - 1) * ROW), UDim2.fromOffset(WIDTH - 12, ROW - 2)
		kit.round(row, 7)
		row.MouseEnter:Connect(function()
			row.BackgroundTransparency = 0.3
		end)
		row.MouseLeave:Connect(function()
			row.BackgroundTransparency = 1
		end)
		local function words(text: string, color: Color3, side: Enum.TextXAlignment, x: number, w: number)
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Position, t.Size = UDim2.fromOffset(x, 3), UDim2.fromOffset(w, 16)
			t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, 12, color, text
			t.TextXAlignment = side
			t.TextTruncate = Enum.TextTruncate.AtEnd
			t.Parent = row
		end
		words(nameOf(goal), kit.LIGHT, Enum.TextXAlignment.Left, 6, WIDTH - 82)
		words(if full then Text.get("next.ready") else goal.n .. "/" .. goal.all, if full then GREEN else kit.ACCENT, Enum.TextXAlignment.Right, WIDTH - 78, 60)
		local track = Instance.new("Frame")
		track.BackgroundColor3 = kit.DARK
		track.BorderSizePixel = 0
		track.Position, track.Size = UDim2.fromOffset(6, 22), UDim2.fromOffset(WIDTH - 24, 5)
		kit.round(track, 3)
		track.Parent = row
		local key = goal.kind .. tostring(goal.id)
		local to = math.clamp(goal.n / goal.all, 0.02, 1)
		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = if full then GREEN else kit.ACCENT
		fill.BorderSizePixel = 0
		fill.Size = UDim2.fromScale(bars[key] or to, 1)
		kit.round(fill, 3)
		fill.Parent = track
		bars[key] = to
		TweenService:Create(fill, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromScale(to, 1) }):Play()
		row.Activated:Connect(function()
			-- selene: allow(mismatched_arg_count) -- callback starts as an empty placeholder and is swapped in later
			onPress(goal)
		end)
		row.Parent = card
	end
end

title.Activated:Connect(function()
	folded = not folded
	paint()
end)

function Goals.set(list: { any })
	last = list
	paint()
end

-- While the first guide shows the way there is only one thing to do.
function Goals.setQuiet(on: boolean)
	quiet = on
	paint()
end

function Goals.setFew(on: boolean)
	if few ~= on then
		few = on
		paint()
	end
end

function Goals.setShown(on: boolean)
	shown = on
	paint()
end

function Goals.start(press: (any) -> ())
	onPress = press
	Fit.watch(paint)
end

return Goals
