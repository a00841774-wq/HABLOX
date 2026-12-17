-- Draws the room: floor, walls, furniture and avatars, all as 2D pixel
-- sprites inside a ScreenGui. Also answers "what is under this point?".

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local RoomGrid = require(Shared.RoomGrid)
local Iso = require(Shared.Iso)
local IsoRaster = require(Shared.IsoRaster)
local Furniture = require(Shared.Furniture)
local AvatarArt = require(Shared.AvatarArt)
local Art = require(Shared.Art)
local RoomArt = require(Shared.RoomArt)
local PixelSprite = require(script.Parent.PixelSprite)

local RoomView = {}

local FURNI_OUTLINE = RoomArt.FURNI_OUTLINE
local CURSOR_COLOR = 0xffffff
local CURSOR_BAD_COLOR = 0xff4d4d

local HUD_SPACE = 70 -- screen pixels kept free at the bottom for the HUD

local state -- RoomRules.State, shared with Main
local root: Frame? = nil
local layers: { [string]: Frame } = {}
local pixelSize = 2
local minX, minY = 0, 0

local itemViews: { [number]: any } = {}
local avatarViews: { [number]: any } = {}
local cursor: Frame? = nil
local ghost: any = nil
local hoverLabel: TextLabel? = nil

RoomView.onRebuilt = nil :: (() -> ())?

----------------------------------------------------------------------------
-- Coordinates
----------------------------------------------------------------------------

-- Art-pixel point -> offset inside the room frame.
local function artToRoom(ax: number, ay: number): UDim2
	return UDim2.fromOffset(math.floor((ax - minX) * pixelSize + 0.5), math.floor((ay - minY) * pixelSize + 0.5))
end
RoomView.artToRoom = artToRoom

-- Screen point (top-left of the screen, like GetMouseLocation) -> art pixels.
function RoomView.screenToArt(screen: Vector2): (number, number)
	if not root then
		return 0, 0
	end
	local scale = root:FindFirstChildOfClass("UIScale")
	local s = pixelSize * (if scale then scale.Scale else 1)
	local rel = screen - root.AbsolutePosition
	return rel.X / s + minX, rel.Y / s + minY
end

function RoomView.pixelSize(): number
	return pixelSize
end

function RoomView.layer(name: string): Frame
	return layers[name]
end

----------------------------------------------------------------------------
-- Floor and walls (drawn once into one big sprite)
----------------------------------------------------------------------------

----------------------------------------------------------------------------
-- Sprites for furniture and avatars
----------------------------------------------------------------------------

local function zFor(depth: number, layer: number): number
	return 100 + math.floor(depth * 20) + layer
end

-- Builds the sprite (and the grid used for click testing) for a furniture piece.
local function furnitureSprite(typeId: string, rot: number, itemState: number, opts)
	local sheet = Art.furniture[typeId]
	if sheet then
		local img = PixelSprite.fromSheet(sheet, rot .. "_" .. itemState, pixelSize, opts)
		if img then
			return img, PixelSprite.boxGrid(sheet)
		end
	end
	local def = Furniture.defs[typeId]
	local grid = IsoRaster.render(Furniture.boxes(def, rot, itemState), { outline = FURNI_OUTLINE })
	return PixelSprite.fromGrid(grid, pixelSize, opts), grid
end

local function itemDepth(item): number
	local def = Furniture.defs[item.type]
	local w, d = Furniture.footprint(def, item.rot)
	return Iso.depth(item.x + (w - 1) / 2, item.y + (d - 1) / 2)
end

local function placeSprite(sprite: GuiObject, grid, ax: number, ay: number)
	sprite.Position = artToRoom(ax - grid.ox, ay - grid.oy)
end

function RoomView.addItem(item)
	RoomView.removeItem(item.id)
	local sprite, grid = furnitureSprite(item.type, item.rot, item.state, nil)
	local h = RoomGrid.height(state.grid, item.x, item.y) or 0
	local ax, ay = Iso.project(item.x, item.y, h * Config.STEP_HEIGHT)
	placeSprite(sprite, grid, ax, ay)
	local depth = itemDepth(item)
	sprite.ZIndex = zFor(depth, 0)
	sprite.Name = "Item" .. item.id
	sprite.Parent = layers.Entities
	itemViews[item.id] = { sprite = sprite, grid = grid, ax = ax, ay = ay, depth = depth }
end

function RoomView.removeItem(id: number)
	local view = itemViews[id]
	if view then
		view.sprite:Destroy()
		itemViews[id] = nil
	end
