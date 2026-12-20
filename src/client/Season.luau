--!strict
-- The season window: a path of free rewards, how far we are, and a button
-- that hands over what is ready, one reward at a time.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local Rules = require(Shared.Season)
local Text = require(Shared.Text)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Glyphs = require(script.Parent.Glyphs)
local Hud = require(script.Parent.Hud)
local Perks = require(script.Parent.Perks)
local Robux = require(Shared.Robux)

local Season = {}
Season.onTake = (function(_gold: boolean) end) :: (gold: boolean) -> ()
local golden = false -- looking at the golden track

local kit = (Hud :: any).kit
local NIGHT, TILE, SOON = Color3.fromRGB(30, 44, 82), Color3.fromRGB(226, 238, 250), Color3.fromRGB(74, 94, 144)
local GOLD = Color3.fromRGB(255, 206, 84)
local ICE, INK, GREEN = Color3.fromRGB(176, 224, 250), Color3.fromRGB(36, 46, 80), Color3.fromRGB(120, 220, 130)
local COLS, CW, CH, GAP = 5, 100, 78, 7
local W = COLS * (CW + GAP) - GAP + 36

local data: any = nil
local window: Frame? = nil
local waiting = false -- a reward is on its way

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxSeason"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 8
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function words(parent: Instance, text: string, size: number, color: Color3, x: number, y: number, w: number, h: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.Font, t.TextSize, t.TextColor3, t.Text = Enum.Font.Arcade, size, color, text
	t.Parent = parent
	return t
end

local function button(parent: Instance, name: string, text: string, color: Color3, x: number, y: number, w: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Position, b.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, 32)
	b.Font, b.TextSize, b.TextColor3, b.Text = Enum.Font.Arcade, 16, kit.DARK, text
	kit.round(b, 8)
	b.Parent = parent
	return b
end

-- What a reward is called.
function Season.nameOf(reward: Rules.Reward): string
	if reward.monies then
		return Text.get("season.monies", { n = reward.monies })
	elseif reward.crate then
		return Rarity.CRATE[reward.crate].name
	elseif reward.habloxs then
		return Text.get("season.habloxs", { n = reward.habloxs })
	elseif reward.look then
		return Text.get("season.look", { name = Robux.NAME[reward.look].name })
	end
	local typeId, finish = Rarity.parse(reward.piece)
	return Rarity.title(typeId :: string, finish)
end

local function picture(reward: Rules.Reward, parent: Instance)
	local art: Frame
	if reward.piece then
		local typeId, finish = Rarity.parse(reward.piece)
		art = kit.preview(typeId, 66, finish)
		art.Position = UDim2.fromOffset(0, -8)
	elseif reward.look then
		local name = words(parent, Players.LocalPlayer.DisplayName, 15, Color3.new(1, 1, 1), 2, 24, CW - 4, 20)
		name.TextTruncate = Enum.TextTruncate.AtEnd
		require(script.Parent.Names).paint(name, reward.look, false)
		return
	else
		art = Glyphs.make(if reward.crate then "crate_" .. reward.crate elseif reward.habloxs then "pack_habloxs1" else "pack_monies2", 2)
		art.Position = UDim2.new(0.5, 0, 0.5, -7)
	end
	art.Parent = parent
end

local paint: () -> ()
function paint()
	local season = data and Rules.now(os.time())
	local c = window
	if not c or not season then
		return
	end
	for _, child in ipairs(c:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local reached = Rules.reached(season, data.points)
	local rewards = if golden then season.gold else season.rewards
	local taken = if golden then data.gold else data.got
	local locked = golden and not data.premium
	local all = #rewards
	c.BackgroundColor3 = if golden then Color3.fromRGB(74, 50, 26) else NIGHT
	local flake = Glyphs.make("snowflake", 1)
	flake.Position = UDim2.fromOffset(36, 34)
	flake.Parent = c
	words(c, season.name, 22, ICE, 62, 12, 320, 24).TextXAlignment = Enum.TextXAlignment.Left
	local days = math.max(1, math.ceil(data.left / 86400))
	local left = words(c, Text.get(if days == 1 then "season.lastDay" else "season.days", { n = days }), 12, kit.LIGHT, 62, 35, 278, 28)
	left.TextXAlignment, left.TextWrapped = Enum.TextXAlignment.Left, true
	local close = button(c, "Close", "X", SOON, W - 50, 14, 32)
	close.TextColor3 = kit.LIGHT
	close.Activated:Connect(function()
		Feel.play("ui")
		Season.close()
	end)
	local other = button(c, "Track", Text.get(if golden then "season.free" else "season.gold"), if golden then TILE else GOLD, W - 222, 14, 162)
	other.Activated:Connect(function()
		Feel.play("ui")
		golden = not golden
		paint()
	end)
	-- The way to the next reward.
	local track = Instance.new("Frame")
	track.Position, track.Size = UDim2.fromOffset(18, 64), UDim2.fromOffset(W - 36, 12)
	track.BackgroundColor3 = INK
	track.BorderSizePixel = 0
	kit.round(track, 6)
	track.Parent = c
	local fill = Instance.new("Frame")
	local part = if reached >= all then 1 else (data.points % Rules.STEP) / Rules.STEP
	fill.Size = UDim2.fromScale(math.max(part, 0.02), 1)
	fill.BackgroundColor3 = kit.ACCENT
	fill.BorderSizePixel = 0
	kit.round(fill, 6)
	fill.Parent = track
	words(c, if reached >= all then Text.get("season.full") else Text.get("season.next", { a = data.points % Rules.STEP, b = Rules.STEP, n = reached + 1 }), 13, kit.LIGHT, 18, 80, W - 36, 16)
	-- The rewards, in reading order.
	for i, reward in ipairs(rewards) do
		local x, y = (i - 1) % COLS, (i - 1) // COLS
		local got, ready = i <= taken, i > taken and i <= reached and not locked
		local cell = Instance.new("Frame")
		cell.Name = "Step_" .. i
		cell.Position, cell.Size = UDim2.fromOffset(18 + x * (CW + GAP), 102 + y * (CH + GAP)), UDim2.fromOffset(CW, CH)
		cell.BackgroundColor3 = if got or ready then TILE elseif golden then Color3.fromRGB(122, 88, 46) else SOON
		cell.BackgroundTransparency = if got then 0.35 else 0
		cell.BorderSizePixel = 0
		cell.ClipsDescendants = true
		kit.round(cell, 9)
		cell.Parent = c
		if reward.piece then
			kit.outline(cell, kit.ACCENT, 2, 0)
		elseif ready then
			kit.outline(cell, GREEN, 2, 0)
		end
		picture(reward, cell)
		words(cell, tostring(i), 12, if got or ready then INK else ICE, 6, 4, 24, 12).TextXAlignment = Enum.TextXAlignment.Left
		local name = words(cell, Season.nameOf(reward), 11, if got or ready then INK else kit.LIGHT, 2, CH - 17, CW - 4, 14)
		name.TextTruncate = Enum.TextTruncate.AtEnd
		if got or i == taken + 1 and ready then
			local mark = Instance.new("TextLabel")
			mark.Name = if got then "Got" else "Ready"
			mark.AnchorPoint = Vector2.new(1, 0)
			mark.Position, mark.Size = UDim2.new(1, -4, 0, 4), UDim2.fromOffset(if got then 34 else 46, 15)
			mark.BackgroundColor3 = if got then SOON else GREEN
			mark.BorderSizePixel = 0
			mark.Font, mark.TextSize = Enum.Font.Arcade, 11
			mark.TextColor3 = if got then kit.LIGHT else kit.DARK
			mark.Text = Text.get(if got then "season.got" else "season.isReady")
			mark.ZIndex = 3
			kit.round(mark, 5)
			mark.Parent = cell
		end
	end
	local rows = math.ceil(all / COLS)
	local bottom = 102 + rows * (CH + GAP)
	local n = reached - taken
	if locked then
		local buy = button(c, "BuyGold", Text.get("season.goldBuy") .. ": " .. Perks.priceText("season"), GOLD, W / 2 - 190, bottom + 5, 380)
		buy.Activated:Connect(function()
			Feel.play("ui")
			Perks.buy("season")
		end)
	elseif n > 0 then
		local take = button(c, "Take", if n == 1 then Text.get("season.take") else Text.get("season.takeOf", { n = n }), GREEN, W / 2 - 120, bottom + 5, 240)
		take.Activated:Connect(function()
			if not waiting then
				waiting = true
				task.delay(1.5, function()
					waiting = false
				end)
				Season.onTake(golden)
			end
		end)
	else
		words(c, Text.get("season.how"), 13, ICE, 18, bottom + 6, W - 36, 16)
	end
	words(c, Text.get(if golden then "season.goldNote" else "season.keep"), 12, kit.LIGHT, 18, bottom + 42, W - 36, 14)
end

function Season.isOpen(): boolean
	return window ~= nil
end

function Season.close()
	if window then
		window:Destroy()
		window = nil
	end
end

function Season.show()
	local season = data and Rules.now(os.time())
	if not season then
		return
	end
	Season.close()
	Hud.clearWindows()
	local c = Instance.new("Frame")
	c.Name = "Window"
	c.Active = true
	c.AnchorPoint = Vector2.new(0.5, 0.5)
	c.Position = UDim2.fromScale(0.5, 0.47)
	c.Size = UDim2.fromOffset(W, 102 + math.ceil(#season.rewards / COLS) * (CH + GAP) + 66)
	c.BackgroundColor3 = NIGHT
	c.BorderSizePixel = 0
	kit.round(c, 16)
	kit.outline(c, ICE, 2, 0.3)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = c
	window = c
	paint()
	c.Parent = gui
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

-- News from the server: nil when there is no season now.
function Season.set(new: any)
	data = new
	waiting = false
	if not new then
		Season.close()
		Hud.setSeason(nil)
		return
	end
	local season = Rules.now(os.time())
	Hud.setSeason(if season then Rules.reached(season, new.points) - new.got + (if new.premium then Rules.reached(season, new.points) - new.gold else 0) else nil)
	paint()
end

require(script.Parent.Perks).watch(paint)

return Season
