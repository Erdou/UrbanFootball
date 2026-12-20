---
name: Input State Machine
description: Long-press detection, ESC/onBack consume flags, one action per BACK press, and dedupe patterns for Garmin key input
type: standard
---

# Input State Machine

Garmin SDK fires both `onKey(KEY_ESC)` and `onBack()` for the ESC/back button. Use consume flags to prevent double-handling.

## ESC/onBack Double-Fire Fix

```monkeyc
var _consumeNextOnBack = false;

function onKey(keyEvent) {
    if (keyEvent.getKey() == WatchUi.KEY_ESC) {
        _consumeNextOnBack = true;
        handleBackAction();
        return true;
    }
}

function onBack() {
    if (_consumeNextOnBack) {
        _consumeNextOnBack = false;
        return true;  // Already handled in onKey
    }
    handleBackAction();
    return true;
}
```

Apply this pattern in every delegate that overrides both `onKey` and `onBack`.

## One BACK Press on the Match Screen

The match screen delegate (`UrbanFootballActivityDelegate`) also handles `onKeyPressed`/`onKeyReleased(KEY_ESC)` to tell a short BACK press (goalie reset) from a long one (goalie settings). One physical press then reaches it as `onKeyPressed(ESC)`, followed by `onBack()` **and** `onKeyReleased(ESC)` in either order. Both must never act: the second one would no longer see the mode the first one closed and would reset the goalie timer.

- The press acts once, on `onKeyReleased`, which knows its duration. `handleBackCommand(isLongPress)` is the single action: close Score Adjust Mode or the exclusion picker; otherwise open the goalie settings (long), kick off during the warm-up (short) or reset the goalie timer (short).
- `onBack()` while the press is still down (`_backButtonDownAt != null`) only records that it came; the release acts for the whole press.
- `onBack()` right after the release of a press whose `onBack` had not come yet (`BACK_PRESS_ON_BACK_AFTER_RELEASE_MS`) is swallowed.
- `onKeyReleased(ESC)` without a press seen on this screen is ignored: the press went down on another screen (pause menu, goalie settings) whose BACK brought the match screen back. Otherwise it would reset the goalie timer, or kick off during the warm-up.
- `onBack()` with no button press in progress is a swipe right on touch watches: it acts as a short press, except during the warm-up, where it does nothing (only the BACK button kicks off).
- Once the match is live, a press whose hold has already acted as the menu behavior (`onMenu`: on Venu 2 the menu behavior is a BACK button hold, which opens Score Adjust Mode) does nothing on release.
- When the delegate hands the screen over while BACK may be held (pause menu timer), it forgets the press.

Do not add per-mode consume flags for BACK on the match screen: every BACK use (new modes included) goes through `handleBackCommand`.

## Long-Press Detection

Track key-down timestamps and compare on release:

```monkeyc
const LONG_PRESS_THRESHOLD_MS = 550;
const LONG_PRESS_DEDUPE_MS = 300;
var _buttonDownAt = null;
var _lastLongPressAt = -LONG_PRESS_DEDUPE_MS;  // Negative init: first press always works

function onKeyPressed(keyEvent) {
    _buttonDownAt = System.getTimer();
}

function onKeyReleased(keyEvent) {
    var now = System.getTimer();
    var isLongPress = (_buttonDownAt != null) &&
                      ((now - _buttonDownAt) >= LONG_PRESS_THRESHOLD_MS);
    _buttonDownAt = null;

    if (isLongPress && (now - _lastLongPressAt) >= LONG_PRESS_DEDUPE_MS) {
        _lastLongPressAt = now;
        handleLongPress();
    } else if (!isLongPress) {
        handleShortPress();
    }
}
```

## Key rules

- Initialize dedupe timestamps to negative threshold value to avoid first-press edge case
- Always null-check `_buttonDownAt` before computing duration
- Use `_consumeNextUpRelease` when `onMenu()` also fires for UP key
