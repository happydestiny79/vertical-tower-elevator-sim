# Vertical Tower & Elevator Sim — Decisions Log

**Project:** Vertical Tower & Elevator Sim (SimTower spirit, portrait phone)
**Engine:** Godot 4.6.2, gl_compatibility, portrait 720x1280 canvas_items stretch
**Standard:** game-quality-standards v1.3.0

## Pass 1 — Scope Lock + Playable Core

### Dimension target
Gate 0 (MVP playable): a fresh player can launch, play one full round (route the car, manage
rush-hour traffic), reach a clear win/time-out state, and restart without a crash or dead end.

### Scope (ponytail — one mechanic, one loop)
- 10-floor tower, one elevator car, capacity 4, speed 2.2 floors/sec.
- Rush-hour spawner ramps spawn frequency as the round progresses.
- Player taps a floor to route the car; people board/alight automatically at the car's position.
- 60s round. Win at 12 deliveries. Lose when the clock hits 0.
- Tap = route. No drag, no timing pressure, no fail-state punishment.

### Architecture
- `scripts/TowerLogic.gd` — pure `RefCounted` rules: movement, boarding/alighting, capacity,
  spawning, win/time conditions. No nodes, no input, no rendering → headless-testable.
- `scripts/Main.gd` — presentation + input only. Owns `_draw()` rendering and taps; delegates all
  decisions to TowerLogic. Same pattern as Mindful-Messengers' TherapyWorld / GameWorld split.
- `tests/TowerLogicTest.gd` — SceneTree test harness (`--script`), runs headless, exits non-zero on failure.

### Deliberate omissions (Pass 1 scope lock)
- No animations/particles/audio yet — first slice must prove the loop, then Pass 3 adds feel.
- No multi-stop routing beyond "go to floor" (simplest legible control on a phone).
- No persistence yet; reset is instant ("New Game").

### Verification performed
- `godot --headless --script res://tests/TowerLogicTest.gd` → PASS: 16 assertions
  (movement, boarding, capacity limit, delivery, win condition, time limit, spawn validity).
- `godot --headless --path . --quit-after 30` → clean boot, exit 0.
- `Main.tscn` is the main scene in `project.godot`.

### Known gap / next
- Local Android APK build not verified: `godot --install-android-build-template` timed out in this
  WSL session. Per the Godot release protocol, the APK is produced by GitHub Actions
  (`.github/workflows/build-android.yml`, preset "Android" → `builds/android/VerticalTower.apk`).
  The `origin` remote does not exist yet — `happydestiny79/vertical-tower-elevator-sim` was not
  found on push, so CI artifact delivery is pending repo creation or a configured remote.

## Decision log
- Godot over Flutter: existing toolchain and Android export preset/CI patterns are already proven
  in Mindful-Messengers; Godot suits this 2D tower UI.
- Portrait keep-aspect stretch: handles tall phones without letterboxing on landscape PCs.
- Time limit as the fail state (not "lost passengers") — non-punitive, ends the round cleanly.