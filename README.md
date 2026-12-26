# Vertical Tower & Elevator Sim

A portrait, phone-first tower-building / elevator-rush sim with SimTower spirit.
Build intent by routing a single car through a 10-floor tower and managing
rush-hour arrivals before the 60-second round ends.

## Run locally

```bash
godot --path .
```

## Test the logic headlessly

```bash
godot --headless --path . --script res://tests/TowerLogicTest.gd
```

## Build the Android APK

The release APK is produced by GitHub Actions (`.github/workflows/build-android.yml`),
which imports the project, installs the Android export template, exports debug build
"Android" to `builds/android/VerticalTower.apk`, and uploads it as an artifact.