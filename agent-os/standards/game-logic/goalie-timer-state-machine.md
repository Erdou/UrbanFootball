---
name: Goalie Timer State Machine
description: Clock-reference-based countdown timer that survives app suspend/resume
type: standard
---

# Goalie Timer State Machine

The goalie timer uses absolute clock references (`System.getTimer()`) instead of accumulated elapsed time. This ensures the timer stays accurate even if the app is suspended and resumed by the OS.

## Three states

| State | Condition | `getGoalieRemainingSeconds()` returns |
|-------|-----------|--------------------------------------|
| Pre-activity | `!activityStarted` | Full duration (static) |
| Running | `isRecording` | Live countdown from clock |
| Paused | `!isRecording && _goaliePausedRemainingSeconds != null` | Frozen snapshot |

## Pause/Resume semantics

```monkeyc
// Pause: snapshot remaining time from clock
function pauseGoalieTimer() {
    _goaliePausedRemainingSeconds = computeGoalieRemainingFromClock(System.getTimer());
    _lastGoalieAlertAt = null;  // Clear pending alert
}

// Resume: recalculate clock reference from snapshot
function resumeGoalieTimer() {
    var elapsed = goalieTimerDurationSeconds - _goaliePausedRemainingSeconds;
    goalieTimerStart = System.getTimer() - (elapsed * 1000);
    _goaliePausedRemainingSeconds = null;
}

// Reset: restart from full duration
function resetGoalieTimer() {
    goalieTimerStart = System.getTimer();
    _goaliePausedRemainingSeconds = null;
    _lastGoalieAlertAt = null;
}
```

## Key rule

- `goalieTimerStart` is the single source of truth for running state
- `_goaliePausedRemainingSeconds` is only a snapshot used during pause
- On resume, reconstruct `goalieTimerStart` from the snapshot, don't use the snapshot as a new countdown base
- Clear alert state (`_lastGoalieAlertAt`) on pause, resume, and reset
- With the match timer, the goalie clock also freezes during the half-time break, a clock stoppage and after full time, at the exact instant (`freezeGoalieTimerAt` / `releaseGoalieTimerAt`, see match-timer-state-machine)
- Re-arm the pre-alert (`rearmGoaliePreAlert()`) wherever the goalie countdown restarts (activity start, reset, conceded-goal reset, new match), not on pause or resume (see goalie-pre-alert)
- Every restart goes through `restartGoalieCycle()`; callers then say what the undo records keep (see below and score-undo-window)

## Undoing a goalie cycle

A cycle that a reset replaced is kept as its **elapsed time** when the new one started (`getGoalieElapsedMs(now)` just before `restartGoalieCycle()`), with its two pre-alert flags. `restoreGoalieCycle(offsetMs, armed, fired)` adds it to whatever the new cycle has run since (`setGoalieElapsedMs(now, getGoalieElapsedMs(now) + offsetMs)`), so the old countdown goes on with the time since the reset, overtime and pulses included. It works on the running clock as on a snapshot: an activity pause, the half-time break or full time (match timer freeze, `_goalieFrozenElapsedMs` keeps its millisecond phase), and a period that ends or starts inside the 3-second window.

The elapsed time is only valid while the cycle that replaced it is still the current one: every other restart must drop it (`_undo.dropGoalieCycles()` on reconfiguration; new match and kick-off clear every undo record).

## Manual reset undo

```monkeyc
// View: BACK, bottom tap or swipe right while recording (match, half-time break, full time)
function resetGoalieTimer() {
    var now = System.getTimer();
    var elapsedBefore = getGoalieElapsedMs(now);
    var armed = _goaliePreAlertArmed;
    var fired = _goaliePreAlertFired;
    restartGoalieCycle();
    if (activityStarted && isRecording) {
        _undo.recordGoalieReset(elapsedBefore, armed, fired, now + GOALIE_RESET_UNDO_WINDOW_MS);
    } else {
        _undo.dropGoalieCycles();
    }
}

// Delegate: the same control within 3 s undoes it instead of resetting again
if (_view.isGoalieResetUndoActive()) {
    _view.undoGoalieReset();  // restoreGoalieCycle(...) + _undo.finishGoalieResetUndo(now)
}
```

- While the reset can be undone, the goalie line is drawn in `palette.scoreUndo` (not on monochrome builds)
- Pausing closes it (`pauseGoalieTimer()`), like the goal undo

## Reset on conceded goal (optional)

The `goalieResetOnConcede` app setting says which score is the wearer's team (off by default). The App decides (`doesGoalResetGoalieTimer(scorerIsLeft)`): only a goal for the other side counts.

```monkeyc
// Delegate, after a successful increment that opened the undo window
_view.startScoreUndoWindow(isLeft);
maybeResetGoalieTimerOnGoal(isLeft);  // -> _view.resetGoalieTimerForConcededGoal()

// View: same restart as the manual reset (pre-alert re-armed), plus the replaced cycle for the goal undo
function resetGoalieTimerForConcededGoal() {
    var elapsedBeforeGoal = getGoalieElapsedMs(System.getTimer());
    var armed = _goaliePreAlertArmed;
    var fired = _goaliePreAlertFired;
    restartGoalieCycle();
    _undo.clearGoalieReset();  // an earlier manual reset no longer points at the cycle in progress
    _undo.setGoalGoalieCycle(elapsedBeforeGoal, armed, fired);
}

// Undo (restoreGoalieCycle): the new cycle's elapsed time plus the old one's, applied to whatever
// state the clock is in now
setGoalieElapsedMs(now, getGoalieElapsedMs(now) + offsetMs);
```

- The automatic restart goes through `restartGoalieCycle()` so it is a new goalie cycle like a manual reset (overtime pulse stops)
- The goal's cycle lives exactly as long as the goal's undo record; undoing that goal restores the elapsed time of the previous cycle and both pre-alert flags, so a warning already played is not repeated and a warning still due is not lost
- The cycle is an elapsed time, not a clock reference, because the match timer can freeze or release the goalie clock inside the 3-second window. `getGoalieElapsedMs` / `setGoalieElapsedMs` read and write either the running clock or the frozen snapshot (`_goalieFrozenElapsedMs` with its millisecond phase), never switching between them: a goal in the half-time break or after full time leaves the goalie frozen at the full duration and its undo puts the frozen value back; a goal just before half-time undone in the break restores the half-time value, which the second half resumes from
- A manual reset takes the goal's cycle away (the goal undo then keeps the new countdown) and holds it: undoing that reset gives it back to the goal while the goal can still be undone; undoing the goal first chains the two elapsed times, so undoing the reset afterwards goes back to the cycle from before the goal
- A goalie reconfiguration or a new match drops it
- Score Adjust Mode decrements never touch the goalie timer
- No effect when the goalie timer is disabled
