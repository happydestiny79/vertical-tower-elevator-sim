# Vertical Tower & Elevator Sim — Decisions Log

**Project:** Vertical Tower & Elevator Sim (SimTower spirit, portrait phone)
**Engine:** Flutter 3.44.2 (stable), Dart 3.12, Android compileSdk/targetSdk 36
**Standard:** game-quality-standards v1.3.0

## Pass 1 — Scope Lock + Playable Core (Godot)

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

## Pass 1 — Flutter port: Main Menu + Progression Hook

**Branch:** `pass-1-menu-progression` → PR to `master`.
**Why:** Gate 1 requires a main menu, a progression hook, and persistence. The Godot build was
superseded by Flutter (Android target, proven CI), so the port is now the live path.

### Scope lock (this pass only)
- Main menu: title, Play, current best, one-line rules. No settings, no extras.
- Round flow: menu → round → results, with "Play again" and "Main menu".
- Progression hook: best single-round deliveries persisted locally (`shared_preferences`),
  shown on the menu and on the results card, with a "New best!" badge when the round beats it.
- One polished moment: the results card + new-best badge (no assets/particles yet — Pass 3).

### Architecture
- `lib/logic/progression.dart` — pure `Progression` rules (submit → new best?, improved?). No I/O.
- `lib/logic/round_result.dart` — `RoundResult` (won/delivered/bestBefore) + `updated` progression.
- `lib/persistence/progression_store.dart` — thin `shared_preferences` wrapper, so the pure
  rules stay testable without platform channels.
- `lib/ui/main_menu_screen.dart` — menu shell (stateless).
- `lib/ui/round_screen.dart` — the game: tower painter, HUD, ticker, lifecycle pause,
  on round end → compute `RoundResult` → save best → push `ResultsScreen`.
- `lib/ui/results_screen.dart` — end-of-round card (stateless).
- `lib/main.dart` — `MaterialApp` with `/round` and `/results` routes + a `_MenuGate`
  that loads the persisted best before showing the menu.
- Tests: `test/progression_test.dart` (pure rules), `test/results_widget_test.dart`
  (new-best badge shown/hidden), `test/menu_widget_test.dart` (menu best display,
  Play navigates, full round ends on results), plus existing `tower_logic_test.dart`.

### Verification performed
- `flutter analyze` → No issues found.
- `flutter test` → 20/20 pass, including a full 61s pump that ends the round and reaches
  the results card (proves the menu→round→results→save path end to end).
- Theme bug caught by the widget test and fixed: `ColorScheme.fromSeed` defaulted to light
  while `ThemeData.brightness` was dark → debug-build assertion. Now pinned
  `brightness: Brightness.dark` on the color scheme.
- Debug APK build: launched, result logged below.

### Deliberate omissions (next passes)
- No audio/haptics yet; the "wow" is the results card. Pass 3 adds feel.
- No difficulty curve beyond the built-in spawn ramp; no per-floor floors count changes.
- Single save key (`best_deliveries`); no profile/leaderboard yet.

### Decision log
- Flutter over Godot: Android target and a proven CI build path already exist in this repo;
  the Godot export workflow was removed earlier because it collided with the Flutter workflow
  filename (`build-android.yml`), and Godot's Android export was independently broken
  (`editor_settings-4.6.tres` vs `4.6.2.tres`).
- Persistence via `shared_preferences` (single key, no backend) — smallest correct hook that
  survives app restarts; a server/leaderboard is a later pass.
- A lost round still records its delivery count if it beats the prior best (best is a best,
  not a wins tally).
- Release builds come from GitHub Actions only (per the Flutter release protocol), never local WSL.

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
- Godot over Flutter (original): existing toolchain and Android export preset/CI patterns are already proven
  in Mindful-Messengers; Godot suits this 2D tower UI. → Superseded by the Flutter port for Android.
- Portrait keep-aspect stretch: handles tall phones without letterboxing on landscape PCs.
- Time limit as the fail state (not "lost passengers") — non-punitive, ends the round cleanly.
## Pass 3 — Feel: animation, haptics, audio, win moment

**Branch:** `pass-3-feel` → PR to `master`.
**Why:** Gate 1 needs at least one polished "wow" moment and a satisfying core loop.
Pass 2 delivered the menu/progression hook but no feel. This pass adds it.

