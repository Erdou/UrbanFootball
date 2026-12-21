---
name: Match Timer State Machine
description: Period-based match clock with explicit phases, ordered events and clock stoppages; per-period features hook into the view's match handlers
type: standard
---

# Match Timer State Machine

`UrbanFootballMatchTimer` models the match: which period is played, whether play is on, in a break or over, and how much time is left. It is pure state (no drawing, haptics or navigation) and is independent of the goalie timer and of the activity timer. The activity view owns one instance and reacts to its events.

## Phases

```
PRE_MATCH ──kickOff()──> PLAYING (period 1) ──period over──> BREAK ──break over──> PLAYING (period 2) ... ──last period over──> FINISHED
```

- `UrbanFootballMatch.PHASE_*` and `UrbanFootballMatch.EVENT_*` constants live in a module (class constants cannot be read through the class name).
- Count-up mode (`periodCount == 0`, the default): `kickOff()` still moves to `PLAYING` period 1, but `update()` never ends it and `getRemainingSeconds()` returns `null`. The view keeps the activity-based count-up game time.
- Break of 0 minutes: the next period starts straight after the previous one (no `BREAK` phase).
- `FINISHED`: the clock no longer drives anything; the activity keeps recording until the user saves or discards.
- Early end (goal limit, see goal-limit): `finishEarly(now)` goes to `FINISHED` from `PLAYING` or `BREAK`, in count-up mode too. It runs `update(now)` first, so a period that ran out at the same moment ends on time. `reopen(now)` takes such an end back to the phase, period, elapsed time and pre-alert state it stopped at (the time spent over is not counted). `getEndReason()` is `END_REASON_TIME`, `END_REASON_GOAL_LIMIT` or `END_REASON_NONE`; only a goal-limit end can be reopened.

## Clock model

Same principle as the goalie timer: absolute `System.getTimer()` references, never accumulated ticks.

```monkeyc
var _phaseElapsedMs = 0;   // time spent in the phase before _runningSince
var _runningSince = null;  // null while stopped

function getPhaseElapsedMs(nowMs) {
    if (_runningSince == null) { return _phaseElapsedMs; }
    return _phaseElapsedMs + (nowMs - _runningSince);
}
```

- `pause(now)` folds the running time into `_phaseElapsedMs`; `resume(now)` sets `_runningSince`.
- Two independent reasons hold the clock: the activity pause (`pause` / `resume`, `_activityPaused`) and a stoppage (`stopClock` / `restartClock`, `_stopped`). It runs only when neither holds it, so resuming the activity during a stoppage keeps the clock stopped.
- A transition carries the overflow into the next phase (`elapsed - duration`), so a late tick never shifts the rest of the match.
- `update(now)` loops until no transition is due, so one call may cross several phases.

## Stoppage

The referee stops the match clock while the activity keeps recording (injury, lost ball, discussion).

```monkeyc
function canStopClock(now)   // period mode, PLAYING, not stopped, period end not yet due
function stopClock(now)      // false when canStopClock(now) is false; folds the running time
function restartClock(now)   // false when no stoppage; runs again unless the activity is paused
function isClockStopped()
function getStoppageMs(now)  // total stoppage time of the match, counted while the activity records
```

- Only during a period: never in `PRE_MATCH`, `BREAK`, `FINISHED`, or in count-up mode (the count-up game time is the activity timer). A period whose end is due but not yet processed cannot be stopped: the view calls `update()` and dispatches first.
- The clock holds its exact value (milliseconds folded, no tick involved); a period cannot end during a stoppage, so no transition or event happens while stopped.
- `getStoppageMs` excludes activity pauses (`_stoppageSince` is folded on `pause`, set again on `resume`); `reset()` clears the stoppage and its total.
- Stopping or restarting the clock closes no undo record (see score-undo-window), and no FIT lap: `stopMatchClock()` dispatches only a transition already due, and the period lap closes when the period really ends, so its lap time is the period plus its stoppages.
- A stoppage is not an event: the view's command methods `stopMatchClock()` / `restartMatchClock()` call the hooks `onMatchClockStopped(now)` / `onMatchClockRestarted(now)` with the instant of the command.

## Events

