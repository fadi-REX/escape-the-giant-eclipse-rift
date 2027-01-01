# Escape the Giant: Eclipse Rift

Start in Rift Plaza and step into one of five glowing bays to play alone or with up to three friends. Each course has 25 stages and a rocket flight every fifth stage.

1. **Cyber Obby** is open from the start. Clear the last flight to earn a token and unlock Solar Forge.
2. **Solar Forge** is the expert course. Dodge swinging anvils, cross split bridges and fly through five foundry tunnels. Complete it to earn a second token.

Each first clear awards one permanent token. Replays keep both levels open and can improve your time. Studio uses session data only. The passport shows the save status.

## Play in Roblox Studio

1. Download the [Roblox place](./Escape-the-Giant-Preview.rbxlx) using **Download raw file**, or clone this repository.
2. Open `Escape-the-Giant-Preview.rbxlx` in Roblox Studio and press **Play**.
3. Walk into a bay, choose **Cyber Obby** and press **Start solo**. In groups, the leader chooses a course, teammates press **Ready up** and the leader starts the countdown. In Studio, open **Stages** with **T** and tap the course name to switch tracks. Practice skips do not earn tokens, XP or times.

Open **Rocket hangar** in the plaza with the button or **E** before entering a bay. Browse nine free skins, cycle through five glow options and select **Equip**. **Original** restores Comet. The selection lasts for this server session. All models use the same controls and collision rules.

Use **WASD**, the arrow keys, or touch dragging to steer the rocket. A crash after the gold checkpoint lets you retry from there.

## Cyber Obby flights

Fly through the bright square frame. The gold ring marks the checkpoint. Avoid red obstacles, including the marked walls, mines and spinning blades. The nearest hazard is brightest. Fly through the mint ring to finish.

| Stage | Flight | Duration | Checkpoint |
| --- | --- | --- | --- |
| 5 | First Flight | 15 s | 8 s |
| 10 | Plasma Run | 24 s | 13 s |
| 15 | Blade Storm | 35 s | 19 s |
| 20 | Rocket Rift | 63 s | 32 s |
| 25 | Eclipse Break | 80 s | 34 s |

## Cyber Obby's last two stages

On **24 · Switchback**, jump the red beams from the fixed platforms. Watch where the moving decks will be when you land. The last jump takes you to the runway.

On **25 · Eclipse Break**, enter the portal and follow the moving frames. The gold relay at 34 seconds is your retry point. After it, watch for orbiting mines, closing jaws and scissor blades.

At a fork, pick a side and stay in that lane as the divider widens. Fly through the exit to see the skippable victory cinematic. **Next level unlocked** appears on the first qualifying Cyber Obby clear.

## Solar Forge

Follow the copper switchbacks. Purple tiles fall shortly after landing. Flashing split bridges have an alternate lane. Wait on a stable platform for the overhead hammer to rise, then cross beneath it. Jump red seams even when the next landing is close. The giant gives less warning and attacks more frequently here.

The expert flights use the same controls. Moving obstacles begin before the gold checkpoint. The HUD gives a suggested crossing position for each obstacle. Steer toward that lane as the obstacle approaches. The checkpoint restores the ship in the center.

| Stage | Flight | Challenge | Obstacles | Duration | Checkpoint |
|---|---|---|---:|---:|---:|
| 5 | Cinder Slalom | Sliding lanes and vents | 24 | 37 s | 16 s |
| 10 | Blast Bellows | Closing furnace teeth | 30 | 41 s | 18 s |
| 15 | Turbine Shaft | Drifting turbines and closing corner presses | 40 | 50 s | 23 s |
| 20 | Arc Loom | Tilted rails and crossed beams | 63 | 69 s | 32 s |
| 25 | Corona Collapse | Missing sparks and mixed obstacles | 88 | 89 s | 38 s |

## Multiplayer and testing

