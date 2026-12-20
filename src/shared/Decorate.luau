--!strict
-- "Decorate for me": works out a cosy way to stand pieces from a bag in a
-- room. It only adds to what is there. A rug goes in the middle, a sofa looks
-- over it at a table, chairs sit round, lamps and plants fill the corners and
-- the rest lines the two back walls, where it hides nothing. Every piece has
-- to leave a way from the door to everywhere else.

local Furniture = require(script.Parent.Furniture)
local Rarity = require(script.Parent.Rarity)
local RoomGrid = require(script.Parent.RoomGrid)
local RoomRules = require(script.Parent.RoomRules)
local Sets = require(script.Parent.Sets)

local Decorate = {}

Decorate.MOST = 14 -- pieces in one go

export type Step = { code: string, x: number, y: number, rot: number }

-- Which way each rotation looks, as in World3D.
local FACING = { [0] = Vector2.new(1, 0), [1] = Vector2.new(0, 1), [2] = Vector2.new(-1, 0), [3] = Vector2.new(0, -1) }

type Piece = { code: string, id: string, def: Furniture.Def, role: string, rank: number, set: string? }

local function roleOf(id: string, def: Furniture.Def): string?
	if def.special or def.hotel or def.use == "teleport" or not Rarity.ownable(id) then
		return nil
	end
	local size = def.footprint.w * def.footprint.d
	if def.seat then
		if Furniture.height(def) > 45 then
			return "wall" -- (a throne goes against a wall, not in front of the sofa)
		end
		return if size >= 2 then "sofa" else "chair"
	elseif def.walkable then
		return if string.find(id, "rug") then "rug" else nil -- (dance floors and such are the owner's idea)
	elseif def.category == "lights" then
		return if Furniture.height(def) >= 16 then "lamp" else "small"
	elseif def.category == "tables" then
		-- Low ones and dining tables stand in the middle; cupboards do not.
		return if string.find(id, "table") or string.find(id, "coffee") or string.find(id, "tea$") then "table" else "wall"
	elseif size == 1 and Furniture.height(def) < 12 then
		return "small"
	elseif string.find(id, "plant") or string.find(id, "palm") or string.find(id, "fern") or string.find(id, "tree") or string.find(id, "cactus") or string.find(id, "monstera") or string.find(id, "bonsai") then
		return "plant"
	end
	return "wall"
end

-- Can people still get from the door to (nearly) everywhere, and onto seats?
local function open(state: RoomRules.State): boolean
	local grid = state.grid
	local start = grid.door
	local seen: { [number]: boolean } = { [start.y * 1000 + start.x] = true }
	local queue = { { start.x, start.y } }
	local at = 1
	while queue[at] do
		local x, y = queue[at][1], queue[at][2]
		at += 1
		for _, step in pairs(FACING) do
			local nx, ny = x + step.X, y + step.Y
			local key = ny * 1000 + nx
			-- Nobody walks across a seat, so a seat is reached but never passed.
			if not seen[key] and RoomRules.isWalkable(state, nx, ny) and math.abs((RoomGrid.height(grid, nx, ny) or 0) - (RoomGrid.height(grid, x, y) or 0)) <= 1 then
				seen[key] = true
				if not RoomRules.seatAt(state, nx, ny) then
					table.insert(queue, { nx, ny })
				end
			end
		end
	end
	for _, door in ipairs(grid.doors) do
		if not seen[door.y * 1000 + door.x] then
			return false
		end
	end
	local all, reached = 0, 0
	local fine = true
	RoomGrid.forEachTile(grid, function(x, y)
		if RoomRules.isWalkable(state, x, y) then
			all += 1
			if seen[y * 1000 + x] then
				reached += 1
			elseif RoomRules.seatAt(state, x, y) then
				fine = false
			end
		end
	end)
	return fine and reached >= all * 0.94
end

function Decorate.plan(real: RoomRules.State, bag: { string }, seed: number, room: number): { Step }
	local random = Random.new(seed)
	local grid = real.grid
	-- Worked out on a copy, so nothing in the room changes yet.
	local state: RoomRules.State = { grid = grid, items = table.clone(real.items), avatars = real.avatars }
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	RoomGrid.forEachTile(grid, function(x, y)
		minX, minY, maxX, maxY = math.min(minX, x), math.min(minY, y), math.max(maxX, x + 1), math.max(maxY, y + 1)
	end)

	-- What there is to use, and the style the room will lean on: one that has
	-- a lot in this bag, a different one now and then.
	local pieces: { Piece } = {}
	local inSet: { [string]: { [string]: boolean } } = {}
	for _, code in ipairs(bag) do
		local id = Rarity.parse(code)
		local def = id and Furniture.defs[id]
		local role = if id and def then roleOf(id, def) else nil
		if id and def and role then
			local set = Sets.of(id)
			table.insert(pieces, { code = code, id = id, def = def, role = role, rank = Rarity.RANK[Rarity.of(id).id], set = if set then set.id else nil })
			if set then
				inSet[set.id] = inSet[set.id] or {}
				inSet[set.id][id] = true
			end
		end
	end
	local style, best = nil :: string?, 0
	for id, have in pairs(inSet) do
		local n = 0
		for _ in pairs(have) do
			n += 1
		end
		local score = n * random:NextNumber(0.5, 1.3)
		if n >= 2 and score > best then
			style, best = id, score
		end
	end
	local used: { [Piece]: boolean } = {}
	local usedType: { [string]: number } = {}
	local function take(role: string): Piece?
		local found: Piece?, top = nil, -math.huge
		for _, piece in ipairs(pieces) do
			if piece.role == role and not used[piece] and (usedType[piece.id] or 0) < (if role == "chair" then 2 else 1) then
				local score = (if piece.set ~= nil and piece.set == style then 6 else 0) + piece.rank + random:NextNumber(0, 2.5)
				if role == "chair" and usedType[piece.id] then
					score += 5 -- a pair of the same
				end
				if score > top then
					found, top = piece, score
				end
			end
		end
		return found
	end

	local steps: { Step } = {}
	local nextId = -1
	-- Stands a piece in the best spot by `judge` (nil = not there at all).
	local function stand(piece: Piece, judge: (middle: Vector2, rot: number, x: number, y: number, w: number, d: number, z: number) -> number?): any
		used[piece] = true
		if #steps >= room then
			return nil
		end
		local spots = {}
		for rot = 0, 3 do
			if Furniture.isAllowedRotation(piece.def, rot) then
				local w, d = Furniture.footprint(piece.def, rot)
				for x = minX, maxX - w do
					for y = minY, maxY - d do
						local ok, _, z = RoomRules.canPlace(state, piece.def, x, y, rot)
						if ok then
							local middle = Vector2.new(x + w / 2, y + d / 2)
							local score = judge(middle, rot, x, y, w, d, z or 0)
							if score then
								-- Clear of the door, and nothing tall at the front.
								if piece.role ~= "rug" and (middle - Vector2.new(grid.door.x + 0.5, grid.door.y + 0.5)).Magnitude < 1.9 then
									score -= 6
								end
								score -= math.max(0, Furniture.height(piece.def) - 14) * 0.04 * ((middle.X - minX) / (maxX - minX) + (middle.Y - minY) / (maxY - minY))
								table.insert(spots, { score = score + random:NextNumber(0, 0.3), x = x, y = y, rot = rot, z = z or 0, middle = middle })
							end
						end
					end
				end
			end
		end
		table.sort(spots, function(a, b)
			return a.score > b.score
		end)
		for i = 1, math.min(#spots, 10) do
			local spot = spots[i]
			local item: any = { id = nextId, type = piece.id, x = spot.x, y = spot.y, rot = spot.rot, state = 0, z = spot.z }
			state.items[nextId] = item
			if open(state) then
				nextId -= 1
				usedType[piece.id] = (usedType[piece.id] or 0) + 1
				table.insert(steps, { code = piece.code, x = spot.x, y = spot.y, rot = spot.rot })
				return spot
			end
			state.items[nextId] = nil
		end
		return nil
	end
	local function near(target: Vector2): (middle: Vector2) -> number
		return function(middle)
			return -(middle - target).Magnitude
		end
	end

	-- A bit towards the back corner, so the group is in full view.
	local centre = Vector2.new(minX + (maxX - minX) * 0.5, minY + (maxY - minY) * 0.5)
	local turn = random:NextInteger(0, 1) -- the sofa looks away from one back wall or the other
	local look = FACING[turn]

	local rug = take("rug")
	local onRug = if rug then stand(rug, near(centre)) else nil
	local middle = if onRug then onRug.middle else centre

	local sofa = take("sofa")
	local sofaAt = nil
	if sofa then
		local goal = middle - look * 1.6
		sofaAt = stand(sofa, function(m, rot)
			return if rot == turn then -(m - goal).Magnitude else nil
		end)
	end
	local table1 = take("table")
	local tableAt = nil
	if table1 then
		local goal = if sofaAt then sofaAt.middle + look * 2.1 else middle
		tableAt = stand(table1, function(m, _, _, _, _, _, z)
			return if z > 4 then nil else -(m - goal).Magnitude -- (on the rug, not on another table)
		end)
	end
	local heart = if tableAt then tableAt.middle else middle
	local side = Vector2.new(look.Y, look.X)
	for i, goal in ipairs({ heart - side * 2, if sofaAt then heart + side * 2 else heart + look * 2 }) do
		local chair = take("chair")
		if chair then
			stand(chair, function(m, rot)
				local to = heart - m
				if to.Magnitude < 0.5 or to.Unit:Dot(FACING[rot]) < 0.7 then
					return nil -- it has to look at the table
				end
				return -(m - goal).Magnitude - (if i == 2 then 0.1 else 0)
			end)
		end
	end

	local function corners(m: Vector2): number
		return -math.min(m.X - minX, maxX - m.X) - math.min(m.Y - minY, maxY - m.Y)
	end
	local function apart(m: Vector2): number
		-- A little air round everything that is already there.
		local closest = 4
		for _, item in pairs(state.items) do
			local def = Furniture.defs[item.type]
			if def and not (def.walkable and not def.seat) then
				local w, d = Furniture.footprint(def, item.rot)
				closest = math.min(closest, (Vector2.new(item.x + w / 2, item.y + d / 2) - m).Magnitude)
			end
		end
		return closest
	end
	-- A lamp by the sofa, another far from it.
	for i = 1, 2 do
		local lamp = take("lamp")
		if lamp then
			stand(lamp, function(m, _, _, _, _, _, z)
				if z > 4 then
					return nil
				elseif i == 1 and sofaAt then
					return -(m - (sofaAt.middle + side * 2)).Magnitude
				end
				return corners(m) + apart(m) * 0.5
			end)
		end
	end
	for _ = 1, 2 do
		local plant = take("plant")
		if plant then
			stand(plant, function(m, _, _, _, _, _, z)
				return if z > 4 then nil else corners(m) * 1.4 + apart(m) * 0.5
			end)
		end
	end
	-- Shelves, machines and showpieces along the two back walls, backs to them.
	for _ = 1, 4 do
		local thing = take("wall")
		if thing then
			local free = #thing.def.rotations == 1
			stand(thing, function(m, rot, x, y, _, _, z)
				local against = (x == minX and (rot == 0 or free)) or (y == minY and (rot == 1 or free))
				return if z > 4 or not against then nil else apart(m)
			end)
		end
	end
	-- And something little on a table.
	for _ = 1, 2 do
		local small = take("small")
		if small then
			stand(small, function(_, rot, _, _, _, _, z)
				return if z > 4 then (if rot == turn then 1 else 0) else nil
			end)
		end
	end
	return steps
end

return Decorate
