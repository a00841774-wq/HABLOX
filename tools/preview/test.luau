local RoomGrid = require("./RoomGrid")
local RoomRules = require("./RoomRules")
local Pathfinder = require("./Pathfinder")
local Furniture = require("./Furniture")
local Iso = require("./Iso")
local IsoRaster = require("./IsoRaster")
local AvatarArt = require("./AvatarArt")
local Config = require("./Config")

local fails = 0
local function check(cond, msg) if not cond then fails += 1; print("FAIL: " .. msg) else print("ok: " .. msg) end end

local grid = RoomGrid.load("lounge")
check(grid.width == 10 and grid.depth == 10, "grid size")
check(RoomGrid.height(grid, 0, 0) == 1 and RoomGrid.height(grid, 5, 5) == 0, "heights")
check(RoomGrid.height(grid, 10, 0) == nil, "out of bounds")

local state = { grid = grid, items = {}, avatars = {} }
local id = 1
local function add(t, x, y, r)
  local def = Furniture.defs[t]
  local ok, why = RoomRules.canPlace(state, def, x, y, r)
  if ok then state.items[id] = { id = id, type = t, x = x, y = y, rot = r, state = 0 }; id += 1 end
  return ok, why
end
check(add("rug", 5, 5, 0), "rug placed")
check(add("sofa", 4, 4, 1), "sofa placed")
check(add("table", 6, 4, 0), "table")
check(add("chair", 7, 4, 1), "chair")
check(add("lamp", 9, 3, 0), "lamp")
check(add("plant", 0, 3, 0), "plant 0,3")
check(add("plant", 3, 0, 0), "plant 3,0")
check(add("chair", 1, 1, 0), "chair 1,1")
check(add("chair", 2, 1, 2), "chair 2,1")
local ok, why = add("table", 6, 4, 0); check(not ok and why == "occupied", "occupied rejected")
ok, why = add("sofa", 3, 2, 1); check(not ok and why == "uneven floor", "uneven rejected: " .. tostring(why))
ok, why = add("table", 0, 6, 0); check(not ok and why == "doorway", "door rejected")
ok, why = add("rug", 9, 9, 0); check(not ok and why == "no floor", "edge rejected")
ok, why = add("chair", 8, 8, 5); check(not ok, "bad rotation rejected")

-- Footprint rotation
local w, d = Furniture.footprint(Furniture.defs.sofa, 1); check(w == 2 and d == 1, "sofa rot1 footprint")
for _, b in ipairs(Furniture.boxes(Furniture.defs.sofa, 1, 0)) do
  check(b[1] >= 0 and b[4] <= 2.0001 and b[2] >= 0 and b[5] <= 1.0001, "rotated box inside footprint")
end

-- Paths
local p = Pathfinder.find(state, 0, 6, 9, 9); check(p ~= nil and #p > 0, "path door->corner, len " .. (p and #p or -1))
p = Pathfinder.find(state, 0, 6, 6, 4); check(p == nil, "no path into table")
p = Pathfinder.find(state, 0, 6, 1, 1); check(p ~= nil, "path up the stage")
p = Pathfinder.find(state, 0, 6, 7, 4); check(p ~= nil and p[#p][1] == 7, "path to chair")
for i, t in ipairs(p or {}) do
  check(RoomRules.isWalkable(state, t[1], t[2]), "path tile walkable " .. t[1] .. "," .. t[2])
end
local seat = RoomRules.seatAt(state, 7, 4); check(seat ~= nil and seat.rot == 1, "seat found")
check(RoomRules.directionOf(1, 1, 3) == 0 and RoomRules.directionOf(-1, 1, 3) == 1 and RoomRules.directionOf(0, -1, 0) == 3, "directions")

-- Iso pick round trip
for _, t in ipairs({ {0,0}, {5,5}, {9,9}, {3,2}, {0,9}, {9,0} }) do
  local cx, cy = Iso.tileCenter(grid, t[1], t[2])
  local px, py = Iso.pick(grid, cx, cy)
  check(px == t[1] and py == t[2], "pick " .. t[1] .. "," .. t[2])
end
check(Iso.pick(grid, -500, -500) == nil, "pick outside")

-- Avatars
for _, pose in ipairs(AvatarArt.POSES) do
  for dir = 0, 3 do
    local g = AvatarArt.build({1,2,3,4}, pose, dir)
    check(g.width == 16 and g.height > 20, "avatar " .. pose .. dir .. " " .. g.width .. "x" .. g.height)
  end
end

-- Rasters
for _, tid in ipairs(Furniture.order) do
  local def = Furniture.defs[tid]
  for _, r in ipairs(def.rotations) do
    local g = IsoRaster.render(Furniture.boxes(def, r, 0), { outline = 0x111111 })
    check(g.width > 0 and g.height > 0, tid .. " rot " .. r .. " raster " .. g.width .. "x" .. g.height)
  end
end
print(fails == 0 and "ALL PASSED" or ("FAILURES: " .. fails))
