--!strict
-- A* pathfinding on the tile grid, with diagonal moves.
-- Rules: you can step up or down one height level at a time, and you can't
-- cut a corner diagonally past a blocked tile. Seats are only for sitting:
-- you get on and off at the front or the sides, and never walk across them.

local RoomGrid = require(script.Parent.RoomGrid)
local RoomRules = require(script.Parent.RoomRules)

local Pathfinder = {}

local MAX_NODES = 4000

local NEIGHBOURS = {
	{ 1, 0 },
	{ -1, 0 },
	{ 0, 1 },
	{ 0, -1 },
	{ 1, 1 },
	{ 1, -1 },
	{ -1, 1 },
	{ -1, -1 },
}

local function key(x: number, y: number): number
	return y * 1000 + x
end

local function canStep(state: RoomRules.State, fx: number, fy: number, tx: number, ty: number): boolean
	if not RoomRules.isWalkable(state, tx, ty) then
		return false
	end
	local h1 = RoomGrid.height(state.grid, fx, fy) or 0
	local h2 = RoomGrid.height(state.grid, tx, ty) or 0
	if math.abs(h1 - h2) > 1 then
		return false
	end
	if fx ~= tx and fy ~= ty then
		-- Diagonal: both side tiles must be walkable too.
		if not RoomRules.isWalkable(state, tx, fy) or not RoomRules.isWalkable(state, fx, ty) then
			return false
		end
	end
	return true
end

-- Directions by rotation, the same as in World3D.
local FRONT = { [0] = { 1, 0 }, [1] = { 0, 1 }, [2] = { -1, 0 }, [3] = { 0, -1 } }

-- Is going between a seat and the tile next to it (dx, dy away) allowed?
local function besideSeat(rot: number, dx: number, dy: number): boolean
	local f = FRONT[rot]
	if dx ~= 0 and dy ~= 0 then
		return false
	end
	return not (dx == -f[1] and dy == -f[2])
end

local function seatStepOk(state: RoomRules.State, fx: number, fy: number, tx: number, ty: number, gx: number, gy: number): boolean
	local to = RoomRules.seatAt(state, tx, ty)
	if to and (tx ~= gx or ty ~= gy or not besideSeat(to.rot, fx - tx, fy - ty)) then
		return false
	end
	local from = RoomRules.seatAt(state, fx, fy)
	return not from or besideSeat(from.rot, tx - fx, ty - fy)
end

-- Small binary heap keyed by f-score.
local function push(heap: { { number } }, node: { number })
	table.insert(heap, node)
	local i = #heap
	while i > 1 do
		local parent = i // 2
		if heap[parent][1] <= heap[i][1] then
			break
		end
		heap[parent], heap[i] = heap[i], heap[parent]
		i = parent
	end
end

local function pop(heap: { { number } }): { number }?
	local n = #heap
	if n == 0 then
		return nil
	end
	local top = heap[1]
	heap[1] = heap[n]
	heap[n] = nil
	n -= 1
	local i = 1
	while true do
		local l, r = i * 2, i * 2 + 1
		local smallest = i
		if l <= n and heap[l][1] < heap[smallest][1] then
			smallest = l
		end
		if r <= n and heap[r][1] < heap[smallest][1] then
			smallest = r
		end
		if smallest == i then
			break
		end
		heap[smallest], heap[i] = heap[i], heap[smallest]
		i = smallest
	end
	return top
end

-- Returns the list of tiles to walk through (not including the start),
-- or nil if the goal can't be reached. `avoid` (optional) is a set of
-- tiles, by Pathfinder.key, to walk around (for example other people).
local function search(state: RoomRules.State, sx: number, sy: number, gx: number, gy: number, avoid: { [number]: boolean }?, seatRules: boolean): { { number } }?
	if sx == gx and sy == gy then
		return {}
	end
	if not RoomRules.isWalkable(state, gx, gy) then
		return nil
	end

	local function heuristic(x: number, y: number): number
		-- Octile distance.
		local dx, dy = math.abs(x - gx), math.abs(y - gy)
		return math.max(dx, dy) + 0.414 * math.min(dx, dy)
	end

	local open: { { number } } = {}
	local cameFrom: { [number]: number } = {}
	local gScore: { [number]: number } = { [key(sx, sy)] = 0 }
	local closed: { [number]: boolean } = {}
	push(open, { heuristic(sx, sy), sx, sy })

	local visited = 0
	while true do
		local node = pop(open)
		if not node then
			return nil
		end
		local x, y = node[2], node[3]
		local k = key(x, y)
		if not closed[k] then
			closed[k] = true
			visited += 1
			if visited > MAX_NODES then
				return nil
			end
			if x == gx and y == gy then
				local path = {}
				local cur = k
				while cur ~= key(sx, sy) do
					table.insert(path, 1, { cur % 1000, cur // 1000 })
					cur = cameFrom[cur]
				end
				return path
			end
			for _, n in ipairs(NEIGHBOURS) do
				local nx, ny = x + n[1], y + n[2]
				local nk = key(nx, ny)
				if not closed[nk] and not (avoid and avoid[nk]) and canStep(state, x, y, nx, ny) and (not seatRules or seatStepOk(state, x, y, nx, ny, gx, gy)) then
					local cost = if n[1] ~= 0 and n[2] ~= 0 then 1.414 else 1
					local g = gScore[k] + cost
					if gScore[nk] == nil or g < gScore[nk] then
						gScore[nk] = g
						cameFrom[nk] = k
						push(open, { g + heuristic(nx, ny), nx, ny })
					end
				end
			end
		end
	end
end

function Pathfinder.find(state: RoomRules.State, sx: number, sy: number, gx: number, gy: number, avoid: { [number]: boolean }?): { { number } }?
	-- If furniture boxes a seat in, climbing over beats being stuck.
	return search(state, sx, sy, gx, gy, avoid, true) or search(state, sx, sy, gx, gy, avoid, false)
end

Pathfinder.canStep = canStep
Pathfinder.key = key

return Pathfinder
