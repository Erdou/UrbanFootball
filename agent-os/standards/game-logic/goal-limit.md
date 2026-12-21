---
name: Goal Limit
description: First to N goals ends the match like full time, once the goal cannot be undone; a correction under N takes it back
type: standard
---

# Goal Limit

"First to N goals": the match ends as soon as a team has N goals, or at full time with the match timer, whichever comes first. Off by default (N = 0). With the limit off, every new path is inert and the app is identical to the version without it.

## Ownership

- `UrbanFootballGoalLimitModel` holds N and every rule about when it counts. It is pure (no timers, drawing, haptics, input) and decides only: `shouldEnd(...)`, `shouldReopen(...)`.
- `UrbanFootballMatchTimer` applies the decision: `finishEarly(now)` and `reopen(now)` (see match-timer-state-machine). The end reason (`END_REASON_TIME` / `END_REASON_GOAL_LIMIT`) lives there.
- The activity view owns one model, reads the score and the undo state, and calls the timer. The delegates are not involved: no input path knows about the limit.
- The App reads the `goalLimit` property (0–20, Garmin Connect) and pushes it with `configureGoalLimit()`; the goal limit screen (pause menu → Settings → Goal limit, color watches; `SETTINGS_ROW_GOAL_LIMIT`) writes the same property (`Application.Properties.setValue`), so the value is kept between sessions. It applies to the match being played at once. Monochrome builds leave the screen out: their Settings row opens the goalie timer directly, and the limit is set in Garmin Connect.

## When the match ends

```
shouldEnd(phase, left, right, undoableGoalSide, isCorrectingScore):
    phase is PLAYING or BREAK                      // not before kick-off, not after the end
    and not isCorrectingScore                      // Score Adjust Mode open
    and max(left - undoable(left), right - undoable(right)) >= N
```

- The goal still in its 3-second undo window does not count (`getUndoableGoalSide()`, the only place the view reads it). The goal counts as soon as the window closes, whatever closes it: expiry, pause, exclusion picker.
- Checked on every refresh tick (after the timer's own transitions), and in the undo-window and Score Adjust Mode expiry callbacks so the end lands on the moment the goal becomes final.
- The end goes through the usual hooks: `onMatchPeriodEnded(period, true)` freezes the goalie timer at that instant (when a period was being played), `onMatchFinished()` plays the full-time alert; `syncExclusionClock()` stops the exclusions. The activity keeps recording and scores stay editable.
- Reached during the half-time break: the match ends there, without a second half.
- Time running out inside the undo window: `finishEarly()` applies the due transition first, so the match ends on time.
- Count-up mode: the match line (`Full time`) replaces the game time once the match is over; later goals are stamped with the game time of the end.

## When the match starts again

```
shouldReopen(endReason, left, right):
    endReason == END_REASON_GOAL_LIMIT and (N == 0 or (left < N and right < N))
```

- Asked after a score goes down (Score Adjust Mode, or an undo) and after N changes (`configureGoalLimit()`): N raised above the score or turned off takes a goal-limit end back, like a score correction. Lowering N to the current score or below ends the match at the next check.
- `reopen()` puts the timer back in the period or break where it stopped; `onMatchReopened()` releases the goalie timer from its snapshot starting now (`resumeGoalieTimerAfterReopen()`), the exclusions run again, and the period-start pulse plays. The time spent over is not counted by the match timer or the goalie timer. Without the match timer, the game time is the time since kick-off and keeps counting.
- A match that ended on time never starts again.

## Rules

- A new match (`startNewMatch()`) restarts the timer, which clears the end and its reason; the limit stays as set.
- Features that react to the end of a match use `onMatchFinished()` and `getMatchEndReason()`, never the limit itself. Winner-stays rotation happens at New match from the score, whatever ended the match (see winner-stays).
- Clock stoppage (#24): a goal-limit end during a stoppage ends it (`finishEarly()` folds its time and clears it; the goalie timer keeps the snapshot taken at the stoppage, `freezeGoalieTimerForMatch()` does not take another). After the end the clock follows the activity only; `reopen()` runs it unless the activity is paused and never restores the stoppage.
- Period laps (#22): the end closes the period lap through `onMatchPeriodEnded`, or the break lap through `onMatchFinished()` (which calls `requestPeriodLap()`; one lap per batch). An end while the activity is paused leaves `_periodLapPending`, closed by `resumeMatchTimer()` (same timer time). `onMatchReopened()` adds no lap and drops a pending one: the period goes on in the lap opened at the end.
- End-of-match summary (`buildMatchSummary()`): after a goal-limit end, `getPlayedDurationMs()` stops at the time of the end (a period cut short counts only what was played) and the count-up time is the game time of the end; the summary lists the periods reached only, so a match ended in the first half shows one half row.
- The pre-start screen shows `Goal limit: N` while the limit is on (a value kept from an earlier session must not end a match by surprise). Nothing shows it during the match.
- Pre-start layout: the line follows the match line. When the icon has reached the top of the screen and the lines would still run into the clock or the bottom edge (Instinct, 166–176 px, with the time of day), the title is left out and the lines move up into its place. Without the goal limit line the pre-start layout is exactly the previous one.
- Values: 0 (No) and 1 to `UrbanFootballGoalLimit.MAX_GOALS` (20), by steps of 1, shown without a unit so no plural form is needed.
