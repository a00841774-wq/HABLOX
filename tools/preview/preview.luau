local RoomGrid = require("./RoomGrid")
local Furniture = require("./Furniture")
local Iso = require("./Iso")
local IsoRaster = require("./IsoRaster")
local AvatarArt = require("./AvatarArt")
local RoomArt = require("./RoomArt")
local Config = require("./Config")

local grid = RoomGrid.load("lounge")
local x0, y0, x1, y1 = Iso.roomBounds(grid)
local W, H = math.ceil(x1 - x0), math.ceil(y1 - y0)
local canvas = {}
for r = 1, H do canvas[r] = {} end
local function blit(g, ax, ay)
  local left = math.floor(ax - g.ox - x0 + 0.5)
  local top = math.floor(ay - g.oy - y0 + 0.5)
  for r = 1, g.height do
    local line = g.pixels[r]
    if line then for c = 1, g.width do
      local v = line[c]
      if v then local rr, cc = top + r, left + c; if canvas[rr] and cc >= 1 and cc <= W then canvas[rr][cc] = v end end
    end end
  end
end
blit(IsoRaster.render(RoomArt.floorBoxes(grid), { keepOrder = true }), 0, 0)
local items = {
  {"rug",5,5,0},{"sofa",4,4,1},{"table",6,4,0},{"chair",7,4,1},{"lamp",9,3,0,1},{"plant",0,3,0},{"plant",3,0,0},{"chair",1,1,0},{"chair",2,1,2},
}
local sprites = {}
for _, it in ipairs(items) do
  local def = Furniture.defs[it[1]]
  local w, d = Furniture.footprint(def, it[4])
  local g = IsoRaster.render(Furniture.boxes(def, it[4], it[5] or 0), { outline = RoomArt.FURNI_OUTLINE })
  local h = RoomGrid.height(grid, it[2], it[3]) or 0
  local ax, ay = Iso.project(it[2], it[3], h * Config.STEP_HEIGHT)
  table.insert(sprites, { z = Iso.depth(it[2] + (w-1)/2, it[3] + (d-1)/2) * 20, g = g, ax = ax, ay = ay })
end
local avatars = {
  { {1,2,3,1}, "stand", 0, 3, 7, 0 }, { {3,4,2,3}, "walk1", 1, 8, 7, 0 }, { {2,3,6,2}, "sit", 1, 7, 4, 9 },
  { {4,1,5,4}, "sit", 0, 1, 1, 9 }, { {1,6,4,1}, "walk2", 3, 5, 8, 0 }, { {5,7,8,6}, "stand", 2, 2, 5, 0 },
}
for _, a in ipairs(avatars) do
  local g = AvatarArt.build(a[1], a[2], a[3])
  local cx, cy = Iso.tileCenter(grid, a[4], a[5])
  table.insert(sprites, { z = Iso.depth(a[4], a[5]) * 20 + 5, g = g, ax = cx, ay = cy + 2 - a[6] })
end
table.sort(sprites, function(a, b) return a.z < b.z end)
for _, s in ipairs(sprites) do blit(s.g, s.ax, s.ay) end
print("P3", W, H, 255)
for r = 1, H do
  local out = {}
  for c = 1, W do
    local v = canvas[r][c] or Config.VOID_COLOR
    table.insert(out, string.format("%d %d %d", (v // 65536) % 256, (v // 256) % 256, v % 256))
  end
  print(table.concat(out, " "))
end
