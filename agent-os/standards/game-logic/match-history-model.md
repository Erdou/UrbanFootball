---
name: Match History Model
description: Finished matches of the activity as pure data; New match closes a lap and restarts the match
type: standard
---

# Match History Model

One activity can hold several matches. `UrbanFootballMatchHistoryModel` records the finished ones; the match being played keeps its score on the activity view (`scoreA` / `scoreB`), so the scoring code does not depend on the model.

## Ownership

- The activity view owns one instance as `matchHistory`, created in `initialize()` and cleared by `clearRecordingSession()` (save/discard).
- The model is pure data: no drawing, haptics, session or navigation calls. Screens and modes read it; only `startNewMatch()` writes it.

## Interface

| Call | Returns |
|---|---|
| `getCurrentMatchNumber()` | 1, then one more per finished match |
| `getFinishedCount()` / `hasFinishedMatches()` | finished matches (not bounded by the list) |
| `getFinishedLeftTotal()` / `getFinishedRightTotal()` | goals of the finished matches, per side |
| `getListedCount()` | finished matches kept in the list (at most 99) |
| `getListedMatchNumber(i)`, `getListedLeftScore(i)`, `getListedRightScore(i)` | entry `i`, 0 = oldest listed |
| `getListedLeftTeam(i)`, `getListedRightTeam(i)` | winner-stays team id of entry `i` (0 = A), -1 without the mode (color builds only) |
| `finishMatch(left, right, leftTeam, rightTeam)` | records a match (teams null without winner stays), returns its number |
| `clear()` | back to match 1 |

Storage: one packed Number per listed match (`left * 256 + right`, then the winner-stays teams as id + 1 in 3 bits each from bit 16 and bit 19), grown in steps of 8, capped at 99 (the oldest entry drops off; totals and FIT laps keep every match).

## New match

```
Pause menu → Matches (list) → START → New match? (summary of the match it closes) → START
  → session.start() (App)
  → startNewMatch() (view):
      closeScoredLap()              // lap fields = score of the match being closed, then
                                    // addSessionLap(); on success the lap fields are held 2 s
      finishMatchInHistory(leftLeaves) // finishMatch(score, teams), then the winner-stays rotation
      score = 0-0, undo records / Score Adjust cleared, clearExclusions()
      syncScoreToFit()              // session fields only while held
      _kickOffTimerMs = session timer  // game clock restarts at 00:00
      goalie timer restarted, start overlay
```

## FIT fields

- Session fields 0/1 (`left_team_score`, `right_team_score`): goals of all matches per side (with one match, its score: unchanged from the single-match app).
- Lap fields 2/3 (`match_left_team_score`, `match_right_team_score`): score of the match played in the lap, at the end of the lap; shown in the Garmin Connect laps table (`displayInActivityLaps`). A match in halves has several laps (periods, break, after full time): each one shows the running match score, and the match's last lap its final score. A correction made after a lap closed shows from the next lap on.
- Values are clamped to 254 (255 is the FIT "invalid" value of a uint8).

## Rules

- The SDK writes field data "at the next opportunity" and a later `setData()` replaces a value not yet written (`FitContributor.Field.setData`). So after `addSessionLap()` the lap fields keep the closed match's score for `LAP_FIELDS_HOLD_MS` (2 s): `syncScoreToFit()` only updates the session fields while `_lapFieldsHeldUntil` is set, the refresh tick releases the hold, and saving releases it at once (`releaseLapFields()`).
- Features that reset per match hook into `startNewMatch()`: exclusions (cleared with their pending end alerts) today; goal timeline and match timer when they land. Features that count across matches hook in there too: winner stays records the teams and rotates them in `finishMatchInHistory()` (see winner-stays).
- A user who never starts a new match must see the same screens (except the extra pause-menu row) and get one lap with the same session fields (several with the match timer's half-time, see match-timer-state-machine).
