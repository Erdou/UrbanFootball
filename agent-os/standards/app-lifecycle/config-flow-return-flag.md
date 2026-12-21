---
name: Configuration Flow with Return Flag
description: App-level flags determine back navigation target for goalie settings
type: standard
---

# Configuration Flow with Return Flag

Two boolean flags (`_goalieSettingsReturnToMain`, `_goalieSettingsFromPause`) determine where back navigation goes from goalie settings. Simpler than a navigation stack for the current use case, though may evolve for robustness.

## Three entry points, different return targets

```
Initial setup:
  Environment → Match Timer → [Match Duration → Half-time → [Break Duration] →] Goalie Mode → Goalie Duration → Warm-up? → Main Activity
  (back returns to previous config screen; the match screens only appear when Match Timer is Yes,
   Break Duration only when Half-time is Yes; finishGoalieSettings() leads on to Warm-up?)

Back from the pre-start screen (Main Activity before the first START, no session):
  Main Activity → Warm-up? → … (same chain as above) … → Environment → BACK closes the app
  (returnToSetupFromPreStart() clears both flags; every question opens with the answer already given,
   the environment included; confirming forward again goes through openMainView(), which applies
   the goalie and match timer answers to the cached main view)

In-activity settings, openGoalieModeView(true) — no caller since the long BACK press was removed (#17);
the pause menu entry below replaces it:
  Main Activity → Goalie Mode (with Cancel) → Goalie Duration → Main Activity
  (back returns to main activity, preserving timer)

Pause menu settings (match or warm-up), openGoalieSettingsFromPause():
  Pause Menu → Settings → Goalie Mode → Goalie Duration → Settings
  (monochrome watches: Pause Menu → Goalie Mode → … → Pause Menu)
  (confirm applies configureGoalieTimer(..., reset) like the in-activity flow, then returns;
   back changes nothing and goes up one screen; with the match timer in its break or after full
   time, the reset leaves the goalie timer frozen at the new duration until the next period)

Pause menu foul counter (color watches), openFoulModeView():
  Pause Menu → Settings → Foul Mode → [Foul Limit] → Settings (Fouls row)
  (no flag: the foul screens have their own delegates, which call setFoulCounterFromWatch() on
   confirm and returnToSettingsFromFouls() on back; back from Foul Limit reopens Foul Mode on Yes;
   nothing is stored before the confirm)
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

- Set `_goalieSettingsReturnToMain` to `true` when entering settings from main activity (in-game)
- Set it to `false` when entering from initial configuration flow, from the pause menu, or when BACK on the
  pre-start screen reopens the setup (`returnToSetupFromPreStart()`)
- `_goalieSettingsFromPause` is set only by `openGoalieSettingsFromPause()` and cleared by every other
  entry point (`returnToSetupFromPreStart()` included); `finishGoalieSettings()` and
  `handleBackFromGoalieMode()` check it first
- Back from the duration screen reopens the mode screen with `showGoalieModeView()`, which keeps both flags
- "Yes" sets the enabled flag before the duration screen: a back out of the pause flow restores it from
  the match view (`_mainView.goalieTimerEnabled`), so nothing changes
- `preserveGoalieTimer` is only `true` when returning from in-activity settings
- Cancel option in goalie mode view is only shown when `_goalieSettingsReturnToMain` is `true` (the pause
  flow has BACK and the Settings menu instead)
