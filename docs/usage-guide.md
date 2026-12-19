# Usage Guide

## Setup Flow

When you launch the app, these configuration screens appear before the main activity screen:

1. **Environment** — Choose **Outdoor** (GPS enabled) or **Indoor** (GPS off).
2. **Match Timer** — Choose **No** (default) to keep the game time counting up, or **Yes** to count the match down. If enabled, pick the **total** match duration (1–99 minutes, default 90), then answer **Half-time**: **Yes** (default) splits it into two equal halves with a break, **No** plays it in one go. See [Match Timer](#match-timer).
3. **Goalie Timer** — Choose **Yes** to enable or **No** to disable. If enabled, pick a duration (1–99 minutes, default 7).

Navigate these screens with the **UP/DOWN** buttons to move between options and **START** to confirm. You can also tap an option directly on the touchscreen. **BACK** returns to the previous screen.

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

## Match Timer

By default the game time counts up from kick-off, exactly as before. To count the match down instead, answer **Yes** to **Match timer** during setup:

- **Match duration** is the total length of the match (default 90 minutes; the starting value can be changed with **Default match length** in the app settings).
- **Half-time: Yes** splits it into two equal halves (90 → 2 × 45:00, 45 → 2 × 22:30) with a break in between. **No** plays a single period of the full length.

Your answers are kept while the app stays open (going back through setup shows them again) and reset to the defaults the next time it starts.

Two more options live in Urban Football's app settings in Connect IQ (Garmin Connect app or Garmin Express):

| Setting | Values | Default |
|---|---|---|
| **Default match length (min)** | 1–99 | 90 |
| **Half-time break (min)** | 0–30 (0 = second half starts straight away) | 5 |
| **Warning before period end (min, 0 = off)** | 0–10 | 2 |

With the match timer on, the game time line counts down instead:

- Before kick-off, the pre-start screen shows the first half, e.g. **Period 1/2: 45:00** (just **Game: 90:00** without half-time).
- **START** kicks off the first half.
- During the break the line shows **Break** and the time left; the second half starts on its own when the break ends.
- When the last period reaches zero the line shows **Full time**. The activity keeps recording and scores can still be changed until you pause and save.

The match timer is independent of the goalie timer: resetting or reconfiguring the goalie timer never touches it. Pausing the activity pauses the match timer (half or break), and resuming continues it where it stopped. Settings changed during a match apply to the next match.

### Match Alerts

| Moment | Vibration |
|---|---|
| Warning before the end of a period | 2 short pulses |
| End of the first half (break starts) | 3 pulses |
| Second half starts (end of break) | 1 long pulse |
| Full time | 5 pulses |

Match alerts take priority over goalie overtime pulses: the goalie pulses pause while a match alert plays, then carry on.

---

## Goalie Timer

The goalie timer counts down from the configured duration while recording.

| Action | How |
|---|---|
| Reset timer | **Short-press BACK** or tap the **bottom of the screen** |
| Change timer settings | **Long-press BACK** (opens configuration) |

When the timer reaches zero it enters **overtime** and a **vibration pulse** repeats every ~1 second until you reset the timer or pause the activity.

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
- The goalie timer pauses automatically when the activity is paused and resumes when you continue. The match timer does the same.
- Maximum score per side is 99.
