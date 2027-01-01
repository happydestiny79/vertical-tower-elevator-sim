# Status — Vertical Tower & Elevator Sim

_Updated: 2026-12-30 by rosemary (Hermes)_

## Live URL

- **Game (GitHub Pages): LIVE — https://happydestiny79.github.io/vertical-tower-elevator-sim/** — Pages enabled (build_type: workflow, source: master, deploy-pages.yml), PR #19 merged, deploy run **52862701910** success, live URL HTTP 200. This is the URL to test in a browser.
- **APK (device-testing alternative):** the latest `build-android` run (run 52859648563, success) produced `vertical-tower-apk` + `vertical-tower-aab` artifacts (7-day retention) — downloadable via the workflow run/artifacts for on-device testing.
- Source of truth: the `main` branch, updated in the same PR as the change.

## What's playable

- Full core loop: menu → route the elevator car → deliver 12 people in 60s → win/lose → results → back to menu; best score persists.
- **Onboarding (new):** a "How to play" dialog (via the round "?" button and the menu "?" button) explaining the loop; a nearest-pickup/target-floor highlight (the floor with waiting people nearest the car is tinted/marked, and the car's target floor lights up while moving); and a pickup/dropoff toast ("Picked up N · Dropped off N") when the car stops.
- **Visuals (new):** sky-gradient background, city skyline silhouette, floors with a highlight band, a rounded elevator car with a window + door, and people drawn as simple figures (head + body) instead of dots; the nearest-pickup floor gets a marker.
- **Guided hint banner (new):** on the first round a non-blocking banner ("Tap a floor to move the car — nearest pickup is highlighted. Tap to dismiss.") sits above the floor area (floor taps still work) and shows once (persisted).
- Menu controls: mute, volume slider, music toggle, **text-size dropdown (100%–200%)**, **reduce-motion switch**, **haptics on/off switch**. Text size persists and scales all text (global `MediaQuery` scaler) plus round canvas HUD/floor numbers (passed to the painter); results and "Play again" inherit it. Reduce motion (persisted) makes the results card appear statically. Haptics (persisted, default on) gates `HapticFeedback` via a `Haptics` wrapper.
- Cumulative stats (rounds/wins, separate `StatsStore`, recorded on round finish) shown on the results card and the menu (refreshed on re-entry).
- Web build: deployed to GitHub Pages (live URL above) and verified locally (menu + round load).

## Test results

- Suite: `flutter analyze` (clean) + `flutter test` — unit/widget/E2E (menu, progression, results, robustness, win/loss, soak, volume, music, text-size, reduce-motion, haptics, stats, menu-stats, **next-pickup hint + how-to-play dialog**, **hint banner show/dismiss/persist**) — **64/64 passed**, analyze clean.
- Web build: `flutter build web` succeeds (output `build/web`).
- CI: build-android green on master (run 52859648563, APK/AAB artifacts); deploy-pages green on master (run 52862701910, live URL HTTP 200); PR CI on open PRs.
- Device: not device-tested yet (no physical device available)

## Known bugs

- No critical bugs known in the automated suite.
- Not verified (blocked, no device): real 5-minute device soak, 60 fps on mid-range, TalkBack/VoiceOver pass.
- Play store assets not yet created; app not published to Play.

## Next step

- Onboarding + visual overhaul is in (how-to-play, pickup/dropoff toast, nearest-pickup/target highlights, sky/skyline/figures/nicer car). Next: re-test the live URL for clarity; a device for the Gate 2 soak/60fps/screen-reader pass; and the APK (run 52859648563) for on-device testing.

## Ready gate

- [x] live URL loads — (GitHub Pages URL, HTTP 200, app served)
- [x] tests pass in CI — (local analyze/test 63/63 + build-android + deploy-pages green)
- [ ] full loop playable start to finish — (web loads from Pages; needs a human/device to confirm the full loop end-to-end)

→ Gate not fully met: no physical device for the end-to-end/soak/screen-reader pass (live URL is up).