The plaza has 100 spaced arrival slots. The place's Roblox server limit is a separate setting. Each of five bays launches its own race for one to four players after a five-second countdown. Leaving resets readiness. Every member must have cleared Cyber Obby to play Solar Forge. Levels 03 to 12 are marked **Coming soon** and cannot be launched.

Run `tests/Plaza.luau`, `tests/ForgeJumps.luau` and `tests/FlightRoutes.luau` from the Studio server command bar in Play mode. They check spawn and checkpoint placement, jump geometry at rest and flight simulations. Flight checks cover both courses at 20 and 60 Hz, from launch and checkpoint. Run `tests/FlightSync.luau` on the client to exercise delayed steering updates. Playtest hazard timing and giant attacks separately. Before raising capacity, test a populated server on phones and check that tokens survive a rejoin in a private published build with online saving.

Local rollback tags include `before-solar-forge-expert` for the mirrored flights and `before-lobby-tokens` for the original lobby.

### Preventing stationary shortcuts

Every new or changed stage needs a shortcut check. For flights, `tests/FlightRoutes.luau` discovers every numbered route in Cyber and Forge. It samples 3,933 positions at half-stud spacing in each half, including the tunnel boundaries. It reports the course, stage, half and a sample position if a player can coast through. It also reproduces the four original Turbine Shaft corner runs with a single drag and release at 20, 30 and 60 Hz.

When adding a Cyber flight, add its steering goals to the test. For a Forge flight, set each wave's safe lane. Update the scan bounds if the tunnel or ship limits change. A grid can miss narrow gaps. Also play the route with touch controls, try parking after the first few obstacles and verify the intended path remains readable and clearable.

### Join checks

The lobby streams nearby geometry first. The server requests the selected starting pad during the bay countdown and the next landing area during the last four seconds of a flight. Roblox can pause a player while a destination finishes streaming.

Run `tests/LobbyStreaming.luau` on a fresh Studio client in the plaza before entering a race. Check that the first pad appears during the countdown, then test both courses, a flight, and the return to the plaza. A client may retain visited regions. A smaller initial part count alone cannot establish the cause of Roblox error 262. The rollback tag is `before-join-streaming`.

### Stage completion checks

In a fresh Studio playtest with normal motion, run `tests/StageEffects.luau` on the client. It simulates presentation attributes in practice mode to check both courses, including effect cleanup, non-colliding geometry, respawn suppression and the two final title cards. Stop the playtest afterwards. Use `tests/FlightRoutes.luau` separately for flight physics.

For visual QA, run across a checkpoint, then exit a flight. Check that the lighting follows the forward arrow and the previous flight sign disappears. The claw should land alongside the runner and leave the lane clear. With reduced motion enabled, expect a deck glow, a chime and a still victory shot. Check Skip during the victory cinematic.

### Groups, flight rendering and cosmetics

Run `tests/Groups.luau` on the Studio server for party rules with simulated players. For the multiplayer check, join a bay with four clients, try a fifth, change the selected level, leave during countdown and try to start Solar Forge with one new player. Check the roster and race standings independently in two bays.

On a fresh Studio client in the plaza, run `tests/SkinViews.luau`, `tests/VictoryCards.luau` and `tests/FlightViews.luau`. The flight test seeks to each wave and resets to each gold checkpoint. It checks display and cleanup independently of the server route tests. Keep `StageEffects` last because it changes presentation attributes.

The client reuses up to three obstacle waves in a moving window extending 128 studs forward and 7 behind. Touch mode reduces decorative tunnel geometry. Server collision continues to use the authored routes. Compare frame times on a physical phone during flight, after a retry and after several consecutive runs.

## Versions

The [before-redesign branch](https://github.com/fadi-REX/escape-the-giant-eclipse-rift/tree/before-redesign) preserves the earlier 23-stage map with four flights. Download that version into a separate folder to compare them.

The place file contains the Luau scripts. Publishing a playable experience to Roblox is a separate step.