end

-- Where an avatar's feet are drawn, in art pixels.
local function avatarFeet(avatar): (number, number)
	local cx, cy = Iso.tileCenter(state.grid, avatar.x, avatar.y)
	return cx, cy + 2 - (avatar.sit and avatar.seatZ or 0)
end

local function buildAvatarPose(view, pose: string)
	local avatar = view.avatar
	if Art.avatar then
		local img = PixelSprite.fromSheet(Art.avatar, pose .. "_" .. view.dir, pixelSize)
		if img then
			return img, PixelSprite.boxGrid(Art.avatar)
		end
	end
	local grid = AvatarArt.build(avatar.figure, pose, view.dir)
	return PixelSprite.fromGrid(grid, pixelSize), grid
end

local function setLook(view, pose: string, dir: number)
	if view.dir ~= dir then
		for _, v in pairs(view.variants) do
			v.sprite:Destroy()
		end
		view.variants = {}
		view.dir = dir
		view.pose = nil
	end
	if view.pose == pose then
		return
	end
	local variant = view.variants[pose]
	if not variant then
		local sprite, grid = buildAvatarPose(view, pose)
		sprite.Position = UDim2.fromOffset(-grid.ox * pixelSize, -grid.oy * pixelSize)
		sprite.Parent = view.container
		variant = { sprite = sprite, grid = grid }
		view.variants[pose] = variant
	end
	for name, v in pairs(view.variants) do
		v.sprite.Visible = name == pose
	end
	view.pose = pose
	view.grid = variant.grid
end

function RoomView.addAvatar(avatar)
	RoomView.removeAvatar(avatar.userId)
	local container = Instance.new("Frame")
	container.Name = "Avatar" .. avatar.userId
	container.BackgroundTransparency = 1
	container.Size = UDim2.fromOffset(0, 0)
	local view = {
		avatar = avatar,
		container = container,
		variants = {},
		dir = -1,
		pose = nil,
		grid = nil,
		movingUntil = 0,
		tween = nil,
		depth = Iso.depth(avatar.x, avatar.y),
		finalDepth = nil,
	}
	avatarViews[avatar.userId] = view
	local fx, fy = avatarFeet(avatar)
	container.Position = artToRoom(fx, fy)
	container.ZIndex = zFor(view.depth, 5)
	setLook(view, if avatar.sit then "sit" else "stand", avatar.dir)
	container.Parent = layers.Entities
end

function RoomView.removeAvatar(userId: number)
	local view = avatarViews[userId]
	if view then
		if view.tween then
			view.tween:Cancel()
		end
		view.container:Destroy()
		avatarViews[userId] = nil
	end
end

-- The avatar took one step (state already updated): glide to the new tile.
function RoomView.stepAvatar(avatar, duration: number)
	local view = avatarViews[avatar.userId]
	if not view then
		return
	end
	view.avatar = avatar
	local fx, fy = avatarFeet(avatar)
	if view.tween then
		view.tween:Cancel()
	end
	view.tween = TweenService:Create(view.container, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Position = artToRoom(fx, fy),
	})
	view.tween:Play()
	view.movingUntil = os.clock() + duration
	-- Draw on top of both tiles while between them, then settle.
	local newDepth = Iso.depth(avatar.x, avatar.y)
	view.depth = math.max(view.depth, newDepth)
	view.finalDepth = newDepth
	view.container.ZIndex = zFor(view.depth, 5)
	setLook(view, view.pose or "stand", avatar.dir)
end

-- The avatar's whole state changed (stopped, sat down, stood up).
function RoomView.updateAvatar(avatar)
	local view = avatarViews[avatar.userId]
	if not view then
		RoomView.addAvatar(avatar)
		return
	end
	view.avatar = avatar
	if os.clock() >= view.movingUntil then
		if view.tween then
			view.tween:Cancel()
		end
		local fx, fy = avatarFeet(avatar)
		view.container.Position = artToRoom(fx, fy)
		view.depth = Iso.depth(avatar.x, avatar.y)
		view.container.ZIndex = zFor(view.depth, 5)
		setLook(view, if avatar.sit then "sit" else "stand", avatar.dir)
	end
end

-- Current feet position of an avatar on screen, in art pixels.
function RoomView.avatarArtPosition(userId: number): (number?, number?)
	local view = avatarViews[userId]
	if not view or not root then
		return nil, nil
	end
	local pos = view.container.Position
	return pos.X.Offset / pixelSize + minX, pos.Y.Offset / pixelSize + minY
