---
name: Undo Window
description: 3-second undo of the last goal, exclusion or goalie reset by repeating the same press; UrbanFootballUndoModel records
type: standard
---

# Undo Window

A goal, an exclusion and a manual goalie reset can each be undone for 3 seconds by repeating the press that made them. While an action can be undone it is drawn in gray (`palette.scoreUndo`). Nothing changes when the undo is not used: no extra press, no extra screen.

## Rules

- Window: 3 s for every action (`SCORE_UNDO_WINDOW_MS`, `EXCLUSION_UNDO_WINDOW_MS`, `FOUL_UNDO_WINDOW_MS`, `GOALIE_RESET_UNDO_WINDOW_MS`)
- Opens only on a real change during the match (activity started and recording): a goal that raised the score (not clamped at 99), an exclusion that started (team not full), a manual goalie reset
- Side-locked: only that team's control (UP / DOWN, or a tap on that half) undoes a goal, an exclusion or a foul
- Goalie reset: the same control again (BACK short press, bottom tap, swipe right) undoes it instead of resetting again
- Two independent records: one for the latest goal, exclusion or foul (a new one replaces it), one for the latest goalie reset. A goal followed by a reset keeps both undoable
- After a goal, the other team's control is ignored until the window ends (unchanged behavior); after an exclusion or a foul, it scores as usual (and that goal makes the exclusion or foul final)
- Closed by: pause, Score Adjust Mode, the referee picker, new match, kick-off, save/discard; exclusions turned off in the settings close an exclusion record, the foul counter turned off a foul record
- Half-time break and full time (match timer): a reset or an exclusion there is recorded and undone like during play; the goalie timer and exclusion countdowns stay frozen until the next period, and the undo keeps them frozen
- Clock stoppage (START hold, match timer): same as the break, and stopping or restarting the clock closes no record. The match screen stays up, so the gray marks and "repeat the press" keep working, and a mistake noticed right after the whistle is still undoable. The restorations go through `getGoalieElapsedMs` / `setGoalieElapsedMs`, which read and write the stoppage's millisecond snapshot (`isMatchInPlay()` is false during a stoppage)
- Not undoable: Score Adjust decrements, new match (its FIT lap is already closed; its confirmation screen protects it), kick-off after the warm-up
- Monochrome builds draw no gray mark on the exclusion countdown, the latest foul pip or the goalie line (`UrbanFootballMatchPalette.showsUndoMarks()`): gray comes out black there, and the goalie line would cover the game line on Instinct. The vibration is the cue
- Undo feedback: the goal undo's short vibration (`vibrate(25, 60)`)
- Goal limit (see goal-limit): the goal still in its window does not count; the match ends only once the window has closed, whatever closes it (expiry, pause, exclusion picker, an exclusion replacing the record). The view reads that goal through `getUndoableGoalSide()` only, and `onUndoTimerTick()` checks the limit right after the expiry

## What an undo puts back

| Action | Restored |
|---|---|
| Goal | score −1, latest goal of that side removed from the timeline, FIT fields, and the goalie cycle if the goal restarted it (see goalie-timer-state-machine) |
| Exclusion | that exclusion removed by its identifier (`UrbanFootballExclusionModel.remove(id)`), which frees its place in the limit of 2; nothing if it already ended |
| Goalie reset | previous goalie cycle via its elapsed time (also when the match timer froze or released the goalie clock inside the window), both pre-alert flags; overtime follows from the countdown |
| Foul (foul counter) | `UNDO_TEAM_FOUL` record; `UrbanFootballFoulModel.undoLast(team)` takes that foul back from the period and lap it was counted in (a foul in the half-time break stays the ended period's) |

## Model

`UrbanFootballUndoModel` is pure data (no timers, drawing, haptics or input); every time is a `System.getTimer()` value passed in. The activity view owns it (`_undo`), records actions and applies the restorations; the delegate decides which control undoes what.

```monkeyc
// Team record: latest goal, exclusion or foul
_undo.recordGoal(isLeft, expiresAt);
_undo.setGoalGoalieCycle(offsetMs, armed, fired);   // right after, when the goal restarted the goalie timer
_undo.recordExclusion(isLeft, exclusionId, expiresAt);
_undo.recordTeamAction(UNDO_TEAM_FOUL, isLeft, expiresAt);
_undo.getTeamKind(nowMs);                           // UNDO_TEAM_NONE / GOAL / EXCLUSION / FOUL
_undo.isTeamAction(kind, isLeft, nowMs);
_undo.finishGoalUndo();

// Goalie reset record
_undo.recordGoalieReset(offsetMs, armed, fired, expiresAt);
_undo.isGoalieResetOpen(nowMs);
_undo.finishGoalieResetUndo(nowMs);

_undo.expire(nowMs);          // heartbeat and onUpdate
_undo.dropGoalieCycles();     // the goalie timer restarted for another reason
_undo.clear();
```

A null expiry keeps a record until it is replaced or cleared; nothing uses it today, but a later "undo from the pause menu" would not need another model.

## View and delegate

```monkeyc
// Delegate: adjustScore(isLeft, +1, ...)
if (_view.isExclusionUndoSide(isLeft)) { _view.undoLastExclusion(); return; }
if (_view.isFoulUndoSide(isLeft)) { _view.undoLastFoul(); return; }
if (_view.isScoreUndoWindowActive()) { if (_view.isScoreUndoSide(isLeft)) { _view.undoLastScoreIncrease(); } return; }

// Delegate: resetGoalieTimer() (BACK through handleBackCommand, bottom tap)
if (_view.isGoalieResetUndoActive()) { _view.undoGoalieReset(); return; }
```

- One timer (`_undoTimer`) repaints at the next expiry of either record (`scheduleUndoTimer()`); `onUpdate()` and the 1 s heartbeat also call `maybeExpireUndoRecords()` (see timer-state-expiration)
- The gray countdown is located with `UrbanFootballExclusionModel.getListIndex(id, nowMs)`; the exclusion renderer then draws that one piece of the line in the undo color, from the same left edge, so nothing moves
