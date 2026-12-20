--!strict
-- Furniture for the strip that rolls when a crate opens. Its pictures are
-- real models, and one that was never shown yet takes a moment to arrive, so
-- a few of every rarity are fetched quietly after joining and the strip
-- fills up with those.

local ContentProvider = game:GetService("ContentProvider")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Furniture = require(Shared.Furniture)
local Rarity = require(Shared.Rarity)
local RoomGrid = require(Shared.RoomGrid)
local Sets = require(Shared.Sets)
local World3D = require(Shared.World3D)

local Reel = {}

local OF_EACH = 8 -- pieces of every rarity
local last = ""
local ready: { [string]: { string } } = {}

-- A piece of this rarity whose picture shows at once (nil: none came yet).
function Reel.pick(tier: string): string?
	local list = ready[tier]
	if not list or #list == 0 then
		return nil
	end
	local id = list[math.random(1, #list)]
	if id == last then -- never the same one twice in a row
		id = list[(table.find(list, id) :: number) % #list + 1]
	end
	last = id
	return id
end

function Reel.start(grid: RoomGrid.Grid)
	task.spawn(function()
		task.wait(12) -- the hotel itself comes first
		local pools: { [string]: { string } } = {}
		for _, id in ipairs(Furniture.order) do
			if Rarity.ownable(id) and not Furniture.defs[id].earn and Sets.out(id, os.time()) then
				local tier = Rarity.of(id).id
				pools[tier] = pools[tier] or {}
				table.insert(pools[tier], id)
			end
		end
		-- One of each rarity, round after round, so every rarity has some early.
		for _ = 1, OF_EACH do
			for tier, pool in pairs(pools) do
				if #pool > 0 then
					local id = table.remove(pool, math.random(1, #pool)) :: string
					local ok = pcall(function()
						local def = Furniture.defs[id]
						local model = World3D.buildItem(grid, id, 0, 0, def.rotations[1], 0)
						ContentProvider:PreloadAsync({ model })
						model:Destroy()
					end)
					if ok then
						ready[tier] = ready[tier] or {}
						table.insert(ready[tier], id)
					end
					task.wait(0.25)
				end
			end
		end
	end)
end

return Reel
