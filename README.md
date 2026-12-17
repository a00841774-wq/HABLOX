# HABLOX

A 2D pixel-art social hangout for Roblox, inspired by the feel of classic
2000s hotel chat games: an isometric room, little pixel people, chat
bubbles that drift up the screen, and furniture you can place and sit on.
Everything (names, art, rooms) is original.

> **This is the 3D version** (branch `claude/hablox-3d`). The 2D pixel
> version lives on branch `claude/project-thread-ez0gwa`. Both use the same
> rooms, furniture and rules, so you can switch between them to compare
> (see "Switching between 2D and 3D" below).

## What the 3D version does

- A **3D room** built from the same text heightmap as the 2D one, seen
  through a **fixed isometric-style camera** (no camera turning).
- Players keep their **own Roblox avatars**.
- **Click or tap a tile to walk.** Keyboard and thumbstick walking are
  turned off. The server finds the path (A\*) and walks your avatar there
  tile by tile, so everyone sees the same thing.
- **Chat** is Roblox's own chat, with bubbles above avatars' heads.
- **Furniture** is made from the same blocks as the 2D placeholders: pick a
  piece in the bar, press **R** to rotate, click a tile to place it. Click a
  piece to **Rotate**, **Pick up**, **Turn on/off** (the lamp really lights
  up) or **Sit**. Walking onto a chair or sofa makes you sit.

## Switching between 2D and 3D

Rojo follows whatever branch VS Code has checked out, so switching is one
terminal command while Rojo is connected:

```sh
git checkout claude/hablox-3d            # 3D version
git checkout claude/project-thread-ez0gwa  # 2D version
```

Then press **Stop** and **Play** in Studio again. (If git says a branch
doesn't exist yet, run `git fetch` first.)

## Run it (step by step)

You need: **Roblox Studio**, **VS Code** and the **Rojo** extension for VS Code
(search "Rojo" in the VS Code Extensions panel; you already have this).

1. **Get the code on your Mac.**
   In VS Code: press `Cmd+Shift+P`, type **Git: Clone**, paste
   `https://github.com/a00841774-wq/hablox`, and choose a folder.
   Open the folder when VS Code asks.
   (To try a branch that isn't merged yet, click the branch name in the
   bottom-left corner of VS Code and pick it.)
2. **Start Rojo.** Press `Cmd+Shift+P`, type **Rojo: Open menu**.
   - The first time only: click **Install Roblox Studio plugin**, then
     restart Roblox Studio if it was open.
   - Click **default.project.json** to start the Rojo server. It shows
     a port number, usually `34872`.
3. **Make a new place in Studio.** Open Roblox Studio, click **New**, then
   **Baseplate**.
4. **Connect.** In Studio, open the **Plugins** tab, click **Rojo**, then
   **Connect**. The code now appears in Studio (under ReplicatedStorage,
   ServerScriptService and StarterPlayer) and stays in sync while you edit
   in VS Code.
5. **Play.** Press **Play** (or `F5`). You should see the room from above
   at an angle, with your avatar at the doorway on the left.
6. **Try multiplayer.** In Studio's **Test** tab, set **Clients** to 2 and
   click **Start**. Two windows open: walk and chat in one, watch the other.

Tip: save the place (`File > Save to File`) so you can reopen it and just
press Connect next time.

### Controls

| Action | How |
| --- | --- |
| Walk | Click / tap a floor tile |
| Chat | Roblox's chat (press `/` or click the chat icon) |
| Place furniture | Click a piece in the bar, click a tile. `R` = rotate, `Esc` = cancel |
| Use furniture | Click it: a panel shows Sit / Turn on / Rotate / Pick up |
| See a name | Hover over (or tap) a person |

Note: Roblox skips chat filtering inside Studio tests. Filtering works
normally once the game runs on Roblox servers.

## How the code is organised

```
default.project.json        Tells Rojo where each folder goes in Studio
src/shared/   (ReplicatedStorage.Shared: used by server and client)
  Config.luau               Numbers to tweak (limits, speeds)
  Layouts.luau              Room shapes as heightmaps (add new rooms here)
  RoomGrid.luau             Reads a heightmap into a grid
  RoomRules.luau            Where you can walk, place and sit
  Pathfinder.luau           A* pathfinding on the tiles
  Furniture.luau            Furniture list (size, rotations, seat, toggle, shape)
  World3D.luau              Builds the 3D room and furniture from those
  Iso.luau, IsoRaster.luau  Draw the small furniture pictures in the bar
  Art.luau                  (2D sprite sheet slot, used by the bar pictures)
src/server/Main.server.luau Room state, walking avatars, furniture, players
src/client/                 (StarterPlayerScripts.Client)
  Main.client.luau          Camera, clicking, placing furniture
  Hud.luau                  Furniture bar and panels
  PixelSprite.luau          Draws the furniture pictures in the bar
```

The **server is the boss**: clients only ask ("walk to 5,3", "place a chair
here") and the server checks the request, changes the room and tells
everyone.

## Art

All furniture is built from simple blocks (`src/shared/Furniture.luau`),
the same shapes the 2D version draws as pixel art, and the room is built in
`src/shared/World3D.luau`. Real models or textures can replace them later.

## Known limits of this prototype

- One room per server; furniture is shared by everyone and isn't saved
  yet (it resets when the server restarts).
- Anyone can move anyone's furniture (no owner rights yet).
- Furniture can't be stacked.

## Next steps (from the design plan)

Emotes (wave, dance), saving rooms, owner rights, a room browser, an
inventory and shop, the first mini-game. See the project's design research.
