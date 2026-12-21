# Usage Guide

## Setup Flow

When you launch the app, these configuration screens appear before the main activity screen:

1. **Environment** — Choose **Outdoor** (GPS enabled) or **Indoor** (GPS off).
2. **Match Timer** — Choose **No** (default) to keep the game time counting up, or **Yes** to count the match down. If enabled, pick the **total** match duration (1–120 minutes, default 90; 1-minute steps up to 10, then 5-minute steps), then answer **Half-time**: **Yes** (default) splits it into two equal halves and asks for the break length, **No** plays it in one go. See [Match Timer](#match-timer).
3. **Goalie Timer** — Choose **Yes** to enable or **No** to disable. If enabled, pick a duration (1–99 minutes, default 7).
4. **Warm-up?** — Choose **Yes** to record a warm-up before kick-off (see [Warm-up Phase](#warm-up-phase-optional)), or keep **No** (preselected) to start the match directly.

Navigate these screens with the **UP/DOWN** buttons to move between options and **START** to confirm. You can also tap an option directly on the touchscreen. **BACK** (or a swipe right on touchscreen watches) returns to the previous screen, with the answer you gave there selected.

### Changing an Answer Before the Start

After the last question, the pre-start screen waits for **START**. Until you press it, nothing is recorded and you can still change any answer:

1. Short-press **BACK** (or swipe right) on the pre-start screen: the **Warm-up?** question comes back, with your answer selected.
2. Press **BACK** again to go further back, one question at a time, up to **Environment**. Every question shows the answer you gave.
3. Change what you need and confirm each question with **START** (or a tap) to reach the pre-start screen again. The match uses the answers you confirmed last: environment (GPS on or off), match timer, duration, half-time and break, goalie timer and its duration, warm-up.

**BACK** on the **Environment** question closes the app. Holding BACK on the pre-start screen does nothing, as on the match screen: press and release it briskly (within 0.7 s).

Once you have pressed **START**, BACK goes back to its usual job: it kicks off the match after a [warm-up](#warm-up-phase-optional) and resets the [goalie timer](#goalie-timer) during the match.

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

### Match Screen Layout

Choose what the live match screen shows large: on the watch, from **Settings** → **Layout** in the pause menu (see [Choosing the Layout on the Watch](#choosing-the-layout-on-the-watch)), or with **Match screen layout** in Urban Football's app settings in Connect IQ. Both places share the same setting: a layout chosen on the watch shows in the phone settings, and the other way round. It is remembered from one session to the next.

- **Large score** (default) — the score is large in the middle and the game time sits on a small line under it, exactly as before.
- **Large timer** — the game time is large in the middle of the screen, under a small **Game** label, and the score is smaller, right under the heart rate gauge. Handy when you referee and mostly need the time.

With **Large timer**:

- The goalie timer, the time of day, the exclusion countdowns (under each score), the team colors (behind each score) and the light or dark theme work as with **Large score**.
- The undo window, Score Adjust Mode and the exclusion picker still color the score. Their reminders (`Exclusion: START`, `Exclusion 2:00`) replace the small label only, so the game time stays on screen.
- What can still be [undone](#undo) turns gray as with **Large score**: the score after a goal, the countdown of an exclusion just started, the **Goalie** line after a reset. The large time itself never turns gray.
- The sizes adapt to the watch: on small screens (fēnix 7S, Instinct), or with the clock and exclusions on, the ball icon between the scores may become a short dash, then the time and the score step down a size; the time is never smaller than the score.
- With the [match timer](#match-timer) on, the large time is its countdown: the small label shows the period (for example **Period 1/2**, just **Game** without half-time) or **Break**, and at the end **Full time** takes the place of the time.
- While the [clock is stopped](#stopping-the-clock), the small label reads **Stopped** on the orange band; the large time keeps its color.
- When the [goal limit](#goal-limit) ends the match, **Full time** takes the place of the time, with or without the match timer; if a correction puts the match back on, the time comes back.
- On AMOLED watches, the reduced always-on screen also shows the game time large and the score smaller (see below).
- Tap zones and buttons do not change.

The watch applies a layout chosen in Connect IQ as soon as it receives the updated settings, even mid-match. Only the live match screen changes.

#### Choosing the Layout on the Watch

1. Pause the activity (**START**), select **Settings**, the last row of the pause menu (one **UP** press from **Resume**), and press **START**, or tap it.
2. Select **Layout**, the third row of the **Settings** menu (two **DOWN** presses from **Colors**), which shows the current layout under it, and press **START**, or tap it.
3. Choose **Large score** or **Large timer** with **UP**/**DOWN** and press **START**, or tap it. The **Settings** menu shows the new layout under **Layout**.
4. Press **BACK** for the pause menu and resume: the match screen shows the new layout at once, mid-match too.

- **BACK** on the layout screen keeps the layout as it was.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Layout** entry: their **Settings** row opens the goalie timer directly. Set the layout there with **Match screen layout** in Connect IQ.

### Team Colors

Give each team a color to see at a glance which team plays on which side: on the watch, from **Settings** → **Colors** in the pause menu (see [Choosing Colors on the Watch](#choosing-colors-on-the-watch)), or with **Left team color** and **Right team color** in Urban Football's app settings in Connect IQ. Both places offer **None** (default), **White**, **Black**, **Red**, **Orange**, **Yellow**, **Green**, **Sky blue**, **Blue**, **Purple**, and **Pink**, and they share the same setting: a color chosen on the watch shows in the phone settings, and the other way round.

- On the live match screen, each team's half of the score area, from the edge of the screen to the ball icon, takes the team's color. The score is drawn in black or white, whichever reads best on that color.
- On the light theme, white, yellow, and sky blue get a gray edge; on the dark theme, black and blue get a light gray edge, so every color stands out from the background.
- While a score is highlighted — the 3-second undo window, Score Adjust Mode, or the exclusion picker — its colored area empties to an outline and the score shows its usual gray or orange.
- The heart rate gauge, ball icon, game time, goalie timer, exclusion countdowns, and clock keep the theme's colors.
- With **None** on both sides, the screen looks exactly as before. You can also color one team only.
- The watch applies new colors as soon as it receives the updated settings, even mid-match. Colors appear on the live match screen only.
- Colors are remembered from one session to the next.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) cannot show colors: their **Settings** row has no **Colors** entry, and the Connect IQ settings have no effect there.
- The reduced always-on screen of AMOLED watches (see below) never shows team colors.

#### Choosing Colors on the Watch

1. Pause the activity (**START**), select **Settings**, the last row of the pause menu (one **UP** press from **Resume**), and press **START**, or tap it. The **Settings** menu opens on **Colors**, which shows the two current colors: press **START**, or tap it.
2. The **Colors** screen shows two rows: **Left** and **Right**, each with the team's color and its name. Press **UP**/**DOWN** (or swipe up/down) to choose a side and **START** to change it, or tap the side.
3. The list of colors opens on the team's current color, in the middle of the screen, with the colors before and after it above and below. Press **UP**/**DOWN**, or swipe up/down, to move through the list (it loops: after **Pink** comes **None**). Press **START** to pick the color in the middle, or tap any color shown.
4. Back on the **Colors** screen, the right side is selected, so setting both teams reads left then right. Press **BACK** (or swipe right) to return to the **Settings** menu, and **BACK** again for the pause menu.

- **BACK** in the list of colors keeps the team's color as it was.
- The **Settings** menu has six rows: **Colors**, **Goalie timer**, **Layout**, **Goal limit**, **Fouls** and **Winner stays**. When they do not all fit (smaller round screens), it shows three at a time and scrolls as you move, with a small arrow under the last row while more rows follow, as in the pause menu; tapping the arrow scrolls without opening anything.
- The new colors show on the match screen as soon as you resume, in the light or dark theme.
- **Left** and **Right** are the sides of the match screen: the color belongs to the team playing on that side. With [winner stays](#winner-stays), each side also shows its team's letter, and the color goes with that team.
- On watches without UP/DOWN buttons (Venu, vívoactive, Approach S70/S72…), tap the side, then tap the color, or swipe to it and press the top button.
- During the optional [warm-up](#warm-up-phase-optional), **START** opens the same pause menu: colors chosen there show on the match screen from kick-off.
- On AMOLED watches, if the screen dims into its always-on mode while the **Settings**, **Colors** or color list screen is open, the screen turns dim gray with thin color rings, like the reduced match screen.

### Always-On Screen (AMOLED Watches)

On watches with an AMOLED screen (for example Forerunner 965, 265 and 165, epix, Venu, fēnix 8 AMOLED), the watch can dim the screen into a low-power always-on mode. In that mode Garmin turns the screen off if an app lights up too much of it, so Urban Football switches the pre-start and match screens to a reduced black layout instead:

- the score (or the app name before kickoff), the game time and the goalie timer, in dim grey; with the [match timer](#match-timer) on, its line (period, break or full time, with the time left) replaces the game time, before kickoff too, and turns red while the [clock is stopped](#stopping-the-clock); with the **Large timer** layout, that time is drawn large under a small label and the score is smaller (while the clock is stopped, only the small label turns red);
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
| Stop the match clock, keep recording | Hold **START** until it vibrates during a half (match timer on, see [Stopping the Clock](#stopping-the-clock)) |

On pause, a menu appears with six options: **Resume**, **Save**, **Discard**, **Goals** (the [goal timeline](#goal-timeline)), **Matches** and **Settings** ([team colors](#choosing-colors-on-the-watch), [goalie timer](#changing-the-goalie-timer-from-the-pause-menu), [match screen layout](#choosing-the-layout-on-the-watch), [goal limit](#setting-the-goal-limit-on-the-watch), [fouls](#turning-the-counter-on-from-the-watch) and [winner stays](#winner-stays)). Use UP/DOWN to navigate and START to confirm, or tap an option. **Settings** is the last row: one **UP** press from **Resume** reaches it, a second one reaches **Matches**, and a third one **Goals**. When not every row fits on the screen, a small arrow under the last visible row shows that the list continues; tap it, swipe, or press DOWN to scroll.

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
| Change goalie timer settings | Pause menu → **Settings** → **Goalie timer** (the new duration applies from kick-off) |
| Team colors | Pause menu → **Settings** → **Colors** (they show from kick-off) |
| Large score or large timer | Pause menu → **Settings** → **Layout** (applies as soon as you resume) |
| Foul counter | Pause menu → **Settings** → **Fouls** (fouls are counted from kick-off) |
| Matches (pause menu) | Shows match 1 at 0 – 0; a new match can only be started after kick-off |

Only a short BACK press made on the **Warm-up** screen itself kicks off. Holding BACK does not, and neither does coming back to the warm-up with BACK from the pause menu or its settings.

On AMOLED watches, when the screen dims into its always-on mode during the warm-up, it shows only **Warm-up**, the warm-up time and, if enabled, the time of day.

In Garmin Connect the warm-up is saved as its own lap, and the match starts a new lap at kick-off, so the match lap's time, distance and heart rate only cover the match (with the match timer's half-time, the match laps are split as in [Laps per Half](#laps-per-half)). The activity totals still include the warm-up. The warm-up lap carries a 0 – 0 match score and is not counted as a match. If you save without kicking off, the activity contains only the warm-up lap.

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
- With the match timer, the half-time break, a [clock stoppage](#stopping-the-clock) and full time change nothing: a reset or an exclusion made there is undone the same way, and the goalie timer and exclusion countdowns stay stopped until play resumes. Stopping or restarting the clock does not end an undo window either. A reset undone just after the half-time whistle or the kick-off of the second half gives back exactly the goalie time of the replaced countdown.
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
- Exclusions pause with the activity (like the goalie timer) and resume when you resume it. With the match timer on, they also stop during the half-time break, while the [clock is stopped](#stopping-the-clock) and after full time. Saving or discarding the activity clears them, and so does starting a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)).
- While the picker is open, **START does not pause**; press it again once the picker is closed.
- Holding DOWN is not used: on fenix, epix and Forerunner watches it opens the watch's own music controls.
- Watches without UP/DOWN buttons (Venu, vívoactive, Approach S50/S70/S72, D2 Air X10): hold the bottom button (Score Adjust Mode, where available), press the top button, then tap the team's half; or hold the screen, then tap. Exclusions are not available there when the touchscreen is disabled.
- With the [foul counter](#foul-counter) also on, the picker opens on a foul: press **START** once to move on to the exclusion (the game line then shows `Exclusion 2:00`), then **UP** or **DOWN**. The reminder in Score Adjust Mode reads `Foul: START` instead, and START in the picker shows the next action instead of closing it (**BACK** or 5 seconds still close it).

---

## Foul Counter

Optional referee tool to count each team's accumulated fouls, as on a futsal scoreboard. Turn it on from the watch's pause menu (**Settings** → **Fouls**, see [below](#turning-the-counter-on-from-the-watch)), or enable **Foul counter** in Urban Football's app settings in Connect IQ and set **Foul limit per period** (1–10, default 5, the futsal value). Both places share the same settings. It is **off by default**; while off, the app behaves and looks exactly as before.

| Action | How |
|---|---|
| Count a foul for the **left** team | **Hold UP** (Score Adjust Mode), press **START**, then **UP**; or **hold the screen**, then tap the **left half** |
| Count a foul for the **right** team | The same, then **DOWN**, or tap the **right half** |
| Take back a foul counted by mistake | Within 3 seconds: press the same team's button again (or tap the same half) |
| Take a foul back later | Open the picker, press **START** until the game line shows `Foul -1`, then **UP** or **DOWN** |
| Close the picker | **BACK**, or wait 5 seconds |

Count the foul for the team that **committed** it.

### Turning the Counter On from the Watch

1. Pause the activity (**START**), select **Settings** (the last row of the pause menu) and press **START**.
2. Select **Fouls**, the fifth row (two **UP** presses from **Colors**): it shows the current limit (`Limit: 5`), or **No**. Press **START**, or tap it.
3. Answer **Yes** or **No**. After **Yes**, set the limit with **UP**/**DOWN** (or tap **+** / **−**), 1 to 10, and press **START**, or tap the value or the check mark.

- The counter works as soon as you resume, and the choice is saved at once to the same settings as Garmin Connect, so it is kept for the next sessions.
- **No** turns the counter off; the counts are kept and show again if you turn it back on during the activity.
- **BACK** goes back one screen and changes nothing; the **Settings** menu comes back on **Fouls**.
- Turned on from the pause menu, during an activity, the counter works on the watch at once, but that activity records no foul field in Garmin Connect (see [In Garmin Connect](#in-garmin-connect)): fouls are recorded from the next activity on.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Settings** menu (their **Settings** row opens the goalie timer directly): turn the counter on in Garmin Connect there.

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
- With the [match timer](#match-timer) on, minutes count the time played in the match, half-time break excluded: a goal 1:30 into the second half of a 2 × 45 match is **47'**. A goal entered during the break or after full time gets the last minute of the half or of the match (**45'**, **90'**), and one entered while the [clock is stopped](#stopping-the-clock) gets the minute at which it stopped.
- After the [goal limit](#goal-limit) has ended the match, with or without the match timer, a goal entered gets the minute in which the match ended.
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

Your answers are kept while the app stays open (going back through setup, including from the pre-start screen, shows them again) and reset to the defaults the next time it starts. If you go back and change the match duration, the proposed break follows it, unless you had set a different break yourself.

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
- With the **Large timer** [match screen layout](#match-screen-layout), the countdown is drawn large under a small **Period 1/2** (or **Break**) label, and **Full time** is shown large in its place.

The match timer does not depend on the goalie timer: resetting or reconfiguring the goalie timer never touches it. The goalie timer, however, stops with the ball: it is frozen during the half-time break, while the [clock is stopped](#stopping-the-clock) and after full time (no early warning or overtime pulse then), and runs again when play does. Pausing the activity pauses the match timer (half or break), and resuming continues it where it stopped. Settings changed during a match apply to the next match.

**Left** and **right** always mean the sides of the match screen, and they do not switch at half-time, even if the teams change ends on the pitch: the left score and **UP**, the left team color, **My team: left score** (goalie reset on a conceded goal) and **Left team score** in Garmin Connect all stay with the team that kicked off on the left of the screen, and the same goes for the right side.

Temporary exclusions stop counting during the half-time break and after full time: the rest of an exclusion is served at the start of the second half, as with temporary dismissals in the laws of the game.

### Stopping the Clock

For an injury, a lost ball or a discussion, stop the match clock without pausing the activity:

| Action | How |
|---|---|
| Stop the match clock | Hold **START** during a half until the watch vibrates (one long vibration, after 0.7 s), then let go |
| Restart it | Hold **START** again until it vibrates (one shorter vibration) |
| Pause the activity | Press **START** briefly, as always (during a stoppage too) |

- A press counts as a hold from 0.7 s: the clock stops (or restarts) at that moment, while you still hold START, and letting go afterwards does nothing more. During a half, a short press pauses as soon as you let go, so the watch can tell a press from a hold. Everywhere else (no match timer, before kick-off, warm-up, half-time break, full time, Score Adjust Mode, exclusion picker) START acts as soon as you press it, as before.
- While the clock is stopped, the match line reads **Stopped** with the time where it stopped, on an orange band (black band on monochrome Instinct watches); on the always-on screen of AMOLED watches it is red. The period number comes back when the clock restarts.
- With the **Large timer** [layout](#match-screen-layout), only the small label above the time reads **Stopped** on the band (red on the always-on screen); the large time keeps its color.
- The activity keeps recording: time, distance and heart rate go on in Garmin Connect. A stoppage starts no lap: with half-time, the half's lap covers it (see [Laps per Half](#laps-per-half)).
- What follows play stops too: the [temporary exclusion](#temporary-exclusions) countdowns and the [goalie timer](#goalie-timer) (no early warning or overtime pulse meanwhile), to the millisecond, and they restart with the clock. The warning before the end of the half and the end-of-half alerts come later by as long as the stoppage lasted.
- Goals still count during a stoppage, with the minute at which the clock stopped, and do not restart it. Score Adjust Mode, the exclusion picker and a goalie reset (**BACK**) work as usual; a goalie timer reset during the stoppage shows the full duration and starts when the clock restarts. An exclusion started during the stoppage keeps its full length until the clock restarts.
- Stopping or restarting the clock keeps the 3-second [undo](#undo) of the last goal, exclusion or goalie reset: undoing a reset made just before the stop puts back the countdown where it would have stopped, and undoing one made during the stoppage puts back the stopped value.
- Pausing during a stoppage keeps it: after **Resume** the clock is still stopped until you hold START again. Starting a new match, saving or discarding ends it, and so does the [goal limit](#goal-limit) when it ends the match during the stoppage.
- The clock can only be stopped during a half: not during the half-time break, after full time, before kick-off, or without the match timer (the count-up game time is the activity's own time). If the half ends while you are holding START, nothing happens (double short vibration).
- Watches without UP/DOWN buttons (Venu, vívoactive, Approach S50/S70/S72, D2 Air X10) use a hold of the top button themselves (controls menu): the clock stoppage is not available there for now, and START works exactly as before.

### Match Alerts

| Moment | Vibration |
|---|---|
| Warning before the end of a period | 2 short pulses |
| End of the first half (break starts) | 3 pulses |
| Second half starts (end of break) | 1 long pulse |
| Full time | 5 pulses |

Match alerts take priority over goalie overtime pulses: the goalie pulses pause while a match alert plays, then carry on.

### Laps per Half

With **Half-time: Yes**, the activity is split into laps at every whistle, so Garmin Connect shows the time, distance and heart rate of each half on its own. Nothing changes on the watch screen.

| Lap | Starts | Ends |
|---|---|---|
| Warm-up (if any) | START | kick-off |
| First half | kick-off | end of the first half |
| Break | end of the first half | second-half kick-off |
| Second half | second-half kick-off | full time |
| After the match | full time | **Save**, or a [new match](#several-matches-in-one-activity) |

- Each lap carries the score of the match at the end of the lap (**Left team score**, **Right team score**): the half-time score on the first half, the final score on the second half and on the time after the match. A goal entered during the break counts in the break lap. These lap scores are in the activity file; the Garmin Connect mobile app does not show these lap score columns by default (its laps tab lists time, distance and average speed).
- The watch closes each lap within a second of the whistle. Pausing the activity pauses the match timer, so a pause never ends a half, and the lap **Time** in Garmin Connect leaves the paused time out.
- A [clock stoppage](#stopping-the-clock) starts no lap: the activity keeps recording, so the half's lap also covers the stoppage, and its **Time** in Garmin Connect is the half's length plus the stoppages.
- Starting a new match closes the lap in progress (a half, the break or the time after the match) with the score of the match just finished; the new match gets its own laps.
- If you undo or remove a goal right after the end of a half, the lap of that half keeps it; the following laps and the activity summary do not.
- A [goal limit](#goal-limit) end closes the lap of the half (or of the break) like full time; if a correction then puts the match back on, no lap is added and the half goes on in the lap that started at the end.
- If you save straight after full time, the last lap only lasts a few seconds.

With **Half-time: No**, or without the match timer, there is no extra lap: the match is a single lap, as before.

---

## Goal Limit

A common rule when teams rotate: the match stops as soon as one team has scored a set number of goals, or when the time is up, whichever comes first. Set the number of goals (1–20) on the watch, from **Settings** → **Goal limit** in the pause menu (see [Setting the Goal Limit on the Watch](#setting-the-goal-limit-on-the-watch)), or with **Goal limit (0 = off)** in Urban Football's app settings in Connect IQ. Both places share the same setting. It is **off by default**; while off, the app behaves and looks exactly as before. The limit is remembered between sessions and applies to every match, new matches of the same activity included.

- It works with or without the [match timer](#match-timer): with it, the match ends at the limit or at full time, whichever comes first; without it, the match is "first to N goals".
- Before kick-off, the pre-start screen reminds you of it, for example **Goal limit: 2**, under the match timer line. On the smallest screens (Instinct with the time of day shown), the app name above it makes room for it when the lines would not fit otherwise. Nothing shows it on the match screen.
- Changing it during a match applies to that match at once: if a team already has that many goals, the match ends (with the activity paused, you see **Full time** when you resume). After the limit has ended a match, raising it above the score or setting it to **No** puts the match back on, as a [disallowed goal](#goal-disallowed) does.

### Setting the Goal Limit on the Watch

1. Pause the activity (**START**), select **Settings** (the last row of the pause menu) and press **START**.
2. Select **Goal limit**, the fourth row (three **DOWN** presses, or two **UP** presses from **Colors**): it shows the current limit, or **No**. Press **START**, or tap it.
3. Set the number of goals with **UP**/**DOWN** (or tap **+** / **−**): **No**, then 1 to 20. Press **START**, or tap the value or the check mark, to confirm.

- **BACK** leaves the limit unchanged; in both cases the **Settings** menu comes back on **Goal limit**.
- The new limit is saved at once to the same setting as Garmin Connect, so it is kept for the next sessions.
- It is available during the match and during the optional warm-up.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Settings** menu (their **Settings** row opens the goalie timer directly): set the limit in Garmin Connect there.

### When a Team Reaches the Limit

- The goal that reaches the limit keeps its [3-second undo window](#undo): undo it there and nothing ends. The match ends when the window closes: after 3 seconds, or sooner if you pause or open the exclusion picker.
- While **Score Adjust Mode** is open the match does not end: it waits until the mode closes, so a goal removed there never ends the match.
- Then it is exactly like full time on the clock: **5 pulses**, the game line shows **Full time** (with or without the match timer), the goalie timer and the temporary exclusions stop, and the activity keeps recording. Scores can still be changed; goals entered afterwards get the last minute of the match in the [goal timeline](#goal-timeline).
- If time runs out while that goal is still in its undo window, the match simply ends on time.
- A goalie timer reset or an exclusion made just before the end can still be [undone](#undo) after it, as after full time on the clock: the goalie timer then shows the time it would have had at the end, and stays stopped.
- If the limit is reached during the half-time break (a goal entered late), the match ends there: there is no second half.
- If the limit is reached while the [clock is stopped](#stopping-the-clock) (a goal during the stoppage, or the limit lowered in **Settings**), the match ends and the stoppage with it: the line shows **Full time**, not **Stopped**. The time played stops where the clock stopped.
- With **Half-time: Yes**, the end closes the lap of the half, or of the break, as full time does, and the time after the match gets its own lap (see [Laps per Half](#laps-per-half)). If the activity is paused at that moment, the lap closes when you resume.
- The [end-of-match summary](#end-of-match-summary) (**Save?**, **New match?**) shows the time played up to the end, and only the halves actually played: a match ended in the first half has a single half row.
- To play the next match, use **Matches** → **New match** in the pause menu, as after any match (see [Several Matches in One Activity](#several-matches-in-one-activity)).

### Goal Disallowed

If a correction in Score Adjust Mode leaves both teams under the limit again, the match goes on where it stopped, with **one long pulse**: the match timer (period or break), the goalie timer and the exclusions run again from the time they had when the match ended. The time the match spent over is not counted by them, as if the clock had been stopped. Without the match timer, the game time is the time since kick-off and keeps counting throughout.

A match that ended on time never starts again, whatever the score.

- If the match had ended during a clock stoppage, it goes on with the clock running: the stoppage does not come back (hold START to stop it again).
- With **Half-time: Yes**, a disallowed goal adds no lap: the half goes on in the lap that started at the end, so that half is split in two laps at the moment of the end.

---

## Goalie Timer

The goalie timer counts down from the configured duration while recording.

| Action | How |
|---|---|
| Reset timer | **Short-press BACK** or tap the **bottom of the screen** |
| Undo the reset | Within 3 seconds, the same again: **short-press BACK**, tap the **bottom of the screen**, or swipe right (see [Undo](#undo)) |
| Change timer settings | Pause menu → **Settings** → **Goalie timer** (see [below](#changing-the-goalie-timer-from-the-pause-menu)) |

Only a short BACK press made on the match screen itself resets the goalie timer. It keeps running when BACK closes Score Adjust Mode or the exclusion picker, and when BACK brings you back to the match from the pause menu or from another screen. Before the first **START**, BACK on the pre-start screen goes back to the setup questions instead (see [Changing an Answer Before the Start](#changing-an-answer-before-the-start)).

Holding BACK does nothing in Urban Football: on some watches, such as the fēnix 7 Pro, the watch itself uses a BACK hold (to show its glances). A BACK press counts as short when it is released within 0.7 s; a slightly longer press is ignored, without any vibration, so press and release BACK briskly.

When the timer reaches zero it enters **overtime** and a **vibration pulse** repeats every ~1 second until you reset the timer or pause the activity.

### Changing the Goalie Timer from the Pause Menu

1. Pause the activity (**START**), select **Settings** (the last row) and press **START**.
2. Select **Goalie timer**, the second row, which shows the current duration (or **No**), and press **START**. On monochrome Instinct watches, **Settings** opens it directly.
3. Answer **Yes** or **No**, as in the setup. After **Yes**, set the duration with **UP**/**DOWN** and press **START**.

- Confirming works like a reset: when you resume, the countdown restarts from the full duration, any overtime vibration stops and the early warning is re-armed. Pausing has already ended the [undo](#undo) windows, so no earlier goal or goalie reset can bring the previous countdown back, and nothing stays gray.
- **No** turns the goalie timer off; **Yes** turns it back on.
- **BACK** on these screens goes back one screen and changes nothing.
- During the optional warm-up the same menu is available; the new setting applies from kick-off.
- With the [match timer](#match-timer), a change made during the half-time break, a [clock stoppage](#stopping-the-clock) or after full time leaves the goalie timer stopped, showing the new full duration, until play resumes (the next half kicks off, or the clock is restarted); Resume does not start it earlier.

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
| **START** (center) | Start / pause recording | With the match timer, during a half: stop / restart the match clock |
| **UP** (top-left) | +1 left score (within 3 s of a left goal or exclusion: undo it) | Enter Score Adjust Mode |
| **DOWN** (bottom-left) | +1 right score (within 3 s of a right goal or exclusion: undo it) | — |
| **BACK** (bottom-right) | Reset goalie timer (within 3 s of a reset: undo it) | — |
| **BACK** on the pre-start screen | Back to the setup questions (**Warm-up?** first) | — |
| **BACK** during the warm-up | Kick off the match | — |
| **BACK** in pause menu | Resume activity | — |
| **START** in Score Adjust Mode (exclusions or foul counter enabled) | Open the referee picker | — |
| **UP / DOWN** in the referee picker | Foul / exclusion / foul taken back for the left / right team, as shown on the game line | — |
| **START** in the referee picker | Next action (foul, exclusion, foul taken back), or close it when there is only one | — |
| **UP/DOWN** in goal timeline | Scroll one page | — |
| **BACK/START** in goal timeline | Back to pause menu | — |
| **UP/DOWN** in Settings | Move between Colors, Goalie timer, Layout, Goal limit and Fouls | — |
| **START** in Settings | Open the selected entry | — |
| **BACK** in Settings | Back to the pause menu | — |
| **UP/DOWN** in Colors | Choose the left or right side | — |
| **START** in Colors | Open the list of colors of that side | — |
| **UP/DOWN** in the list of colors | Previous / next color | — |
| **START** in the list of colors | Pick the color in the middle | — |
| **BACK** in Colors / list of colors | Back to Settings / to Colors (no change) | — |
| **UP/DOWN** in Layout | Choose Large score or Large timer | — |
| **START** in Layout | Keep the selected layout, back to Settings | — |
| **BACK** in Layout | Back to Settings (no change) | — |
| **UP/DOWN** in Goal limit | One goal more / less (No below 1) | — |
| **START** / **BACK** in Goal limit | Confirm / leave unchanged, back to Settings | — |
| **UP/DOWN** in Winner stays | One team more / less (No below 3) | — |
| **START** / **BACK** in Winner stays | Confirm / leave unchanged, back to Settings | — |
| **UP** on **New match?** (winner stays) | The other team goes off (Next line changes) | — |

---

## Save & Discard

After pausing, the pause menu offers:

- **Resume** — Continue recording.
- **Save** — Save the activity session to Garmin. A confirmation screen appears with the [summary of the match](#end-of-match-summary); press START to confirm.
- **Discard** — Throw away the session. A confirmation screen appears; press START to confirm.
- **Goals** — Review the [goal timeline](#goal-timeline), then return to the pause menu.
- **Matches** — See the scores of the matches played in this activity, and start a new match (see [Several Matches in One Activity](#several-matches-in-one-activity)).
- **Settings** — Choose each team's color (see [Choosing Colors on the Watch](#choosing-colors-on-the-watch); not on monochrome Instinct watches), change the goalie timer (see [Changing the Goalie Timer from the Pause Menu](#changing-the-goalie-timer-from-the-pause-menu)), choose the match screen layout (see [Choosing the Layout on the Watch](#choosing-the-layout-on-the-watch); not on monochrome Instinct watches) set the goal limit (see [Setting the Goal Limit on the Watch](#setting-the-goal-limit-on-the-watch); not on monochrome Instinct watches) and turn on [winner stays](#winner-stays) (not on monochrome Instinct watches).

In both confirmation screens, press **DOWN** or **BACK** to go back to the pause menu instead.

### End-of-Match Summary

The **Save?** confirmation shows, under its question, the summary of the match you are about to save:

```
     Save?
    3  -  2
  Game: 90:00
 Period 1  2 - 1
 Period 2  1 - 1
```

- **Score** — the score on the match screen, left team on the left. With [team colors](#team-colors), a bar of each team's color sits under its score (black and blue get a light gray edge so they show on the black background; no bars on monochrome Instinct watches).
- **Time played** — the game time of the match, pauses excluded. With the [match timer](#match-timer), the half-time break is not counted: a full 2 × 45 match reads **90:00**; saved during the second half, it shows the time played so far.
- **Goals per half** — with a two-half match timer, one row per half played: the goals each team scored in it. A goal entered during the break counts in the first half, one entered after full time in the second, as on the [goal timeline](#goal-timeline). During the break only the first half is listed. Without the match timer, or with a single period, there are no rows.
- **Several matches** — when the activity holds more than one match, the time line names the match, for example **Match 3 · 52:13**: the summary covers the match being played, which is the last lap. The other matches are in **Matches**. On some watches (fēnix 7 Pro) the time line and the period rows then use a smaller font, so the match name fits next to the save icon; the question and the score stay where they are.

The buttons do not change: **START** (or the download icon) saves, **DOWN** or **BACK** (or the arrow) goes back to the pause menu. Nothing opens by itself at full time, and no extra press is needed.

The summary follows the score: undone goals and corrections made in Score Adjust Mode are already taken into account. If you save before kicking off (warm-up only), the confirmation shows the plain **Save?** question.

On small screens the rows are left out when they do not fit next to the icons and the Instinct's round subscreen (Instinct watches, very long translations): the score and the time played stay, the time alone if its label does not fit. If even they cannot fit, the confirmation shows the plain **Save?** question. On AMOLED watches in always-on mode, the summary is reduced to the score and the time played, in dim text that moves a few pixels every minute.

### Final Score in Garmin Connect

When you save, the score shown on the watch is stored with the activity: **Left team score** and **Right team score** (the numbers on the left and right of the match screen). Corrections made with score undo or Score Adjust Mode are included.

After the watch syncs, open the activity in Garmin Connect: both values appear in the activity summary, with the data recorded by Urban Football. A discarded activity records nothing.

If you played several matches (see below), each match is a lap of the activity, with the left and right team score of that match recorded in the lap, and the activity summary shows the goals of all matches added up for each side. The lap scores are in the activity file, but the Garmin Connect mobile app does not show these lap score columns by default (its laps tab lists time, distance and average speed). With the match timer's half-time, each half, the break and the time after the match are laps too (see [Laps per Half](#laps-per-half)).

With the [foul counter](#foul-counter) on when the recording starts, the activity also records **Left team fouls** and **Right team fouls** (activity summary: the whole activity; **Laps**: each lap).

---

## Several Matches in One Activity

Play several matches in a row without stopping the recording: each match keeps its own score and its own lap in Garmin Connect. With three teams or more taking turns, see [Winner Stays](#winner-stays).

### Starting a New Match

1. At the end of a match, press **START** to pause.
2. Select **Matches** (two **UP** presses from **Resume**) and press **START**, or tap it.
3. The match list opens. Press **START**, or tap the green **+** next to it.
4. The **New match?** screen asks for confirmation, with the [summary](#end-of-match-summary) of the match it closes (score, time played, goals per half). Press **START**, or tap **+**, to confirm. Press **DOWN** or **BACK**, or tap the arrow, to go back to the list.

The new match starts right away: the recording resumes, the score goes back to **0 – 0**, and the game time and the goalie timer restart. With the match timer on, it starts again from the first half with the same duration, half-time and break. Running temporary exclusions are cleared, without their end-of-exclusion buzz, and the [goal timeline](#goal-timeline) starts empty. The match you just finished is closed with its score.

Start the new match when it kicks off: until then, stay on the pause menu (the activity stays paused) or keep the previous match running.

### Match List

The **Matches** screen lists the matches of the activity, the latest first:

- the match being played, marked with a green ▶ and its current score;
- every finished match, with its number and final score.

Press **UP**/**DOWN** or swipe up/down to scroll when the list is longer than the screen. Press **BACK** (or swipe right) to return to the pause menu.

The list shows the latest 99 finished matches; every match, however many, keeps its own lap in Garmin Connect.

### What Garmin Connect Shows

- **Laps** — one lap per match, with its **Left team score** and **Right team score** recorded in the lap (the Garmin Connect mobile app does not show these lap score columns by default (its laps tab lists time, distance and average speed)). The last lap is the match on screen when you save. With the match timer's half-time, a match is split into its halves, the break and the time after the match, each lap with the match score at its end (see [Laps per Half](#laps-per-half)).
- **Activity summary** — **Left team score** and **Right team score** are the goals of all matches added up for each side.

If you save right after starting a new match, the last lap is that new match, at 0 – 0.

If you never start a new match, the activity has a single lap (or one per half, break and after-match time with half-time), with the match score in the summary as before (and in its last lap).

## Winner Stays

For sessions with three teams or more sharing one pitch: the winner of each match stays on, the loser goes off to the back of the queue and the next team comes on. The watch keeps track of the teams, the order they come on in and their wins. It is **off by default**; while off, every screen looks exactly as before.

It is available on color watches only: monochrome Instinct watches (Instinct E, Instinct 3 Solar) leave it out and ignore the setting.

### Turning It On

- On the watch: pause the activity (**START**), select **Settings** (the last row of the pause menu) and press **START**; then select **Winner stays**, the last row of the **Settings** menu (one **UP** press from **Colors**), with its podium icon: it shows the number of teams, or **No**. Press **START**, or tap it, and set the number with **UP**/**DOWN** (or tap **+** / **−**): **No**, then **3** to **6**. **START** (or a tap on the value or the check mark) confirms; **BACK** leaves it unchanged; in both cases the **Settings** menu comes back on **Winner stays**. It is available during the warm-up and during the match.
- Or with **Winner stays (number of teams)** in Urban Football's app settings in Connect IQ (**Off**, 3, 4, 5, 6).

Both places share the same setting, and it is remembered between sessions, so the next session starts with the same number of teams: set it back to **No** for a session with two teams.

The mode applies at once, even in the middle of an activity: the match being played becomes the first match of the rotation, team **A** on the left against team **B** on the right; the other teams (**C**, **D**…) wait in that order, and every team starts with no win.

### Teams and Sides

- Teams are named by letters, **A** to **F**. On the match screen, each team's letter sits beside the outer edge of its score (on its color, with [team colors](#team-colors)). With a two-digit score on a small screen there is no room left for it: the letter is then left out.
- [Team colors](#team-colors) belong to the teams, not to the sides: the **Colors** screen names the team playing on each side (**Left · C**), and a color chosen there is the color of that team, kept when it moves side or goes off. Colors of **A** and **B** are the **Left team color** and **Right team color** settings; colors of **C** to **F** are chosen on the watch, while the team plays, and remembered too.
- The winner keeps its side of the screen; the team that comes on takes the side of the team that goes off, as on the pitch.

### Starting the Next Match

The rotation happens when you start a new match (see [Starting a New Match](#starting-a-new-match)), whatever ended the match: full time, the [goal limit](#goal-limit), or simply your decision to start the next one. The score on the watch at that moment decides.

- Once the match is over (**Full time** on the clock or at the goal limit), **START** opens the pause menu on **Matches**: press **START** to open the list, **START** again for the **New match?** confirmation, and **START** to confirm. During play, the pause menu still opens on **Resume**.
- **New match?** shows, under the summary of the match it closes, the next match: **Next: A - C** (left team first).
- The loser goes off. After a draw, the team that has been on the pitch the longest (the one that stayed from the match before) goes off; at the first match, **A** goes off.
- To make the other team go off (penalties, another house rule), press **UP** on **New match?**, or tap the **Next** line: it changes to the other pairing. Press it again to come back.
- Starting a new match cannot be undone: its confirmation is there for that.

### Wins and Queue

**Matches** in the pause menu starts with the teams, under a **Wins** header: first the two teams on the pitch (marked ▶, left team first), then the waiting teams, numbered in the order they will come on, each with its number of wins. The matches follow, each with its two letters around the score (**3  A 2 - 1 B**). Scroll with **UP**/**DOWN** (or a swipe).

- A match is won by the score. A draw gives no win, even to the team that stays on.
- A win counts when the next match starts: the match being played is not counted yet.
- Matches played before the mode was turned on have no letters.

### Changing the Number of Teams

- **More teams**: the new letters join the back of the queue, with no win.
- **Fewer teams**: the highest letters leave the queue. A team that is playing finishes its match, then goes off and does not come back, whatever the result; its letter disappears from the list.
- **No**: the rotation stops and **New match** works as without the mode. Turning it on again starts a new rotation, **A** against **B**, with no wins.

### What Garmin Connect Shows

When the mode is on as the recording starts (the first **START**), each lap also records its teams: **Left team** and **Right team**, as numbers (**1** = A, **2** = B, … **6** = F), next to the lap's **Left team score** and **Right team score**. Turned on later, the activity keeps the score fields only. The activity summary still adds up the goals of each side of the screen, whatever team played there.

### Goalie Timer Reset on Conceded Goal

[Reset goalie timer when my team concedes](#reset-on-conceded-goal) stays tied to a side of the screen (**My team: left score** / **right score**). When your team changes side from one match to the next, change that setting, or reset the goalie timer by hand.

---

## Quick Reference

For the full Garmin store listing with features and controls, see the [Store Listing](store-listing/en.md) (available in [36 languages](store-listing/)).

---

## Tips

- Touchscreen input can be disabled in the app settings if you prefer buttons only.
- Button-triggered scores give a short vibration; screen taps do not.
- The goalie timer pauses automatically when the activity is paused and resumes when you continue. The match timer does the same.
- To stop only the match clock (injury, lost ball) and keep recording, hold START during a half instead of pressing it.
- Maximum score per side is 99 in each match.
