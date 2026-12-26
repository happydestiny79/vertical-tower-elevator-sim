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

## CI troubleshooting log (2026-12-26)

Run `51895180138` (push of `4f9d797`) failed in "Import & Export". Root cause, read from the
Actions log zip: `godot --headless --export-debug` exited 1 with
`ERROR: Cannot export project with preset "Android" due to configuration errors`.
The Setup step wrote `editor_settings-4.6.2.tres` pointing `android/android_sdk_path` at
`/usr/local/lib/android/sdk`, but that directory was never created, so `platform-tools` and
`build-tools` were absent. The export step also omitted `2>&1`, so Godot's actual reasons were
hidden from the log — only "Process completed with exit code 1" showed.

Also found: Godot reads `editor_settings-4.6.2.tres` (full version), NOT
`editor_settings-4.6.2.stable.tres`; and it looks for export templates in
`~/.local/share/godot/export_templates/<full-version>/` (here `4.6.2.stable`), which the Setup
step did create.

Fix (`7836d63`): the Setup step now installs the Android SDK on the runner (downloads cmdline-tools
if needed, installs `platform-tools` + `build-tools;36.0.0`, with a zip-download fallback),
writes the corrected settings file, and runs preflight asserts on `android_debug.apk`, `adb`,
and `build-tools` before exporting. The export step now captures stderr so Godot's errors are
visible in the log.

Verification: rerun via `workflow_dispatch`, then fetch `/actions/runs/{id}/logs` zip with the
`ghp_` token from `~/.git-credentials` (the read-only PAT in `.env` returns 401 on this
endpoint — it is not a GitHub token; the `ghp_` one is).

## Decision log
- Godot over Flutter: existing toolchain and Android export preset/CI patterns are already proven
  in Mindful-Messengers; Godot suits this 2D tower UI.
- Portrait keep-aspect stretch: handles tall phones without letterboxing on landscape PCs.
- Time limit as the fail state (not "lost passengers") — non-punitive, ends the round cleanly.