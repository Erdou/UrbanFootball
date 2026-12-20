---
name: Score Adjust Mode
description: Long-press-activated decrement mode for score correction without touchscreen
type: standard
---

# Score Adjust Mode

A modal decrement mode activated by long-press, designed so score corrections work without touchscreen (limited physical buttons). Auto-expires after 5 seconds of inactivity, refreshing on each adjustment for batch corrections.

## Rules

- Long-press UP (≥550ms) enters adjust mode targeting the left score (the team on the left side)
- UP release in adjust mode switches to the other team's score
- DOWN release in adjust mode decrements the selected score
- The selection stores the team (`true` = team A, see ui/team-colors "Teams and sides"), so the
  highlighted score and the score DOWN lowers are always the same, on whichever side it is drawn
- Each adjustment refreshes the 5-second timeout
- Entering adjust mode clears any active undo window (mutually exclusive)
- Back button or timeout exits adjust mode; a BACK press that exits it never also resets the goalie timer (see ui/input-state-machine)

## State transitions

```
Normal mode
  └─ Long-press UP → Adjust mode (left selected)
       ├─ UP tap → switch to right side (timeout refreshed)
       ├─ DOWN tap → decrement selected side (timeout refreshed)
       ├─ 5s inactivity → exit to normal mode
       └─ Back button → exit to normal mode (goalie timer untouched)
```

## Implementation

```monkeyc
const SCORE_ADJUST_MODE_TIMEOUT_MS = 5000;
var _scoreAdjustModeTeamA = null;  // true=team A, false=team B, null=inactive
var _scoreAdjustModeExpiresAt = null;

// Called with _view.isTeamAOnSide(true): the left score is selected first.
function enterScoreAdjustMode(isTeamA) {
    clearScoreUndoWindow();  // Mutually exclusive
    _scoreAdjustModeTeamA = isTeamA;
    _scoreAdjustModeExpiresAt = System.getTimer() + SCORE_ADJUST_MODE_TIMEOUT_MS;
    _scoreAdjustModeTimer.start(method(:onScoreAdjustModeEndTick),
        SCORE_ADJUST_MODE_TIMEOUT_MS + 30, false);
}

function refreshScoreAdjustModeTimeout() {
    _scoreAdjustModeExpiresAt = System.getTimer() + SCORE_ADJUST_MODE_TIMEOUT_MS;
    _scoreAdjustModeTimer.stop();
    _scoreAdjustModeTimer.start(method(:onScoreAdjustModeEndTick),
        SCORE_ADJUST_MODE_TIMEOUT_MS + 30, false);
}
```
