--!strict
-- The guide's big arrow: it hops over the thing to click next. It is drawn on
-- the screen, so no wall, plant or door sign can hide it, and when the thing
-- is out of view it waits at the edge and points the way.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Glyphs = require(script.Parent.Glyphs)

local Pointer = {}

local EDGE = Vector2.new(110, 130) -- how far from the sides it stays (the menus are there)
local TOP = 150 -- the guide's line of text is above this

local top: Vector3? = nil
local foot: Vector3? = nil
local sign = 0 -- pixels of door sign to hop over

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxPointer"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -1 -- under the menus
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local arrow = Instance.new("Frame")
arrow.Name = "Arrow"
arrow.BackgroundTransparency = 1
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.Size = UDim2.fromOffset(64, 64)
arrow.Parent = gui
Glyphs.make("pointer", 2).Parent = arrow

-- `over` is where the arrow floats, `floor` the foot of the same thing.
-- nil puts it away.
function Pointer.at(over: Vector3?, floor: Vector3?, person: boolean?)
	top, foot = over, floor
	sign = if person then 0 else 26
	gui.Enabled = over ~= nil
end

RunService.RenderStepped:Connect(function()
	local camera = Workspace.CurrentCamera
	if not top or not foot or not camera then
		return
	end
	local view = camera.ViewportSize
	local hop = math.abs(math.sin(os.clock() * 4)) * 14
	local p, low = camera:WorldToViewportPoint(top), camera:WorldToViewportPoint(foot)
	local x, y = p.X, p.Y - sign - 30
	if low.Z > 0 and low.X > EDGE.X and low.X < view.X - EDGE.X and low.Y > TOP and low.Y < view.Y - EDGE.Y then
		if y > TOP then
			arrow.Position = UDim2.fromOffset(x, y - hop)
			arrow.Rotation = 0
		else -- no room above it: from below, pointing up
			arrow.Position = UDim2.fromOffset(low.X, low.Y + 44 + hop)
			arrow.Rotation = 180
		end
		return
	end
	-- Out of view: at the edge, pointing there.
	local middle = view / 2
	local way = Vector2.new(low.X, low.Y) - middle
	if low.Z <= 0 then
		way = -way
	end
	local half = Vector2.new(middle.X - EDGE.X - 20, middle.Y - TOP)
	local scale = math.min(half.X / math.max(math.abs(way.X), 1), half.Y / math.max(math.abs(way.Y), 1), 1)
	local at = middle + way * scale
	local dir = if way.Magnitude > 1 then way.Unit else Vector2.new(0, 1)
	arrow.Position = UDim2.fromOffset(at.X + dir.X * (hop - 14), at.Y + dir.Y * (hop - 14))
	arrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) - 90
end)

return Pointer
