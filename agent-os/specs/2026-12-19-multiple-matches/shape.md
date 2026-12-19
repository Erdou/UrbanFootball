# Multiple Matches in One Activity — Shaping Notes

## Scope

At the end of a match, start a new one without stopping the recording: the score goes back to
0-0, the game clock and the goalie timer restart, each match keeps its score and its own lap in
Garmin Connect, and the watch lists the scores of the matches played in the activity.
Out of scope: winner-stays rotation (it builds on the model below), per-period laps, warm-up.

## Decisions

- **One new pause-menu row, "Matches", placed last.** Resume/Save/Discard keep their positions
  and indices (one UP press from Resume reaches it). It opens the match list; the list's START
  (green arc + "+" icon) opens a "New match?" confirmation built like Save?/Discard? (START or
  "+" confirms; DOWN, BACK or the arrow go back to the list). The new match never starts from a
  single press: START on the list only opens the confirmation.
- **The new match starts at once.** Confirming resumes the recording, closes the finished match's
  lap and kicks off the next match (start overlay and cue, like Resume). Players who need a break
  stay on the pause menu and confirm at kick-off.
- **Match list**: the match being played first (green play marker, current score), then the
  finished matches from the latest. UP/DOWN and vertical swipes scroll by pages (swipes ignored
  with the touchscreen disabled), BACK or swipe right return to the pause menu with Matches
  selected. Fresh view each time, opening on the current match.
- **FIT**: lap fields 2/3 hold each match's score (`displayInActivityLaps`, same labels as the
  session fields). Session fields 0/1 keep their ids and become the goals of all matches added up
  per side, so a single-match activity records the same values as before. No new session field:
  a "number of matches" field would change the single-match summary.
- **Lap timing**: the SDK doc only says field data is written "at the next opportunity" and that
  a later `setData()` replaces a value not yet written; it does not say whether `addLap()` writes
  the lap message at once. So `startNewMatch()` writes the closing score, calls `addSessionLap()`,
  and keeps that score in the lap fields for 2 s (session fields keep following the score);
  saving releases the hold at once.
- **Temporary exclusions (#9)** are per match: New match clears running exclusions and their
  pending end-of-exclusion alerts, so no countdown runs into the next match or during its start
  overlay. Alternative: carry them over into the next match.
- **Saving right after New match**: the last lap is the new match at 0-0 (a FIT lap cannot be
  removed); the totals are unchanged.
- **Memory**: the list keeps the latest 99 finished matches, one packed Number each (< 1 KB);
  older ones drop off the list but stay in the totals and in the FIT laps.
- **Fixed-layout pause menu (fenix 7)**: three rows plus a cropped preview of Matches, as the
  menu already did for more than three rows; with the time of day shown, the preview stops above
  the clock.

## Alternatives left to the owner

- "New match" as its own pause-menu row (fewer presses, one more row) and "Matches" only for the
  list, or only after a first new match.
- A dedicated end-of-match screen when the match timer reaches full time (PR #13), offering
  "New match" / "Resume".
- New match leaves the activity paused at 0-0 and the lap starts at the next START (kick-off).
- Session fields: score of the last match instead of the totals, or an extra "matches" field.

## Compatibility with open pull requests

- Warm-up (#6): same `addSessionLap()` (name, signature, contract), same `_kickOffTimerMs` /
  `getSessionTimerMs()` for the game clock. `canStartNewMatch()` requires `activityStarted`, so a
  new match is impossible during the warm-up.
- Goal timeline (#11): adds a Goals row at index 3; one of the two rows moves to index 4 at merge
  time. `startNewMatch()` should clear the timeline.
- Match timer (#13): `startNewMatch()` should `resetMatchTimer()` then `kickOffMatch()`; a
  full-time screen could open the match list.

## Standards Applied

- app-lifecycle/app-as-coordinator — App opens the list and confirmation and starts the new match
- game-logic/activity-session-lifecycle, game-logic/match-history-model
- ui/renderer-pattern — stateless match list renderer, view owns the scroll position
- ui/input-state-machine — `_consumeNextOnBack` for the ESC/onBack double fire
- ui/view-caching-strategy — list view created fresh, confirmation cached
- ui/custom-icon-drawing — list, "+" and play marker drawn with primitives
- resources/string-key-naming, resources/localization-scope — `matchListTitle`,
  `newMatchConfirmTitle` in all 36 languages
