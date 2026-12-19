---
name: Activity Session Lifecycle
description: Session persists across settings trips; first-start vs resume have distinct behaviors
type: standard
---

# Activity Session Lifecycle

The recording session intentionally stays alive during settings navigation so GPS and recording continue uninterrupted. First start and resume are distinct paths.

## Session states

```
App launch → No session (session = null, activityStarted = false)
  └─ Press START → Create session + start recording (activityStarted = true)
       ├─ Press START again → Pause (isRecording = false, session stays alive)
       ├─ Navigate to settings → Session persists (view cached)
       ├─ Resume from pause → session.start() (no markActivityStarted)
       ├─ New match (pause menu → Matches → confirm) → session.start() + startNewMatch()
       ├─ Save → session.stop() + session.save() + exit
       └─ Discard → session.stop() + session.discard() + exit
```

## First-start vs resume

```monkeyc
var firstStart = !_view.activityStarted;
_view.session.start();
_view.isRecording = true;

if (firstStart) {
    _view.markActivityStarted();   // One-time init: set flag, clear undo state
    playStartFeedback();
} else {
    _view.resumeGoalieTimer();     // Reconstruct clock reference
    _view.triggerStartAnimation(); // Show overlay on resume too
    playStartFeedback();
}
```

## Rules

- Session is created once per game, reused across pause/resume cycles
- `activityStarted` flag is set once (first start) and never reset until save/discard
- GPS mode is re-applied at session creation to ensure correct state
- The session is attached with `_view.setRecordingSession()`, which also creates the FIT score fields (`UrbanFootballFitContributor`) before the first `start()`
- Every score change (increment, undo, Score Adjust decrement) calls `syncScoreToFit()` so the FIT fields always match the screen: lap fields = score of the match being played, session fields = that score plus the finished matches' goals
- FIT laps only go through `_view.addSessionLap()` (returns false without a session, while paused, or if `addLap()` throws); a new match calls it after the session has resumed
- "New match" keeps the session and `activityStarted`: it closes the match's lap, records its score in `matchHistory`, and restarts score, game clock (`_kickOffTimerMs`) and goalie timer (see match-history-model)
- View caching preserves scores, timers, and session across settings trips
- Save/discard fully resets state through `clearRecordingSession()`: session = null, FIT contributor = null, isRecording = false, activityStarted = false, match history cleared, game clock offset = 0
