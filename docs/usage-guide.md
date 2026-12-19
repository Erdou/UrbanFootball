# Usage Guide

## Setup Flow

When you launch the app, two configuration screens appear before the main activity screen:

1. **Environment** — Choose **Outdoor** (GPS enabled) or **Indoor** (GPS off).
2. **Goalie Timer** — Choose **Yes** to enable or **No** to disable. If enabled, pick a duration (1–99 minutes, default 7).

Navigate these screens with the **UP/DOWN** buttons to move between options and **START** to confirm. You can also tap an option directly on the touchscreen.

---

## Main Activity Screen

### Time of Day

Enable **Show time of day** in Urban Football's app settings in Connect IQ to display the current local time at the bottom of the pre-start, match, and pause screens. It is **off by default**, and your choice is remembered between sessions.

The clock follows the watch's 12/24-hour setting and keeps updating while the match is paused. It is separate from the elapsed game time and goalie countdown. No extra button press or setup question is required.

### Starting & Stopping

| Action | How |
|---|---|
| Start recording | Press **START** (center button) |
| Pause recording | Press **START** again while recording |

On pause, a menu appears with three options: **Resume**, **Save**, or **Discard**. Use UP/DOWN to navigate and START to confirm, or tap an option.

### Scoring

There are two ways to change the score — **buttons** or **screen taps**. Both are only active while recording.

#### Button Controls

| Button | Short Press | Long Press |
|---|---|---|
| **UP** (left button) | +1 left score | Enter Score Adjust Mode (left side selected) |
| **DOWN** (right button) | +1 right score | — |

#### Touchscreen Taps

```
┌─────────────────────┐
│          │          │
│  Tap to  │  Tap to  │
│   +1     │   +1     │
│  LEFT    │  RIGHT   │
│          │          │
│──────────┴──────────│
│   Tap to reset      │
│   goalie timer      │
└─────────────────────┘
     bottom ~30%
```

- **Left half** of the screen — +1 left score.
- **Right half** of the screen — +1 right score.
- **Bottom ~30%** of the screen — Reset goalie timer (if enabled).

### Score Undo

After any score increase, a **3-second undo window** opens. The scored side is highlighted on screen. Tap that side (or press its button) again during the window to undo.

### Score Adjust Mode

For correcting scores downward:

1. **Long-press UP** to enter Score Adjust Mode (left side selected).
2. **Release UP** to toggle between left and right side.
3. **Press DOWN** to decrease the selected side by 1.
4. **Short-press BACK** or wait 5 seconds to exit.

---

## Goalie Timer

The goalie timer counts down from the configured duration while recording.

| Action | How |
|---|---|
| Reset timer | **Short-press BACK** or tap the **bottom of the screen** |
| Change timer settings | **Long-press BACK** (opens configuration) |

When the timer reaches zero it enters **overtime** and a **vibration pulse** repeats every ~1 second until you reset the timer or pause the activity.

### Reset on Conceded Goal

A common rule between friends: the team that concedes a goal changes goalie. To have the goalie timer follow it, set **Reset goalie timer when my team concedes** in Urban Football's app settings in Connect IQ and pick which score on the watch is your team's:

| Setting | Goalie timer restarts when |
|---|---|
| **Off** (default) | Never on a goal — reset it by hand as before |
| **My team: left score** | The **right** score goes up |
| **My team: right score** | The **left** score goes up |

- The countdown restarts from the full duration, exactly like a manual reset, and any overtime vibration stops.
- Goals scored by your own team leave the goalie timer alone.
- Undoing the goal within the 3-second undo window also puts the goalie timer back where it was. If you reset the timer by hand after the goal, that reset is kept.
- Lowering a score in Score Adjust Mode does not change the goalie timer.
- The setting has no effect when the goalie timer is turned off.

---

## Button Reference

All five physical buttons on the watch:

| Button | Short Press | Long Press |
|---|---|---|
| **START** (center) | Start / pause recording | — |
| **UP** (top-left) | +1 left score | Enter Score Adjust Mode |
| **DOWN** (bottom-left) | +1 right score | — |
| **BACK** (bottom-right) | Reset goalie timer | Open goalie timer config |
| **BACK** in pause menu | Resume activity | — |

---

## Save & Discard

After pausing, the pause menu offers:

- **Resume** — Continue recording.
- **Save** — Save the activity session to Garmin. A confirmation screen appears; press START to confirm.
- **Discard** — Throw away the session. A confirmation screen appears; press START to confirm.

In both confirmation screens, press **DOWN** or **BACK** to go back to the pause menu instead.

### Final Score in Garmin Connect

When you save, the score shown on the watch is stored with the activity: **Left team score** and **Right team score** (the numbers on the left and right of the match screen). Corrections made with score undo or Score Adjust Mode are included.

After the watch syncs, open the activity in Garmin Connect: both values appear in the activity summary, with the data recorded by Urban Football. A discarded activity records nothing.

---

## Quick Reference

For the full Garmin store listing with features and controls, see the [Store Listing](store-listing/en.md) (available in [36 languages](store-listing/)).

---

## Tips

- Touchscreen input can be disabled in the app settings if you prefer buttons only.
- Button-triggered scores give a short vibration; screen taps do not.
- The goalie timer pauses automatically when the activity is paused and resumes when you continue.
- Maximum score per side is 99.
