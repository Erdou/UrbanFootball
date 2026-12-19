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

On pause, a menu appears with four options: **Resume**, **Save**, **Discard**, or **Matches**. Use UP/DOWN to navigate and START to confirm, or tap an option. **Matches** is the last row: one **UP** press from **Resume** reaches it.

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
- **Matches** — See the scores of the matches played in this activity, and start a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)).

In both confirmation screens, press **DOWN** or **BACK** to go back to the pause menu instead.

### Final Score in Garmin Connect

When you save, the score shown on the watch is stored with the activity: **Left team score** and **Right team score** (the numbers on the left and right of the match screen). Corrections made with score undo or Score Adjust Mode are included.

After the watch syncs, open the activity in Garmin Connect: both values appear in the activity summary, with the data recorded by Urban Football. A discarded activity records nothing.

If you played several matches (see below), each match is a lap of the activity: the **Laps** tab shows the left and right team score of every match, and the activity summary shows the goals of all matches added up for each side.

---

## Several Matches in One Activity

Play several matches in a row without stopping the recording: each match keeps its own score and its own lap in Garmin Connect.

### Starting a New Match

1. At the end of a match, press **START** to pause.
2. Select **Matches** (one **UP** press from **Resume**) and press **START**, or tap it.
3. The match list opens. Press **START**, or tap the green **+** next to it.
4. The **New match?** screen asks for confirmation. Press **START**, or tap **+**, to confirm. Press **DOWN** or **BACK**, or tap the arrow, to go back to the list.

The new match starts right away: the recording resumes, the score goes back to **0 – 0**, and the game time and the goalie timer restart. The match you just finished is closed with its score.

Start the new match when it kicks off: until then, stay on the pause menu (the activity stays paused) or keep the previous match running.

### Match List

The **Matches** screen lists the matches of the activity, the latest first:

- the match being played, marked with a green ▶ and its current score;
- every finished match, with its number and final score.

Press **UP**/**DOWN** or swipe up/down to scroll when the list is longer than the screen. Press **BACK** (or swipe right) to return to the pause menu.

The list shows the latest 99 finished matches; every match, however many, keeps its own lap in Garmin Connect.

### What Garmin Connect Shows

- **Laps** — one lap per match, with its **Left team score** and **Right team score**. The last lap is the match on screen when you save.
- **Activity summary** — **Left team score** and **Right team score** are the goals of all matches added up for each side.

If you save right after starting a new match, the last lap is that new match, at 0 – 0.

If you never start a new match, the activity has a single lap, with the match score in the summary as before (and in that lap).

---

## Quick Reference

For the full Garmin store listing with features and controls, see the [Store Listing](store-listing/en.md) (available in [36 languages](store-listing/)).

---

## Tips

- Touchscreen input can be disabled in the app settings if you prefer buttons only.
- Button-triggered scores give a short vibration; screen taps do not.
- The goalie timer pauses automatically when the activity is paused and resumes when you continue.
- Maximum score per side is 99 in each match.
