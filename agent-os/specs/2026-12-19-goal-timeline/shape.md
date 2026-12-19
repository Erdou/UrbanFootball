# Goal Timeline — Shaping Notes

## Scope

Stamp every goal with the scoring side and the game time, and show the chronology of the
goals without waiting for a dedicated end-of-match screen. Out of scope: writing the goal
times to the FIT file, and a full end-of-match screen.

## Decisions

- **Game time** is the match clock (`timerTime` since the current match's kick-off, pauses
  excluded), the same clock as the "Game" line on the match screen. Starting a new match
  (Matches → New match) empties the timeline. Stored in seconds; shown as the football minute (the minute
  being played: 12:03 → `13'`). `mm:ss` was tried first: with the time on the scoring side it is
  too wide for round screens (4 rows on a fenix 7 Pro, none on Instinct or Venu Sq 2 past one
  hour, from the SDK font metrics). Switching back is a one-function change in the renderer.
- **The timeline mirrors the score.** A goal is recorded on every real score increase (no entry
  when the score is clamped at 99). Every decrease removes the most recent goal of that side:
  the 3-second undo removes the goal just added; Score Adjust Mode removes that side's latest
  goal, the most likely mistake and the only one the watch can identify. Score Adjust can only
  decrease, so a missed goal is added as a normal +1 and is stamped with the time it was entered.
- **Bounded memory.** One packed Number per goal (seconds × 2 + side bit), grown in steps of 16
  and capped at 198 entries (both sides at the 99-goal maximum, so the cap is never hit while
  the timeline mirrors the score): about 1 KB in the worst case, which also fits the 128 KB
  Instinct devices.
- **Display: a Goals item in the pause menu**, after Discard so Resume/Save/Discard keep their
  positions; Matches (multiple matches) comes last, so UP from Resume reaches Matches, then Goals. It works mid-match (half-time) and before
  saving. Alternatives left to the owner: show the timeline automatically between Save and the
  save confirmation; show it after saving instead of the 2-second "Activity saved" exit; a
  hidden shortcut (hold UP in the pause menu) that leaves the menu unchanged.
- **Row layout**: running score centred, minute on the scoring side (left team on the left as on
  the match screen), scorer's number brighter. Font, row count and band are computed from the
  real font metrics and the round edge: the largest of SMALL/TINY/XTINY that shows at least
  three rows. A scroll indicator on the right edge appears when the list overflows.
- **Navigation**: UP/DOWN and vertical swipes scroll by pages with one row of overlap (swipes are
  ignored when the touchscreen is disabled); BACK, swipe right or START return to the pause menu
  with Goals selected. The view is created fresh each time and opens at the first goal.

## Reuse by the end-of-match screen

- `UrbanFootballGoalTimelineModel` (owned by the activity view as `goalTimeline`) is the data:
  `getCount()`, `isLeftGoal(i)`, `getGameSeconds(i)`, `countLeftGoalsThrough(i)`,
  `getLatestGameSeconds()`, plus `addGoal` / `removeLatestGoal` / `clear` for writers.
- `UrbanFootballGoalTimelineRenderer.drawTimeline(dc, width, height, top, bottom, model, firstIndex)`
  fills any vertical band and returns the number of rows that fit; `drawEmptyMessage`,
  `getTitlePosition` and `clampFirstIndex` complete it. It holds no state.
- `UrbanFootballGoalTimelineView` / `Delegate` show the list full screen; only the delegate's
  back target (`returnToPauseMenuFromGoalTimeline`) is specific to the pause menu.
- When a match clock with periods exists, the period can be packed into the same entry and
  the minute shown within the period, without changing the callers.

## Standards Applied

- app-lifecycle/app-as-coordinator — App opens the timeline and returns to the pause menu
- ui/renderer-pattern — stateless renderer, view owns the scroll position
- ui/input-state-machine — `_consumeNextOnBack` for the ESC/onBack double fire
- ui/view-caching-strategy — timeline view created fresh, like config screens
- ui/custom-icon-drawing — pause menu Goals icon drawn with primitives
- resources/string-key-naming, resources/localization-scope — `goalTimelineTitle`,
  `goalTimelineEmpty` in all 36 languages