`kickOff()` and `update()` return the transitions that happened, in order, as `[eventType, periodIndex]` pairs. The timer never calls back into views (no reference cycle).

| Event | When |
|---|---|
| `EVENT_PERIOD_START` | Kick-off (period 1) and every later period start |
| `EVENT_PRE_ALERT` | Once per period, `preAlert` before its end (skipped if the warning is not shorter than the period) |
| `EVENT_PERIOD_END` | Every period end, including the last one |
| `EVENT_MATCH_END` | Right after the last `EVENT_PERIOD_END`, or after `finishEarly()` (preceded by `EVENT_PERIOD_END` when a period was being played) |
| `EVENT_MATCH_REOPEN` | `reopen()`: a goal-limit end taken back |

The view's `dispatchMatchEvents()` maps them to hooks:

```monkeyc
function onMatchPeriodStarted(periodIndex) {}            // period 1 at kick-off, then each restart
function onMatchPreAlert(periodIndex) {}
function onMatchPeriodEnded(periodIndex, isFinalPeriod) {}
function onMatchFinished() {}                            // full time, on the clock or at the goal limit
function onMatchReopened(periodIndex) {}                 // goal-limit end taken back
```

`isFinalPeriod` is true for the last period and for the period an early end stopped (an `EVENT_MATCH_END` follows it in the batch). Read `getMatchEndReason()` in `onMatchFinished()` to tell the two ends apart; everything else (alert, frozen goalie timer and exclusions, `Full time` line) is the same.

Features that act per period (laps, foul counters, side switch, end-of-match summary) add their code to these hooks rather than polling the phase.

Period laps: `onMatchPeriodEnded` (every period, the last one included) and `onMatchPeriodStarted` for periods after the first call `requestPeriodLap()`, which only flags a lap when the match has more than one period. `dispatchMatchEvents()` closes at most one lap per batch, after the hooks (`closeScoredLap()`), so a period end and the next kick-off on the same tick (0-minute break) never leave an empty break lap. The lap closes on the tick that sees the transition, up to one refresh (1 s) after the exact end; the overflow carried into the next phase keeps that delay from adding up.

The foul counter does: `onMatchPeriodStarted(periodIndex)` calls `UrbanFootballFoulModel.startPeriod(periodIndex)`, which clears the counts for periods after the first. Fouls counted during the break or after full time therefore still belong to the period that ended. Without periods (count-up or a single period) the counts cover the whole match. Since every period has its own lap, the lap foul fields hold the fouls counted during each period and each break; a foul counted during the break is shown with the first period's fouls but recorded in the break's lap.

A half-time side switch changes `getTeamOnSide()` in the view, the only side ↔ team mapping (team colors follow it), from `onMatchPeriodStarted(periodIndex)` for the period that starts, and moves the scores with it.

## Integration points

| Activity event | Call |
|---|---|
| First START (`markActivityStarted`) | `kickOffMatch()` |
| Pause (START while recording) | `pauseMatchTimer()`: flushes due transitions, then stops the clock; called before `session.stop()` so a lap due at that moment closes on the running session, and before `pauseGoalieTimer()` |
| Resume (pause menu or START) | `resumeMatchTimer()` |
| Save / discard | `resetMatchTimer()` |
| New match (pause menu, same activity) | `restartMatchTimer()`: reset, latest format, kick-off |
| Every refresh tick (1 s) | `update()` + dispatch, then one match alert pulse |
| START hold during a period (see ui/input-state-machine) | `stopMatchClock()` / `restartMatchClock()`: `update()` + dispatch, then stop or restart at the same `now` |
| New match, save, discard | `reset()` ends a stoppage |
| Settings / main view opened | `configureMatchTimer(periodCount, matchMinutes, break, warning)`: ignored after kick-off |

## Haptics

Match alerts are runs of single pulses, one per refresh tick (some Forerunners ignore vibration patterns). While a match pulse plays on a tick, the goalie overtime pulse is skipped for that tick. Hooks call `requestMatchAlert(level)`; when several transitions land in one batch (a 0-minute break ends a period and starts the next), only the highest level plays: full time > period end > period start > pre-alert.