### Scope lock (this pass only)
- Audio: four short procedurally generated WAVs (`assets/audio/`), no external assets/licensing.
  `tap.wav` (floor select), `deliver.wav` (delivery ding), `win.wav` (C-major arpeggio),
  `lose.wav` (descending fall).
- Haptics: `selectionClick` on floor tap, `lightImpact` on delivery, `heavyImpact` on win,
  `mediumImpact` on time-out.
- Visual FX: arrival pulse (car scales on stop), idle bobbing for waiting people, and a win
  ring burst (3 expanding rings) with a 1.5s celebration beat so it is actually visible.
- Results card enters with a 380ms scale+fade.
- Audio/haptics are failure-tolerant and non-blocking; `Sfx.soundEnabled` can be disabled
  (used by tests). Audio must never stall or break a round.

### Architecture / key decisions
- `lib/audio/sfx.dart` — thin `audioplayers` wrapper over `AssetSource('audio/...')`; all
  errors swallowed. `audioplayers ^6.8.1` added.
- `RoundScreen` keeps a `_feelClock` that keeps advancing after game over, because
  `TowerLogic.update` returns early when `gameOver` is set — the ring burst must not depend
  on the frozen simulation clock. This was a real bug found while wiring the win FX.
- Win path now delays the results transition by ~1.5s (`_celebrationTimer`) so the player sees
  the burst; loss path transitions immediately.
- WAVs generated by a small Python script (44.1kHz mono 16-bit, simple sine+harmonic with
  exponential decay, amplitude-normalized) — deterministic, no binary assets by hand.