end

-- Called every frame: walk animation and settling draw order.
function RoomView.animate()
	local now = os.clock()
	for _, view in pairs(avatarViews) do
		if now < view.movingUntil then
			local frame = math.floor(now / Config.WALK_FRAME_TIME) % 2
			setLook(view, if frame == 0 then "walk1" else "walk2", view.dir)
		else
			if view.finalDepth then
				view.depth = view.finalDepth
				view.finalDepth = nil
				view.container.ZIndex = zFor(view.depth, 5)
			end
			setLook(view, if view.avatar.sit then "sit" else "stand", view.avatar.dir)
		end
	end
end

----------------------------------------------------------------------------
-- Clicking: what is under a point?
----------------------------------------------------------------------------

local function gridHit(grid, left: number, top: number, ax: number, ay: number): boolean
	if not grid then
		return false
	end
	local col = math.floor(ax - left) + 1
	local row = math.floor(ay - top) + 1
	local line = grid.pixels[row]
	return line ~= nil and line[col] ~= nil
end

-- Returns "avatar", userId  or  "item", itemId  or nil.
function RoomView.hitTest(ax: number, ay: number): (string?, number?)
	local best, bestKind, bestId = -math.huge, nil, nil
	for id, view in pairs(itemViews) do
		local z = view.sprite.ZIndex
		if z > best and gridHit(view.grid, view.ax - view.grid.ox, view.ay - view.grid.oy, ax, ay) then
			best, bestKind, bestId = z, "item", id
		end
	end
	for userId, view in pairs(avatarViews) do
		local z = view.container.ZIndex
		if z > best and view.grid then
			local fx, fy = RoomView.avatarArtPosition(userId)
			if fx and gridHit(view.grid, fx - view.grid.ox, fy - view.grid.oy, ax, ay) then
				best, bestKind, bestId = z, "avatar", userId
			end
		end
	end
	return bestKind, bestId
end

----------------------------------------------------------------------------
-- Tile cursor, placement ghost and hover name
----------------------------------------------------------------------------

local function diamondOutline(): IsoRaster.PixelGrid
	local w, h = Config.TILE_W, Config.TILE_H
	local pixels = {}
	for row = 1, h do
		pixels[row] = {}
	end
	-- Walk the four edges of the diamond.
	for col = 1, w do
		local x = col - 0.5
		local dy = (1 - math.abs(x - w / 2) / (w / 2)) * (h / 2)
		local yTop = math.clamp(math.floor(h / 2 - dy) + 1, 1, h)
		local yBottom = math.clamp(math.ceil(h / 2 + dy), 1, h)
		pixels[yTop][col] = CURSOR_COLOR
		pixels[yBottom][col] = CURSOR_COLOR
	end
	return { width = w, height = h, ox = w / 2, oy = 0, pixels = pixels }
end

function RoomView.showCursor(x: number?, y: number?, bad: boolean?)
	if not cursor then
		return
	end
	if x == nil or y == nil or not RoomGrid.exists(state.grid, x, y) then
		cursor.Visible = false
		return
	end
	local h = RoomGrid.height(state.grid, x, y) or 0
	local ax, ay = Iso.project(x, y, h * Config.STEP_HEIGHT)
	cursor.Position = artToRoom(ax - Config.TILE_W / 2, ay)
	cursor.Visible = true
	local color = PixelSprite.toColor3(if bad then CURSOR_BAD_COLOR else CURSOR_COLOR)
	for _, f in ipairs(cursor:GetChildren()) do
		if f:IsA("Frame") then
			f.BackgroundColor3 = color
		end
	end
end

-- Shows a see-through preview of a piece about to be placed.
function RoomView.showGhost(typeId: string?, rot: number?, x: number?, y: number?, ok: boolean?)
	local key = if typeId then typeId .. ":" .. tostring(rot) .. ":" .. tostring(ok) else nil
	if ghost and ghost.key ~= key then
		ghost.sprite:Destroy()
		ghost = nil
	end
	if not typeId or x == nil or y == nil or not RoomGrid.exists(state.grid, x, y) then
		if ghost then
			ghost.sprite.Visible = false
		end
		return
	end
	if not ghost then
		local sprite, grid = furnitureSprite(typeId, rot or 0, 0, {
			transparency = 0.35,
			tint = if ok then nil else CURSOR_BAD_COLOR,
		})
		sprite.Parent = layers.Ghost
		ghost = { key = key, sprite = sprite, grid = grid }
	end
	local h = RoomGrid.height(state.grid, x, y) or 0
	local ax, ay = Iso.project(x, y, h * Config.STEP_HEIGHT)
	placeSprite(ghost.sprite, ghost.grid, ax, ay)
	ghost.sprite.Visible = true
