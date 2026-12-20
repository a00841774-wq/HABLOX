--!strict
-- A name over the head of everybody who has something to show: a VIP, or
-- somebody wearing a name colour or a title. Drawn on the screen and moved
-- along with the head, like the chat bubbles (client/Feel).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Robux)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Perks = require(script.Parent.Perks)

local Names = {}

local GOLD, GOLD2 = Color3.fromRGB(255, 236, 150), Color3.fromRGB(255, 186, 50)
local INK = Color3.fromRGB(29, 20, 36)
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 120)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 220, 110)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 240, 150)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(120, 190, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(230, 140, 255)),
})

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxNames"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -2 -- under the bubbles
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function hex(n: number): Color3
	return Color3.fromHex(string.format("%06x", n))
end

local function words(parent: Instance, size: number, order: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = Color3.new(1, 1, 1)
	t.LayoutOrder = order
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Color = INK
	edge.Parent = t
	t.Parent = parent
	return t
end

-- Paints a label with a look (nil = plain white, or gold for a VIP).
function Names.paint(label: TextLabel, lookId: string?, vip: boolean)
	local fade = label:FindFirstChildOfClass("UIGradient")
	if not fade then
		fade = Instance.new("UIGradient")
		fade.Rotation = 90
		fade.Parent = label
	end
	local look = if lookId then Rules.NAME[lookId] else nil
	if lookId == "c_rainbow" then
		fade.Rotation = 0
		fade.Color = RAINBOW
	elseif look and look.color then
		fade.Rotation = 90
		fade.Color = ColorSequence.new(hex(look.color), hex(look.color2 or look.color))
	elseif vip then
		fade.Rotation = 90
		fade.Color = ColorSequence.new(GOLD, GOLD2)
	else
		fade.Color = ColorSequence.new(Color3.new(1, 1, 1))
	end
end

type Tag = { frame: Frame, name: TextLabel, title: TextLabel, crown: ImageLabel, height: number }
local tags: { [Player]: Tag } = {}

local function make(player: Player): Tag
	local frame = Instance.new("Frame")
	frame.Name = player.Name
	frame.BackgroundTransparency = 1
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.AutomaticSize = Enum.AutomaticSize.XY
	local stack = Instance.new("UIListLayout")
	stack.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.Padding = UDim.new(0, 1)
	stack.Parent = frame
	local crown = Perks.picture("vip", 30)
	crown.LayoutOrder = 1
	crown.Parent = frame
	local name = words(frame, 16, 2)
	local title = words(frame, 12, 3)
	frame.Parent = gui
	return { frame = frame, name = name, title = title, crown = crown, height = 0 }
end

local function refresh(player: Player)
	local vip = player:GetAttribute("Vip") == true
	local color, title = player:GetAttribute("NameColor"), player:GetAttribute("NameTitle")
	local titled = if type(title) == "string" then Rules.NAME[title] else nil
	if not vip and type(color) ~= "string" and not titled then
		local old = tags[player]
		if old then
			old.frame:Destroy()
			tags[player] = nil
		end
		Feel.lift(player.UserId, 0)
		return
	end
	local tag = tags[player] or make(player)
	tags[player] = tag
	tag.name.Text = player.DisplayName
	Names.paint(tag.name, if type(color) == "string" then color else nil, vip)
	tag.crown.Visible = vip
	tag.title.Visible = titled ~= nil
	tag.title.Text = if titled then titled.name else ""
	tag.height = 20 + (if vip then 31 else 0) + (if titled then 16 else 0)
	Feel.lift(player.UserId, tag.height + 4)
end

local function added(player: Player)
	for _, key in ipairs({ "Vip", "NameColor", "NameTitle", "DisplayName" }) do
		player:GetAttributeChangedSignal(key):Connect(function()
			refresh(player)
		end)
	end
	refresh(player)
end
Players.PlayerAdded:Connect(added)
for _, player in ipairs(Players:GetPlayers()) do
	added(player)
end
Players.PlayerRemoving:Connect(function(player)
	local tag = tags[player]
	if tag then
		tag.frame:Destroy()
		tags[player] = nil
	end
	Feel.lift(player.UserId, 0)
end)

function Names.setShown(on: boolean)
	gui.Enabled = on
	require(script.Parent.Followers).setLabels(on)
end

RunService.RenderStepped:Connect(function()
	local camera = Workspace.CurrentCamera
	if not camera or not gui.Enabled then
		return
	end
	local small = Fit.scale() < 0.8
	for player, tag in pairs(tags) do
		local head = player.Character and player.Character:FindFirstChild("Head")
		local shown = false
		if head and head:IsA("BasePart") then
			local at, onScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1.5, 0))
			shown = onScreen
			tag.frame.Position = UDim2.fromOffset(at.X, at.Y)
		end
		tag.frame.Visible = shown
		tag.name.TextSize = if small then 13 else 16
	end
end)

return Names
