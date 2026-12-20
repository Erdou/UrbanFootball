---
name: Configuration Flow with Return Flag
description: App-level flag determines back navigation target for goalie settings
type: standard
---

# Configuration Flow with Return Flag

A simple boolean flag (`_goalieSettingsReturnToMain`) determines where back navigation goes from goalie settings. Simpler than a navigation stack for the current use case, though may evolve for robustness.

## Two entry points, different return targets

```
Initial setup:
  Environment → Match Timer → [Match Duration → Half-time → [Break Duration] →] Goalie Mode → Goalie Duration → Warm-up? → Main Activity
  (back returns to previous config screen; the match screens only appear when Match Timer is Yes,
   Break Duration only when Half-time is Yes; finishGoalieSettings() leads on to Warm-up?)

Back from the pre-start screen (Main Activity before the first START, no session):
  Main Activity → Warm-up? → … (same chain as above) … → Environment → BACK closes the app
  (returnToSetupFromPreStart() clears the flag; every question opens with the answer already given,
   the environment included; confirming forward again goes through openMainView(), which applies
   the goalie and match timer answers to the cached main view)

In-activity settings (from the pause menu; no longer a long BACK press, which the app never uses):
  Main Activity → Goalie Mode → Goalie Duration → Main Activity
  (back returns to main activity, preserving timer)
```

## Implementation

```monkeyc
var _goalieSettingsReturnToMain = false;

// From initial setup: back goes to the previous setup question
function openGoalieModeView(showCancelOption) {
    _goalieSettingsReturnToMain = showCancelOption == true;
    // ...
}

// Back handler checks the flag
function handleBackFromGoalieMode() {
    if (_goalieSettingsReturnToMain) {
        openMainViewPreservingGoalieTimer();  // Return to game
    } else if (!_matchTimerEnabled) {
        openMatchModeView();  // Previous setup question
    } else if (_matchHalfTimeEnabled) {
        openBreakDurationView();
    } else {
        openHalfTimeView();
    }
}
```

## Rules

- Set flag to `true` when entering settings from main activity (in-game)
- Set flag to `false` when entering from initial configuration flow, and when BACK on the pre-start screen reopens the setup (`returnToSetupFromPreStart()`)
- `preserveGoalieTimer` is only `true` when returning from in-activity settings
- Cancel option in goalie mode view is only shown when flag is `true`
