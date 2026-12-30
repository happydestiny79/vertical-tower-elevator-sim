# Vertical Tower & Elevator Sim

A SimTower-inspired tower/elevator game. Two implementations live here:

| | Engine | Where | Status |
|---|---|---|---|
| Godot 4.6 | GDScript | `project.godot`, `scripts/`, `tests/` | CI-built APK failing (see below) |
| Flutter | Dart | `lib/`, `android/`, `test/` | **Working** — `flutter build apk` produces a release APK |

## Flutter implementation (recommended path to Android)

```bash
cd vertical_tower_flutter          # or run from repo root if Flutter is at top level
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build web          # -> build/web (verified locally: menu + round load in a browser)
```

- `lib/logic/tower_logic.dart` — pure game logic (mirrors `scripts/TowerLogic.gd`).
- `lib/main.dart` — custom-painter UI + 60 Hz ticker; no extra dependencies.
- `test/tower_logic_test.dart` — 6 unit tests, all passing.
- Menu controls: mute (speaker button) and a volume slider, both persisted locally (shared_preferences).

## Godot implementation

`.github/workflows/build-android.yml` in the Godot directory is **broken**:
Godot 4.6 loads `editor_settings-4.6.tres` (major.minor, not `4.6.2`), so the
Android SDK is never picked up and export fails with a generic "configuration
errors" message. The Godot build is superseded by the Flutter path.

## CI

`.github/workflows/build-android.yml` (Flutter) runs on push/PR to `master`
and on manual dispatch: Java 17 → Flutter → `pub get` → analyze → test →
clean → build APK + AAB → upload artifacts.