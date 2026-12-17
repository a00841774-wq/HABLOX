# Offline checks (optional, for developers)

These scripts run the shared game code outside Roblox with the
[Luau command line tool](https://github.com/luau-lang/luau/releases):

- `test.luau` checks the room rules, pathfinding, click picking and art.
- `preview.luau` draws a picture of the room (as a PPM image) using the
  exact same art code the game uses. `docs/preview.png` was made with it.

Because the game code uses Roblox-style `require(script.Parent.X)`, copy
`src/shared/*.luau` into a folder next to these scripts and change those
lines to `require("./X")` first, for example:

```sh
mkdir -p /tmp/hb && for f in src/shared/*.luau; do
  sed -E 's/require\(script\.Parent\.([A-Za-z]+)\)/require(".\/\1")/' "$f" > /tmp/hb/$(basename "$f")
done
cp tools/preview/*.luau /tmp/hb/ && cd /tmp/hb && luau test.luau
```
