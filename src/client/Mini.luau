-- Small models of whole rooms, for pictures: the gallery's frames and the
-- cinema's trailers. They are built from the same pieces as the real rooms.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Furniture = require(Shared.Furniture)
local RoomGrid = require(Shared.RoomGrid)
local World3D = require(Shared.World3D)

local Mini = {}

export type Mini = { model: Model, width: number, depth: number, high: number } -- in studs

local AT_ONCE = 10 -- pieces built in one frame

-- Only what can be seen in a picture stays.
local function strip(root: Instance)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") then
			for _, tag in ipairs(CollectionService:GetTags(d)) do
				d:RemoveTag(tag)
			end
			if d.Transparency >= 1 then
				d:Destroy()
			end
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
			d:Destroy()
		end
	end
end

-- Takes a few frames (call it from its own thread). `alive` can stop it.
function Mini.build(layout: any, items: { any }, alive: (() -> boolean)?): Mini?
	local grid = RoomGrid.fromLayout(layout)
	grid.origin = Vector3.zero
	local model = Instance.new("Model")
	local ok = pcall(function()
		local room = World3D.buildRoom(grid)
		for _, name in ipairs({ "WallsFX", "WallsFZ" }) do
			local far = room:FindFirstChild(name)
			if far then
				far:Destroy()
			end
		end
		strip(room)
		room.Parent = model
	end)
	if not ok then
		return nil
	end
	-- What stands on the floor first, then what stands on top of it: the
	-- saved heights are already right, so the order does not matter here.
	for i, item in ipairs(items) do
		if i % AT_ONCE == 0 then
			task.wait()
			if alive and not alive() then
				model:Destroy()
				return nil
			end
		end
		if Furniture.defs[item.type] then
			pcall(function()
				local piece = World3D.buildItem(grid, item.type, item.x, item.y, item.rot, item.state or 0, item.z or 0, item.tint)
				strip(piece)
				piece.Parent = model
			end)
		end
	end
	local T = World3D.TILE
	return { model = model, width = grid.width * T, depth = grid.depth * T, high = 8 }
end

-- The whole room from above, like the game itself shows it.
function Mini.camera(mini: Mini, aspect: number): Camera
	local camera = Instance.new("Camera")
	camera.FieldOfView = 20
	local middle = Vector3.new(mini.width / 2, 3.4, mini.depth / 2)
	local across = (mini.width + mini.depth) * 0.71 + 2
	local tall = across * 0.63 + 11
	local far = math.max(across / aspect, tall) / 2 / math.tan(math.rad(10))
	camera.CFrame = CFrame.lookAt(middle + Vector3.new(1, 1.15, 1).Unit * far, middle)
	return camera
end

function Mini.view(parent: Instance, mini: Mini, aspect: number): ViewportFrame
	local view = Instance.new("ViewportFrame")
	view.BackgroundColor3 = Color3.fromRGB(24, 20, 34)
	view.BorderSizePixel = 0
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient, view.LightColor = Color3.fromRGB(172, 164, 158), Color3.fromRGB(120, 112, 100)
	view.LightDirection = Vector3.new(-0.4, -1, -0.7)
	local camera = Mini.camera(mini, aspect)
	camera.Parent = view
	view.CurrentCamera = camera
	mini.model:Clone().Parent = view
	view.Parent = parent
	return view
end

-- Where a piece of this room stands: its corner on the floor, facing +X, just
-- as its Blender parts are drawn.
function Mini.frame(grid: any, item: any): CFrame
	local def = Furniture.defs[item.type]
	local T = World3D.TILE
	local w, d = Furniture.footprint(def, item.rot)
	local O = World3D.originOf(grid)
	return CFrame.new(O.X + item.x * T + w * T / 2, World3D.tileTop(grid, item.x, item.y), O.Z + item.y * T + d * T / 2)
		* CFrame.Angles(0, -item.rot * math.pi / 2, 0)
		* CFrame.new(-def.footprint.w * T / 2, 0, -def.footprint.d * T / 2)
end

-- A flat picture on that piece: `size` studs wide and high, seen from its front.
function Mini.sheet(parent: Instance, at: CFrame, wide: number, high: number, pixels: number): (SurfaceGui, Part)
	local p = Instance.new("Part")
	p.Name = "Sheet"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(0.05, high, wide)
	p.CFrame = at
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Right
	face.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	face.CanvasSize = Vector2.new(math.round(wide * pixels), math.round(high * pixels))
	face.LightInfluence = 0
	face.ClipsDescendants = true
	face.ResetOnSpawn = false
	-- (Roblox only draws little 3D pictures on a surface when it sits in
	-- PlayerGui; it goes away together with its sheet)
	face.Adornee = p
	face.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	p.Destroying:Once(function()
		face:Destroy()
	end)
	p.Parent = parent
	return face, p
end

return Mini
