# One Lap per Period — Shaping Notes

## Scope

Internal idea (Trello "Un lap par période"), not a user request: with the match timer in halves, close
a FIT lap at each period end so Garmin Connect shows heart rate and distance per period. Reuses the
lap mechanics of the warm-up (#6), New match (#14) and the lap score fields (#8). Nothing changes on
the watch screen.

## Decisions

- **Split: one lap per period, one per break, one after full time.** A 2-period match records
  [warm-up] | period 1 | break | period 2 | after the match (until Save or New match). Counting the
  break in period 2, or the post-match time in the last period, would dilute that period's heart
  rate and distance, the card's whole point. The break and the time after full time are laps of
  their own, like the warm-up; between two matches of one activity, the after-match lap is the rest
  between them. Saving right after full time leaves a lap of a few seconds (a FIT lap cannot be
  removed).
- **Only with half-time.** A match in one period, or without the match timer, records the same laps
  as master (no full-time lap either). No setting: the match timer is off by default and
  unreleased, and a setting would cost a setup question or a Garmin Connect setting that a
  sideloaded app never receives.
- **Score per lap: the match score at the end of the lap** (what `syncScoreToFit()` already writes),
  not the goals of the period. It matches the existing laps (warm-up 0-0, a match lap = its final
  score), keeps the match's last lap equal to its final score and leaves the session fields
  unchanged. A goal in the break counts in the break lap (its minute stays the last of the period,
  as in the goal timeline). A correction after a lap closed (undo 1-3 s after the whistle, Score
  Adjust later) shows from the next lap on; per-period goals would make such a lap negative, which a
  uint8 cannot hold, and the laps would no longer add up.
- **Timing: the refresh tick.** The hooks run on the tick that sees the transition, up to 1 s after
  the exact end; `addSessionLap()` marks "now". The overflow carried by the match timer keeps the
  delay from adding up, and FIT timestamps have a 1 s resolution. No dedicated Timer (their number
  is limited per device).
- **One lap per batch.** `requestPeriodLap()` only flags; `dispatchMatchEvents()` closes one lap after
  the hooks. A period end and the next kick-off on the same tick (0-minute break, possible in the
  model only) record no empty break lap.
- **Pause.** The match clock pauses with the activity, so no period ends while paused. A transition
  due inside the last refresh interval is settled by `pauseMatchTimer()`, now called before
  `session.stop()`, so its lap closes on the running session. This also fixes a latent goalie bug: a
  break ending in that interval released the goalie clock after `pauseGoalieTimer()` had run, so
  it kept counting while paused.
- **New match** closes the lap in progress (part of a period, the break or the after-match time) with
  the finished match's score, as before; the next match records its own period laps.
- **One helper.** `closeScoredLap()` (write the score, `addSessionLap()`, hold the lap fields 2 s) is
  shared by the warm-up kick-off, New match and the period laps.

## Owner's decision (20/12/2026)

After testing on his fēnix 7 Pro, the owner kept the three defaults: a lap after full time, the
running score in each lap, and nothing extra without half-time.

Alternatives set aside:
- No lap at full time: the last period would run until Save.
- A lap at full time even without half-time (separates the post-match time of a one-period match).
- Goals of the period in each lap instead of the running score.

## Verification

- Simulator: FIT decoding of saved activities with short test periods (see the PR).
- Owner, fēnix 7 Pro with a 4-minute match: warm-up, first half, break and second half laps as
  expected. In the Garmin Connect mobile app, the laps ("Circuits") tab lists time, distance and
  average speed by default: the lap score fields are in the FIT file but not among those columns.
  Not checked: the web laps table, and what a total row would do with the lap score fields.

## Standards Applied

- game-logic/match-timer-state-machine — laps from the period hooks, one per batch
- game-logic/activity-session-lifecycle — `addSessionLap()` through `closeScoredLap()`, pause order
- game-logic/match-history-model — lap fields hold the match score at the end of each lap
