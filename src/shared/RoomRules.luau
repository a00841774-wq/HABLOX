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

function RoomRules.itemCovers(item: Item, x: number, y: number): boolean
	local def = Furniture.defs[item.type]
	if not def then
		return false
	end
	local w, d = Furniture.footprint(def, item.rot)
	return x >= item.x and x < item.x + w and y >= item.y and y < item.y + d
end

-- The furniture piece on a tile (or nil).
function RoomRules.itemAt(state: State, x: number, y: number, ignoreId: number?): Item?
	for id, item in pairs(state.items) do
		if id ~= ignoreId and RoomRules.itemCovers(item, x, y) then
			return item
		end
	end
	return nil
end

function RoomRules.isWalkable(state: State, x: number, y: number): boolean
	if not RoomGrid.exists(state.grid, x, y) then
		return false
	end
	local item = RoomRules.itemAt(state, x, y)
	if item then
		local def = Furniture.defs[item.type]
		return def ~= nil and def.walkable
	end
	return true
end

-- Returns the seat on a tile, if there is one.
function RoomRules.seatAt(state: State, x: number, y: number): (Item?, Furniture.Def?)
	local item = RoomRules.itemAt(state, x, y)
	if item then
		local def = Furniture.defs[item.type]
		if def and def.seat then
			return item, def
		end
	end
	return nil, nil
end

function RoomRules.avatarOn(state: State, x: number, y: number): boolean
	for _, avatar in pairs(state.avatars) do
		if avatar.x == x and avatar.y == y then
			return true
		end
	end
	return false
end

-- Can a piece of type `def` go at (x, y) with rotation `rot`?
-- ignoreId lets a piece be checked against everything except itself (for rotating).
function RoomRules.canPlace(state: State, def: Furniture.Def, x: number, y: number, rot: number, ignoreId: number?): (boolean, string?)
	if not Furniture.isAllowedRotation(def, rot) then
		return false, "rotation"
	end
	local baseHeight: number? = nil
	for _, t in ipairs(Furniture.tiles(def, x, y, rot)) do
		local tx, ty = t[1], t[2]
		local h = RoomGrid.height(state.grid, tx, ty)
		if h == nil then
			return false, "no floor"
		end
		if baseHeight == nil then
			baseHeight = h
		elseif baseHeight ~= h then
			return false, "uneven floor"
		end
		if (tx == state.grid.door.x and ty == state.grid.door.y) or RoomGrid.doorAt(state.grid, tx, ty) then
			return false, "doorway"
		end
		if RoomRules.itemAt(state, tx, ty, ignoreId) then
			return false, "occupied"
		end
		if not def.walkable and RoomRules.avatarOn(state, tx, ty) then
			return false, "someone is standing there"
		end
	end
	return true, nil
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
