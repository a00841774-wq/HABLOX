--!strict
-- Small screens: everything on the screen shrinks together, so the menus
-- fit a phone the way they fit a computer. Sizes and places are written for
-- a computer and never need to know.

local Workspace = game:GetService("Workspace")

local Fit = {}

local now = 1
local watchers: { () -> () } = {}

local function measure(): number
	local camera = Workspace.CurrentCamera
	local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	if view.X < 10 or view.Y < 10 then
		return 1 -- the screen is not there yet
	end
	return math.clamp(math.min(view.X / 900, view.Y / 560), 0.55, 1)
end

-- How much smaller than on a computer everything is drawn (1 = full size).
function Fit.scale(): number
	return now
end

-- Calls fn now, and again each time the screen changes.
function Fit.watch(fn: () -> ())
	table.insert(watchers, fn)
	fn()
end

-- Shrinks a whole ScreenGui (its full-screen pieces stay full-screen).
function Fit.attach(gui: ScreenGui)
	local scale = Instance.new("UIScale")
	scale.Name = "Fit"
	scale.Parent = gui
	Fit.watch(function()
		scale.Scale = now
	end)
end

-- A full-screen layer whose offsets are real screen pixels again, for things
-- that fly between places measured on the screen.
function Fit.raw(layer: GuiObject)
	local scale = Instance.new("UIScale")
	scale.Parent = layer
	Fit.watch(function()
		scale.Scale = 1 / now
		layer.Size = UDim2.fromScale(now, now)
	end)
end

local function update()
	local fresh = measure()
	if fresh ~= now then
		now = fresh
		for _, fn in ipairs(watchers) do
			fn()
		end
	end
end

local function follow()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	end
	update()
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(follow)
follow()

return Fit
