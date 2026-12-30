# Status — Vertical Tower & Elevator Sim

_Updated: 2026-12-30 by rosemary (Hermes)_

## Live URL

- Game: **none** — no public live URL. A web build exists (`flutter build web` → `build/web`) and was verified locally in a browser (menu + round load), but **GitHub Pages is not enabled** (left off per instructions), so it is not public. Not published to Google Play yet.
- APK/AAB: produced by CI (`build-android.yml`) on merge to `main`; not posted as a stable release link yet.
- Source of truth: the `main` branch, updated in the same PR as the change.

## What's playable

- Full core loop: menu → route the elevator car → deliver 12 people in 60s → win/lose → results → back to menu; best score persists.
- Menu controls: mute (speaker button), a volume slider, a music on/off toggle, a **text-size dropdown (100%–200%)**, a **reduce-motion switch**, and a **haptics on/off switch**. Text size is persisted and scales all app text (a global `MediaQuery` scaler) plus the round canvas HUD/floor numbers (passed explicitly to the painter); results and "Play again" inherit it. Reduce motion (persisted) makes the results card appear statically (no entrance animation). Haptics (persisted, default on) gates the `HapticFeedback` calls in the round via a `Haptics` wrapper.
- Cumulative stats: each finished round is recorded (rounds/wins) in a separate `StatsStore` (kept apart from the best-score `Progression`). The results card shows "Rounds: X    Wins: Y" after each round, and the menu shows the same totals, refreshed each time it becomes visible (so it's not stale after a round).
- Web build: builds and runs in a browser — verified locally: menu loads, and Play → `/#/round` renders the round screen. (Local-only; not published.)
- Not playable yet: no physical-device run (no device in this environment) and no public live URL (Pages off per instructions, not Play-published).

## Test results

- Suite: `flutter analyze` (clean) + `flutter test` — unit/widget/E2E (menu, progression, results, robustness, win/loss integration, soak, volume slider, music toggle, text-size, reduce-motion, haptics, stats, menu-stats) — **58/58 passed**, analyze clean (incl. text-size persistence/clamp + menu control + app-load, reduce-motion persistence + static-vs-animated card + menu switch, haptics persistence + gate + menu switch, stats recordRound + store round-trip + results display/omit, menu stats display/omit + app-load, and existing large-text-scale robustness).
- Web build: `flutter build web` succeeds (output `build/web`, 2.1 MB `main.dart.js`).
- Local browser check: menu loads; Play → `/#/round` renders the round screen (verified at http://127.0.0.1:8124/).
- CI run: https://github.com/happydestiny79/vertical-tower-elevator-sim/actions/runs/52245226823 (master 7622999, green) — each PR's CI runs on the open PR (build-android).
- Screenshots: local browser check only (no Pages deploy to screenshot).
- Device: not device-tested yet (no physical device available)

## Known bugs

- No critical bugs known in the automated suite.
- No public live URL — GitHub Pages intentionally left off (per instructions); the web build is local-only.
- Not verified (blocked, no device): real 5-minute device soak, 60 fps on mid-range, TalkBack/VoiceOver pass.
- Play store assets (icon / feature graphic / screenshots) not yet created; app not published.

## Next step

- Menu stats display (with refresh on re-entry) added; stats now shown on both the results card and the menu. Next: consider enabling GitHub Pages (owner decision) for a live URL, and a device for the Gate 2 soak/60fps/screen-reader pass.

## Ready gate

- [ ] live URL loads — (none: Pages off per instructions, local-only web build)
- [x] tests pass in CI — (local analyze/test 58/58 + web build OK; PR CI on the open PR)
- [ ] full loop playable start to finish — (web round loads locally; no live URL/device for a human play)

→ Gate NOT met: no `Ready for playtest` issue opened.