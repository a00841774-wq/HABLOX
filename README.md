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

- **3D rooms** built from text heightmaps, floating in a plain black void, seen
  through an isometric-style camera you can **zoom** (mouse wheel, `+`/`-`)
  and **turn** (`Q`/`E`). The wall nearest the camera hides itself.
- **Mood lighting** with a day/night cycle (8 minutes per day), glowing lamps,
  wallpaper, windows and wall lights.
- Players keep their **own Roblox avatars**. **Click or tap a tile to walk**;
  the server finds the path and glides your avatar there. One person per tile.
- **Pixel-style chat bubbles**, a tile highlight under the mouse, footstep
  dust and small sounds.
- **Emotes** (Wave, Dance, Laugh, Cheer) behind the smiley at the bottom. Click another
  player for a menu (Wave / Walk to / Add friend).
- **Fun furniture**: dice you roll, a drinks machine that gives you a drink,
  teleporter booths that link to each other, a jukebox, lamps, seats.
- **The hotel**: you arrive in the lobby. The elevator is a floor picker that
  puts you straight into that floor's hallway, 12 doors to a floor. Everyone
  gets a floor and room number for good when their suite is made (1207 is the
  7th door on floor 12). Doors have a lamp: green is open, amber means ring
  first, red is closed. The elevator button on the left is a shortcut.
- **Your own suite**: the key button on the left takes you home, and once
  there lets you pay Monies to make a room bigger on any side (8 x 8 up to 14 x 14) and to add
  rooms next door or upstairs (6 rooms, 3 floors), each behind its own door.
- **Your door, your rules**: Ask me (visitors ring the bell), Friends,
  Everyone, or Pass holders only. Click a guest to send them out or ban them.
- **Saving**: your suite, Monies, passes and bans are saved between visits.
- **Lobby music**: four jazz songs in a shuffled loop, only in the lobby. The
  speaker button at the top right turns it off (songs: `src/client/Music.luau`).

## Cosy furniture from Blender

The detailed pieces (sofa, chair, table, lamp, plant, rug, fireplace,
bookshelf, log basket, windows, door, wall panels, floor) are made by a script,
`tools/blender/cosy_assets.py`, and uploaded to Roblox as one model. They are
kept **in the place file**, in `ReplicatedStorage > FurnitureModels`, so save
the place in Studio. If they go missing, run
`tools/studio/import_cosy_set.luau` in Studio's Command Bar. Without them the
game draws simple blocks instead.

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

Tip: save the place (`File > Save to File`) so you can reopen it and just
press Connect next time.

### Controls

| Action | How |
| --- | --- |
| Walk | Click / tap a floor tile |
| Talk | Press `/` or click the speech bubble at the bottom |
| Edit the room | **Edit room** button (bottom left); your avatar steps out until you click **Done** |
| Place furniture | In edit mode: click a piece in the bar, click a tile. `R` = rotate, `Esc` = cancel |
| Move furniture | In edit mode: click it, then Rotate / Pick up |
| Use furniture | While playing: click it to sit, switch it on, roll, get a drink... |
| See a name | Hover over (or tap) a person |
| Zoom / turn | Mouse wheel or `+` `-`, and `Q` `E` (or the buttons top right) |
| Emotes | The smiley at the bottom |
| Change room | The elevator button on the left, then **Go** |

### Turning on room saving (do this once)

Saving uses Roblox DataStores, which only work for a published game:

1. In Studio: **File > Publish to Roblox**. Make a new game, give it a name,
   click **Create**.
2. **Home** tab > **Game Settings** > **Security**.
3. Switch on **Enable Studio Access to API Services**, then **Save**.
4. Stop and start Play again. The "(not saved: publish first)" note next to
   your room name disappears.

### Jukebox music (optional)

Put the id of an audio you're allowed to use (one you uploaded, or a free
one from the Creator Store) in `JUKEBOX_MUSIC_ID` in `src/shared/Config.luau`.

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
  Assets.luau               Ids of the pictures uploaded to Roblox
  IconSheet.luau            Where each icon sits on the icon picture
  Suites.luau               Rooms, doors and floors of a suite; growing them
  Hotel.luau                Floors, hallways and room numbers
  Access.luau               Who may come in: door modes, passes, bans
  Pricing.luau              What growing and extra rooms cost
  Text.luau                 All the words players see
  World3D.luau              Builds the 3D room and furniture from those
  Iso.luau, IsoRaster.luau  Draw the small furniture pictures in the bar
  Art.luau                  (2D sprite sheet slot, used by the bar pictures)
src/server/Main.server.luau Rooms, walking avatars, furniture, players
src/server/PlayerStore.luau Loads and saves each player (DataStores, one server at a time)
src/client/                 (StarterPlayerScripts.Client)
  Main.client.luau          Camera, clicking, placing furniture
  Hud.luau                  Furniture bar, emotes, panels, room browser
  Feel.luau                 Chat bubble style, sounds, tile highlight, dust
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

- Only rooms of people in the same server can be visited.
- The front doors stay shut until there is an outside.
- The lounge is shared and not saved (it resets when the server restarts).
- Furniture can't be stacked, and there is no inventory or shop yet.

## Next steps (from the design plan)

An inventory and shop, friends' rooms across servers, the first mini-game.
See the project's design research.