| Alert | Pulses |
|---|---|
| Pre-alert | 2 × 300 ms |
| Period end (not last) | 3 × 600 ms |
| Next period starts | 1 × 800 ms |
| Full time | 5 × 600 ms |

The stoppage cues are played by the delegate when the command succeeds, outside the match alert queue: one 500 ms buzz when the clock stops, one 250 ms buzz when it restarts, the double short refusal buzz when a hold comes too late (the period ended while START was held).

## Rules

- The format is chosen on the watch during setup (Match Timer → Match Duration → Half-time → Break Duration, before the goalie question; views and delegates subclass the goalie screens). Half-time maps to 2 equal periods, no half-time to 1; the total duration is split in seconds (45 min → 2 × 22:30). The break (1–30 min) defaults to match / 6 (nearest minute, at least 1) and follows later changes of the duration until the user confirms a different value. The warning and the duration screen's starting value come from Garmin Connect settings (`readNumberSetting` with clamping).
- Temporary exclusions run only while the match is in play: `shouldExclusionClockRun()` also requires `isMatchInPlay()` (false during `BREAK`, a stoppage and `FINISHED`). The tick dispatches match events before syncing the exclusion clock; a stoppage syncs it at the instant of the command (`syncExclusionClockAt(now)`).
- The goalie timer follows the same rule: `isGoalieClockRunning()` = recording and in play. `onMatchPeriodEnded` snapshots it (`freezeGoalieTimerForMatch`), `onMatchPeriodStarted` for periods after the first resumes it; pause/resume/reset while frozen keep the snapshot (a reset, manual or on a conceded goal, sets it to the full duration). Freeze and release use the exact end and kick-off of the period (`getMatchPhaseStartedAt(now)` = `now - getPhaseElapsedMs(now)`), not the refresh tick that notices them up to a second later: the goalie runs exactly as long as the match clock, keeps its millisecond phase across the break, and a whole-second snapshot (goalie reset during the break) never puts its second boundaries on the ticks. If a whole break goes by between two refreshes, nothing is frozen. A stoppage freezes and releases it at the instant of the command (`freezeGoalieTimerAt(now)` / `releaseGoalieTimerAt(now)`, shared with the period end and kick-off); a goalie reset during the stoppage leaves the full duration, which starts when the clock restarts. Early warning and overtime pulses only run while it runs. The conceded-goal undo works on elapsed time so it crosses a freeze or a release (see goalie-timer-state-machine).
- The match duration screen moves by 1 minute up to 10, then by 5 up to 120; the break screen stays 1–30 by 1 minute. The App passes everything to the view through `configureMatchTimer`; the format is frozen at kick-off.
- The model still supports up to 4 periods; only 1 or 2 are offered on screen.
- Goal minutes (goal timeline) use `getPlayedMs(now)` in period mode: periods already played plus the current one, breaks and stoppages excluded, capped 1 ms before the end of the period during a break or after full time, and frozen at the time of an early end. A goal entered during a stoppage takes the time at which the clock stopped. In count-up mode the view keeps the game time of a goal-limit end (`_countUpEndGameTimeMs`); `getPlayedGameTimeMs()` gives the frozen value in both modes.
- The `Full time` line replaces the game time whenever the match is over, count-up mode included (`showsMatchLine()`), on the bright and always-on screens.
- The end-of-match summary uses `getPlayedDurationMs(now)`: the same time played, stoppages excluded, but a period already over counts in full (a finished 2 × 45 reads 90:00). Opened during a stoppage, it shows the time at which the clock stopped. After a goal-limit end it is the time really played (the period stopped at the time of the end, a break counted as its period over); in count-up mode the summary takes the game time of the end.
- Pausing the activity pauses the match clock in every phase, so a period or break cannot end while the pause menu is open. A stoppage survives an activity pause and resume.
- Display: during a stoppage `formatMatchLine` uses the "Stopped" label with the frozen time; the match screen draws that line on a band (`palette.clockStoppedFill` / `clockStoppedText`: orange and black, inverted text colors on monochrome), the always-on screen in red. A prompt in its place (exclusion picker, Score Adjust reminder) is drawn as usual.
- Keep the timer free of UI, haptics and session calls; put reactions in the view hooks.
