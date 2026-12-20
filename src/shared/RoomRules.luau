--!strict
-- Rules about the room that both the server and the client need:
-- where you can walk, where furniture fits, where you can sit.
-- The server is the authority; the client uses the same rules to show
-- a green or red preview before asking the server.

local RoomGrid = require(script.Parent.RoomGrid)
local Furniture = require(script.Parent.Furniture)

export type Item = {
	id: number,
	type: string,
	x: number,
	y: number,
	rot: number,
	state: number,
	z: number?, -- art pixels above the floor, when it stands on another piece
	finish: string?, -- a special finish (shared/Rarity)
	serial: number?, -- its number, on a Legendary piece
	tint: number?, -- the colour its owner gave it (Furniture.TINTS)
	stars: number?, -- how far its owner polished it (shared/Polish)
	nx: number?, -- nudged off the middle of its tile, in quarter tiles (-1, 0 or 1)
	ny: number?,
}

export type Avatar = {
	userId: number,
	name: string,
	figure: { number },
	x: number,
	y: number,
	dir: number,
	sit: boolean,
	seatZ: number,
}

export type State = {
	grid: RoomGrid.Grid,
	items: { [number]: Item },
	avatars: { [number]: Avatar },
}

local RoomRules = {}

RoomRules.MAX_STACK = 62 -- art pixels: nothing may reach higher than this (the walls are 70)

function RoomRules.itemCovers(item: Item, x: number, y: number): boolean
	local def = Furniture.defs[item.type]
	if not def then
		return false
	end
	local w, d = Furniture.footprint(def, item.rot)
	return x >= item.x and x < item.x + w and y >= item.y and y < item.y + d
end

-- The piece on a tile (or nil). Pieces can stand on each other: this is the
-- one on top. `ignore` is a piece's id, or a set of ids, to look past.
function RoomRules.itemAt(state: State, x: number, y: number, ignore: any?): Item?
	local best: Item? = nil
	for id, item in pairs(state.items) do
		local skip = if type(ignore) == "table" then ignore[id] else id == ignore
		if not skip and RoomRules.itemCovers(item, x, y) and (not best or (item.z or 0) > (best.z or 0)) then
			best = item
		end
	end
	return best
end

function RoomRules.isWalkable(state: State, x: number, y: number): boolean
	if not RoomGrid.exists(state.grid, x, y) then
		return false
	end
	for _, item in pairs(state.items) do
		if RoomRules.itemCovers(item, x, y) then
			local def = Furniture.defs[item.type]
			if not def or not def.walkable then
				return false
			end
		end
	end
	return true
end

-- Returns the seat on a tile, if there is one (on top, and reachable).
function RoomRules.seatAt(state: State, x: number, y: number): (Item?, Furniture.Def?)
	local item = RoomRules.itemAt(state, x, y)
	if item then
		local def = Furniture.defs[item.type]
		if def and def.seat and RoomRules.isWalkable(state, x, y) then
			return item, def
		end
	end
	return nil, nil
end

-- How high (art pixels) someone standing on a tile is lifted by a rug, a
-- dance floor or a booth.
function RoomRules.liftAt(state: State, x: number, y: number): number
	local lift = 0
	for _, item in pairs(state.items) do
		if RoomRules.itemCovers(item, x, y) then
			local def = Furniture.defs[item.type]
			lift = math.max(lift, (item.z or 0) + (def.top or def.step or 0))
		end
	end
	return lift
end

function RoomRules.avatarOn(state: State, x: number, y: number): boolean
	for _, avatar in pairs(state.avatars) do
		if avatar.x == x and avatar.y == y then
			return true
		end
	end
	return false
end

