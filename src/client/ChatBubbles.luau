-- Classic-style chat bubbles: each message pops up above the room at the
-- speaker's position, then the whole stack drifts upwards like a log.

local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local AvatarArt = require(Shared.AvatarArt)
local IsoRaster = require(Shared.IsoRaster)
local PixelSprite = require(script.Parent.PixelSprite)
local RoomView = require(script.Parent.RoomView)

local ChatBubbles = {}

local BASELINE = -6 -- art y of the lowest bubble row (just above the back corner of the floor)
local MAX_ROWS = 14
local BUBBLE_HEIGHT = 15 -- art pixels

local bubbles: { { frame: Frame, row: number, artX: number } } = {}
local lastShift = 0

local function rowPosition(artX: number, row: number): UDim2
	return RoomView.artToRoom(artX, BASELINE - row * Config.BUBBLE_ROW_HEIGHT)
end

local function escape(s: string): string
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function shiftUp()
	for i = #bubbles, 1, -1 do
		local b = bubbles[i]
		b.row += 1
		if b.row > MAX_ROWS then
			b.frame:Destroy()
			table.remove(bubbles, i)
		else
			TweenService:Create(b.frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
				Position = rowPosition(b.artX, b.row),
			}):Play()
		end
	end
	lastShift = os.clock()
end

-- text must already be filtered by Roblox (TextChatService does this).
-- It arrives with special characters escaped, ready for RichText.
function ChatBubbles.add(avatar, text: string, nameColor: number)
	local layer = RoomView.layer("Bubbles")
	if not layer then
		return
	end
	local ps = RoomView.pixelSize()
	local artX = RoomView.avatarArtPosition(avatar.userId) or 0

	for _, b in ipairs(bubbles) do
		if b.row == 0 then
			shiftUp()
			break
		end
	end

	local bubble = Instance.new("Frame")
	bubble.Name = "Bubble"
	bubble.AnchorPoint = Vector2.new(0.5, 1)
	bubble.AutomaticSize = Enum.AutomaticSize.X
	bubble.Size = UDim2.fromOffset(0, BUBBLE_HEIGHT * ps)
	bubble.BackgroundColor3 = Color3.new(1, 1, 1)
	bubble.BorderSizePixel = 0
	bubble.Position = rowPosition(artX, 0)

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = ps
	stroke.Color = Color3.fromRGB(29, 20, 36)
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = bubble

	-- The head and text sit in a row inside this frame; the tail stays
	-- outside the row so the layout doesn't move it.
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.AutomaticSize = Enum.AutomaticSize.X
	content.Size = UDim2.fromOffset(0, BUBBLE_HEIGHT * ps)
	content.Parent = bubble

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, ps)
	pad.PaddingRight = UDim.new(0, ps * 4)
	pad.Parent = content

	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, ps * 3)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = content

	-- The speaker's little head.
	local headGrid = AvatarArt.head(avatar.figure)
	local headHolder = Instance.new("Frame")
	headHolder.BackgroundTransparency = 1
	headHolder.Size = UDim2.fromOffset(headGrid.width * ps, BUBBLE_HEIGHT * ps)
	headHolder.LayoutOrder = 1
	local head = PixelSprite.fromGrid(headGrid, ps)
	head.Position = UDim2.fromOffset(0, ps)
	head.Parent = headHolder
	headHolder.Parent = content

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromOffset(0, BUBBLE_HEIGHT * ps)
	label.Font = Enum.Font.Arcade
	label.TextSize = 8 * ps
	label.TextColor3 = Color3.fromRGB(29, 20, 36)
	label.RichText = true
	label.LayoutOrder = 2
	local hex = string.format("#%06x", IsoRaster.shade(nameColor, 0.7))
	label.Text = string.format('<font color="%s">%s:</font> %s', hex, escape(avatar.name), text)
	label.Parent = content

	-- A tiny tail under the bubble.
	local tail = Instance.new("Frame")
	tail.AnchorPoint = Vector2.new(0.5, 0)
	tail.Position = UDim2.new(0.5, 0, 1, ps)
	tail.Size = UDim2.fromOffset(ps * 2, ps * 2)
	tail.BackgroundColor3 = Color3.fromRGB(29, 20, 36)
	tail.BorderSizePixel = 0
	tail.Parent = bubble

	bubble.Parent = layer
	table.insert(bubbles, { frame = bubble, row = 0, artX = artX })
	lastShift = os.clock()
end

-- Called every frame: old bubbles drift up on their own.
function ChatBubbles.update()
	if #bubbles > 0 and os.clock() - lastShift > Config.BUBBLE_DRIFT_TIME then
		shiftUp()
	end
end

-- After the room is rebuilt (window resized), old bubbles are gone.
function ChatBubbles.clear()
	bubbles = {}
end

return ChatBubbles
