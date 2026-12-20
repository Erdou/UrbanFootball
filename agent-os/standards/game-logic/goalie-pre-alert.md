---
name: Goalie Pre-Alert
description: One-shot double vibration before goalie time runs out, re-armed per goalie cycle
type: standard
---

# Goalie Pre-Alert

An optional warning before the goalie countdown reaches zero. The delay comes from the `goaliePreAlertSeconds` app setting (`0` = off, default). It must stay distinguishable from the overtime pulse and must never fire on its own after a reset.

## Pattern

```monkeyc
// VibeProfile takes (duty cycle %, length ms).
Attention.vibrate([
    new Attention.VibeProfile(100, 150),
    new Attention.VibeProfile(0, 100),
    new Attention.VibeProfile(100, 150)
]);
```

The overtime pulse is a light single tick repeated every second; the pre-alert is a firm double buzz played once.

## Rules

- Only check when: goalie timer enabled AND recording AND `Attention has :vibrate` AND threshold > 0
- Arm only after the countdown is seen above the threshold, so a delay >= the goalie duration never fires
- Fire once per cycle, when `0 < remaining <= threshold` while armed
- Re-arm (`armed = false`, `fired = false`) on every new cycle: activity start, reset, duration/mode change, new match (`startNewMatch()`)
- Keep both flags across pause and resume, so pausing never triggers or repeats the warning
- A conceded-goal reset re-arms like any reset; undoing that goal restores both flags with the countdown (see goalie-timer-state-machine)
- Undoing a manual reset (within 3 s) restores both flags with the countdown too
- A threshold changed mid-cycle re-evaluates `armed` against the new value; it never fires instantly
- Zero and below belong to the overtime pulse; the pre-alert never fires there
- Exclusion end alerts keep priority: while one is playing or queued, defer the pre-alert (stay armed, not fired) and fire it on a later tick
- Run `maybeGoaliePreAlert()` after `maybeAlertExclusionEnd()` in `onTimerTick()`, since `Attention.vibrate` replaces any pattern already playing
- Read the threshold from the App each tick (`app.getGoaliePreAlertSeconds()`), so `onSettingsChanged()` applies without a restart