-- A piece and everything standing on it, as a set of ids.
function RoomRules.stackOn(state: State, base: Item): { [number]: boolean }
	local set = { [base.id] = true }
	local grew = true
	while grew do
		grew = false
		for id, item in pairs(state.items) do
			if not set[id] then
				for lowerId in pairs(set) do
					local lower = state.items[lowerId]
					if lower and (item.z or 0) > (lower.z or 0) then
						local lw, ld = Furniture.footprint(Furniture.defs[lower.type], lower.rot)
						local w, d = Furniture.footprint(Furniture.defs[item.type], item.rot)
						if item.x < lower.x + lw and lower.x < item.x + w and item.y < lower.y + ld and lower.y < item.y + d then
							set[id] = true
							grew = true
							break
						end
					end
				end
			end
		end
	end
	return set
end

-- Can a piece of type `def` go at (x, y) with rotation `rot`? Also returns
-- why not, or how high it would stand (on a table, a rug...).
-- ignoreId = the piece being moved: it and whatever stands on it don't count.
function RoomRules.canPlace(state: State, def: Furniture.Def, x: number, y: number, rot: number, ignoreId: number?): (boolean, string?, number?)
	if not Furniture.isAllowedRotation(def, rot) then
		return false, "rotation", nil
	end
	local moving = ignoreId and state.items[ignoreId]
	local ignore = if moving then RoomRules.stackOn(state, moving) else nil
	local baseHeight: number? = nil
	local support: number? = nil
	for _, t in ipairs(Furniture.tiles(def, x, y, rot)) do
		local tx, ty = t[1], t[2]
		local h = RoomGrid.height(state.grid, tx, ty)
		if h == nil then
			return false, "no floor", nil
		end
		if baseHeight == nil then
			baseHeight = h
		elseif baseHeight ~= h then
			return false, "uneven floor", nil
		end
		if (tx == state.grid.door.x and ty == state.grid.door.y) or RoomGrid.doorAt(state.grid, tx, ty) then
			return false, "doorway", nil
		end
		local under = RoomRules.itemAt(state, tx, ty, ignore)
		local here = 0
		if under then
			local underDef = Furniture.defs[under.type]
			if not underDef.top then
				return false, "occupied", nil
			end
			here = (under.z or 0) + underDef.top
		end
		if support == nil then
			support = here
		elseif math.abs(support - here) > 0.01 then
			return false, "uneven", nil
		end
		if not def.walkable and RoomRules.avatarOn(state, tx, ty) then
			return false, "someone is standing there", nil
		end
	end
	local z = support or 0
	if z > 0 and z + Furniture.height(def) > RoomRules.MAX_STACK then
		return false, "too high", nil
	end
	return true, nil, z
end

-- After a piece was moved or taken away: whatever stood on it drops down.
-- Returns the pieces whose height changed.
function RoomRules.settle(state: State): { Item }
	local sorted = {}
	for _, item in pairs(state.items) do
		table.insert(sorted, item)
	end
	table.sort(sorted, function(a, b)
		local az, bz = a.z or 0, b.z or 0
		return if az ~= bz then az < bz else a.id < b.id
	end)
	local changed = {}
	for i, item in ipairs(sorted) do
		local z = 0
		if (item.z or 0) > 0 then
			local w, d = Furniture.footprint(Furniture.defs[item.type], item.rot)
			for j = 1, i - 1 do
				local lower = sorted[j]
				local lowerDef = Furniture.defs[lower.type]
				local lw, ld = Furniture.footprint(lowerDef, lower.rot)
				if item.x < lower.x + lw and lower.x < item.x + w and item.y < lower.y + ld and lower.y < item.y + d then
					z = math.max(z, (lower.z or 0) + (lowerDef.top or Furniture.height(lowerDef)))
				end
			end
		end
		if math.abs(z - (item.z or 0)) > 0.01 then
			item.z = z
			table.insert(changed, item)
		end
	end
	return changed
end

-- Direction (0-3) for a step from one tile to the next.
-- 0 = +x (down-right on screen), 1 = +y (down-left), 2 = -x (up-left), 3 = -y (up-right).
function RoomRules.directionOf(dx: number, dy: number, current: number): number
	if dx > 0 then
		return 0
	elseif dx < 0 then
		return if dy > 0 then 1 else 2
	elseif dy > 0 then
		return 1
	elseif dy < 0 then
		return 3
	end
	return current
end

return RoomRules
