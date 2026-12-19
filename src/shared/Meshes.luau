--!strict
-- Finds the detailed pieces made in Blender (see tools/blender).
-- They live in ReplicatedStorage.FurnitureModels inside the place file, as
-- MeshParts named after the piece. A piece's pivot is its tile corner on the
-- floor, facing +X. If one is missing, World3D draws simple blocks instead.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Meshes = {}

local function template(name: string): MeshPart?
	local folder = ReplicatedStorage:FindFirstChild("FurnitureModels")
	local found = folder and folder:FindFirstChild(name)
	return if found and found:IsA("MeshPart") then found else nil
end

function Meshes.has(name: string): boolean
	return template(name) ~= nil
end

-- Copies a piece into `parent` with its corner at `at`; nil if it's missing.
-- It can be stretched (scale) and painted with another picture (texture).
function Meshes.place(parent: Instance, name: string, at: CFrame, scale: Vector3?, texture: string?): MeshPart?
	local source = template(name)
	if not source then
		return nil
	end
	local p = source:Clone()
	if scale then
		p.Size *= scale
		p.PivotOffset = p.PivotOffset.Rotation + p.PivotOffset.Position * scale
	end
	if texture then
		p.TextureID = texture
	end
	p:PivotTo(at)
	p.Parent = parent
	return p
end

-- Makes a piece glow and light up its surroundings.
function Meshes.glow(p: BasePart, color: Color3, lightColor: Color3, range: number, brightness: number, flicker: boolean?)
	p.Material = Enum.Material.Neon
	p.Color = color
	p.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = lightColor
	light.Range = range
	light.Brightness = brightness
	light.Parent = p
	if flicker then
		light:SetAttribute("Flicker", brightness) -- the client makes it dance
		light:AddTag("HabloxFlicker")
	else
		light:SetAttribute("Breath", brightness) -- a lamp's glow swells and settles, very gently
		light:AddTag("HabloxBreath")
	end
end

return Meshes
