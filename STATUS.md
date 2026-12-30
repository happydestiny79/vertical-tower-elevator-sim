# Status — Vertical Tower & Elevator Sim

_Updated: 2026-12-30 by rosemary (Hermes)_

## Live URL

- **GitHub Pages: NOT yet active.** The deploy workflow (`deploy-pages.yml`, PR #19, open) is ready to build `flutter web --release` (base-href `/vertical-tower-elevator-sim/`) and deploy to `https://happydestiny79.github.io/vertical-tower-elevator-sim/` on merge to `master`. But Pages is **not enabled** — the API returns 404 for `PUT /pages` with the current token (it lacks `pages`/`admin` scope; it can push/PR but not manage Pages settings). To activate: one-time toggle in GitHub **Settings → Pages → Source: "GitHub Actions"** (or provide a token with pages scope), then merge #19 and it deploys.
- **APK (device-testing alternative):** the latest `build-android` run (run 52859648563, success) produced `vertical-tower-apk` + `vertical-tower-aab` artifacts (7-day retention) — downloadable via the workflow run/artifacts for on-device testing (the "unless it's an apk" option).
- Source of truth: the `main` branch, updated in the same PR as the change.

## What's playable

- Full core loop: menu → route the elevator car → deliver 12 people in 60s → win/lose → results → back to menu; best score persists.
- Menu controls: mute, volume slider, music toggle, **text-size dropdown (100%–200%)**, **reduce-motion switch**, **haptics on/off switch**. Text size persists and scales all text (global `MediaQuery` scaler) plus round canvas HUD/floor numbers (passed to the painter); results and "Play again" inherit it. Reduce motion (persisted) makes the results card appear statically. Haptics (persisted, default on) gates `HapticFeedback` via a `Haptics` wrapper.
- Cumulative stats (rounds/wins, separate `StatsStore`, recorded on round finish) shown on the results card and the menu (refreshed on re-entry).
- Web build: builds and runs in a browser (verified locally: menu + round load); deploy to Pages ready in PR #19 (pending Pages enable).

## Test results

- Suite: `flutter analyze` (clean) + `flutter test` — unit/widget/E2E (menu, progression, results, robustness, win/loss, soak, volume, music, text-size, reduce-motion, haptics, stats, menu-stats) — **58/58 passed**, analyze clean.
- Web build: `flutter build web` succeeds (output `build/web`).
- CI: build-android green on master (latest run 52859648563, APK/AAB artifacts); PR CI on open PRs.
- Device: not device-tested yet (no physical device available)

## Known bugs

- No critical bugs known in the automated suite.
- Pages not yet enabled (API 404 — token lacks pages/admin scope; needs one-time Settings toggle or a pages-scope token) — deploy workflow ready in PR #19 (open).
- Not verified (blocked, no device): real 5-minute device soak, 60 fps on mid-range, TalkBack/VoiceOver pass.
- Play store assets not yet created; app not published to Play.

## Next step

- Enable Pages (one-time Settings toggle: Source → GitHub Actions) or provide a pages-scope token → merge #19 → web live at the Pages URL. Otherwise download the APK from run 52859648563 for device testing. Then a device for the Gate 2 soak/60fps/screen-reader pass.

## Ready gate

- [ ] live URL loads — (Pages not yet enabled; deploy workflow ready in PR #19)
- [x] tests pass in CI — (local analyze/test 58/58 + build-android green; PR CI on open PRs)
- [ ] full loop playable start to finish — (needs a human/device via Pages or the APK)

→ Gate not fully met: no live URL yet (Pages enable blocked by token scope) and no device.