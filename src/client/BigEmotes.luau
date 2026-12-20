--!strict
-- The row above the emote wheel: six big emotes everybody in the room sees.
-- They come with the Emote Pack; without it a press shows what it is.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Rules = require(Shared.Robux)
local Text = require(Shared.Text)
local Burst = require(script.Parent.Burst)
local Perks = require(script.Parent.Perks)

local BigEmotes = {}

local ART = { confetti = "bit", hearts = "heart", coins = "coin", stars = "star", snow = "flake", rainbow = "bit" }
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 90)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 224, 88)),
	ColorSequenceKeypoint.new(0.66, Color3.fromRGB(98, 216, 120)), ColorSequenceKeypoint.new(1, Color3.fromRGB(88, 150, 255)),
})

-- Little bits of paper in different colours; a rainbow is six stacked bows.
local function draw(id: string, parent: Instance)
	if id == "confetti" then
		for i, spot in ipairs({ { 10, 9, 20, 0xff5478 }, { 25, 6, -15, 0xffc43c }, { 18, 19, 40, 0x60d68c }, { 7, 25, -30, 0x5abeff }, { 28, 24, 10, 0xbe78ff } }) do
			local bit = Instance.new("Frame")
			bit.AnchorPoint = Vector2.new(0.5, 0.5)
			bit.Position = UDim2.fromOffset(spot[1], spot[2])
			bit.Size = UDim2.fromOffset(11, 6)
			bit.Rotation = spot[3]
			bit.BackgroundColor3 = Color3.fromHex(string.format("%06x", spot[4]))
			bit.BorderSizePixel = 0
			bit.ZIndex = 23 + i
			bit.Parent = parent
		end
		return
	elseif id == "rainbow" then
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		clip.Position = UDim2.fromOffset(0, 7)
		clip.Size = UDim2.fromOffset(36, 18)
		clip.ZIndex = 23
		clip.Parent = parent
		for i, c in ipairs({ 0xff5a5a, 0xffa040, 0xffe058, 0x62d878, 0x58b0ff, 0x3a2c34 }) do
			local r = 18 - (i - 1) * 2.4
			local bow = Instance.new("Frame")
			bow.AnchorPoint = Vector2.new(0.5, 0.5)
			bow.Position = UDim2.fromOffset(18, 18)
			bow.Size = UDim2.fromOffset(r * 2, r * 2)
			bow.BackgroundColor3 = Color3.fromHex(string.format("%06x", c))
			bow.BorderSizePixel = 0
			bow.ZIndex = 23 + i
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = bow
			bow.Parent = clip
		end
		return
	end
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromOffset(34, 34)
	image.Image = Burst.ART[ART[id]]
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	image.ZIndex = 23
	image.Parent = parent
end

function BigEmotes.build(wheel: Frame, kit: any, _iconButton: any)
	local bar = Instance.new("Frame")
	bar.Name = "BigEmotes"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 0, 4)
	bar.Size = UDim2.fromOffset(318, 76)
	bar.BackgroundColor3 = kit.PANEL
	bar.BackgroundTransparency = 0.12
	bar.BorderSizePixel = 0
	bar.Active = true
	bar.ZIndex = 21
	kit.round(bar, 14)
	bar.Parent = wheel
	local edge = Instance.new("UIStroke")
	edge.Thickness = 2
	edge.Parent = bar
	local fade = Instance.new("UIGradient")
	fade.Color = RAINBOW
	fade.Parent = edge
	edge.Color = Color3.new(1, 1, 1)
	local buttons = {}
	for i, id in ipairs(Rules.EMOTES) do
		local b = Instance.new("TextButton")
		b.Name = "Big_" .. id
		b.Text = ""
		b.AutoButtonColor = true
		b.BackgroundColor3 = kit.TILE
		b.BorderSizePixel = 0
		b.Position = UDim2.fromOffset(9 + (i - 1) * 51, 8)
		b.Size = UDim2.fromOffset(46, 60)
		b.ZIndex = 22
		kit.round(b, 8)
		local art = Instance.new("CanvasGroup")
		art.Name = "Art"
		art.BackgroundTransparency = 1
		art.Position = UDim2.fromOffset(5, 4)
		art.Size = UDim2.fromOffset(36, 36)
		art.ZIndex = 23
		draw(id, art)
		art.Parent = b
		local word = Instance.new("TextLabel")
		word.BackgroundTransparency = 1
		word.Position = UDim2.new(0, 0, 1, -17)
		word.Size = UDim2.new(1, 0, 0, 13)
		word.Font = Enum.Font.Arcade
		word.TextSize = 10
		word.TextColor3 = kit.LIGHT
		word.Text = Text.get("bigEmote." .. id)
		word.ZIndex = 23
		word.Parent = b
		b.Parent = bar
		buttons[i] = art
		b.Activated:Connect(function()
			wheel.Visible = false
			if Perks.has("emotes") then
				Perks.send("bigEmote", { id = id })
			else
				Perks.offer("emotes")
			end
		end)
	end
	Perks.watch(function()
		for _, art in ipairs(buttons) do
			art.GroupTransparency = if Perks.has("emotes") then 0 else 0.45
		end
	end)
end

return BigEmotes
