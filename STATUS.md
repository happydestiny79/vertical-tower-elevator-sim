# Status — Vertical Tower & Elevator Sim

_Updated: 2026-12-29 by rosemary (Hermes)_

## Live URL

- Game: **none** — no public live URL. A web build exists (`flutter build web` → `build/web`) and was verified locally in a browser (menu + round load), but **GitHub Pages is not enabled** (left off per instructions), so it is not public. Not published to Google Play yet.
- APK/AAB: produced by CI (`build-android.yml`) on merge to `main`; not posted as a stable release link yet.
- Source of truth: the `main` branch, updated in the same PR as the change.

## What's playable

- Full core loop: menu → route the elevator car → deliver 12 people in 60s → win/lose → results → back to menu; best score persists.
- Menu controls: mute (speaker button), a volume slider, and a music on/off toggle — all persisted locally (shared_preferences). SFX on tap/deliver/win/lose; a looping procedural ambient bed plays when music is on (master volume scales it).
- Web build: builds and runs in a browser — verified locally: menu loads, and Play → `/#/round` renders the round screen. (Local-only; not published.)
- Not playable yet: no physical-device run (no device in this environment) and no public live URL (Pages off per instructions, not Play-published).

## Test results

- Suite: `flutter analyze` (clean) + `flutter test` — unit/widget/E2E (menu, progression, results, robustness, win/loss integration, soak, volume slider, music toggle) — 39/39 passed, analyze clean.
- Web build: `flutter build web` succeeds (output `build/web`).
- Local browser check: menu loads; Play → `/#/round` renders the round screen (verified at http://127.0.0.1:8124/).
- CI run: https://github.com/happydestiny79/vertical-tower-elevator-sim/actions/runs/52245226823 (master 7622999, green) — this PR's CI is on the open PR (build-android).
- Screenshots: local browser check only (no Pages deploy to screenshot).
- Device: not device-tested yet (no physical device available)

## Known bugs

- No critical bugs known in the automated suite.
- No public live URL — GitHub Pages intentionally left off (per instructions); the web build is local-only.
- Not verified (blocked, no device): real 5-minute device soak, 60 fps on mid-range, TalkBack/VoiceOver pass.
- Play store assets (icon / feature graphic / screenshots) not yet created; app not published.

## Next step

- Web build added + locally verified (menu + round); this PR is left open for review. Next: enable GitHub Pages (owner decision) for a live URL, and a device for the Gate 2 soak/60fps/screen-reader pass.

## Ready gate

- [ ] live URL loads — (none: Pages off per instructions, local-only web build)
- [x] tests pass in CI — (local analyze/test 39/39 + web build OK; PR CI on the open PR)
- [ ] full loop playable start to finish — (web round loads locally; no live URL/device for a human play)

→ Gate NOT met: no `Ready for playtest` issue opened.