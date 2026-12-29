# Status — Vertical Tower & Elevator Sim

_Updated: 2026-12-28 by rosemary (Hermes)_

## Live URL

- Game: **none** — mobile-only Flutter app; there is no web build and GitHub Pages is not enabled for this repo. The app is not published to Google Play yet.
- APK/AAB: produced by CI (`build-android.yml`) on merge to `main`; not posted as a stable release link yet.
- Source of truth: the `main` branch, updated in the same PR as the change.

## What's playable

- Full core loop: menu → route the elevator car → deliver 12 people in 60s → win/lose → results → back to menu; best score persists.
- Menu controls: mute (speaker button), a volume slider, and a music on/off toggle — all persisted locally (shared_preferences). SFX on tap/deliver/win/lose; a looping procedural ambient bed plays when music is on (master volume scales it).
- Not playable yet: no physical-device run (no device in this environment) and no public live URL (mobile-only, not Play-published).

## Test results

- Suite: `flutter analyze` (clean) + `flutter test` — unit/widget/E2E (menu, progression, results, robustness, win/loss integration, soak, volume slider, music toggle) — 39/39 passed, analyze clean.
- CI run: https://github.com/happydestiny79/vertical-tower-elevator-sim/actions/runs/52245226823 (master 7622999, green)
- Screenshots: n/a (no web build to screenshot; mobile app)
- Device: not device-tested yet (no physical device available)

## Known bugs

- No critical bugs known in the automated suite.
- Not verified (blocked, no device): real 5-minute device soak, 60 fps on mid-range, TalkBack/VoiceOver pass.
- Play store assets (icon / feature graphic / screenshots) not yet created; app not published.

## Next step

- The gate needs a live URL and a device: add a web build + GitHub Pages live URL (or Play release) plus a device for the real Gate 2 soak/60fps/screen-reader pass. This slice: ambient music bed (procedural looping track + persisted on/off toggle) + STATUS.md. Next: continue small slices (audio-focus API, text-size settings) as branch + PR.

## Ready gate

- [ ] live URL loads — (none: mobile-only app, no web/Pages)
- [x] tests pass in CI — (master 7622999 green, run 52245226823; analyze/test 39/39 green)
- [ ] full loop playable start to finish — (win/loss E2E green; no live URL/device for a human play)

→ Gate NOT met: no `Ready for playtest` issue opened.