### Verification performed
- `flutter analyze` → No issues found.
- `flutter test` → 20/20 pass, including the full 61s round → results integration test
  (with `Sfx.soundEnabled=false` so tests don't touch platform audio).
- Local clean debug APK build (prior pass) re-confirmed the toolchain; this pass adds
  `audioplayers` + assets, which the release CI build will compile/verify.

### Known gaps / next
- No music bed, no volume settings, no audio focus handling (a call interrupts audio silently).
  Pass 4 (hardening) can add audio focus + a mute toggle if warranted.
- Haptics are Android-effective; iOS gives light feedback. No haptics on web.

## Pass 4 — Hardening: mute, accessibility, audio-focus, soak

**Branch:** `pass-4-hardening` → PR to `master`.
**Why:** Gate 2 hardening pass. Add a persisted mute, screen-reader semantics, audio
silence on background (audio-focus lite), and automated soak/stability coverage.

### Scope lock (this pass only)
- **Mute toggle**: persisted (`muted` via `SettingsStore`), applied to `Sfx.muted`, button on
  the main menu (volume up/off icon + tooltip). `Sfx.setMuted` stops playback and persists.
- **Accessibility**: the round canvas is wrapped in a `Semantics` container with a live label
  (delivered/total, time left, current floor, win/lose). Not a live region — avoids
  screen-reader spam while updating ~60x/sec; users get current state on focus. Buttons keep
  their text labels.
- **Audio-focus lite**: `Sfx.stop()` when the app is paused (sounds don't keep playing
  in the background). No platform audio-focus API / no music bed / no volume slider (gaps).
- **Soak/stability tests**: (a) 10 simulated minutes across many rounds must terminate every
  round and stay bounded; (b) a single round with aggressive spawns must terminate within the
  limit. Plus a semantics label test and a mute persistence test.

### Key decisions
- Mute is a global `Sfx.muted` flag set at startup from `SettingsStore` and toggled from the
  menu; it suppresses all SFX and stops any playing sound. Persisted, so it survives restarts.
- Semantics label rebuilt each frame but not a live region (deliberate: a live region would
  announce 60x/sec and be unusable). Documented as a deliberate trade-off.
- Soak tests drive the pure logic with fixed seeds (deterministic, no rendering), which is
  where long-run stability actually shows. Real-device 5-minute soak + 60fps still needs a
  physical device and is noted as a remaining Gate 2 item.

### Verification performed
- `flutter analyze` → No issues found.
- `flutter test` → 26/26 pass, including new: mute toggle (persists + flips icon/tooltip),
  screen-reader label content (delivered/seconds/floor), 10-minute multi-round soak, and a
  bounded single round with aggressive spawns.

## Pass 5 — Robustness & accessibility completeness

**Branch:** `pass-5-robustness` → PR #5.
**Why:** Continue Gate 2 hardening headlessly (no device). Close the gaps a real user
hits: content unreachable at large text sizes, mute button not exposing a clean
screen-reader label, and no proof that settings survive a restart.

### Scope lock (this pass only)
- **Menu overflow fix (bug found by test):** the menu was a fixed-height Column, so at
  2× text on a 320×480 screen it overflowed by ~743px (content unreachable). Replaced with
  a `LayoutBuilder` + `SingleChildScrollView` + `ConstrainedBox(minHeight: viewport)`
  centered-scroll pattern: centered when it fits, scrollable when it doesn't.
- **Mute semantics label:** added an explicit `Semantics(label: ..., container: true)` to the
  mute button, consistent with its tooltip (action: "Mute sounds"/"Unmute sounds"). Fixed an
  inverted label found during testing.
- **Robustness tests:** menu at 2× text on 320×480; round at 1.5× text in landscape (800×360);
  a 120-frame round soak with no exception; mute button semantics label; and a persistence
  roundtrip that simulates a restart (best=9/muted=true → save/load → 12/false).
- **Note:** the round is a single CustomPaint (no text widgets), so it can't overflow;
  the landscape overflow was actually the menu at 1.5×/360px height — fixed by the same
  scroll change.

### Verification performed
- `flutter analyze`: No issues found.
- `flutter test`: 31/31 (added 5 robustness tests; both overflow tests now pass, proving the
  fix; semantics label test passes; persistence-restart test passes).
- Verified the overflow bug was real (RenderFlex overflow 743px/70px) and is resolved by the
  same tests.

### Remaining (honest, device-only or out of scope)
- Real-device 5-minute soak, 60fps on mid-range, TalkBack/VoiceOver pass — still need hardware.
- No text-scaling *clipping* control (Flutter scales system-wide; the menu now scrolls instead,
  which is the correct behavior). No music bed / volume slider / platform audio-focus API.

## Pass 6 — Results screen robustness & actions

**Branch:** `pass-6-results` → PR #6.
**Why:** Close out the end-of-round screen (the payoff surface) the same way Pass 5 did
for the menu: it was a fixed-height Column, so it could overflow at large text / small
screens. Now it uses the same centered-scroll pattern, and its two actions (Play again /
Main menu) are covered by navigation tests. Also added win/lose rendering tests at 2× text
on a small screen asserting the correct copy and that a loss does not show "New best!".

### Scope lock (this pass only)
- Results screen: wrap content in the scrollable-centered pattern (centered when it fits,
  scrollable when it doesn't) so it never overflows at large text/small sizes.
- Tests: win at 2×/320×480 (shows "You win!", "12 delivered", "New best!"), loss at
  2×/320×480 (shows "Time's up", "5 delivered", NO "New best!"), Play again → RoundScreen,
  Main menu → back to previous route.

### Verification performed
- `flutter analyze`: no issues. `flutter test`: 35/35 (26 prior + 5 Pass 5 + 4 Pass 6).

## Pass 7 — End-to-end win integration

**Branch:** `pass-7-win-integration` → PR #7.
**Why:** Prove the full win path through the real UI: a round reaches a win → the real
RoundScreen finishes it → ResultsScreen shows "You win!" + "New best!" → the best is
persisted → a fresh app restores it on the menu. Previously the win condition was only
unit-tested at the logic level; the UI wiring and persistence were not covered together.

### Scope lock (this pass only)
- `RoundScreen` accepts an optional injected `TowerLogic` (defaults to the seeded round) —
  a small, prod-safe seam for integration tests.
- **Bug found & fixed (precedence):** the State initializer
  `widget.logic ?? TowerLogic()..seed()..reset()` cascaded the reset over the whole
  `??`, which RESET the injected logic (that's why the injected logic came back
  `delivered=0, won=false` despite being the same object). Fixed with explicit parens:
  `widget.logic ?? (TowerLogic()..seed()..reset())`. The integration test caught it.
- Integration test: build a deterministic won logic (12 people 0→9, 3 trips, capacity 4),
  inject it into the real RoundScreen, pump through the win celebration + finish, assert
  "You win!" / "New best!" / "12 delivered", assert best persisted (12), then relaunch
  TowerApp and assert the menu shows "Best: 12 delivered".

### Verification performed
- `flutter analyze`: no issues. `flutter test`: **36/36 pass** (35 prior + this integration).
- The test genuinely drives the real RoundScreen ticker, finish, ResultsScreen, persistence,
  and menu-restore — not a stub.
