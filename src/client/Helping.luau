--!strict
-- The small card the host sees while somebody helps arrange the lounge: who
-- it is, a button to stop, and one to put back what they moved.

local Players = game:GetService("Players")
local Text = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Text)
local Fit = require(script.Parent.Fit)
local Hud = require(script.Parent.Hud)

local Helping = {}
Helping.onStop = (function() end) :: (number) -> ()
Helping.onBack = (function() end) :: () -> ()

local kit = (Hud :: any).kit
local busy, shown = false, true

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxHelping"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Enabled = false
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local card = Instance.new("Frame")
card.Name = "Card"
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.new(0.5, 0, 0, 60) -- (under the lines that pop up at the top)
card.AutomaticSize = Enum.AutomaticSize.XY
card.BackgroundColor3 = kit.PANEL
card.BackgroundTransparency = 0.12
card.BorderSizePixel = 0
kit.round(card, 12)
kit.outline(card, Color3.fromRGB(255, 226, 180), 1, 0.8)
card.Parent = gui
local pad = Instance.new("UIPadding")
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 8)
pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
pad.Parent = card
local rows = Instance.new("UIListLayout")
rows.Padding = UDim.new(0, 4)
rows.HorizontalAlignment = Enum.HorizontalAlignment.Right
rows.SortOrder = Enum.SortOrder.LayoutOrder
rows.Parent = card

local function row(order: number, name: string, words: string, press: string, onPress: () -> ())
	local line = Instance.new("Frame")
	line.Name = name
	line.BackgroundTransparency = 1
	line.AutomaticSize = Enum.AutomaticSize.XY
	line.LayoutOrder = order
	kit.makeRow(line, 10)
	line.Parent = card
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromOffset(0, 26)
	label.Font, label.TextSize, label.TextColor3 = Enum.Font.Arcade, 14, kit.LIGHT
	label.Text = words
	label.LayoutOrder = 1
	label.Parent = line
	local b = Instance.new("TextButton")
	b.Name = "Press"
	b.BackgroundColor3 = kit.ACCENT
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(#press * 9 + 20, 26)
	b.Font, b.TextSize, b.TextColor3 = Enum.Font.Arcade, 14, kit.DARK
	b.Text = press
	b.LayoutOrder = 2
	kit.round(b, 7)
	b.Activated:Connect(onPress)
	b.Parent = line
end

function Helping.set(data: any)
	for _, child in ipairs(card:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i, helper in ipairs(data.list) do
		row(i, "Helper_" .. helper.userId, Text.get("help.with", { name = helper.name }), Text.get("help.stop"), function()
			Helping.onStop(helper.userId)
		end)
	end
	if data.back then
		row(99, "Back", Text.get("help.moved"), Text.get("help.back"), function()
			Helping.onBack()
		end)
	end
	busy = #data.list > 0 or data.back == true
	gui.Enabled = busy and shown
end

function Helping.setShown(on: boolean)
	shown = on
	gui.Enabled = busy and shown
end

return Helping
