---
name: Score Undo Window
description: 3-second temporal undo after score increment, team-locked to prevent wrong-team undo
type: standard
---

# Score Undo Window

After a score increment, a 3-second undo window opens for that team only. Re-tapping the side showing that team's (grayed) score undoes the increment. Team-locking prevents accidentally undoing the wrong team's score. The window stores the team (`true` = team A, see ui/team-colors "Teams and sides"); buttons and taps name a side and go through `isTeamAOnSide()` first, and drawing grays the team's score on its current side.

## Rules

- Window opens only on increment (delta > 0), not on decrement
- Only the scoring team can be undone; while the window is open, the other side does nothing
- If score was clamped (at 0 or 99 boundary), no window opens
- Window auto-expires after 3 seconds
- Entering score adjust mode clears any active undo window
- Undoing a goal that restarted the goalie timer (reset on conceded goal) also restores the previous goalie countdown

## Flow

```
Tap left → scoreA++ → undo window opens (left, 3s)
  ├─ Re-tap left within 3s → scoreA-- (undo) → window closes
  ├─ Tap right within 3s → scoreB++ → new undo window (right, 3s)
  └─ 3s expires → window closes, next left tap increments again
```

## Implementation

```monkeyc
const SCORE_UNDO_WINDOW_MS = 3000;
var _scoreUndoTeamA = null;  // true=team A, false=team B
var _scoreUndoExpiresAt = null;

// isTeamA comes from _view.isTeamAOnSide(side of the button or tap).
function adjustScore(isTeamA, delta, withVibration) {
    if (isScoreUndoWindowActive() && isTeamA == _scoreUndoTeamA && delta > 0) {
        // Undo: decrement instead of increment
        applyScoreDelta(isTeamA, -1);
        clearScoreUndoWindow();
        return;
    }
    applyScoreDelta(isTeamA, delta);
    if (updatedScore != previousScore && delta > 0) {
        startScoreUndoWindow(isTeamA);
    }
}
```
