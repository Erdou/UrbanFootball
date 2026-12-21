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
  ├─ Short-press BACK / swipe right (pre-start, isPreStart()) → back to the setup questions; nothing to undo
  ├─ "Warm-up?" answered Yes: Press START → Create session + start recording (warm-up, activityStarted = false)
  │    ├─ Press START → Pause / resume / save / discard as below (still in warm-up)
  │    └─ Short-press BACK → kickOff(): addSessionLap() + game clock from 00:00 (activityStarted = true)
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

## Warm-up and laps

- `activityStarted` means "match kicked off". During the warm-up it stays `false`, so scoring, the goalie timer, the game clock and exclusions (`canStartExclusionCommand()`, `shouldExclusionClockRun()`) stay idle with no extra guard; `kickOff()` also clears exclusions and the goal timeline so the match starts clean (goal minutes count from kick-off, like the game clock); `isWarmUpActive()` tells the warm-up apart from the pre-start screen.
- The game clock is the session timer minus `_kickOffTimerMs`, set at kick-off after the warm-up and again at each new match (0 for a first match without warm-up).
- The warm-up is not a match: it never enters `matchHistory`, `canStartNewMatch()` is false until kick-off, and its lap closes with 0-0 in the lap score fields (held like a finished match's lap).
- `UrbanFootballActivityView.addSessionLap()` is the only place that calls `session.addLap()`. It returns `false` (no lap) without a session or while paused. Any feature that splits the recording (kick-off, periods, several matches) goes through it, by way of `closeScoredLap()`: write the score into the lap fields, close the lap, hold the lap fields for `LAP_FIELDS_HOLD_MS`.
- Period laps: with the match timer in halves (`getPeriodCount() > 1`), the end of each period and of the break closes a lap (see match-timer-state-machine), and full time closes the last period's lap, so the time until Save or New match is its own lap. Without half-time or without the match timer, no extra lap.

## Rules

- Session is created once per game, reused across pause/resume cycles
- `activityStarted` flag is set once (first start) and never reset until save/discard
- GPS mode is re-applied at session creation to ensure correct state
- The session is attached with `_view.setRecordingSession()`, which also creates the FIT score fields (`UrbanFootballFitContributor`) before the first `start()`
- Every score change (increment, undo, Score Adjust decrement) calls `syncScoreToFit()` so the FIT fields always match the screen: lap fields = score of the match being played (so a closed lap holds the match score at its end), session fields = that score plus the finished matches' goals
- FIT laps only go through `_view.addSessionLap()` (returns false without a session, while paused, or if `addLap()` throws); a new match calls it after the session has resumed
- Pausing settles the match timer (`pauseMatchTimer()`, which dispatches transitions already due) before `session.stop()`, so a period lap that falls in the last refresh interval closes on the running session; the goalie timer is paused after it, in the phase that follows
- "New match" keeps the session and `activityStarted`: it closes the match's lap, records its score in `matchHistory`, and restarts score, game clock (`_kickOffTimerMs`) and goalie timer (see match-history-model)
- View caching preserves scores, timers, and session across settings trips
- Save/discard fully resets state through `clearRecordingSession()`: session = null, FIT contributor = null, isRecording = false, activityStarted = false, match history cleared, game clock offset = 0, warm-up cleared (`clearWarmUp()`)
