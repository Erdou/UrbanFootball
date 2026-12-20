# Usage Guide

## Setup Flow

When you launch the app, these configuration screens appear before the main activity screen:

1. **Environment** — Choose **Outdoor** (GPS enabled) or **Indoor** (GPS off).
2. **Match Timer** — Choose **No** (default) to keep the game time counting up, or **Yes** to count the match down. If enabled, pick the **total** match duration (1–120 minutes, default 90; 1-minute steps up to 10, then 5-minute steps), then answer **Half-time**: **Yes** (default) splits it into two equal halves and asks for the break length, **No** plays it in one go. See [Match Timer](#match-timer).
3. **Goalie Timer** — Choose **Yes** to enable or **No** to disable. If enabled, pick a duration (1–99 minutes, default 7).
4. **Warm-up?** — Choose **Yes** to record a warm-up before kick-off (see [Warm-up Phase](#warm-up-phase-optional)), or keep **No** (preselected) to start the match directly.

Navigate these screens with the **UP/DOWN** buttons to move between options and **START** to confirm. You can also tap an option directly on the touchscreen. **BACK** returns to the previous screen.

---

## Main Activity Screen

### Time of Day

Enable **Show time of day** in Urban Football's app settings in Connect IQ to display the current local time at the bottom of the pre-start, match, and pause screens. It is **off by default**, and your choice is remembered between sessions.

The clock follows the watch's 12/24-hour setting and keeps updating while the match is paused. It is separate from the elapsed game time and goalie countdown. No extra button press or setup question is required.

### Match Screen Theme

Set **Match screen theme** in Urban Football's app settings in Connect IQ to choose how the live match screen looks:

- **Light** (default) — white background with dark text.
- **Dark** — black background with light text. Easier on the eyes in low light and uses less battery on AMOLED screens.

Only the live match screen changes: the setup, pre-start, and pause screens are always dark. Scores, game time, goalie timer, heart rate gauge, and the time-of-day clock all follow the chosen theme. The watch applies a new theme as soon as it receives the updated settings, even mid-match.

### Team Colors

Set **Left team color** and **Right team color** in Urban Football's app settings in Connect IQ to see at a glance which team plays on which side. Each list offers **None** (default), **White**, **Black**, **Red**, **Orange**, **Yellow**, **Green**, **Sky blue**, **Blue**, **Purple**, and **Pink**.

- On the live match screen, each team's half of the score area, from the edge of the screen to the ball icon, takes the team's color. The score is drawn in black or white, whichever reads best on that color.
- On the light theme, white, yellow, and sky blue get a gray edge; on the dark theme, black and blue get a light gray edge, so every color stands out from the background.
- While a score is highlighted — the 3-second undo window, Score Adjust Mode, or the exclusion picker — its colored area empties to an outline and the score shows its usual gray or orange.
- The heart rate gauge, ball icon, game time, goalie timer, exclusion countdowns, and clock keep the theme's colors.
- With **None** on both sides, the screen looks exactly as before. You can also color one team only.
- The watch applies new colors as soon as it receives the updated settings, even mid-match. Colors appear on the live match screen only.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) cannot show colors: the settings have no effect there.
- The reduced always-on screen of AMOLED watches (see below) never shows team colors.

### Always-On Screen (AMOLED Watches)

On watches with an AMOLED screen (for example Forerunner 965, 265 and 165, epix, Venu, fēnix 8 AMOLED), the watch can dim the screen into a low-power always-on mode. In that mode Garmin turns the screen off if an app lights up too much of it, so Urban Football switches the pre-start and match screens to a reduced black layout instead:

- the score (or the app name before kickoff), the game time and the goalie timer, in dim grey; with the [match timer](#match-timer) on, its line (period, break or full time, with the time left) replaces the game time, before kickoff too;
- the goalie timer turns red in overtime;
- running temporary exclusions, as small red countdowns under each team's score (the exclusion picker is not shown);
- with the [foul counter](#foul-counter) on, each team's foul lamps, in grey on the outer side of its score (red at the limit, the count in red past it);
- the time of day, if **Show time of day** is enabled.

This reduced screen is the same whatever the **Match screen theme**: even with **Light**, it never uses the white background. The whole layout moves by a few pixels every minute so that no pixel stays lit in the same place. As soon as the watch brings the screen back to full brightness, the full match screen returns in the theme you chose. Nothing changes on watches with a MIP screen (for example fēnix 7 or Forerunner 955).

### Starting & Stopping

| Action | How |
|---|---|
| Start recording | Press **START** (center button) |
| Pause recording | Press **START** again while recording |

On pause, a menu appears with five options: **Resume**, **Save**, **Discard**, **Goals** (the [goal timeline](#goal-timeline)) and **Matches**. Use UP/DOWN to navigate and START to confirm, or tap an option. **Matches** is the last row: one **UP** press from **Resume** reaches it, and a second one reaches **Goals**. When not every row fits on the screen, a small arrow under the last visible row shows that the list continues; tap it, swipe, or press DOWN to scroll.

### Warm-up Phase (optional)

Answer **Yes** to the **Warm-up?** question at the end of the setup to record your warm-up before the match. **No** is preselected: with it, START on the pre-start screen kicks off the match directly, exactly as before.

With **Yes**:

1. Press **START** on the pre-start screen. Recording begins (GPS, heart rate) and the **Warm-up** screen shows your heart rate and how long you have been warming up. The game clock and goalie timer do not run, the score cannot change, and no exclusion can be started.
2. Short-press **BACK** to kick off. A green arc next to the BACK button reminds you. The match starts from 00:00 with the usual start cue, exactly as if you had pressed START without a warm-up.

With the [match timer](#match-timer) on, its countdown starts at this kick-off, not when the warm-up starts: the warm-up never eats into the first half.

| Action during the warm-up | How |
|---|---|
| Kick off the match | Short-press **BACK** (physical button only; swipes and taps do nothing) |
| Pause / Save / Discard | Press **START**, as during the match |
| Change goalie timer settings | Pause menu → **Settings** → **Goalie** |
| Matches (pause menu) | Shows match 1 at 0 – 0; a new match can only be started after kick-off |

Only a short BACK press made on the **Warm-up** screen itself kicks off. Holding BACK does not, and neither does coming back to the warm-up with BACK from the pause menu or its settings.

On AMOLED watches, when the screen dims into its always-on mode during the warm-up, it shows only **Warm-up**, the warm-up time and, if enabled, the time of day.

In Garmin Connect the warm-up is saved as its own lap, and the match starts a new lap at kick-off, so the match lap's time, distance and heart rate only cover the match. The activity totals still include the warm-up. The warm-up lap carries a 0 – 0 match score and is not counted as a match. If you save without kicking off, the activity contains only the warm-up lap.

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

### Undo

A goal, an exclusion, a foul and a goalie timer reset can each be undone for **3 seconds**: repeat the same press. What can still be undone is shown in gray.

| Just done | In gray for 3 seconds | To undo it |
|---|---|---|
| Goal | That team's score | Press the same button (**UP** or **DOWN**) again, or tap the same half |
| [Exclusion](#temporary-exclusions) | Its countdown | Press that team's button (**UP** or **DOWN**) again, or tap that team's half |
| [Foul](#foul-counter) | Its lamp (the count, past the limit) | Press that team's button (**UP** or **DOWN**) again, or tap that team's half |
| [Goalie timer](#goalie-timer) reset | The **Goalie** line | Short-press **BACK** again, tap the bottom of the screen again, or swipe right |

- Undoing gives one short vibration.
- An undone exclusion disappears and frees its place among the team's 2.
- An undone goalie reset puts the countdown back as if the reset had not happened: it goes on from where it was, with the seconds since the reset, overtime and its vibration included. The early warning is neither repeated nor lost.
- Only the latest goal, exclusion or foul can be undone: a new one takes its place. After an exclusion or a foul, the other team's button scores as usual, and that goal makes the exclusion or foul final.
- The goalie reset has its own 3 seconds: after a goal followed by a reset, both can still be undone.
- Pausing, opening Score Adjust Mode or the referee picker, and starting a new match end every undo window.
- With the match timer, the half-time break and full time change nothing: a reset or an exclusion made there is undone the same way, and the goalie timer and exclusion countdowns stay stopped until the next half. A reset undone just after the half-time whistle or the kick-off of the second half gives back exactly the goalie time of the replaced countdown.
- Starting a new match cannot be undone (its confirmation screen is there for that), and neither can the kick-off after the warm-up.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no gray: the countdown, the foul lamp and the **Goalie** line stay as they are, and the vibration is the only cue. Undoing works the same.

### Score Adjust Mode

For correcting scores downward:

1. **Long-press UP** to enter Score Adjust Mode (left side selected).
2. **Release UP** to toggle between left and right side.
3. **Press DOWN** to decrease the selected side by 1.
4. **Short-press BACK** or wait 5 seconds to exit. Leaving with BACK does not reset the goalie timer. Holding BACK does not close the mode.

---

## Temporary Exclusions

Optional referee tool to time sin-bin style exclusions. Enable **Temporary exclusions** in Urban Football's app settings in Connect IQ and set **Exclusion duration (min)** (1–20 minutes, default 2). It is **off by default**; while off, the app behaves and looks exactly as before.

| Action | How |
|---|---|
| Open the exclusion picker | **Hold UP** (Score Adjust Mode), then press **START**; or **hold the screen** (touchscreen) |
| Exclude a player from the **left** team | In the picker, press **UP** or tap the **left half** |
| Exclude a player from the **right** team | In the picker, press **DOWN** or tap the **right half** |
| Close the picker without excluding | **BACK**, **START**, or wait 5 seconds |

- In Score Adjust Mode, the game line shows the reminder `Exclusion: START` while the feature is enabled. START opens the picker instead of decreasing the score there; DOWN still decreases it.
- While the picker is open, the game line shows the exclusion length (for example `Exclusion 2:00`) and the teams that can still take an exclusion have their score highlighted in orange.
- Each running exclusion shows its remaining time in red under the team's score, soonest first. When two countdowns do not fit side by side, they are stacked; when there is no room for that either (Venu Sq 2), the soonest one is shown with the number of other running exclusions, for example `0:32 +1`.
- Up to **2 exclusions per team** run at the same time. A third one is refused with a double short buzz.
- An exclusion started by mistake can be [undone](#undo) for 3 seconds: press the same team's button again (or tap the same half). Its countdown is gray meanwhile.
- When an exclusion ends, the watch gives **three long buzzes**. Exclusions ending at nearly the same time are announced one after the other, and goalie overtime pulses wait until the alert is over.
- Exclusions pause with the activity (like the goalie timer) and resume when you resume it. With the match timer on, they also stop during the half-time break and after full time. Saving or discarding the activity clears them, and so does starting a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)).
- While the picker is open, **START does not pause**; press it again once the picker is closed.
- Holding DOWN is not used: on fenix, epix and Forerunner watches it opens the watch's own music controls.
- Watches without UP/DOWN buttons (Venu, vívoactive, Approach S50/S70/S72, D2 Air X10): hold the bottom button (Score Adjust Mode, where available), press the top button, then tap the team's half; or hold the screen, then tap. Exclusions are not available there when the touchscreen is disabled.
- With the [foul counter](#foul-counter) also on, the picker opens on a foul: press **START** once to move on to the exclusion (the game line then shows `Exclusion 2:00`), then **UP** or **DOWN**. The reminder in Score Adjust Mode reads `Foul: START` instead, and START in the picker shows the next action instead of closing it (**BACK** or 5 seconds still close it).

---

## Foul Counter

Optional referee tool to count each team's accumulated fouls, as on a futsal scoreboard. Enable **Foul counter** in Urban Football's app settings in Connect IQ and set **Foul limit per period** (1–10, default 5, the futsal value). It is **off by default**; while off, the app behaves and looks exactly as before.

| Action | How |
|---|---|
| Count a foul for the **left** team | **Hold UP** (Score Adjust Mode), press **START**, then **UP**; or **hold the screen**, then tap the **left half** |
| Count a foul for the **right** team | The same, then **DOWN**, or tap the **right half** |
| Take back a foul counted by mistake | Within 3 seconds: press the same team's button again (or tap the same half) |
| Take a foul back later | Open the picker, press **START** until the game line shows `Foul -1`, then **UP** or **DOWN** |
| Close the picker | **BACK**, or wait 5 seconds |

Count the foul for the team that **committed** it.

### The Referee Picker

Holding UP then pressing START opens the referee picker on `Foul +1`: both scores turn orange and **UP** / **DOWN** (or a tap on a half) count a foul for that team, then the picker closes. **START** moves on to the next action, in this order:

1. `Foul +1` — count a foul.
2. `Exclusion 2:00` — start a temporary exclusion, when [temporary exclusions](#temporary-exclusions) are enabled.
3. `Foul -1` — take a foul back, when a team has a foul in this period. Only the teams that have one are highlighted.

Then back to `Foul +1`. With only one action available, START closes the picker. START never pauses while the picker is open.

In Score Adjust Mode, the game line shows the reminder `Foul: START`.

### On the Screen

Each team's fouls show as small lamps between its score and the ball, one lamp per foul up to the limit, filling from the bottom (with a limit above 5, in two columns, the one next to the score first):

- an outlined lamp for each foul still allowed, a filled lamp for each foul committed;
- at the limit, every lamp turns **red** (monochrome Instinct watches show filled squares instead);
- past the limit, the number of fouls is shown in red instead of the lamps (`6`, `7`…);
- for 3 seconds after a foul, its lamp is gray: pressing the same team's button again takes it back.

With [team colors](#team-colors), a colored team's lamps sit between its colored area and the ball, on the screen background, so the red and gray lamps always stand out. On Instinct watches, the right team's lamps move down below the round window in the top right corner when it would hide them.

### Vibrations

| Moment | Vibration |
|---|---|
| Foul counted | One short buzz |
| Foul that reaches the limit, and **every foul after it** | One long buzz then two short ones |
| Foul taken back | One short light buzz (undo) or one firm buzz (`Foul -1`) |

In futsal, every foul from the limit on gives a direct free kick from the second penalty mark: the vibration reminds you of it each time. Goalie overtime pulses, match alerts and exclusion end alerts wait until it is over.

### Periods and Matches

- With the [match timer](#match-timer) and **Half-time: Yes**, fouls start again from zero when the second half kicks off. During the half-time break, the first half's fouls stay on screen; a foul counted during the break, or after full time, counts for the half that just ended.
- Without half-time, or without the match timer, fouls add up over the whole match.
- Starting a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)) starts from zero; saving or discarding the activity clears them. Fouls cannot be counted before kick-off or during the warm-up.
- There is no manual reset.

### In Garmin Connect

When the foul counter is on as the recording starts, the activity also records **Left team fouls** and **Right team fouls**: in the activity summary, the fouls of the whole activity; in the **Laps** tab, the fouls counted during each lap (one lap per match, see [What Garmin Connect Shows](#what-garmin-connect-shows)). Turned on later in the activity, the counter works on the watch but nothing is recorded for it; turned off during a match, the counts stay and show again when it is turned back on.

---

## Goal Timeline

Every goal is stamped with the **game time** (the same clock as the "Game" line on the match screen, pauses excluded) and the side that scored.

To review it, pause the activity and choose **Goals** in the pause menu:

```
       GOALS
   6'  1 - 0
       1 - 1  10'
  16'  2 - 1
```

- One row per goal, oldest first. The **centre column** is the score after that goal; the **minute** sits on the side that scored (left team on the left, as on the match screen), and the scorer's number is brighter.
- Minutes follow the football convention: the minute being played, so a goal at **12:03** on the game clock is shown as **13'**.
- With the [match timer](#match-timer) on, minutes count the time played in the match, half-time break excluded: a goal 1:30 into the second half of a 2 × 45 match is **47'**. A goal entered during the break or after full time gets the last minute of the half or of the match (**45'**, **90'**).
- Scroll with **UP/DOWN** or by **swiping up/down**: each step moves one page and keeps the last row of the previous page on screen. A bar on the right edge shows where you are in a long list.
- Press **BACK** or **START** (or swipe right) to go back to the pause menu.

The timeline always matches the score:

- A goal undone within the 3-second window disappears.
- **Score Adjust Mode** removes the **most recent** goal of the selected side. With temporary exclusions enabled, START there opens the exclusion picker and changes neither the score nor the timeline; DOWN still removes the goal.
- A goal added later as a correction (a normal +1 after the undo window) is stamped with the time it was entered.

The timeline belongs to the match being played: its minutes count from that match's kick-off, and starting a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)) empties it.

---

## Match Timer

By default the game time counts up from kick-off, exactly as before. To count the match down instead, answer **Yes** to **Match timer** during setup:

- **Match duration** is the total length of the match, 1–120 minutes: UP/DOWN (or + / −) move by 1 minute up to 10, then by 5 minutes. It starts at 90, or at **Default match length** from the app settings.
- **Half-time: Yes** splits it into two equal halves (90 → 2 × 45:00, 45 → 2 × 22:30), then **Break duration** sets the half-time break (1–30 minutes): 15 minutes for a 90-minute match, in proportion otherwise (match length ÷ 6, rounded to the nearest minute: 60 → 10, 45 → 8, 30 → 5), at least 1 minute. **No** plays a single period of the full length.

Your answers are kept while the app stays open (going back through setup shows them again) and reset to the defaults the next time it starts. If you go back and change the match duration, the proposed break follows it, unless you had set a different break yourself.

Two options live in Urban Football's app settings in Connect IQ (Garmin Connect app or Garmin Express):

| Setting | Values | Default |
|---|---|---|
| **Default match length (min)** | 1–120 | 90 |
| **Warning before period end (min, 0 = off)** | 0–10 | 2 |

With the match timer on, the game time line counts down instead:

- Before kick-off, the pre-start screen shows the first half, e.g. **Period 1/2: 45:00** (just **Game: 90:00** without half-time).
- **START** kicks off the first half.
- During the break the line shows **Break** and the time left; the second half starts on its own when the break ends.
- When the last period reaches zero the line shows **Full time**. The activity keeps recording and scores can still be changed until you pause and save.

The match timer does not depend on the goalie timer: resetting or reconfiguring the goalie timer never touches it. The goalie timer, however, stops with the ball: it is frozen during the half-time break and after full time (no early warning or overtime pulse then), and runs again when the second half kicks off. Pausing the activity pauses the match timer (half or break), and resuming continues it where it stopped. Settings changed during a match apply to the next match.

**Left** and **right** always mean the sides of the match screen, and they do not switch at half-time, even if the teams change ends on the pitch: the left score and **UP**, the left team color, **My team: left score** (goalie reset on a conceded goal) and **Left team score** in Garmin Connect all stay with the team that kicked off on the left of the screen, and the same goes for the right side.

Temporary exclusions stop counting during the half-time break and after full time: the rest of an exclusion is served at the start of the second half, as with temporary dismissals in the laws of the game.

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
| Undo the reset | Within 3 seconds, the same again: **short-press BACK**, tap the **bottom of the screen**, or swipe right (see [Undo](#undo)) |
| Change timer settings | Pause menu → **Settings** → **Goalie** |

Only a short BACK press made on the match screen itself resets the goalie timer. It keeps running when BACK closes Score Adjust Mode or the exclusion picker, and when BACK brings you back to the match from the pause menu or from another screen.

Holding BACK does nothing in Urban Football: on some watches, such as the fēnix 7 Pro, the watch itself uses a BACK hold (to show its glances). A BACK press counts as short when it is released within 0.7 s; a slightly longer press is ignored, without any vibration, so press and release BACK briskly.

When the timer reaches zero it enters **overtime** and a **vibration pulse** repeats every ~1 second until you reset the timer or pause the activity.

### Early Warning

Set **Goalie early warning** in Urban Football's app settings in Connect IQ to **15 s**, **30 s**, **1 min** or **2 min** to feel one short **double vibration** when that much goalie time is left. It is **off by default**.

- It fires once per goalie turn; resetting the timer or starting a new match re-arms it.
- It is skipped when the warning is as long as the goalie duration or longer (for example **1 min** with a 1-minute timer), so it never buzzes right after a reset.
- Pausing does not trigger or repeat it: after you resume, it still fires when the countdown reaches the chosen time, if it has not fired yet.
- Changing the setting during a match takes effect for the countdown in progress only if the new time is still ahead; otherwise it applies from the next goalie turn.
- If an exclusion ends at the same moment, its three long buzzes play first and the early warning follows a couple of seconds later.

### Reset on Conceded Goal

A common rule between friends: the team that concedes a goal changes goalie. To have the goalie timer follow it, set **Reset goalie timer when my team concedes** in Urban Football's app settings in Connect IQ and pick which score on the watch is your team's:

| Setting | Goalie timer restarts when |
|---|---|
| **Off** (default) | Never on a goal — reset it by hand as before |
| **My team: left score** | The **right** score goes up |
| **My team: right score** | The **left** score goes up |

- The countdown restarts from the full duration, exactly like a manual reset, and any overtime vibration stops.
- Goals scored by your own team leave the goalie timer alone.
- Undoing the goal within the 3-second undo window also puts the goalie timer back where it was. If you reset the timer by hand after the goal, that reset is kept; undoing that reset too goes back to the countdown from before the goal.
- The early warning follows the goalie timer: it is re-armed when the goal restarts the timer, and undoing the goal brings its state back, so a warning you already felt does not repeat and a warning still to come is not lost.
- With the [match timer](#match-timer) on, a goal your team concedes during the half-time break or after full time also restarts the goalie timer, which then shows the full duration and stays still until the second half kicks off. Undoing it puts back the time shown before, still stopped. If a goal comes just before the end of the first half and you undo it during the break, the goalie timer goes back to the time it had at half-time and continues from there in the second half.
- Lowering a score in Score Adjust Mode does not change the goalie timer.
- The setting has no effect when the goalie timer is turned off.

---

## Button Reference

All five physical buttons on the watch:

| Button | Short Press | Long Press |
|---|---|---|
| **START** (center) | Start / pause recording | — |
| **UP** (top-left) | +1 left score (within 3 s of a left goal or exclusion: undo it) | Enter Score Adjust Mode |
| **DOWN** (bottom-left) | +1 right score (within 3 s of a right goal or exclusion: undo it) | — |
| **BACK** (bottom-right) | Reset goalie timer (within 3 s of a reset: undo it) | — |
| **BACK** during the warm-up | Kick off the match | — |
| **BACK** in pause menu | Resume activity | — |
| **START** in Score Adjust Mode (exclusions or foul counter enabled) | Open the referee picker | — |
| **UP / DOWN** in the referee picker | Foul / exclusion / foul taken back for the left / right team, as shown on the game line | — |
| **START** in the referee picker | Next action (foul, exclusion, foul taken back), or close it when there is only one | — |
| **UP/DOWN** in goal timeline | Scroll one page | — |
| **BACK/START** in goal timeline | Back to pause menu | — |

---

## Save & Discard

After pausing, the pause menu offers:

- **Resume** — Continue recording.
- **Save** — Save the activity session to Garmin. A confirmation screen appears; press START to confirm.
- **Discard** — Throw away the session. A confirmation screen appears; press START to confirm.
- **Goals** — Review the [goal timeline](#goal-timeline), then return to the pause menu.
- **Matches** — See the scores of the matches played in this activity, and start a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)).

In both confirmation screens, press **DOWN** or **BACK** to go back to the pause menu instead.

### Final Score in Garmin Connect

When you save, the score shown on the watch is stored with the activity: **Left team score** and **Right team score** (the numbers on the left and right of the match screen). Corrections made with score undo or Score Adjust Mode are included.

After the watch syncs, open the activity in Garmin Connect: both values appear in the activity summary, with the data recorded by Urban Football. A discarded activity records nothing.

If you played several matches (see below), each match is a lap of the activity: the **Laps** tab shows the left and right team score of every match, and the activity summary shows the goals of all matches added up for each side.

With the [foul counter](#foul-counter) on when the recording starts, the activity also records **Left team fouls** and **Right team fouls** (activity summary: the whole activity; **Laps**: each lap).

---

## Several Matches in One Activity

Play several matches in a row without stopping the recording: each match keeps its own score and its own lap in Garmin Connect.

### Starting a New Match

1. At the end of a match, press **START** to pause.
2. Select **Matches** (one **UP** press from **Resume**) and press **START**, or tap it.
3. The match list opens. Press **START**, or tap the green **+** next to it.
4. The **New match?** screen asks for confirmation. Press **START**, or tap **+**, to confirm. Press **DOWN** or **BACK**, or tap the arrow, to go back to the list.

The new match starts right away: the recording resumes, the score goes back to **0 – 0**, and the game time and the goalie timer restart. With the match timer on, it starts again from the first half with the same duration, half-time and break. Running temporary exclusions are cleared, without their end-of-exclusion buzz, and the [goal timeline](#goal-timeline) starts empty. The match you just finished is closed with its score.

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
- The goalie timer pauses automatically when the activity is paused and resumes when you continue. The match timer does the same.
- Maximum score per side is 99 in each match.
