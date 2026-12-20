--!strict
-- The lost keys (shared/Hunt) on our screen: the key turning in the air where
-- it lies, and a small card with how many we found and where to look next.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Meshes = require(Shared.Meshes)
local RoomRules = require(Shared.RoomRules)
local Text = require(Shared.Text)
local World3D = require(Shared.World3D)
local Feel = require(script.Parent.Feel)
local Fit = require(script.Parent.Fit)
local Hud = require(script.Parent.Hud)

local Hunt = {}
Hunt.onTake = (function() end) :: () -> ()
Hunt.onGo = (function(_roomId: string) end) :: (string) -> ()

local kit = (Hud :: any).kit
local KEY = { { "huntKey", "ffc23c" }, { "huntTag", "d8392f" }, { "huntTagMark", "fff0d2" } }
local SCALE = 1.2

local state: any = nil
local last: any = { on = false }
local ends = 0 -- os.clock when it is over
local shown, quiet = true, true

local gui = Instance.new("ScreenGui")
gui.Name = "HabloxHunt"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = -1
gui.Enabled = false
Fit.attach(gui)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local card = Instance.new("TextButton")
card.Name = "Card"
card.Position, card.Size = UDim2.fromOffset(252, 62), UDim2.fromOffset(196, 52)
card.BackgroundColor3 = kit.PANEL
card.BackgroundTransparency = 0.15
card.BorderSizePixel = 0
card.Text = ""
kit.round(card, 12)
kit.outline(card, Color3.fromRGB(255, 210, 90), 1, 0.4)
card.Parent = gui
local function line(y: number, size: number, color: Color3, side: Enum.TextXAlignment): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position, t.Size = UDim2.fromOffset(12, y), UDim2.new(1, -24, 0, 18)
	t.Font, t.TextSize, t.TextColor3 = Enum.Font.Arcade, size, color
	t.TextXAlignment = side
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = card
	return t
end
local title = line(7, 14, kit.ACCENT, Enum.TextXAlignment.Left)
local clock = line(7, 13, kit.LIGHT, Enum.TextXAlignment.Right)
local hint = line(27, 12, kit.LIGHT, Enum.TextXAlignment.Left)

----------------------------------------------------------------------------
-- The key in the room
----------------------------------------------------------------------------

local model: Model? = nil
local parts: { BasePart } = {}
local base = Vector3.zero
local turning: RBXScriptConnection? = nil

local function hideKey()
	if turning then
		turning:Disconnect()
		turning = nil
	end
	if model then
		model:Destroy()
		model = nil
	end
	parts = {}
end

local function showKey(x: number, y: number)
	hideKey()
	local m = Instance.new("Model")
	m.Name = "LostKey"
	for _, info in ipairs(KEY) do
		local p = Meshes.place(m, info[1], CFrame.new(), Vector3.one * SCALE)
		if p then
			p.Color = Color3.fromHex(info[2])
			p.Material = Enum.Material.SmoothPlastic
			p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored = false, false, false, true
			table.insert(parts, p)
		end
	end
	if parts[1] then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 205, 100), 9, 1.2
		light.Parent = parts[1]
		local glitter = Instance.new("ParticleEmitter")
		glitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		glitter.Color = ColorSequence.new(Color3.fromRGB(255, 225, 140))
		glitter.LightEmission = 0.7
		glitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		glitter.Lifetime = NumberRange.new(0.7, 1.2)
		glitter.Speed = NumberRange.new(0.6, 1.4)
		glitter.SpreadAngle = Vector2.new(180, 180)
		glitter.Rate = 5
		glitter.Parent = parts[1]
	end
	base = World3D.standSpot(state.grid, x, y, RoomRules.liftAt(state, x, y))
	m.Parent = Workspace
	model = m
	turning = RunService.RenderStepped:Connect(function()
		local t = os.clock()
		local at = CFrame.new(base + Vector3.new(0, 0.7 + 0.22 * math.sin(t * 2), 0)) * CFrame.Angles(0, t * 1.6, 0)
		for _, p in ipairs(parts) do
			p:PivotTo(at)
		end
	end)
end

-- Was the key pressed at this point of the screen?
function Hunt.press(point: Vector2): boolean
	local camera = Workspace.CurrentCamera
	if not model or not camera then
		return false
	end
	local middle = camera:WorldToViewportPoint(base + Vector3.new(0, 2.2, 0))
	local top = camera:WorldToViewportPoint(base + Vector3.new(0, 3.9, 0))
	local reach = math.max(24, math.abs(top.Y - middle.Y) * 1.15)
	if middle.Z <= 0 or (Vector2.new(middle.X, middle.Y) - point).Magnitude > reach then
		return false
	end
	Feel.play("click")
	Hunt.onTake()
	return true
end

----------------------------------------------------------------------------
-- The card
----------------------------------------------------------------------------

local function paint()
	gui.Enabled = last.on and shown and not quiet and not (gui.Parent :: Instance):GetAttribute("StoreOpen")
	if not last.on then
		return
	end
	title.Text = Text.get("hunt.title", { n = last.got, m = last.all })
	if last.got >= last.all then
		hint.Text = Text.get("hunt.done")
	elseif last.here then
		hint.Text = Text.get("hunt.here")
	elseif last.hint then
		hint.Text = Text.get("hunt.try", { name = Text.get("room." .. string.gsub(last.hint, "^venue:", "")) })
	end
end

local function place()
	if last.on and last.here and state and not quiet then
		showKey(last.here.x, last.here.y)
	else
		hideKey()
	end
	paint()
end

function Hunt.set(data: any)
	last = data
	ends = os.clock() + (data.left or 0)
	place()
	if quiet or not data.on then
		return
	end
	if data.full then
		Feel.play("rare")
		Hud.celebrate(Text.get("hunt.all"), Text.get(if data.crate then "hunt.allCrate" else "hunt.allSub"))
	elseif data.found then
		Feel.play("place")
		Hud.toast(Text.get("hunt.found", { n = data.got, m = data.all }))
	elseif data.began then
		Feel.play("ui")
		Hud.toast(Text.get("hunt.began"))
	end
end

-- We are in another room now; the server says if a key lies here.
function Hunt.setRoom(newState: any)
	state = newState
	last.here = nil
	hideKey()
end

-- (the first guide comes first)
function Hunt.setQuiet(on: boolean)
	if quiet ~= on then
		quiet = on
		place()
	end
end

function Hunt.setShown(on: boolean)
	shown = on
	paint()
end

card.Activated:Connect(function()
	if not last.here and last.hint and last.got < last.all then
		Hunt.onGo(last.hint)
	end
end)

Players.LocalPlayer:WaitForChild("PlayerGui"):GetAttributeChangedSignal("StoreOpen"):Connect(paint)

task.spawn(function()
	while true do
		if last.on then
			local left = math.max(0, math.floor(ends - os.clock()))
			clock.Text = string.format("%d:%02d", left // 60, left % 60)
		end
		task.wait(0.5)
	end
end)

return Hunt
