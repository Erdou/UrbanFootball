---
name: Input State Machine
description: Long-press detection, ESC/onBack consume flags, one action per short BACK press (no BACK hold), and dedupe patterns for Garmin key input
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

**Never use a long BACK press.** On some watches the system takes a BACK hold (the owner's fēnix 7 Pro shows its glances), so the app cannot rely on it. A BACK press released within `BACK_SHORT_PRESS_MAX_MS` (700 ms) is short; a longer hold that still reaches the app does nothing (no reset, no kick-off, no menu, no mode closed). Settings reached during the activity go through the pause menu. The menu behavior (`onMenu`) is a different gesture: on two-button watches such as Venu 2 it is the system's bottom-button hold, and it keeps opening Score Adjust Mode.

The match screen delegate (`UrbanFootballActivityDelegate`) handles `onKeyPressed`/`onKeyReleased(KEY_ESC)` to know how long BACK was held. One physical press then reaches it as `onKeyPressed(ESC)`, followed by `onBack()` **and** `onKeyReleased(ESC)` in either order (in the simulator, `onBack` comes with the key-down). Both must never act: the second one would no longer see the mode the first one closed and would reset the goalie timer.

- A short press acts once, on `onKeyReleased`, which knows its duration. `handleBackCommand()` is the single action: on the pre-start screen (`isPreStart()`: no session yet), go back to the setup questions (checked first, so it never resets the goalie timer nor opens its undo window); otherwise close Score Adjust Mode or the referee picker (exclusions, fouls), kick off during the warm-up, or reset the goalie timer (or undo that reset when it is less than 3 s old, see score-undo-window).
- `onBack()` while the press is still down (`_backButtonDownAt != null`) only records that it came; the release decides for the whole press.
- `onBack()` right after the release of a press whose `onBack` had not come yet (`BACK_PRESS_ON_BACK_AFTER_RELEASE_MS`) is swallowed.
- `onKeyReleased(ESC)` without a press seen on this screen is ignored: the press went down on another screen (pause menu, goalie settings) whose BACK brought the match screen back. Otherwise it would reset the goalie timer, or kick off during the warm-up.
- `onBack()` with no button press in progress is a swipe right on touch watches: it acts as a short press, except during the warm-up, where it does nothing (only the BACK button kicks off).
- A press whose hold has already acted as the menu behavior (`onMenu` arrives while BACK is down) does nothing on release.
- A press still down is **lost** when the match screen was hidden since it went down (`onHide`: another screen, or a system overlay that took the button) or when it is older than `BACK_PRESS_MAX_MS` (5 s): its release is ignored, and `onBack()` no longer waits for it. A press the system takes therefore never acts later, and the next press or swipe works normally.
- Score Adjust Mode cannot be entered before kick-off (pre-start screen or warm-up): a hold there would otherwise leave an invisible mode that swallows START.

Do not add per-mode consume flags for BACK on the match screen: every BACK use (new modes included) goes through `handleBackCommand`.

## Leaving the Match Screen with BACK

When `handleBackCommand` switches to another screen (the pre-start screen's BACK opens the **Warm-up?** question), the press acted on its release; on watches whose `onBack` (or BACK key action) only follows the release, that rest of the press reaches the new screen's delegate. The new screen must not take it for a second BACK (two questions up at once):

- The App opens the question with `delegate.ignoreBackPressInProgress()`: for `LEFTOVER_BACK_WINDOW_MS` (500 ms, the same window as `BACK_PRESS_ON_BACK_AFTER_RELEASE_MS`), `handleBackAction()` ignores a BACK that did not go down on that screen.
- `onKeyPressed(ESC)` on the question ends the window at once: a press that goes down there is a new press and acts normally. A swipe right within the window is ignored.
- The reverse direction needs nothing new: a BACK release whose press went down on a question is ignored by the match screen (`_backButtonDownAt == null`).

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
