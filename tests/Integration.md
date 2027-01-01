# Rift Plaza integration handoff

The local Studio place and its embedded scripts are the release candidate. The pre-integration source tree is available in commit `c94b247`. Keep tester access and the existing server capacity unchanged. No purchases are configured. Skin choices last for the current server session.

## Studio checks

- LobbyStreaming found neither course loaded on the fresh client. Plaza found 100 arrival slots, five bays, 50 checkpoints and ten flight portals. A solo run launched from bay 3 after five seconds.
- Groups passed 227 assertions with simulated rosters. Real simultaneous clients remain unverified.
- FlightRoutes checked all ten routes at 20 and 60 Hz with full and relay starts, the stationary grid and corner probes. FlightSync exercised steering delays at 20, 30 and 60 Hz. ForgeJumps checked 206 landings at rest.
- FlightViews inspected 335 authored waves with synthetic time seeks, checked relay placement and verified teardown. These checks complement the route simulations. They do not measure end-to-end play on a phone.
- SkinViews checked nine rigs with five glow settings each. The Studio phone emulator accepted all nine selections through the hangar buttons. The Seraph rig appeared in Forge 25.
- StageEffects exercised ten checkpoint transitions, both course titles and practice-mode unlock suppression. VictoryCards checked reduced-motion first-clear, replay and final-course text and cleanup.

## Before and after

The Studio iPhone 13 landscape preset reported a 749 by 388 viewport. Each sample used the original rocket, waited 1.5 seconds at the Stage 25 starting line and recorded three seconds of render steps. Counts include all descendants of RiftTunnel.

| Course | Objects before | Objects after | Frame time p95 before | Frame time p95 after |
| --- | ---: | ---: | ---: | ---: |
| Cyber Obby | 148 | 133 | 17.55 ms | 17.49 ms |
| Solar Forge | 238 | 185 | 17.79 ms | 17.65 ms |

Both versions ran near 60 FPS on the development PC. A single short sample cannot establish a frame-rate improvement. The Forge sample included a 24.08 ms peak after integration. Studio also logged an asset-type mismatch for 203785492. The place source contains no reference to that ID. Check whether it appears in the Roblox client.

## Remaining tester checks

On physical phones, fly each route through the gold relay, die, retry and finish. Check touch steering, memory after repeated flights, launch stalls and the victory skip button. Run separate bays with four clients and try adding a fifth. Confirm that a locked member cannot launch Solar Forge, that leaving cancels the countdown and that each first clear survives a rejoin with online saving enabled. Check a populated server separately before drawing conclusions about 100-player performance.
