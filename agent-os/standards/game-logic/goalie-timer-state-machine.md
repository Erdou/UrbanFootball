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

## Reset on conceded goal (optional)

The `goalieResetOnConcede` app setting says which score is the wearer's team (off by default). The App decides (`doesGoalResetGoalieTimer(scorerIsLeft)`): only a goal for the other side counts.

```monkeyc
// Delegate, after a successful increment that opened the undo window
_view.startScoreUndoWindow(isLeft);
maybeResetGoalieTimerOnGoal(isLeft);  // -> _view.resetGoalieTimerForConcededGoal()

// View: same restart as the manual reset (pre-alert re-armed), plus a snapshot of the goalie cycle
function resetGoalieTimerForConcededGoal() {
    var elapsedBeforeGoal = getGoalieElapsedMs(System.getTimer());
    var preAlertArmedBeforeGoal = _goaliePreAlertArmed;
    var preAlertFiredBeforeGoal = _goaliePreAlertFired;
    resetGoalieTimer();
    _scoreUndoGoalieElapsedMs = elapsedBeforeGoal;
    _scoreUndoGoaliePreAlertArmed = preAlertArmedBeforeGoal;
    _scoreUndoGoaliePreAlertFired = preAlertFiredBeforeGoal;
}

// Undo: the new cycle's elapsed time plus the old one's, applied to whatever state the clock is in now
setGoalieElapsedMs(now, getGoalieElapsedMs(now) + _scoreUndoGoalieElapsedMs);
```

- The automatic restart goes through `resetGoalieTimer()` so it is a new goalie cycle like a manual reset (overtime pulse stops)
- The snapshot lives exactly as long as the score undo window; undoing that goal restores the elapsed time of the previous cycle and both pre-alert flags, so a warning already played is not repeated and a warning still due is not lost
- The snapshot is an elapsed time, not a clock reference, because the match timer can freeze or release the goalie clock inside the 3-second window. `getGoalieElapsedMs` / `setGoalieElapsedMs` read and write either the running clock or the frozen snapshot (`_goalieFrozenElapsedMs` with its millisecond phase), never switching between them: a goal in the half-time break or after full time leaves the goalie frozen at the full duration and its undo puts the frozen value back; a goal just before half-time undone in the break restores the half-time value, which the second half resumes from
- A manual reset, a goalie reconfiguration or a new match drops the snapshot: the undo then keeps the new countdown
- Score Adjust Mode decrements never touch the goalie timer
- No effect when the goalie timer is disabled
