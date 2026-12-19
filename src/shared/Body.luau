--!strict
-- Where a character's body goes when it stands or sits on a spot.
-- Characters are moved by us, not by physics, so they glide in straight
-- lines between tile centres and never bump into or sink into furniture.

local Body = {}

-- Height of the HumanoidRootPart's middle above the feet (standing) or
-- above the cushion (sitting).
function Body.height(character: Model, sit: boolean): number
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return 3
	end
	local half = root.Size.Y / 2
	if sit then
		return half * 1.5
	elseif humanoid.RigType == Enum.HumanoidRigType.R6 then
		return half * 3 + humanoid.HipHeight
	end
	return half + humanoid.HipHeight
end

-- spot = where the feet (or the seat of the trousers) go, look = facing.
function Body.frame(spot: Vector3, look: Vector3, height: number): CFrame
	local at = spot + Vector3.new(0, height, 0)
	return CFrame.lookAt(at, at + look)
end

return Body
