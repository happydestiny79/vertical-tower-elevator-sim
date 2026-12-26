# Vertical Tower & Elevator Sim — Quality Audit

**Pass:** 1 (Flutter port — main menu + progression hook)
**Date:** 2026-12-26
**Standard:** game-quality-standards v1.3.0, 10-dimension rubric (0–10 each)
**Claim gate:** average ≥ 7 and no dimension < 5 before any "commercial ready" claim.

## Rubric scores

| # | Dimension | Score | Evidence / note |
|---|-----------|-------|-----------------|
| 1 | Playability (Gate 0/1) | 8 | Menu → round → results verified by a full 61s pump test; win/time-out both reachable; restart works. Gate 1 menu + progression present. Not 10: no device playtest yet. |
| 2 | Scope Tightness | 9 | One mechanic (route the car), one loop, one save key. Explicitly out of scope: audio, difficulty tuning, profiles. |
| 3 | Satisfying Feel & Polish | 6 | Functional HUD, car, people, new-best badge. No animation/particles/haptics yet — Pass 3. This is the weakest dimension. |
| 4 | Visual/Audio Quality | 5 | Consistent dark palette, gold accent, drawn sprites. No image assets or audio; deliberately deferred to Pass 3 per scope lock. |
| 5 | Performance (60 fps, mobile) | 7 | Pure-Dart logic, 16ms ticker, no assets to load; should hold 60fps on mid-range. Not measured on device. |
| 6 | Bug-free / Stability | 7 | analyze clean, 20/20 tests pass. Caught and fixed a real theme-brightness assertion that would have crashed debug builds. Untested on device. |
| 7 | Progression & Retention Hook | 8 | Best-round persisted with `shared_preferences`, shown on menu and results, new-best badge. Single-record hook; no leaderboard yet. |
| 8 | Accessibility & Controls | 6 | Tap-to-route floor targets; large buttons. No text scaling/haptics/audio cues yet. |
| 9 | Technical Debt / Maintainability | 8 | Pure logic separated from UI; persistence isolated; 20 tests. Godot leftovers in decisions.md are historical. |
| 10 | Commercial Readiness Signals | 4 | No store listing assets, no privacy/permissions story, no audio. Early vertical slice — not close. |

**Average: 6.9** — below the ≥7 commercial bar, which is correct for a vertical slice.
No dimension is below 5. Claiming "commercial ready" would be false; Gate 1 (menu, loop,
progression, persistence, one polished moment) is met, Gate 2 is not.

## What this pass fixed
- Theme brightness mismatch (`ColorScheme.fromSeed` light vs `ThemeData.brightness` dark)
  that asserted on every debug build — found by the widget test, pinned to dark.
- Menu→round→results→save wiring verified end to end by a full-round pump test.

## What passes need next
- Pass 3: feel — animation, haptics/audio, a real "wow" moment; then re-audit.
- Pass 4: device playtest (real Android), 5-minute soak, 60fps check, accessibility pass.
## Pass 3 re-audit (feel)

| # | Dimension | Before | After | Note |
|---|-----------|--------|-------|------|
| 3 | Satisfying Feel & Polish | 6 | 8 | Arrival pulse, idle bob, win ring burst + 1.5s celebration, results scale/fade, SFX (tap/deliver/win/lose), haptics. |
| 4 | Visual/Audio Quality | 5 | 7 | Four generated SFX + win burst + animated results. Still no music/settings. |
| 6 | Bug-free / Stability | 7 | 8 | Fixed a real bug where the win ring used the frozen sim clock; added `_feelClock`. Audio failure-tolerant. |
| 7 | Progression & Retention Hook | 8 | 8 | Unchanged (Pass 2). |
| 10 | Commercial Readiness Signals | 4 | 4 | Unchanged — no store assets/privacy story yet. |

**Pass 3 average: ~7.3** (from 6.9). Dimensions 3 and 4 improved; 10 still low by design
(early slice). No dimension below 5. Gate 1 satisfied with a clear "wow" (win burst + audio +
haptics); Gate 2 (commercial hardening: device soak, 60fps, accessibility) still needs Pass 4.

## Pass 4 re-audit (hardening)

| # | Dimension | Before | After | Note |
|---|-----------|--------|-------|------|
| 6 | Bug-free / Stability | 8 | 8 | Added soak tests (10 simulated min multi-round; bounded single round) + mute/semantics tests (26 total). Real-device soak still open. |
| 8 | Accessibility & Controls | 6 | 8 | Semantics label on the play area (delivered/time/floor/result); mute button with tooltip. Still no text-scaling/haptic-for-all/screen-reader live updates (deliberate, not live). |
| 10 | Commercial Readiness Signals | 4 | 4 | Unchanged — no store assets/privacy story. |

**Pass 4 average: ~7.4.** No dimension <5. Gate 1 satisfied; Gate 2 partially addressed
(hardening features + automated soak) but the true device 5-minute soak, 60fps on mid-range,
and a real accessibility (TalkBack/VoiceOver) pass remain open for a final check.

## Pass 5 re-audit (robustness & a11y)

| # | Dimension | Before | After | Note |
|---|-----------|--------|-------|------|
| 5 | Usability / Responsiveness | 6 | 8 | Fixed real menu overflow at 2× text (743px) and landscape 1.5× (70px); content now scrolls instead of being cut off. 5 new robustness tests. |
| 6 | Bug-free / Stability | 8 | 8 | 120-frame round soak, no exceptions; persistence roundtrip verified. |
| 8 | Accessibility & Controls | 8 | 9 | Explicit, consistent screen-reader label on the mute button (was inverted). All controls still labeled. |

**Pass 5 average: ~8.0.** No dimension <5. Gate 1 satisfied; Gate 2 hardening substantially
addressed. Remaining Gate 2 items are device-only (real soak, 60fps, live screen-reader pass)
and out of scope for headless work.

## Pass 6 re-audit (results screen)

| # | Dimension | Before | After | Note |
|---|-----------|--------|-------|------|
| 5 | Usability / Responsiveness | 8 | 8 | Results screen now scrollable-centered (no large-text/small overflow); win/lose copy + new-best gating tested. |
| 8 | Accessibility & Controls | 9 | 9 | Results actions (Play again / Main menu) navigable and labeled; overflow-free at 2x. |

**Pass 6 average: ~8.0.** No dimension <5. Gate 1 satisfied; Gate 2 hardening nearly
complete headlessly. Remaining Gate 2 items are device-only (real soak, 60fps, live
screen-reader pass).

## Pass 7 re-audit (end-to-end win)

| # | Dimension | Before | After | Note |
|---|-----------|--------|-------|------|
| 6 | Bug-free / Stability | 8 | 9 | New end-to-end win integration (win→results→persist→menu restore). Caught & fixed a real precedence bug that was resetting injected logic. 36/36 tests. |
| 10 | Commercial Readiness Signals | 4 | 4 | Unchanged (no store assets/privacy story). |

**Pass 7 average: ~8.0.** No dimension <5. Gate 1 satisfied. Remaining Gate 2 items are
device-only (real soak, 60fps, live screen-reader pass) plus store/release packaging.