end

function RoomView.showName(userId: number?)
	if not hoverLabel then
		return
	end
	local view = userId and avatarViews[userId]
	if not view then
		hoverLabel.Visible = false
		return
	end
	local fx, fy = RoomView.avatarArtPosition(userId :: number)
	hoverLabel.Text = view.avatar.name
	hoverLabel.Position = artToRoom(fx :: number, (fy :: number) + 4)
	hoverLabel.Visible = true
end

----------------------------------------------------------------------------
-- Building the whole view
----------------------------------------------------------------------------

local function computePixelSize(viewport: Vector2): (number, number)
	local x0, y0, x1, y1 = Iso.roomBounds(state.grid)
	minX, minY = x0, y0
	local w, h = x1 - x0, y1 - y0
	local fit = math.min((viewport.X * 0.96) / w, ((viewport.Y - HUD_SPACE) * 0.94) / h)
	if fit >= 1 then
		return math.floor(fit), 1
	end
	return 1, fit
end

-- (Re)builds everything from the current state. Called at start and when
-- the window size changes.
function RoomView.build(gui: ScreenGui, roomState)
	state = roomState
	if root then
		root:Destroy()
	end
	itemViews = {}
	avatarViews = {}
	ghost = nil

	local viewport = (Workspace.CurrentCamera :: Camera).ViewportSize
	local uiScale
	pixelSize, uiScale = computePixelSize(viewport)
	local x0, y0, x1, y1 = Iso.roomBounds(state.grid)

	local r = Instance.new("Frame")
	r.Name = "Room"
	r.BackgroundTransparency = 1
	-- Centre the room on whole pixels so the pixel art stays sharp.
	local roomW = math.floor((x1 - x0) * pixelSize)
	local roomH = math.floor((y1 - y0) * pixelSize)
	local screen = gui.AbsoluteSize
	r.Position = UDim2.fromOffset(
		math.floor((screen.X - roomW * uiScale) / 2),
		math.floor((screen.Y - HUD_SPACE - roomH * uiScale) / 2)
	)
	r.Size = UDim2.fromOffset(roomW, roomH)
	r.ZIndex = 2
	if uiScale < 1 then
		local s = Instance.new("UIScale")
		s.Scale = uiScale
		s.Parent = r
	end
	root = r

	layers = {}
	for i, name in ipairs({ "Floor", "Cursor", "Entities", "Ghost", "Labels", "Bubbles" }) do
		local layer = Instance.new("Frame")
		layer.Name = name
		layer.BackgroundTransparency = 1
		layer.Size = UDim2.fromScale(1, 1)
		layer.ZIndex = i
		layer.Parent = r
		layers[name] = layer
	end

	-- Floor and walls.
	local floorGrid = IsoRaster.render(RoomArt.floorBoxes(state.grid), { keepOrder = true })
	local floor = PixelSprite.fromGrid(floorGrid, pixelSize)
	floor.Name = "FloorAndWalls"
	placeSprite(floor, floorGrid, 0, 0)
	floor.Parent = layers.Floor

	-- Tile cursor.
	local c = PixelSprite.fromGrid(diamondOutline(), pixelSize)
	c.Name = "TileCursor"
	c.Visible = false
	c.Parent = layers.Cursor
	cursor = c

	-- Hover name tag.
	local label = Instance.new("TextLabel")
	label.Name = "HoverName"
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.BackgroundColor3 = Color3.fromRGB(20, 16, 28)
	label.BackgroundTransparency = 0.2
	label.BorderSizePixel = 0
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.Arcade
	label.TextSize = 7 * pixelSize
	label.Visible = false
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, pixelSize * 2)
	pad.PaddingRight = UDim.new(0, pixelSize * 2)
	pad.PaddingTop = UDim.new(0, pixelSize)
	pad.PaddingBottom = UDim.new(0, pixelSize)
	pad.Parent = label
	label.Parent = layers.Labels
	hoverLabel = label

	for _, item in pairs(state.items) do
		RoomView.addItem(item)
	end
	for _, avatar in pairs(state.avatars) do
		RoomView.addAvatar(avatar)
	end

	r.Parent = gui
	if RoomView.onRebuilt then
		RoomView.onRebuilt()
	end
end

return RoomView
