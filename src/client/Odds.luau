--!strict
-- "Details" of a crate: everything that can come out of the next one, each
-- with its exact chance. The chances come from the same place the server
-- rolls them from (shared/Rarity), promises included.

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local Text = require(Shared.Text)
local Fit = require(script.Parent.Fit)
local Perks = require(script.Parent.Perks)

local Odds = {}

local GOLD = Color3.fromRGB(255, 200, 70)
local LIGHT = Color3.fromRGB(255, 244, 224)
local DARK = Color3.fromRGB(34, 24, 30)

-- A chance in words: never fewer than four digits after the first one that
-- isn't a zero, so nothing rounds away.
function Odds.percent(chance: number): string
	if chance >= 99.99999 then
		return "100%"
	elseif chance <= 0 then
		return "0%"
	end
	local digits = 4
	local v = chance
	while v < 1 and digits < 12 do
		v *= 10
		digits += 1
	end
	local words = string.format("%." .. digits .. "f", chance)
	words = string.gsub(words, "0+$", "")
	words = string.gsub(words, "%.$", "")
	return words .. "%"
end

local open: ScreenGui? = nil
function Odds.close()
	if open then
		open:Destroy()
		open = nil
	end
end

local function label(parent: Instance, order: number, words: string, size: number, color: Color3, height: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.LayoutOrder = order
	t.Size = UDim2.new(1, -12, 0, height)
	t.Font = Enum.Font.Arcade
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextWrapped = true
	t.Text = words
	t.Parent = parent
	return t
end

function Odds.show(crateId: string)
	Odds.close()
	local crate = Rarity.CRATE[crateId]
	local state = Perks.state
	local odds = Rarity.odds(crateId, state.dry, state.points, math.floor(workspace:GetServerTimeNow()))
	local gui = Instance.new("ScreenGui")
	gui.Name = "HabloxOdds"
	gui.DisplayOrder = 70
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	local back = Instance.new("TextButton")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.new()
	back.BackgroundTransparency = 0.45
	back.AutoButtonColor = false
	back.Text = ""
	back.Parent = gui
	back.Activated:Connect(Odds.close)
	local c = Instance.new("Frame")
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	c.Position = UDim2.fromScale(0.5, 0.5)
	c.Size = UDim2.fromOffset(760, 560)
	c.BackgroundColor3 = DARK
	c.BorderSizePixel = 0
	c.Active = true
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = c
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness = GOLD, 3
	edge.Parent = c
	Fit.attach(gui)
	c.Parent = back
	local title = label(c, 0, Text.get("odds.title", { name = crate.name }), 22, GOLD, 30)
	title.Position = UDim2.fromOffset(20, 12)
	local shut = Instance.new("TextButton")
	shut.Name = "Close"
	shut.AnchorPoint = Vector2.new(1, 0)
	shut.Position = UDim2.new(1, -12, 0, 12)
	shut.Size = UDim2.fromOffset(34, 34)
	shut.BackgroundColor3 = LIGHT
	shut.BorderSizePixel = 0
	shut.Font = Enum.Font.Arcade
	shut.TextSize = 18
	shut.TextColor3 = DARK
	shut.Text = "X"
	shut.Parent = c
	shut.Activated:Connect(Odds.close)

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Position = UDim2.fromOffset(20, 52)
	list.Size = UDim2.new(1, -40, 1, -66)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 8
	list.ScrollBarImageColor3 = GOLD
	list.Parent = c
	local stack = Instance.new("UIListLayout")
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.Padding = UDim.new(0, 2)
	stack.Parent = list

	label(list, 1, Text.get("odds.how"), 14, LIGHT, 36)
	-- Finishes: what else can happen to any piece.
	label(list, 2, Text.get("odds.finishes"), 17, GOLD, 26)
	local plain = 100
	local order = 10
	for _, finish in ipairs(Rarity.FINISHES) do
		local chance = finish.chance * crate.finishes / 10
		plain -= chance
		order += 1
		label(list, order, "   " .. finish.name .. ":  " .. Odds.percent(chance), 14, finish.color, 18)
	end
	label(list, 3, "   " .. Text.get("odds.noFinish") .. ":  " .. Odds.percent(plain), 14, LIGHT, 18)
	for n = #odds, 1, -1 do
		local group = odds[n]
		order += 1
		label(list, order, Text.get("odds.tier", { name = group.tier.name, chance = Odds.percent(group.chance) }), 17, group.tier.color, 30)
		local each = Odds.percent(group.chance / #group.pieces)
		local pieces = table.clone(group.pieces)
		table.sort(pieces, function(a, b)
			return Furniture.defs[a].name < Furniture.defs[b].name
		end)
		for k = 1, #pieces, 2 do
			order += 1
			local row = Instance.new("Frame")
			row.LayoutOrder = order
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, -12, 0, 17)
			row.Parent = list
			for side = 0, 1 do
				local id = pieces[k + side]
				if id then
					local t = label(row, 0, Furniture.defs[id].name .. ":  " .. each, 13, LIGHT, 17)
					t.Position = UDim2.new(side * 0.5, 14, 0, 0)
					t.Size = UDim2.new(0.5, -16, 1, 0)
					t.TextWrapped = false
					t.TextTruncate = Enum.TextTruncate.AtEnd
				end
			end
		end
	end
	label(list, order + 1, Text.get("odds.round"), 13, LIGHT, 40)
	open = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

return Odds
