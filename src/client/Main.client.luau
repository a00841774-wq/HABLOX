-- HABLOX client: draws the 2D room, sends clicks to the server and shows
-- what the server says happened.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local RoomGrid = require(Shared.RoomGrid)
local RoomRules = require(Shared.RoomRules)
local Iso = require(Shared.Iso)
local Furniture = require(Shared.Furniture)
local AvatarArt = require(Shared.AvatarArt)

local RoomView = require(script.Parent.RoomView)
local ChatBubbles = require(script.Parent.ChatBubbles)
local Hud = require(script.Parent.Hud)

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("HabloxRemote") :: RemoteEvent

----------------------------------------------------------------------------
-- Hide the default Roblox 3D bits we don't use.
----------------------------------------------------------------------------

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
end)
pcall(function()
	-- We draw our own chat bar and bubbles; messages still go through
	-- TextChatService, so Roblox filtering and chat settings still apply.
	TextChatService.ChatWindowConfiguration.Enabled = false
	TextChatService.ChatInputBarConfiguration.Enabled = false
	TextChatService.BubbleChatConfiguration.Enabled = false
end)

local gui = Instance.new("ScreenGui")
gui.Name = "Hablox"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local void = Instance.new("Frame")
void.Name = "Void"
void.Size = UDim2.fromScale(1, 1)
void.BackgroundColor3 = Color3.fromRGB((Config.VOID_COLOR // 65536) % 256, (Config.VOID_COLOR // 256) % 256, Config.VOID_COLOR % 256)
void.BorderSizePixel = 0
void.ZIndex = 1
void.Parent = gui

gui.Parent = player:WaitForChild("PlayerGui")

----------------------------------------------------------------------------
-- State (a copy of what the server has)
----------------------------------------------------------------------------

local state = nil -- RoomRules.State once the snapshot arrives
local placing: { typeId: string, rot: number }? = nil
local selectedId: number? = nil
local hoverTile: { number }? = nil

local function send(action: string, data: any?)
	remote:FireServer(action, data)
end

local function selectItem(id: number?)
	selectedId = id
	Hud.showSelection(if id then state.items[id] else nil)
end

local function setPlacing(typeId: string?)
	if typeId then
		local def = Furniture.defs[typeId]
		placing = { typeId = typeId, rot = def.rotations[1] }
		selectItem(nil)
	else
		placing = nil
	end
	Hud.showPlacing(typeId)
	RoomView.showGhost(nil)
end

local function refreshPlacingPreview()
	if not state then
		return
	end
	if placing and hoverTile then
		local def = Furniture.defs[placing.typeId]
		local ok = RoomRules.canPlace(state, def, hoverTile[1], hoverTile[2], placing.rot)
		RoomView.showGhost(placing.typeId, placing.rot, hoverTile[1], hoverTile[2], ok)
		RoomView.showCursor(hoverTile[1], hoverTile[2], not ok)
	else
		RoomView.showGhost(nil)
		RoomView.showCursor(if hoverTile then hoverTile[1] else nil, if hoverTile then hoverTile[2] else nil, false)
	end
end

----------------------------------------------------------------------------
-- Messages from the server
----------------------------------------------------------------------------

local handlers = {}

function handlers.snapshot(data)
	state = {
		grid = RoomGrid.load(data.layout),
		items = {},
		avatars = {},
	}
	for _, item in ipairs(data.items) do
		state.items[item.id] = item
	end
	for _, avatar in ipairs(data.avatars) do
		state.avatars[avatar.userId] = avatar
	end
	RoomView.build(gui, state)
end

function handlers.join(avatar)
	if not state then
		return
	end
	state.avatars[avatar.userId] = avatar
	RoomView.addAvatar(avatar)
end

function handlers.leave(userId)
	if not state then
		return
	end
	state.avatars[userId] = nil
	RoomView.removeAvatar(userId)
end

function handlers.move(data)
	if not state then
		return
	end
	local avatar = state.avatars[data.userId]
	if not avatar then
		return
	end
	avatar.x, avatar.y, avatar.dir = data.x, data.y, data.dir
	avatar.sit, avatar.seatZ = false, 0
	RoomView.stepAvatar(avatar, data.time)
end

function handlers.avatar(avatar)
	if not state then
		return
	end
	state.avatars[avatar.userId] = avatar
	RoomView.updateAvatar(avatar)
end

function handlers.itemAdd(item)
	if not state then
		return
	end
	state.items[item.id] = item
	RoomView.addItem(item)
	refreshPlacingPreview()
end

function handlers.itemUpdate(item)
	if not state then
		return
	end
	state.items[item.id] = item
	RoomView.addItem(item)
	if selectedId == item.id then
		Hud.showSelection(item)
	end
end

function handlers.itemRemove(id)
	if not state then
		return
	end
	state.items[id] = nil
	RoomView.removeItem(id)
	if selectedId == id then
		selectItem(nil)
	end
end

function handlers.notice(text)
	Hud.toast(text)
end

remote.OnClientEvent:Connect(function(kind, data)
	local handler = handlers[kind]
	if handler then
		handler(data)
	end
end)

----------------------------------------------------------------------------
-- Controls
----------------------------------------------------------------------------

Hud.build(gui, {
	onChat = function(text: string)
		local channels = TextChatService:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		if general and general:IsA("TextChannel") then
			task.spawn(function()
				local ok, err = pcall(function()
					general:SendAsync(string.sub(text, 1, Config.MAX_CHAT_LENGTH))
				end)
				if not ok then
					warn("Chat failed:", err)
				end
			end)
		else
			Hud.toast("Chat is not available")
		end
	end,
	onPickFurniture = function(typeId: string)
		if placing and placing.typeId == typeId then
			setPlacing(nil)
		else
			setPlacing(typeId)
		end
	end,
	onRotatePlacing = function()
		if placing then
			placing.rot = Furniture.nextRotation(Furniture.defs[placing.typeId], placing.rot)
			refreshPlacingPreview()
		end
	end,
	onCancelPlacing = function()
		setPlacing(nil)
	end,
	onUse = function()
		if selectedId then
			send("use", { id = selectedId })
		end
	end,
	onRotate = function()
		if selectedId then
			send("rotate", { id = selectedId })
		end
	end,
	onPickUp = function()
		if selectedId then
			send("pickup", { id = selectedId })
		end
	end,
	onDeselect = function()
		selectItem(nil)
	end,
})

-- Screen position of a click or touch, measured from the very top-left of
-- the screen (the same space as our IgnoreGuiInset ScreenGui).
local function pointerPosition(input: InputObject): Vector2
	if input.UserInputType == Enum.UserInputType.Touch then
		local inset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + inset
	end
	return UserInputService:GetMouseLocation()
end

local function tileAt(screen: Vector2): (number?, number?)
	local ax, ay = RoomView.screenToArt(screen)
	return Iso.pick(state.grid, ax, ay)
end

local function onClick(screen: Vector2)
	if not state then
		return
	end
	local ax, ay = RoomView.screenToArt(screen)
	local tx, ty = Iso.pick(state.grid, ax, ay)

	if placing then
		if tx and ty then
			local def = Furniture.defs[placing.typeId]
			local ok, why = RoomRules.canPlace(state, def, tx, ty, placing.rot)
			if ok then
				send("place", { type = placing.typeId, x = tx, y = ty, rot = placing.rot })
				setPlacing(nil)
			else
				Hud.toast("Can't place it there (" .. tostring(why) .. ")")
			end
		end
		return
	end

	local kind, id = RoomView.hitTest(ax, ay)
	if kind == "item" and id then
		local item = state.items[id]
		selectItem(id)
		local def = Furniture.defs[item.type]
		if def.walkable then
			-- Rugs and seats can be walked onto; seats make you sit.
			if tx and ty and RoomRules.itemCovers(item, tx, ty) then
				send("walk", { x = tx, y = ty })
			else
				send("walk", { x = item.x, y = item.y })
			end
		end
	elseif kind == "avatar" and id then
		RoomView.showName(id)
	else
		selectItem(nil)
		if tx and ty then
			send("walk", { x = tx, y = ty })
		end
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		onClick(pointerPosition(input))
	elseif t == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.R and placing then
			placing.rot = Furniture.nextRotation(Furniture.defs[placing.typeId], placing.rot)
			refreshPlacingPreview()
		elseif input.KeyCode == Enum.KeyCode.Escape then
			setPlacing(nil)
			selectItem(nil)
		elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.Slash then
			task.defer(Hud.focusChat)
		end
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not state or input.UserInputType ~= Enum.UserInputType.MouseMovement then
		return
	end
	local screen = UserInputService:GetMouseLocation()
	local tx, ty = tileAt(screen)
	hoverTile = if tx and ty then { tx, ty } else nil
	refreshPlacingPreview()
	if not placing then
		local ax, ay = RoomView.screenToArt(screen)
		local kind, id = RoomView.hitTest(ax, ay)
		RoomView.showName(if kind == "avatar" then id else nil)
	end
end)

----------------------------------------------------------------------------
-- Chat: everything goes through TextChatService, so Roblox filters it for
-- each player and respects their chat settings. We only draw the bubbles.
----------------------------------------------------------------------------

local shownMessages: { [string]: boolean } = {}
TextChatService.MessageReceived:Connect(function(message: TextChatMessage)
	if not state or message.Status ~= Enum.TextChatMessageStatus.Success then
		return
	end
	if shownMessages[message.MessageId] then
		return
	end
	shownMessages[message.MessageId] = true
	local source = message.TextSource
	if not source then
		return
	end
	local avatar = state.avatars[source.UserId]
	if avatar and message.Text ~= "" then
		local shirt = AvatarArt.SHIRT[avatar.figure[3]] or 0x333333
		ChatBubbles.add(avatar, message.Text, shirt)
	end
end)

----------------------------------------------------------------------------
-- Every frame, and when the window changes size
----------------------------------------------------------------------------

RunService.RenderStepped:Connect(function()
	if state then
		RoomView.animate()
		ChatBubbles.update()
	end
end)

local resizeToken = 0
local function watchCamera(camera: Camera)
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		resizeToken += 1
		local my = resizeToken
		task.delay(0.4, function()
			if my == resizeToken and state then
				ChatBubbles.clear()
				RoomView.build(gui, state)
				refreshPlacingPreview()
			end
		end)
	end)
end
watchCamera(Workspace.CurrentCamera :: Camera)

-- Ask the server for the room now that we're listening.
send("hello")
