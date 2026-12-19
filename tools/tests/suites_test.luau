-- Checks the rules of suites, prices and entry. Paste into Studio's Command
-- Bar, or run through the Studio connection; it returns a summary.
local Shared = game:GetService("ReplicatedStorage").Shared:Clone() -- fresh copies, so edits are picked up
local Suites = require(Shared.Suites)
local Access = require(Shared.Access)
local Pricing = require(Shared.Pricing)
local Hotel = require(Shared.Hotel)
local RoomGrid = require(Shared.RoomGrid)
local passed, failed = 0, {}
local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed += 1
	else
		table.insert(failed, name .. ": " .. tostring(err))
	end
end
local function eq(a, b)
	if a ~= b then
		error(string.format("expected %s, got %s", tostring(b), tostring(a)), 2)
	end
end

test("prices rise gently, 12 steps cost about 2,400", function()
	local sum = 0
	for i, p in Pricing.GROW do
		sum += p
		if i > 1 then
			assert(p > Pricing.GROW[i - 1] and p <= Pricing.GROW[i - 1] * 1.2)
		end
	end
	eq(#Pricing.GROW, 2 * (Suites.MAX_SIZE - Suites.START_SIZE))
	assert(sum > 2300 and sum < 2500)
	eq(Pricing.room(1), 500)
	eq(Pricing.inCredits(100), 10)
end)
test("growing keeps furniture and doors in place", function()
	local suite = Suites.new()
	local room = suite.rooms[1]
	room.items = { { type = "chair", x = 2, y = 3, rot = 0, state = 0 } }
	Suites.addRoom(suite, room, "room", "z", 4)
	local dx, dy = Suites.grow(room, "-x")
	eq(dx, 1) eq(dy, 0)
	dx, dy = Suites.grow(room, "-y")
	eq(dx, 0) eq(dy, 1)
	Suites.grow(room, "+x")
	Suites.grow(room, "+y")
	local w, d = Suites.size(room)
	eq(w, 10) eq(d, 10) eq(room.steps, 4)
	eq(room.items[1].x, 3) eq(room.items[1].y, 4)
	eq(room.entrance, 5) eq(room.doors[1].at, 5)
	for _, row in room.heights do eq(#row, w) end
	local grid = RoomGrid.fromLayout(Suites.layout(suite, room))
	eq(RoomGrid.doorAt(grid, 5, 0).to, 2)
	eq(RoomGrid.doorAt(grid, 0, 5).to, Suites.OUT)
end)
test("rooms stop at 14 x 14", function()
	local room = Suites.new().rooms[1]
	for _ = 1, 6 do Suites.grow(room, "+x") Suites.grow(room, "-y") end
	for _, side in { "+x", "-x", "+y", "-y" } do eq(Suites.canGrow(room, side), false) end
	eq(Pricing.grow(room.steps), nil)
	eq(Suites.canGrow(Suites.new().rooms[1], "sideways"), false)
end)
test("6 rooms and 3 floors at most", function()
	local suite = Suites.new()
	local a = suite.rooms[1]
	local b = Suites.addRoom(suite, a, "up", "z", 3)
	local c = Suites.addRoom(suite, b, "up", "z", 3)
	eq(c.floor, 2)
	eq(Suites.whyNoRoom(suite, c, "up"), "notice.topFloor")
	eq(Suites.whyNoRoom(suite, c, "room"), nil)
	eq(Suites.whyNoRoom(suite, c, "cellar"), "notice.cantDo")
	for i = 4, 6 do Suites.addRoom(suite, a, "room", "x", i) end
	eq(Suites.whyNoRoom(suite, a, "room"), "notice.maxRooms")
	local grid = RoomGrid.fromLayout(Suites.layout(suite, b))
	eq(grid.doors[1].kind, "down") eq(grid.doors[2].kind, "up")
end)
test("new doors avoid furniture and other doors", function()
	local suite = Suites.new()
	local room = suite.rooms[1]
	local wall, at = Suites.doorSpot(suite, room, function(x, y) return x == 0 or (y == 0 and x ~= 6) end)
	eq(wall, "z") eq(at, 6)
	-- A tall piece in front of the middle of the wall: the door goes beside it.
	wall, at = Suites.doorSpot(suite, room, function(x, y) return y <= 1 and (x == 4 or x == 5) end)
	eq(wall, "z") assert(at <= 1 or at >= 6, "door hidden behind furniture")
	wall, at = Suites.doorSpot(suite, room, function() return true end)
	eq(wall, nil)
	wall, at = Suites.doorSpot(suite, room, function(_, y) return y == 0 end)
	eq(wall, "x") assert(math.abs(at - room.entrance) >= 2)
end)
test("nobody enters without permission", function()
	local rules, now = Access.new(), 1000
	eq(Access.check(rules, 7, true, now), "ring")
	rules.mode = "friends"
	eq(Access.check(rules, 7, true, now), "in") eq(Access.check(rules, 7, false, now), "ring")
	rules.mode = "passes"
	eq(Access.check(rules, 7, true, now), "closed")
	assert(Access.givePass(rules, 7))
	eq(Access.check(rules, 7, false, now), "in")
	rules.mode = "everyone"
	Access.ban(rules, 7, 3600, now)
	eq(Access.check(rules, 7, true, now), "closed") eq(Access.check(rules, 7, true, now + 3601), "in")
	Access.ban(rules, 7, nil, now)
	eq(Access.check(rules, 7, true, now + 1e9), "closed")
	Access.unban(rules, 7)
	rules.mode = "nonsense"
	eq(Access.check(rules, 7, false, now), "ring")
end)
test("at most 50 passes", function()
	local rules = Access.new()
	for i = 1, 50 do assert(Access.givePass(rules, i)) end
	eq(Access.givePass(rules, 51), false) eq(Access.givePass(rules, 50), true)
	Access.takePass(rules, 1)
	eq(Access.givePass(rules, 51), true)
end)
test("room numbers: 12 to a floor, never two the same", function()
	local seen = {}
	for n = 1, 500 do
		local home = Hotel.homeAt(n)
		local number = Hotel.number(home)
		assert(not seen[number] and home.spot >= 1 and home.spot <= 12)
		seen[number] = true
		eq(Hotel.indexOf(home), n)
	end
	eq(Hotel.number(Hotel.homeAt(1)), 101) eq(Hotel.number(Hotel.homeAt(12)), 112) eq(Hotel.number(Hotel.homeAt(13)), 201)
	eq(Hotel.number({ floor = 12, spot = 7 }), 1207)
	eq(Hotel.topFloor(0), 1) eq(Hotel.topFloor(12), 1) eq(Hotel.topFloor(13), 2)
end)
test("every hallway door is on its own floor tile", function()
	local grid = RoomGrid.fromLayout(Hotel.hallLayout(3))
	local tiles, spots = {}, {}
	for _, door in grid.doors do
		assert(RoomGrid.exists(grid, door.x, door.y) and not tiles[door.x .. "," .. door.y] and not spots[door.to])
		tiles[door.x .. "," .. door.y], spots[door.to] = true, true
		eq(if door.wall == "x" then door.x else door.y, 0)
	end
	eq(#grid.doors, 13)
end)
Shared:Destroy()
return string.format("%d passed, %d failed\n%s", passed, #failed, table.concat(failed, "\n"))
