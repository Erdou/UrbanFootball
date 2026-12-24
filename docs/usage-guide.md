# Urban Football User Guide

Urban Football turns your Garmin watch into a scoreboard for five-a-side, futsal and street football.
It records the session as a soccer activity (time, distance, heart rate) while you keep the score with the buttons, and it times the goalie rotation.
A match clock with halves, referee tools (exclusions, fouls), several matches in one session and a "winner stays" rotation are there when you want them, and switched off until you do.

![Urban Football's match screen: heart rate gauge at the top, the score 2 – 1 in the middle, the game time and the yellow goalie countdown below](images/guide/match.png)

> The screens in this guide come from the Connect IQ simulator, on a fēnix 7 Pro in English. On your watch the heart rate gauge shows your heart rate. What changes on Instinct, touchscreen and AMOLED watches is listed in [Differences between watch models](#differences-between-watch-models). A shorter description of the app, in 36 languages, is in the [store listing](store-listing/en.md).

## Contents

1. [Quick start](#quick-start)
2. [Before the match](#before-the-match): setup questions, pre-start screen, warm-up
3. [During the match](#during-the-match): match screen, scoring, undo, Score Adjust Mode
4. [Match timer, goal limit and stopping the clock](#match-timer-goal-limit-and-stopping-the-clock)
5. [Goalie timer](#goalie-timer)
6. [Referee mode: exclusions and fouls](#referee-mode-exclusions-and-fouls)
7. [Several matches and winner stays](#several-matches-and-winner-stays)
8. [Pause menu and Settings](#pause-menu-and-settings): goal timeline, team colors, layout
9. [Saving, and what Garmin Connect shows](#saving-and-what-garmin-connect-shows)
10. [Always-on screen (AMOLED watches)](#always-on-screen-amoled-watches)
11. [App settings in Garmin Connect](#app-settings-in-garmin-connect): theme, time of day, touchscreen
12. [Reference](#reference): [buttons](#buttons), [touch zones](#touch-zones), [all settings and their defaults](#all-settings-and-their-defaults), [differences between watch models](#differences-between-watch-models), [FAQ and tips](#faq-and-tips)

---

## Quick start

On a five-button watch (fēnix, epix, Forerunner, Instinct…), Urban Football uses **START** (top right), **BACK** (bottom right), **UP** (middle left) and **DOWN** (bottom left). On the match screen, **UP** scores for the team on the left of the screen and **DOWN** for the team on the right.

1. From the watch face, press **START** and choose **UrbanFootball** in the list of activities and apps.
2. **Type**: choose **Outdoor** (GPS on) or **Indoor** (GPS off) with **UP**/**DOWN** and press **START**.

   ![The Type question: Outdoor selected, Indoor below it](images/guide/setup-type.png)

3. **Match timer**: keep **No** for a game time that simply counts up (choose **Yes** for a countdown with halves, see [Match timer](#match-timer)), and press **START**.

   ![The Match timer question with No selected](images/guide/setup-match-timer.png)

4. **Goalie timer**: keep **Yes** and press **START**, then set the **Goalie duration** (7 min by default) with **UP**/**DOWN** and press **START**.

   ![The Goalie timer question with Yes selected](images/guide/setup-goalie-timer.png) ![The Goalie duration screen: 7 min between minus and plus, a check mark at the top right](images/guide/setup-goalie-duration.png)

5. **Warm-up?**: keep **No** and press **START** (see [Warm-up](#warm-up) for the other answer).

   ![The Warm-up? question with No selected](images/guide/setup-warm-up.png)

6. The pre-start screen sums up your choices. Nothing is recorded yet. Press **START** at kick-off: the recording starts and the match screen appears.

   ![The pre-start screen: ball icon, Urban Football, Goalie: 07:00 in yellow and a green arc next to START](images/guide/pre-start.png)

7. Score with **UP** (left team) and **DOWN** (right team), or tap the left or right half of the screen on a touchscreen watch.
8. Wrong button? Press the **same** button again within 3 seconds: the goal is taken back. While a goal can still be undone, its score is gray.

   ![Just after a goal for the right team: the 1 on the right is gray for 3 seconds](images/guide/match-undo.png)

9. Goalie change: press **BACK** briefly. The goalie countdown starts again from the full duration. When it reaches zero, the watch vibrates every second until you reset it.
10. Press **START** to pause. The pause menu offers **Resume**, **Save**, **Discard**, **Goals**, **Matches** and **Settings**; **BACK** resumes.

    ![The pause menu: TIMER with the activity time, a red ring, Resume selected, then Save and Discard, and an arrow because the list continues](images/guide/pause-menu.png)

11. To finish, select **Save** (one **DOWN** press) and press **START**. The **Save?** screen shows the match summary: press **START** again. **Activity saved** appears and the app closes; the activity syncs to Garmin Connect like any other.

    ![The Save? confirmation with the summary of a two-half match: 2 – 1, Game: 02:00, the score of each period](images/guide/save-confirm.png)

> **Never hold BACK or DOWN.** Many watches use those holds themselves (glances, music controls), so Urban Football gives them no job: press and release **BACK** briskly. The only button holds the app uses are **UP** ([Score Adjust Mode](#score-adjust-mode)) and, with the match timer, **START** ([stopping the clock](#stopping-the-clock), whistling in [added time](#added-time)).

---

## Before the match

### Setup questions

Each time you start Urban Football, a few questions come before the match. Move with **UP**/**DOWN** and confirm with **START**, or tap an answer on a touchscreen watch. **BACK** (or a swipe right) goes back to the previous question, with the answer you gave there selected. **BACK** on the first question, **Type**, closes the app.

| Question | Answers | Preselected |
|---|---|---|
| **Type** | **Outdoor** (GPS on) or **Indoor** (GPS off) | Outdoor |
| **Match timer** | **Yes** (the match counts down) or **No** (the game time counts up) | No |
| **Added time?** (Match timer **Yes**) | **Yes**: each period goes on past zero until you whistle its end; **No**: it ends on its own at zero (see [Added time](#added-time)) | Yes the first time, then your last answer |
| **Match duration** (Match timer **Yes**) | Total length of the match, 1–120 min: 1-minute steps up to 10, then 5-minute steps | 90, or the **Default match length** app setting |
| **Half-time** (Match timer **Yes**) | **Yes**: two equal halves and a break; **No**: one period | Yes |
| **Break duration** (Half-time **Yes**) | 1–30 min | Match length ÷ 6, rounded to the nearest minute (90 → 15) |
| **Goalie timer** | **Yes** or **No** | Yes |
| **Goalie duration** (Goalie timer **Yes**) | 1–99 min | 7 |
| **Warm-up?** | **Yes** (record a warm-up before kick-off) or **No** | No |

On the duration screens, **UP**/**DOWN** (or a tap on **+** / **−**) change the value, and **START** (or a tap on the value or on the check mark) confirms.

![The Match duration screen: 90 min between minus and plus](images/guide/setup-match-duration.png)

- Your answers are kept while the app stays open (going back through the questions, from the pre-start screen too, shows them again) and go back to the defaults the next time the app starts. Only **Added time?** is remembered from one session to the next.
- If you go back and change the match duration, the proposed break follows it, unless you had set a different break yourself.
- Outdoor turns the GPS on for the activity's distance and track; Indoor keeps it off.

### Pre-start screen

After the last question, the pre-start screen waits for **START**. It shows the app name, the goalie duration in yellow and a green arc next to the **START** button. With the [match timer](#match-timer), the first half is shown too, for example **Period 1/2: 45:00** (just **Game: 90:00** without half-time), and a [goal limit](#goal-limit) kept from an earlier session is recalled under it (**Goal limit: 5**), so it cannot end a match by surprise.

![Pre-start screen with a 90-minute match timer and a goal limit: Period 1/2: 45:00, Goal limit: 5, Goalie: 07:00](images/guide/pre-start-match-timer.png)

#### Changing an answer before the start

Until you press **START**, nothing is recorded and you can still change any answer:

1. Short-press **BACK** (or swipe right) on the pre-start screen: the **Warm-up?** question comes back, with your answer selected.
2. Press **BACK** again to go further back, one question at a time, up to **Type**. Every question shows the answer you gave.
3. Change what you need and confirm each question with **START** (or a tap) to reach the pre-start screen again. The match uses the answers you confirmed last: type (GPS on or off), match timer, added time, duration, half-time and break, goalie timer and its duration, warm-up.

Holding **BACK** on the pre-start screen does nothing, as on the match screen: press and release it briskly (within 0.7 s). Once you have pressed **START**, **BACK** goes back to its usual job: it kicks off the match after a [warm-up](#warm-up) and resets the [goalie timer](#goalie-timer) during the match.

### Warm-up

Answer **Yes** to **Warm-up?** to record your warm-up before the match. With **No** (preselected), **START** on the pre-start screen kicks off the match directly.

With **Yes**:

1. Press **START** on the pre-start screen. Recording begins (GPS, heart rate) and the **Warm-up** screen shows your heart rate and how long you have been warming up. The game time and the goalie timer do not run, the score cannot change, and no exclusion or foul can be given.
2. Short-press **BACK** to kick off. The screen reminds you with **BACK: kick-off** and a green arc next to the **BACK** button. The match starts from 00:00 with the usual start cue, exactly as if you had pressed **START** without a warm-up.

![The Warm-up screen: heart rate, Warm-up, the warm-up time, BACK: kick-off and a green arc next to BACK](images/guide/warm-up.png)

| During the warm-up | How |
|---|---|
| Kick off the match | Short-press **BACK** (physical button only: swipes and taps do nothing) |
| Pause, save or discard | Press **START**, as during the match |
| Goalie timer | Pause menu → **Settings** → **Goalie timer** (the new duration applies from kick-off) |
| Team colors | Pause menu → **Settings** → **Colors** (they show from kick-off) |
| Large score or large timer | Pause menu → **Settings** → **Layout** (applies as soon as you resume) |
| Goal limit, fouls, winner stays | Pause menu → **Settings** (fouls are counted from kick-off) |
| **Matches** (pause menu) | Shows match 1 at 0 – 0; a new match can only be started after kick-off |

- Only a short **BACK** press made on the **Warm-up** screen itself kicks off. Holding **BACK** does not, and neither does coming back to the warm-up with **BACK** from the pause menu or its settings.
- With the [match timer](#match-timer), its countdown starts at this kick-off, not when the warm-up starts: the warm-up never eats into the first half.
- In Garmin Connect the warm-up is its own lap, and the match starts a new lap at kick-off (see [Laps](#laps)).
- On AMOLED watches, when the screen dims into its always-on mode during the warm-up, it shows only **Warm-up**, the warm-up time and, if enabled, the time of day.

---

## During the match

### The match screen

![The match screen in the light theme: heart rate gauge, 2 – 1 with the ball icon between the scores, Game: 00:45, Goalie: 06:15](images/guide/match.png)

- **Heart rate gauge** at the top, colored by heart rate zone, with your heart rate.
- **Score**: the left team's score on the left, the right team's on the right, the ball icon between them. Left and right are the sides of the screen, and they never switch (see [Left and right](#left-and-right)).
- **Game line**: the game time since kick-off, pauses excluded (**Game: 12:34**), or the [match timer](#match-timer) countdown.
- **Goalie line** (if the goalie timer is on): the goalie countdown, red and negative in overtime.
- **Time of day** at the bottom, unless you [turn it off](#time-of-day).
- Optional: [team colors](#team-colors), [exclusion countdowns](#temporary-exclusions) and [foul lamps](#foul-counter). The [layout](#match-screen-layout) can show the time large instead of the score, and the [theme](#match-screen-theme) can be dark.

### Scoring

| | Left team | Right team |
|---|---|---|
| Buttons | Press **UP** | Press **DOWN** |
| Touchscreen | Tap the left half of the screen | Tap the right half of the screen |

- The score only changes while recording: not on the pre-start screen, during the warm-up or while paused.
- A goal gives no vibration; undoing one gives a short one.
- Each side's score goes up to 99 in each match.
- Every goal is stamped with the game time in the [goal timeline](#goal-timeline).
- The bottom 30% of the screen is not a scoring zone: a tap there resets the goalie timer (see [Touch zones](#touch-zones)).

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
- During the 3 seconds after a goal, the other team's button and half do nothing: a goal for the other side goes in once the gray is gone.
- The goalie reset has its own 3 seconds: after a goal followed by a reset, both can still be undone.
- Pausing, opening Score Adjust Mode or the referee picker, and starting a new match end every undo window.
- With the match timer, the half-time break, a [clock stoppage](#stopping-the-clock) and full time change nothing: a reset or an exclusion made there is undone the same way, and the goalie timer and exclusion countdowns stay stopped until play resumes. Stopping or restarting the clock does not end an undo window either. A reset undone just after the half-time whistle or the kick-off of the second half gives back exactly the goalie time of the replaced countdown.
- Starting a new match cannot be undone (its confirmation screen is there for that), and neither can the kick-off after the warm-up.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no gray: the countdown, the foul lamp and the **Goalie** line stay as they are, and the vibration is the only cue. Undoing works the same.

### Score Adjust Mode

To take a goal off later than 3 seconds after it (a goal disallowed, a goal counted twice):

1. **Hold UP** until the left score turns orange: Score Adjust Mode is open, on the left score.
2. Press **UP** to select the other score (and back).
3. Press **DOWN** to take one goal off the selected score. The most recent goal of that side leaves the [goal timeline](#goal-timeline).
4. Short-press **BACK**, hold **UP** again, or wait 5 seconds to leave. Leaving with **BACK** does not reset the goalie timer; holding **BACK** does not close the mode.

![Score Adjust Mode: the left score in orange](images/guide/match-score-adjust.png)

- **START** in Score Adjust Mode takes one goal off too, unless [exclusions or the foul counter](#referee-mode-exclusions-and-fouls) are on: it then opens the referee picker. It never pauses the activity.
- Taps on the score do nothing while the mode is open.
- Lowering a score never restarts the goalie timer.

### Pausing and resuming

Press **START** to pause: the recording, the game time, the goalie timer and the match timer stop, and the [pause menu](#pause-menu) opens. Choose **Resume** (or press **BACK**) to go on where you stopped, with the usual start cue. With the match timer on, a pause never ends a half: the countdown waits for you.

---

## Match timer, goal limit and stopping the clock

### Match timer

By default the game time counts up from kick-off. To count the match down instead, answer **Yes** to **Match timer** during the setup:

- **Match duration** is the total length of the match, 1–120 minutes: **UP**/**DOWN** (or **+** / **−**) move by 1 minute up to 10, then by 5 minutes. It starts at 90, or at **Default match length** from the [app settings](#app-settings-in-garmin-connect).
- **Half-time: Yes** splits it into two equal halves (90 → 2 × 45:00, 45 → 2 × 22:30), then **Break duration** sets the half-time break (1–30 minutes): 15 minutes for a 90-minute match, in proportion otherwise (match length ÷ 6, rounded to the nearest minute: 60 → 10, 45 → 8, 30 → 5), at least 1 minute. **No** plays a single period of the full length.

With the match timer on, the game line counts down:

| Moment | Game line |
|---|---|
| Before kick-off (pre-start screen) | **Period 1/2: 45:00** (just **Game: 90:00** without half-time) |
| During a half | **Period 1/2: 44:12**, then **Period 2/2** (**Game** without half-time) |
| [Added time](#added-time) | **Period 1/2: +01:12**: the time played since the half reached zero |
| Half-time break | **Break** and the time left; the second half starts on its own when the break ends |
| After the last period | **Full time**: the activity keeps recording and scores can still be changed until you pause and save |

![A half being played: 1 – 1, Period 1/2: 44:11](images/guide/match-timer-period.png) ![Half-time break: Break and the time left](images/guide/match-timer-break.png) ![Full time: the score 2 – 1, Full time on the game line, the goalie timer stopped](images/guide/match-full-time.png)

- **START** on the pre-start screen kicks off the first half (after a [warm-up](#warm-up), **BACK** does).
- Pausing the activity pauses the match timer (half or break), and resuming continues it where it stopped.
- The match timer does not depend on the goalie timer: resetting or reconfiguring the goalie timer never touches it. The goalie timer, however, stops with the ball: it is frozen during the half-time break, while the [clock is stopped](#stopping-the-clock) and after full time (no early warning or overtime pulse then), and runs again when play does.
- Temporary exclusions stop counting during the half-time break and after full time: the rest of an exclusion is served at the start of the second half, as with temporary dismissals in the laws of the game.
- With the **Large timer** [layout](#match-screen-layout), the countdown is drawn large under a small **Period 1/2** (or **Break**) label, and **Full time** is shown large in its place.
- Settings changed during a match apply to the next match.
- With half-time, every half, the break and the time after the match are separate laps in Garmin Connect (see [Laps](#laps)).

#### The whistle

Near the end of each period, the ball between the scores turns into a whistle: 5 minutes before the end in a 90-minute match, in proportion otherwise (match length ÷ 18: 3 min 20 s for 60 minutes, 33 s for 10). It stays until the period ends, added time included. It shows with or without added time, and there is no setting for it. When the **Large timer** layout replaces the ball with a dash (small round screens), the dash stays.

#### Added time

With **Added time?** on **Yes**, a period does not stop at zero: the watch vibrates as usual, then the game line counts the time played past the end (**Period 1/2: +01:12**, up to **+99:59**). Play goes on, and so do the goalie timer and the exclusions. You are the one who whistles the end:

| To whistle | Do |
|---|---|
| Half-time | Hold **START** until the watch vibrates (0.7 s), or tap the whistle on the screen. The break then starts, with its full length |
| The end of the match | Press **START**, or tap the whistle: the activity pauses and its menu opens, for **Save** or **Matches** |

- During the first half's added time, the game line shows for a moment, every few seconds, how to whistle: **Hold START: half-time** (**Tap whistle: half-time** on watches without UP/DOWN buttons). Where it is too long for the screen, it shows in two parts.
- The whistle on the screen only acts from zero on. Before that, a tap on it does nothing (double short vibration), so it never ends a half early.
- On watches without UP/DOWN buttons, holding the lower half of the screen whistles too.
- At the end of the match, holding **START** whistles without pausing: **Full time** shows and the activity keeps recording, for a cool-down for example.
- A short **START** during the first half's added time pauses the activity, as always; it does not whistle half-time.
- A goal in added time reads **45+2'** in the [goal timeline](#goal-timeline), and the second half still starts at **46'**.
- The [clock cannot be stopped](#stopping-the-clock) in added time.
- With **Disable touchscreen** on, watches without UP/DOWN buttons have no way to whistle: the question is not asked and periods end on their own at zero.

#### Match alerts

| Moment | Vibration |
|---|---|
| Warning before the end of a period (**Warning before period end**, 2 min by default, 0 = off) | 2 short pulses |
| First half at zero (the break starts, or [added time](#added-time)) | 3 pulses |
| Second half starts (end of break) | 1 long pulse |
| Last period at zero (full time, or [added time](#added-time)) | 5 pulses |
| You whistle the end of a period in added time | 1 long vibration |

Match alerts take priority over goalie overtime pulses: the goalie pulses pause while a match alert plays, then carry on.

#### Left and right

**Left** and **right** always mean the sides of the match screen, and they do not switch at half-time, even if the teams change ends on the pitch: the left score and **UP**, the left team color, **My team: left score** (goalie reset on a conceded goal) and **Left team score** in Garmin Connect all stay with the team that kicked off on the left of the screen, and the same goes for the right side.

### Stopping the clock

For an injury, a lost ball or a discussion, stop the match clock without pausing the activity (match timer on). On watches without UP/DOWN buttons, hold the lower half of the screen instead of **START** (see the last point below):

| Action | How |
|---|---|
| Stop the match clock | Hold **START** during a half until the watch vibrates (one long vibration, after 0.7 s), then let go |
| Restart it | Hold **START** again until it vibrates (one shorter vibration) |
| Pause the activity | Press **START** briefly, as always (during a stoppage too) |

![Clock stopped: Stopped: 44:10 on an orange band](images/guide/match-clock-stopped.png)

- A press counts as a hold from 0.7 s: the clock stops (or restarts) at that moment, while you still hold **START**, and letting go afterwards does nothing more. During a half, a short press pauses as soon as you let go, so the watch can tell a press from a hold. Everywhere else (no match timer, before kick-off, warm-up, half-time break, full time, Score Adjust Mode, referee picker) **START** acts as soon as you press it.
- While the clock is stopped, the game line reads **Stopped** with the time where it stopped, on an orange band (black band on monochrome Instinct watches; red text on the always-on screen of AMOLED watches). The period number comes back when the clock restarts. With the **Large timer** [layout](#match-screen-layout), only the small label above the time reads **Stopped** on the band (red on the always-on screen); the large time keeps its color.
- The activity keeps recording: time, distance and heart rate go on in Garmin Connect. A stoppage starts no lap: the half's lap covers it.
- What follows play stops too: the [exclusion](#temporary-exclusions) countdowns and the [goalie timer](#goalie-timer) (no early warning or overtime pulse meanwhile), to the millisecond, and they restart with the clock. The warning before the end of the half and the end-of-half alerts come later by as long as the stoppage lasted.
- Goals still count during a stoppage, with the minute at which the clock stopped, and do not restart it. Score Adjust Mode, the referee picker and a goalie reset (**BACK**) work as usual; a goalie timer reset during the stoppage shows the full duration and starts when the clock restarts. An exclusion started during the stoppage keeps its full length until the clock restarts.
- Stopping or restarting the clock keeps the 3-second [undo](#undo) of the last goal, exclusion or goalie reset: undoing a reset made just before the stop puts back the countdown where it would have stopped, and undoing one made during the stoppage puts back the stopped value.
- Pausing during a stoppage keeps it: after **Resume** the clock is still stopped until you hold **START** again. Starting a new match, saving or discarding ends it, and so does the [goal limit](#goal-limit) when it ends the match during the stoppage.
- The clock can only be stopped during a half: not in [added time](#added-time), during the half-time break, after full time, before kick-off, or without the match timer (the count-up game time is the activity's own time). If the half ends while you are holding **START**, nothing happens (double short vibration).
- Watches without UP/DOWN buttons (Venu, vívoactive, Approach S50/S70/S72, D2 Air X10) use a hold of the top button themselves (controls menu), so **START** works as usual there. To stop the clock, **keep a finger on the lower half of the screen**, on the match time for example, until the watch vibrates (about 1.5 s); do the same to restart it. That hold never resets the goalie timer, even when you let go too early or start on the goalie line: only a tap there resets it. It is not available when the touchscreen is disabled.

### Goal limit

A common rule when teams rotate: the match stops as soon as one team has scored a set number of goals, or when the time is up, whichever comes first. It is **off by default**.

Set the number of goals (1–20) on the watch, from **Settings** → **Goal limit** in the pause menu, or with **Goal limit (0 = off)** in the [app settings](#app-settings-in-garmin-connect). Both places share the same setting, which is remembered between sessions and applies to every match, new matches of the same activity included.

1. Pause (**START**), select **Settings** (one **UP** press from **Resume**) and press **START**.
2. Select **Goal limit**, the fourth row (three **DOWN** or three **UP** presses from **Colors**): it shows the current limit, or **No**. Press **START**, or tap it.
3. Set the number of goals with **UP**/**DOWN** (or tap **+** / **−**): **No**, then 1 to 20. Press **START**, or tap the value or the check mark, to confirm.

![The Goal limit screen: 5 between minus and plus](images/guide/settings-goal-limit.png)

- **BACK** leaves the limit unchanged; in both cases the **Settings** menu comes back on **Goal limit**.
- The new limit is saved at once to the same setting as Garmin Connect.
- It is available during the match and during the optional warm-up.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Settings** menu (their **Settings** row opens the goalie timer directly): set the limit in Garmin Connect there.
- It works with or without the [match timer](#match-timer): with it, the match ends at the limit or at full time, whichever comes first; without it, the match is "first to N goals".
- Before kick-off, the pre-start screen reminds you of it (**Goal limit: 5**), under the match timer line. On the smallest screens (Instinct with the time of day shown), the app name above it makes room for it when the lines would not fit otherwise. Nothing shows it on the match screen.
- Changing it during a match applies to that match at once: if a team already has that many goals, the match ends (with the activity paused, you see **Full time** when you resume). After the limit has ended a match, raising it above the score or setting it to **No** puts the match back on, as a disallowed goal does (below).

#### When a team reaches the limit

- The goal that reaches the limit keeps its [3-second undo window](#undo): undo it there and nothing ends. The match ends when the window closes: after 3 seconds, or sooner if you pause or open the referee picker.
- While Score Adjust Mode is open the match does not end: it waits until the mode closes, so a goal removed there never ends the match.
- Then it is exactly like full time on the clock: **5 pulses**, the game line shows **Full time** (with or without the match timer), the goalie timer and the temporary exclusions stop, and the activity keeps recording. Scores can still be changed; goals entered afterwards get the last minute of the match in the [goal timeline](#goal-timeline).
- If time runs out while that goal is still in its undo window, the match simply ends on time.
- A goalie timer reset or an exclusion made just before the end can still be [undone](#undo) after it, as after full time on the clock: the goalie timer then shows the time it would have had at the end, and stays stopped.
- If the limit is reached during the half-time break (a goal entered late), the match ends there: there is no second half.
- If the limit is reached while the [clock is stopped](#stopping-the-clock) (a goal during the stoppage, or the limit lowered in **Settings**), the match ends and the stoppage with it: the line shows **Full time**, not **Stopped**. The time played stops where the clock stopped.
- With **Half-time: Yes**, the end closes the lap of the half, or of the break, as full time does, and the time after the match gets its own lap (see [Laps](#laps)). If the activity is paused at that moment, the lap closes when you resume.
- The [end-of-match summary](#end-of-match-summary) (**Save?**, **New match?**) shows the time played up to the end, and only the halves actually played: a match ended in the first half has a single half row.
- To play the next match, use **Matches** → **New match** in the pause menu, as after any match (see [Several matches and winner stays](#several-matches-and-winner-stays)).

#### Goal disallowed

If a correction in Score Adjust Mode leaves both teams under the limit again, the match goes on where it stopped, with **one long pulse**: the match timer (period or break), the goalie timer and the exclusions run again from the time they had when the match ended. The time the match spent over is not counted by them, as if the clock had been stopped. Without the match timer, the game time is the time since kick-off and keeps counting throughout.

- A match that ended on time never starts again, whatever the score.
- If the match had ended during a clock stoppage, it goes on with the clock running: the stoppage does not come back (hold **START** to stop it again).
- With **Half-time: Yes**, a disallowed goal adds no lap: the half goes on in the lap that started at the end, so that half is split in two laps at the moment of the end.

---

## Goalie timer

When the goalie timer is on, the **Goalie** line counts down from its duration (7 minutes by default) while recording, so you know when to change goalie.

| Action | How |
|---|---|
| Reset it (new goalie) | Short-press **BACK**, tap the bottom of the screen, or swipe right (one vibration) |
| Undo the reset | Within 3 seconds, the same again (see [Undo](#undo)) |
| Change its duration, or turn it off | Pause menu → **Settings** → **Goalie timer** (below) |

When it reaches zero, it enters **overtime**: the line turns red and counts up with a minus sign, and a **vibration pulse** repeats about every second until you reset the timer or pause the activity.

![Goalie overtime with a 1-minute goalie timer: Goalie: -00:09 in red](images/guide/match-goalie-overtime.png)

- Only a short **BACK** press made on the match screen itself resets the goalie timer. It keeps running when **BACK** closes Score Adjust Mode or the referee picker, and when **BACK** brings you back to the match from the pause menu or from another screen. Before the first **START**, **BACK** on the pre-start screen goes back to the setup questions instead.
- Holding **BACK** does nothing in Urban Football: on some watches, such as the fēnix 7 Pro, the watch itself uses a **BACK** hold (to show its glances). A **BACK** press counts as short when it is released within 0.7 s; a slightly longer press is ignored, without any vibration, so press and release **BACK** briskly.
- The goalie timer pauses with the activity and resumes with it.
- With the [match timer](#match-timer), it is frozen during the half-time break, while the clock is stopped and after full time.

### Changing the goalie timer during the match

1. Pause (**START**), select **Settings** (one **UP** press from **Resume**) and press **START**.
2. Select **Goalie timer**, the second row, which shows the current duration (or **No**), and press **START**. On monochrome Instinct watches, **Settings** opens it directly.
3. Answer **Yes** or **No**, as in the setup. After **Yes**, set the duration with **UP**/**DOWN** and press **START**.

- Confirming the setting already in use (same duration, or **No** when the timer is off) changes nothing: the countdown, or the overtime, continues where it was when you resume.
- Confirming a change works like a reset: when you resume, the countdown restarts from the full duration, any overtime vibration stops and the early warning is re-armed. Pausing has already ended the [undo](#undo) windows, so no earlier goal or goalie reset can bring the previous countdown back, and nothing stays gray.
- **No** turns the goalie timer off; **Yes** turns it back on.
- **BACK** on these screens goes back one screen and changes nothing.
- During the optional warm-up the same menu is available; the new setting applies from kick-off.
- With the match timer, a change made during the half-time break, a clock stoppage or after full time leaves the goalie timer stopped, showing the new full duration, until play resumes (the next half kicks off, or the clock is restarted); **Resume** does not start it earlier.

### Early warning

Set **Goalie early warning** in the [app settings](#app-settings-in-garmin-connect) to **15 s**, **30 s**, **1 min** or **2 min** to feel one short **double vibration** when that much goalie time is left. It is **off by default**.

- It fires once per goalie turn; resetting the timer or starting a new match re-arms it.
- It is skipped when the warning is as long as the goalie duration or longer (for example **1 min** with a 1-minute timer), so it never buzzes right after a reset.
- Pausing does not trigger or repeat it: after you resume, it still fires when the countdown reaches the chosen time, if it has not fired yet.
- Changing the setting during a match takes effect for the countdown in progress only if the new time is still ahead; otherwise it applies from the next goalie turn.
- If an exclusion ends at the same moment, its three long buzzes play first and the early warning follows a couple of seconds later.

### Reset on a conceded goal

A common rule between friends: the team that concedes a goal changes goalie. To have the goalie timer follow it, set **Reset goalie timer when my team concedes** in the [app settings](#app-settings-in-garmin-connect) and pick which score on the watch is your team's:

| Setting | Goalie timer restarts when |
|---|---|
| **Off** (default) | Never on a goal: reset it by hand |
| **My team: left score** | The **right** score goes up |
| **My team: right score** | The **left** score goes up |

- The countdown restarts from the full duration, exactly like a manual reset, and any overtime vibration stops.
- Goals scored by your own team leave the goalie timer alone.
- Undoing the goal within the 3-second undo window also puts the goalie timer back where it was. If you reset the timer by hand after the goal, that reset is kept; undoing that reset too goes back to the countdown from before the goal.
- The early warning follows the goalie timer: it is re-armed when the goal restarts the timer, and undoing the goal brings its state back, so a warning you already felt does not repeat and a warning still to come is not lost.
- With the match timer on, a goal your team concedes during the half-time break or after full time also restarts the goalie timer, which then shows the full duration and stays still until the second half kicks off. Undoing it puts back the time shown before, still stopped. If a goal comes just before the end of the first half and you undo it during the break, the goalie timer goes back to the time it had at half-time and continues from there in the second half.
- Lowering a score in Score Adjust Mode does not change the goalie timer.
- The setting has no effect when the goalie timer is turned off.
- It stays tied to a side of the screen: with [winner stays](#winner-stays), when your team changes side from one match to the next, change the setting, or reset the goalie timer by hand.

---

## Referee mode: exclusions and fouls

Two optional referee tools, both **off by default**; while they are off, the app behaves and looks as if they did not exist.

- **Temporary exclusions** (sin bin): turn on **Temporary exclusions** in the [app settings](#app-settings-in-garmin-connect) and set **Exclusion duration (min)** (1–20 minutes, default 2).
- **Foul counter** (accumulated fouls, as on a futsal scoreboard): turn it on from the watch (pause menu → **Settings** → **Fouls**, see [below](#turning-the-foul-counter-on-from-the-watch)), or with **Foul counter** and **Foul limit per period** (1–10, default 5, the futsal value) in the app settings. Both places share the same settings.

### The referee picker

Both tools use the same picker, which chooses the team after the action:

| To | Do |
|---|---|
| Open the picker | **Hold UP** (Score Adjust Mode), then press **START**; or **hold the screen** on a touchscreen watch |
| Give the action shown to the **left** team | Press **UP**, or tap the **left half** |
| Give it to the **right** team | Press **DOWN**, or tap the **right half** |
| Show the next action | Press **START** |
| Close the picker | Short-press **BACK**, or wait 5 seconds |

![Score Adjust Mode with the foul counter on: the game line reads Foul: START](images/guide/referee-score-adjust.png) ![The picker open on a foul: both scores orange, Foul +1](images/guide/referee-picker-foul.png) ![After START: Exclusion 2:00](images/guide/referee-picker-exclusion.png)

- In Score Adjust Mode, the game line reminds you with **Exclusion: START**, or **Foul: START** when the foul counter is on. **START** there opens the picker instead of taking a goal off; **DOWN** still takes one off.
- The picker opens on the first action available, and **START** walks through them in this order, then back to the first:
  1. **Foul +1**: count a foul (foul counter on).
  2. **Exclusion 2:00** (the exclusion length): start a temporary exclusion (exclusions on).
  3. **Foul -1**: take a foul back, when a team has a foul in this period. Only the teams that have one are highlighted.
- With only one action available (exclusions alone, for example), **START** closes the picker.
- The teams that can take the action shown have their score highlighted in orange.
- **START** never pauses while the picker is open; press it again once the picker is closed.
- Holding **DOWN** is not used: on fēnix, epix and Forerunner watches it opens the watch's own music controls.
- Watches without UP/DOWN buttons: hold the screen (the upper half during a half with the match timer: the lower half [stops the clock](#stopping-the-clock)), then tap the team's half (see [Differences between watch models](#differences-between-watch-models)).

### Temporary exclusions

![Fouls and exclusions running: five red lamps and a red countdown on the left, two lamps and a countdown on the right](images/guide/referee-fouls-exclusions.png)

- Each running exclusion shows its remaining time in red under the team's score, soonest first. When two countdowns do not fit side by side, they are stacked; when there is no room for that either (Venu Sq 2), the soonest one is shown with the number of other running exclusions, for example `0:32 +1`.
- Up to **2 exclusions per team** run at the same time. A third one is refused with a double short buzz.
- An exclusion started by mistake can be [undone](#undo) for 3 seconds: press the same team's button again (or tap the same half). Its countdown is gray meanwhile.
- When an exclusion ends, the watch gives **three long buzzes**. Exclusions ending at nearly the same time are announced one after the other, and goalie overtime pulses wait until the alert is over.
- Exclusions pause with the activity (like the goalie timer) and resume when you resume it. With the match timer on, they also stop during the half-time break, while the [clock is stopped](#stopping-the-clock) and after full time. Saving or discarding the activity clears them, and so does starting a new match.

### Foul counter

Count the foul for the team that **committed** it.

| Action | How |
|---|---|
| Count a foul for the **left** team | **Hold UP**, press **START** (the picker opens on **Foul +1**), then **UP**; or **hold the screen**, then tap the **left half** |
| Count a foul for the **right** team | The same, then **DOWN**, or tap the **right half** |
| Take back a foul counted by mistake | Within 3 seconds: press the same team's button again (or tap the same half) |
| Take a foul back later | Open the picker, press **START** until the game line shows **Foul -1**, then **UP** or **DOWN** |

#### On the screen

Each team's fouls show as small lamps between its score and the ball, one lamp per foul up to the limit, filling from the bottom (with a limit above 5, in two columns, the one next to the score first):

- an outlined lamp for each foul still allowed, a filled lamp for each foul committed;
- at the limit, every lamp turns **red** (monochrome Instinct watches show filled squares instead);
- past the limit, the number of fouls is shown in red instead of the lamps (`6`, `7`…);
- for 3 seconds after a foul, its lamp is gray: pressing the same team's button again takes it back.

With [team colors](#team-colors), a colored team's lamps sit between its colored area and the ball, on the screen background, so the red and gray lamps always stand out. On Instinct watches, the right team's lamps move down below the round window in the top right corner when it would hide them.

#### Vibrations

| Moment | Vibration |
|---|---|
| Foul counted | One short buzz |
| Foul that reaches the limit, and **every foul after it** | One long buzz then two short ones |
| Foul taken back | One short light buzz (undo) or one firm buzz (**Foul -1**) |

In futsal, every foul from the limit on gives a direct free kick from the second penalty mark: the vibration reminds you of it each time. Goalie overtime pulses, match alerts and exclusion end alerts wait until it is over.

#### Periods and matches

- With the [match timer](#match-timer) and **Half-time: Yes**, fouls start again from zero when the second half kicks off. During the half-time break, the first half's fouls stay on screen; a foul counted during the break, or after full time, counts for the half that just ended.
- Without half-time, or without the match timer, fouls add up over the whole match.
- Starting a new match starts from zero; saving or discarding the activity clears them. Fouls cannot be counted before kick-off or during the warm-up.
- There is no manual reset.

#### Turning the foul counter on from the watch

1. Pause (**START**), select **Settings** (the last row of the pause menu) and press **START**.
2. Select **Fouls**, the fifth row (two **UP** presses from **Colors**): it shows the current limit (**Limit: 5**), or **No**. Press **START**, or tap it.
3. The **Foul counter** question: answer **Yes** or **No**. After **Yes**, set **Foul limit per period** with **UP**/**DOWN** (or tap **+** / **−**), 1 to 10, and press **START**, or tap the value or the check mark.

- The counter works as soon as you resume, and the choice is saved at once to the same settings as Garmin Connect, so it is kept for the next sessions.
- **No** turns the counter off; the counts are kept and show again if you turn it back on during the activity.
- **BACK** goes back one screen and changes nothing; the **Settings** menu comes back on **Fouls**.
- Turned on from the pause menu, during an activity, the counter works on the watch at once, but that activity records no foul field in Garmin Connect: fouls are recorded from the next activity on (see [In Garmin Connect](#in-garmin-connect)).
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Settings** menu: turn the counter on in Garmin Connect there.

---

## Several matches and winner stays

Play several matches in a row without stopping the recording: each match keeps its own score and its own lap in Garmin Connect.

### Starting a new match

1. At the end of a match, press **START** to pause.
2. Select **Matches** (two **UP** presses from **Resume**) and press **START**, or tap it.
3. The match list opens. Press **START**, or tap the green **+** next to it.
4. The **New match?** screen asks for confirmation, with the [summary](#end-of-match-summary) of the match it closes (score, time played, goals per half). Press **START**, or tap **+**, to confirm. Press **DOWN** or **BACK**, or tap the arrow, to go back to the list.

![New match? with the summary of the match it closes and a green plus](images/guide/new-match-confirm.png)

The new match starts right away: the recording resumes, the score goes back to **0 – 0**, and the game time and the goalie timer restart. With the match timer on, it starts again from the first half with the same duration, half-time and break. Running temporary exclusions are cleared, without their end-of-exclusion buzz, fouls start from zero, and the [goal timeline](#goal-timeline) starts empty. The match you just finished is closed with its score.

- Start the new match when it kicks off: until then, stay on the pause menu (the activity stays paused) or keep the previous match running.
- Starting a new match cannot be undone: its confirmation screen is there for that.
- A new match cannot be started during the warm-up, before kick-off.

### Match list

**Matches** in the pause menu lists the matches of the activity, the latest first:

- the match being played, marked with a green ▶, with its number and its current score;
- every finished match, with its number and final score.

![The Matches screen: match 2, being played, at 0 – 1 with a green play mark, then match 1, 2 – 1, and the green plus for a new match](images/guide/match-list.png)

Press **UP**/**DOWN** or swipe up/down to scroll when the list is longer than the screen. Press **BACK** (or swipe right) to return to the pause menu. The list shows the latest 99 finished matches; every match, however many, keeps its own lap in Garmin Connect (see [Several matches in Garmin Connect](#several-matches-in-garmin-connect)).

### Winner stays

For sessions with three teams or more sharing one pitch: the winner of each match stays on, the loser goes off to the back of the queue and the next team comes on. The watch keeps track of the teams, the order they come on in and their wins. It is **off by default**; while off, every screen looks exactly as before. It is available on color watches only: monochrome Instinct watches (Instinct E, Instinct 3 Solar) leave it out and ignore the setting.

#### Turning it on

- On the watch: pause (**START**), select **Settings** (the last row of the pause menu) and press **START**; then select **Winner stays**, the last row of the **Settings** menu (one **UP** press from **Colors**), with its podium icon: it shows the number of teams, or **No**. Press **START**, or tap it, and set the number with **UP**/**DOWN** (or tap **+** / **−**): **No**, then **3** to **6**. **START** (or a tap on the value or the check mark) confirms; **BACK** leaves it unchanged; in both cases the **Settings** menu comes back on **Winner stays**. It is available during the warm-up and during the match.
- Or with **Winner stays (number of teams)** in the [app settings](#app-settings-in-garmin-connect) (**Off**, 3, 4, 5, 6).

Both places share the same setting, and it is remembered between sessions, so the next session starts with the same number of teams: set it back to **No** for a session with two teams.

The mode applies at once, even in the middle of an activity: the match being played becomes the first match of the rotation, team **A** on the left against team **B** on the right; the other teams (**C**, **D**…) wait in that order, and every team starts with no win.

#### Teams and sides

![Winner stays: team A in red on the left, team B in blue on the right, 2 – 1](images/guide/winner-stays-match.png)

- Teams are named by letters, **A** to **F**. On the match screen, each team's letter sits beside the outer edge of its score (on its color, with [team colors](#team-colors)). With a two-digit score on a small screen there is no room left for it: the letter is then left out.
- [Team colors](#team-colors) belong to the teams, not to the sides: the **Colors** screen names the team playing on each side (**Left · C**), and a color chosen there is the color of that team, kept when it moves side or goes off. Colors of **A** and **B** are the **Left team color** and **Right team color** settings; colors of **C** to **F** are chosen on the watch, while the team plays, and remembered too.
- The winner keeps its side of the screen; the team that comes on takes the side of the team that goes off, as on the pitch.

#### Starting the next match

The rotation happens when you start a new match (see [Starting a new match](#starting-a-new-match)), whatever ended the match: full time, the [goal limit](#goal-limit), or simply your decision to start the next one. The score on the watch at that moment decides.

![New match? with winner stays: the summary of A against B and the next match, Next: A - C](images/guide/winner-stays-new-match.png)

- Once the match is over (**Full time** on the clock or at the goal limit, or during the [added time](#added-time) of its last period), **START** opens the pause menu on **Matches**: press **START** to open the list, **START** again for the **New match?** confirmation, and **START** to confirm. During play, the pause menu still opens on **Resume**.
- **New match?** shows, under the summary of the match it closes, the next match: **Next: A - C** (left team first).
- The loser goes off. After a draw, the team that has been on the pitch the longest (the one that stayed from the match before) goes off; at the first match, **A** goes off.
- To make the other team go off (penalties, another house rule), press **UP** on **New match?**, or tap the **Next** line: it changes to the other pairing. Press it again to come back.

#### Wins and queue

**Matches** in the pause menu starts with the teams, under a **Wins** header: first the two teams on the pitch (marked ▶, left team first), then the waiting teams, numbered in the order they will come on, each with its number of wins. The matches follow, each with its two letters around the score (**3  A 2 - 1 B**). Scroll with **UP**/**DOWN** (or a swipe).

![Matches with winner stays: the Wins header, A (1 win) and C on the pitch, B first in the queue; the matches follow below the arrow](images/guide/winner-stays-matches.png)

- A match is won by the score. A draw gives no win, even to the team that stays on.
- The match being played counts too, as its score stands: the team in the lead has its win right away, and loses it if the other team equalizes or the score is corrected. After the last match, the wins are therefore complete without starting another one.
- Matches played before the mode was turned on have no letters.

#### Changing the number of teams

- **More teams**: the new letters join the back of the queue, with no win.
- **Fewer teams**: the highest letters leave the queue. A team that is playing finishes its match, then goes off and does not come back, whatever the result; its letter disappears from the list.
- **No**: the rotation stops and **New match** works as without the mode. Turning it on again starts a new rotation, **A** against **B**, with no wins.

What Garmin Connect records for the teams is described in [Winner stays in Garmin Connect](#winner-stays-in-garmin-connect).

---

## Pause menu and Settings

### Pause menu

**START** on the match screen (or during the warm-up) pauses the activity and opens the pause menu. Its top shows **TIMER** with the activity time (warm-up included), and a red ring runs round the screen while the activity is paused.

| Row | What it does |
|---|---|
| **Resume** | Continue recording (**BACK** does the same) |
| **Save** | Save the activity, after the **Save?** confirmation with the [match summary](#end-of-match-summary) |
| **Discard** | Throw the activity away, after a **Discard?** confirmation |
| **Goals** | The [goal timeline](#goal-timeline) of the match |
| **Matches** | The [match list](#match-list), and the way to [start a new match](#starting-a-new-match) |
| **Settings** | The [Settings menu](#settings-menu): team colors, goalie timer, layout, goal limit, fouls, winner stays |

- Move with **UP**/**DOWN** and press **START**, or tap a row. The list loops: **Settings** is one **UP** press from **Resume**, **Matches** two and **Goals** three.
- When not every row fits on the screen, a small arrow under the last row shown says that the list continues: tap it, swipe, or press **DOWN** to scroll (a tap on the arrow only scrolls, it opens nothing).
- With [winner stays](#winner-stays), the menu opens on **Matches** once the match is over.

### Goal timeline

Every goal is stamped with the **game time** (the clock of the **Game** line, pauses excluded) and the side that scored. To see them, pause and choose **Goals**.

![The goal timeline: one row per goal, the score in the centre and the minute on the side of the team that scored](images/guide/goal-timeline.png)

- One row per goal, oldest first. The centre column is the score after that goal; the minute sits on the side that scored (left team on the left, as on the match screen), and the scorer's number is brighter.
- Minutes follow the football convention: the minute being played, so a goal at **12:03** on the game clock is shown as **13'**.
- With the [match timer](#match-timer) on, minutes count the time played in the match, half-time break excluded: a goal 1:30 into the second half of a 2 × 45 match is **47'**. A goal entered during the break or after full time gets the last minute of the half or of the match (**45'**, **90'**), and one entered while the [clock is stopped](#stopping-the-clock) gets the minute at which it stopped.
- In [added time](#added-time), the minutes past the end of the period are added to its last minute: a goal 1:30 into the added time of a 45-minute first half is **45+2'**, and in the second half **90+2'**. A goal entered after the whistle gets the last minute played.
- After the [goal limit](#goal-limit) has ended the match, with or without the match timer, a goal entered gets the minute in which the match ended.
- Scroll with **UP**/**DOWN** or by swiping up/down: each step moves one page and keeps the last row of the previous page on screen. A bar on the right edge shows where you are in a long list.
- Press **BACK** or **START** (or swipe right) to go back to the pause menu.

The timeline always matches the score:

- A goal undone within the 3-second window disappears.
- Score Adjust Mode removes the **most recent** goal of the selected side. With exclusions or the foul counter on, **START** there opens the referee picker and changes neither the score nor the timeline; **DOWN** still removes the goal.
- A goal added later as a correction (a normal +1 after the undo window) is stamped with the time it was entered.
- The timeline belongs to the match being played: its minutes count from that match's kick-off, and starting a new match empties it.

### Settings menu

The last row of the pause menu, **Settings**, changes things on the watch, during the match or the warm-up, without the phone. Each row shows its current value.

![The Settings menu: Colors with the red and blue team colors, Goalie timer 7 min, Layout Large score, and an arrow because the list continues](images/guide/settings-menu.png) ![The end of the Settings menu: Goal limit, Fouls and Winner stays, each at No, Winner stays selected](images/guide/settings-menu-end.png)

| Row | Shows | Opens | From **Colors** |
|---|---|---|---|
| **Colors** | Both teams' colors | [Team colors](#team-colors) | (first row) |
| **Goalie timer** | The duration, or **No** | [Goalie timer](#changing-the-goalie-timer-during-the-match) Yes/No, then its duration | 1 × **DOWN** |
| **Layout** | **Large score** or **Large timer** | [Match screen layout](#match-screen-layout) | 2 × **DOWN** |
| **Goal limit** | The limit, or **No** | [Goal limit](#goal-limit) (No, 1–20) | 3 × **DOWN** (or 3 × **UP**) |
| **Fouls** | **Limit: 5**, or **No** | [Foul counter](#turning-the-foul-counter-on-from-the-watch) Yes/No, then its limit | 2 × **UP** |
| **Winner stays** | The number of teams, or **No** | [Winner stays](#turning-it-on) (No, 3–6) | 1 × **UP** |

- The menu opens on **Colors**. Move with **UP**/**DOWN** (or swipe up/down) and press **START**, or tap a row. **BACK** (or a swipe right) returns to the pause menu.
- When the rows do not all fit (on the fēnix 7 Pro, for example), it shows three at a time and scrolls as you move, with a small arrow under the last row while more rows follow, as in the pause menu; tapping the arrow scrolls without opening anything.
- After a change (or **BACK** on a setting screen), the menu comes back on the row you opened.
- Everything except the goalie timer is saved at once to the same settings as Garmin Connect, so it is kept for the next sessions and shown in the phone's settings. The goalie timer belongs to this session, like the setup answers.
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) have no **Settings** menu: their **Settings** row opens the goalie timer directly. Set the layout, the goal limit and the foul counter in Garmin Connect there (team colors and winner stays need a color screen).
- On AMOLED watches, if the screen dims into its always-on mode while the **Settings**, **Colors** or color list screen is open, the screen turns dim gray with thin color rings, like the reduced match screen.

### Team colors

Give each team a color to see at a glance which team plays on which side. Each team's half of the score area, from the edge of the screen to the ball icon, takes the team's color.

![Team colors on the match screen: the left team's score on red, the right team's on blue](images/guide/match-team-colors.png)

Set them on the watch (below), or with **Left team color** and **Right team color** in the [app settings](#app-settings-in-garmin-connect). Both places offer **None** (default), **White**, **Black**, **Red**, **Orange**, **Yellow**, **Green**, **Sky blue**, **Blue**, **Purple** and **Pink**, and share the same setting: a color chosen on the watch shows in the phone settings, and the other way round. Colors are remembered from one session to the next.

#### Choosing colors on the watch

1. Pause (**START**), select **Settings** (one **UP** press from **Resume**) and press **START**, or tap it. The **Settings** menu opens on **Colors**, which shows the two current colors: press **START**, or tap it.
2. The **Colors** screen shows two rows, **Left** and **Right**, each with the team's color and its name. Press **UP**/**DOWN** (or swipe up/down) to choose a side and **START** to change it, or tap the side.
3. The list of colors opens on the team's current color, in the middle of the screen, with the colors before and after it above and below. Press **UP**/**DOWN**, or swipe up/down, to move through the list (it loops: after **Pink** comes **None**). Press **START** to pick the color in the middle, or tap any color shown.
4. Back on the **Colors** screen, the right side is selected, so setting both teams reads left then right. Press **BACK** (or swipe right) to return to the **Settings** menu, and **BACK** again for the pause menu.

![The Colors screen: Left Red and Right Blue](images/guide/settings-colors.png) ![The list of colors of the left team, opened on Red in the middle, with Black above and Orange and Yellow below](images/guide/settings-color-list.png)

- **BACK** in the list of colors keeps the team's color as it was.
- The new colors show on the match screen as soon as you resume, in the light or dark theme.
- **Left** and **Right** are the sides of the match screen: the color belongs to the team playing on that side. With [winner stays](#winner-stays), each side also shows its team's letter, and the color goes with that team.
- On watches without UP/DOWN buttons (Venu, vívoactive, Approach S70/S72…), tap the side, then tap the color, or swipe to it and press the top button.
- During the optional [warm-up](#warm-up), **START** opens the same pause menu: colors chosen there show on the match screen from kick-off.

#### How colors look

- The score is drawn in black or white, whichever reads best on the team's color.
- On the light theme, white, yellow and sky blue get a gray edge; on the dark theme, black and blue get a light gray edge, so every color stands out from the background.
- While a score is highlighted (the 3-second undo window, Score Adjust Mode or the referee picker), its colored area empties to an outline and the score shows its usual gray or orange.
- The heart rate gauge, ball icon, game time, goalie timer, exclusion countdowns and clock keep the theme's colors.
- With **None** on both sides, the screen looks exactly as without colors. You can also color one team only.
- The watch applies colors chosen in Garmin Connect as soon as it receives the updated settings, even mid-match. Colors appear on the live match screen only (and as bars under the score of the [end-of-match summary](#end-of-match-summary)).
- Monochrome Instinct watches (Instinct E, Instinct 3 Solar) cannot show colors: they have no **Colors** entry, and the Garmin Connect settings have no effect there.
- The reduced always-on screen of AMOLED watches never shows team colors.

### Match screen layout

Choose what the live match screen shows large:

- **Large score** (default): the score is large in the middle and the game time sits on a small line under it.
- **Large timer**: the game time is large in the middle of the screen, under a small **Game** label, and the score is smaller, right under the heart rate gauge. Handy when you referee and mostly need the time.

![Large timer layout with the match timer: the score 1 – 1 small at the top, Period 1/2 and the countdown large in the middle](images/guide/match-large-timer.png) ![The Layout screen: Large score selected, Large timer below](images/guide/settings-layout.png)

To change it on the watch:

1. Pause (**START**), select **Settings** (one **UP** press from **Resume**) and press **START**, or tap it.
2. Select **Layout**, the third row (two **DOWN** presses from **Colors**), which shows the current layout under it, and press **START**, or tap it.
3. Choose **Large score** or **Large timer** with **UP**/**DOWN** and press **START**, or tap it. The **Settings** menu shows the new layout under **Layout**.
4. Press **BACK** for the pause menu and resume: the match screen shows the new layout at once, mid-match too.

**BACK** on the layout screen keeps the layout as it was. The **Match screen layout** setting in Garmin Connect is the same setting: a layout chosen on the watch shows in the phone settings, and the other way round; it is remembered from one session to the next, and the watch applies a layout chosen in Garmin Connect as soon as it receives the updated settings. Monochrome Instinct watches have no **Layout** entry: set it there with **Match screen layout** in Garmin Connect.

With **Large timer**:

- The goalie timer, the time of day, the exclusion countdowns (under each score), the team colors (behind each score) and the light or dark theme work as with **Large score**. One exception, on Instinct E and Instinct 3 Solar: with the goalie timer on, the time of day is hidden while an exclusion is counting down.
- The undo window, Score Adjust Mode and the referee picker still color the score. Their reminders (**Exclusion: START**, **Exclusion 2:00**…) replace the small label only, so the game time stays on screen.
- What can still be [undone](#undo) turns gray as with **Large score**: the score after a goal, the countdown of an exclusion just started, the **Goalie** line after a reset. The large time itself never turns gray.
- The sizes adapt to the watch: on small screens (fēnix 7S, Instinct), or with the clock and exclusions on, the ball icon between the scores may become a short dash, then the time and the score step down a size; the time is never smaller than the score.
- With the [match timer](#match-timer) on, the large time is its countdown: the small label shows the period (for example **Period 1/2**, just **Game** without half-time) or **Break**, and at the end **Full time** takes the place of the time.
- While the [clock is stopped](#stopping-the-clock), the small label reads **Stopped** on the orange band; the large time keeps its color.
- When the [goal limit](#goal-limit) ends the match, **Full time** takes the place of the time, with or without the match timer; if a correction puts the match back on, the time comes back.
- On AMOLED watches, the reduced always-on screen also shows the game time large and the score smaller.
- Tap zones and buttons do not change. Only the live match screen changes.

---

## Saving, and what Garmin Connect shows

### Save or discard

Pause (**START**), then:

- **Save**: the **Save?** confirmation shows the [summary of the match](#end-of-match-summary). Press **START** (or tap the save icon) to save: **Activity saved** appears and the app closes after two seconds.
- **Discard**: the **Discard?** confirmation appears. Press **START** (or tap the delete icon) to throw the activity away: **Activity discarded** appears and the app closes. A discarded activity records nothing.

In both confirmations, press **DOWN** or **BACK** (or tap the arrow) to go back to the pause menu instead. Nothing opens by itself at full time, and no extra press is needed.

### End-of-match summary

The **Save?** confirmation shows, under its question, the summary of the match you are about to save (and **New match?** shows the one it closes):

![The Save? confirmation: 2 – 1, Game: 02:00, Period 1 1 - 1 and Period 2 1 - 0](images/guide/save-confirm.png)

- **Score**: the score on the match screen, left team on the left. With [team colors](#team-colors), a bar of each team's color sits under its score (black and blue get a light gray edge so they show on the black background; no bars on monochrome Instinct watches).
- **Time played**: the game time of the match, pauses excluded. With the [match timer](#match-timer), the half-time break is not counted: a full 2 × 45 match reads **90:00**, plus the [added time](#added-time) of each half (**96:15**, for example); saved during the second half, it shows the time played so far.
- **Goals per half**: with a two-half match timer, one row per half played, with the goals each team scored in it. A goal entered during the break counts in the first half, one entered after full time in the second, as on the [goal timeline](#goal-timeline). During the break only the first half is listed. Without the match timer, or with a single period, there are no rows.
- **Several matches**: when the activity holds more than one match, the time line names the match, for example **Match 3 · 52:13**: the summary covers the match being played, which is the last lap. The other matches are in **Matches**. On some watches (fēnix 7 Pro) the time line and the period rows then use a smaller font, so the match name fits next to the save icon; the question and the score stay where they are.

The summary follows the score: undone goals and corrections made in Score Adjust Mode are already taken into account. If you save before kicking off (warm-up only), the confirmation shows the plain **Save?** question.

On small screens the rows are left out when they do not fit next to the icons and the Instinct's round subscreen (Instinct watches, very long translations): the score and the time played stay, the time alone if its label does not fit. If even they cannot fit, the confirmation shows the plain **Save?** question. On AMOLED watches in always-on mode, the summary is reduced to the score and the time played, in dim text that moves a few pixels every minute.

### In Garmin Connect

The activity is saved as a soccer activity, named **Urban Football Ext** (Outdoor) or **Urban Football Int** (Indoor), with its time, distance (Outdoor) and heart rate. Urban Football adds its own data:

| Field | Where | When |
|---|---|---|
| **Left team score**, **Right team score** | Activity summary: the goals of all matches added up for each side. **Laps**: the score of the match at the end of each lap | Always |
| **Left team fouls**, **Right team fouls** | Activity summary: the fouls of the whole activity. **Laps**: the fouls counted during each lap | When the [foul counter](#foul-counter) is on as the recording starts |
| **Left team**, **Right team** | **Laps**: the teams of the match, as numbers (**1** = A, **2** = B, … **6** = F) | When [winner stays](#winner-stays) is on as the recording starts (the first **START**) |

- The score is the one shown on the watch when you save: **Left team score** and **Right team score** are the numbers on the left and right of the match screen. Corrections made with undo or Score Adjust Mode are included.
- The lap values are in the activity file, but the Garmin Connect mobile app does not show these lap columns by default (its laps tab lists time, distance and average speed).
- Turned on later in the activity, the foul counter works on the watch but nothing is recorded for it; turned off during a match, the counts stay and show again when it is turned back on. Winner stays turned on later keeps the score fields only. The activity summary always adds up the goals of each side of the screen, whatever team played there.

#### Laps

- **Warm-up**: the warm-up is its own lap, and the match starts a new lap at kick-off, so the match lap's time, distance and heart rate only cover the match. The activity totals still include the warm-up. The warm-up lap carries a 0 – 0 score and is not counted as a match. If you save without kicking off, the activity contains only the warm-up lap.
- **One lap per match**: see [Several matches in Garmin Connect](#several-matches-in-garmin-connect).
- **One lap per half**: with the match timer and **Half-time: Yes**, the activity is split into laps at every whistle, so Garmin Connect shows the time, distance and heart rate of each half on its own. Nothing changes on the watch screen.

| Lap | Starts | Ends |
|---|---|---|
| Warm-up (if any) | **START** | kick-off |
| First half | kick-off | end of the first half |
| Break | end of the first half | second-half kick-off |
| Second half | second-half kick-off | full time |
| After the match | full time | **Save**, or a [new match](#starting-a-new-match) |

- Each lap carries the score of the match at the end of the lap: the half-time score on the first half, the final score on the second half and on the time after the match. A goal entered during the break counts in the break lap.
- The watch closes each lap within a second of the whistle. Pausing the activity pauses the match timer, so a pause never ends a half, and the lap **Time** in Garmin Connect leaves the paused time out.
- A [clock stoppage](#stopping-the-clock) starts no lap: the activity keeps recording, so the half's lap also covers the stoppage, and its **Time** in Garmin Connect is the half's length plus the stoppages. The [added time](#added-time) of a half belongs to its lap too: the lap closes at your whistle.
- Starting a new match closes the lap in progress (a half, the break or the time after the match) with the score of the match just finished; the new match gets its own laps.
- If you undo or remove a goal right after the end of a half, the lap of that half keeps it; the following laps and the activity summary do not.
- A [goal limit](#goal-limit) end closes the lap of the half (or of the break) like full time; if a correction then puts the match back on, no lap is added and the half goes on in the lap that started at the end.
- If you save straight after full time, the last lap only lasts a few seconds.
- With **Half-time: No**, or without the match timer, there is no extra lap: the match is a single lap.

#### Several matches in Garmin Connect

- **Laps**: one lap per match, with its **Left team score** and **Right team score** (with half-time, a match is split into its halves, the break and the time after the match, each lap with the match score at its end). The last lap is the match on screen when you save.
- **Activity summary**: **Left team score** and **Right team score** are the goals of all matches added up for each side.
- If you save right after starting a new match, the last lap is that new match, at 0 – 0.
- If you never start a new match, the activity has a single lap (or one per half, break and after-match time with half-time), with the match score in the summary and in its last lap.

#### Winner stays in Garmin Connect

When the mode is on as the recording starts (the first **START**), each lap also records its teams: **Left team** and **Right team**, as numbers (**1** = A, **2** = B, … **6** = F), next to the lap's **Left team score** and **Right team score**. Turned on later, the activity keeps the score fields only. The activity summary still adds up the goals of each side of the screen, whatever team played there.

---

## Always-on screen (AMOLED watches)

On watches with an AMOLED screen (for example Forerunner 965, 265 and 165, epix, Venu, fēnix 8 AMOLED), the watch can dim the screen into a low-power always-on mode. In that mode Garmin turns the screen off if an app lights up too much of it, so Urban Football switches the pre-start and match screens to a reduced black layout instead.

![Forerunner 965, full brightness: the light match screen with the match timer](images/guide/fr965-match.png) ![Forerunner 965, always-on: the same match in dim gray on black](images/guide/fr965-always-on.png)

The reduced screen shows:

- the score (or the app name before kick-off), the game time and the goalie timer, in dim gray; with the [match timer](#match-timer) on, its line (period, break or full time, with the time left) replaces the game time, before kick-off too, and turns red while the [clock is stopped](#stopping-the-clock); with the **Large timer** layout, that time is drawn large under a small label and the score is smaller (while the clock is stopped, only the small label turns red);
- the goalie timer in red in overtime;
- running temporary exclusions, as small red countdowns under each team's score (the referee picker is not shown);
- with the [foul counter](#foul-counter) on, each team's foul lamps, in gray on the outer side of its score (red at the limit, the count in red past it);
- the time of day, if **Show time of day** is on.

This reduced screen is the same whatever the **Match screen theme**: even with **Light**, it never uses the white background, and it never shows team colors. The whole layout moves by a few pixels every minute so that no pixel stays lit in the same place. As soon as the watch brings the screen back to full brightness, the full match screen returns in the theme you chose. Nothing changes on watches with a MIP screen (for example fēnix 7 or Forerunner 955).

During the warm-up, the always-on screen shows only **Warm-up**, the warm-up time and, if enabled, the time of day.

---

## App settings in Garmin Connect

Some options are only set from the phone. In the Garmin Connect app, open your watch's page, then the Connect IQ apps of the watch (**Activities & Apps** on recent versions), select **Urban Football** and open its **Settings**. Garmin Express on a computer offers the same settings. The watch applies them when it receives them, even mid-match, except where this guide says otherwise; an app copied to the watch by hand, without the Connect IQ store, does not receive them.

The full list, with the defaults, is in [All settings and their defaults](#all-settings-and-their-defaults). Three of them only change how the app looks or reacts:

### Match screen theme

**Match screen theme** chooses how the live match screen looks:

- **Light** (default): white background with dark text.
- **Dark**: black background with light text. Easier on the eyes in low light, and it uses less battery on AMOLED screens.

![Dark theme with the time of day at the bottom](images/guide/match-dark-clock.png)

Only the live match screen changes: the setup, pre-start, warm-up and pause screens are always dark. Scores, game time, goalie timer, heart rate gauge and the time-of-day clock all follow the chosen theme.

### Time of day

The current time shows at the bottom of the pre-start, warm-up, match and pause screens. It is **on by default**; turn off **Show time of day** to hide it. The clock follows the watch's 12/24-hour setting and keeps updating while the match is paused. It is separate from the game time and the goalie countdown.

### Disable touchscreen

Turn on **Disable touchscreen** if you prefer buttons only, for example in the rain: taps, holds and swipes in Urban Football's lists are then ignored, and every action stays available on the buttons (five-button watches).

---

## Reference

### Buttons

![The match screen with the job of each button: UP +1 left (hold: Score Adjust Mode), DOWN +1 right, START start and pause (hold: stop the match clock), BACK goalie reset](images/guide/match-buttons.png)

**Match screen**

| Button | Press | Hold |
|---|---|---|
| **START** | Start the recording (pre-start screen), pause it (match, warm-up) | During a half with the match timer: stop / restart the match clock (0.7 s); in [added time](#added-time): whistle the end of the period |
| **UP** | +1 left score (within 3 s of a left goal, exclusion or foul: undo it) | Score Adjust Mode (hold again: leave it) |
| **DOWN** | +1 right score (within 3 s of a right goal, exclusion or foul: undo it) | Do not use (the watch's music controls on many models) |
| **BACK** | Reset the goalie timer (within 3 s of a reset: undo it) | Nothing (the watch's glances on some models) |
| **BACK** on the pre-start screen | Back to the setup questions (**Warm-up?** first) | Nothing |
| **BACK** during the warm-up | Kick off the match | Nothing |

**Score Adjust Mode and referee picker**

| Button | Score Adjust Mode | Referee picker |
|---|---|---|
| **UP** | Select the other score | The action shown, for the left team |
| **DOWN** | −1 on the selected score | The action shown, for the right team |
| **START** | Open the referee picker (exclusions or fouls on), otherwise −1 on the selected score | Next action (**Foul +1**, **Exclusion**, **Foul -1**), or close it when there is only one |
| **BACK** | Leave (no goalie reset) | Close (no goalie reset) |
| (nothing for 5 s) | Leave | Close |

**Menus and lists**

| Screen | **UP** / **DOWN** | **START** | **BACK** |
|---|---|---|---|
| Setup questions | Choose an answer, or change the value | Confirm | Previous question (closes the app on **Type**) |
| Pause menu | Move between rows | Open the row | Resume |
| **Save?** / **Discard?** | **DOWN**: back to the pause menu | Save / discard | Back to the pause menu |
| **Goals** | Scroll one page | Back to the pause menu | Back to the pause menu |
| **Matches** | Scroll | **New match?** | Back to the pause menu |
| **New match?** | **UP** (winner stays): the other team goes off; **DOWN**: back to the list | Start the new match | Back to the list |
| **Settings** | Move between rows | Open the row | Back to the pause menu |
| **Colors** | Choose the left or right side | Open the list of colors of that side | Back to **Settings** |
| List of colors | Previous / next color | Pick the color in the middle | Back to **Colors** (no change) |
| **Layout** | **Large score** or **Large timer** | Keep it, back to **Settings** | Back to **Settings** (no change) |
| **Goal limit** | One goal more / less (**No** below 1) | Confirm, back to **Settings** | Back to **Settings** (no change) |
| **Foul counter** / **Foul limit per period** | **Yes** or **No** / one more or less (1–10) | Confirm | Back one screen (no change) |
| **Winner stays** | One team more / less (**No** below 3) | Confirm, back to **Settings** | Back to **Settings** (no change) |
| **Goalie timer** / **Goalie duration** (from **Settings**) | **Yes** or **No** / one minute more or less | Confirm | Back one screen (no change) |

### Touch zones

![The match screen's touch zones: left half +1 left team, right half +1 right team, bottom 30 % goalie reset](images/guide/touch-zones.png)

| Where | Gesture | What it does |
|---|---|---|
| Left half of the match screen | Tap | +1 left score (within 3 s of a left goal, exclusion or foul: undo it); in the referee picker, the action for the left team |
| Right half of the match screen | Tap | +1 right score (same rules); in the referee picker, the action for the right team |
| Bottom 30 % of the match screen | Tap | Reset the goalie timer (within 3 s: undo the reset) |
| The whistle between the scores, in [added time](#added-time) | Tap | Whistle half-time; at the end of the match, pause and open the menu |
| Anywhere on the match screen | Hold | Open the referee picker (exclusions or foul counter on) |
| Lower half of the match screen, watches without UP/DOWN buttons | Hold until it vibrates (about 1.5 s) | During a half with the match timer: [stop or restart the match clock](#stopping-the-clock), or whistle the end of the period in [added time](#added-time), instead of opening the picker |
| Anywhere on the match screen | Swipe right | Like a short **BACK**: goalie reset (back to the setup questions on the pre-start screen; nothing during the warm-up) |
| Setup questions, menus, **Settings** rows | Tap | Select and open; swipe right goes back |
| Duration and limit screens | Tap **+** / **−**, the value or the check mark | Change, or confirm |
| **Goals**, **Matches**, **Settings**, **Colors**, list of colors | Swipe up / down | Scroll, or move the selection |
| **Matches**, **New match?** | Tap the green **+** | **New match?** / start the new match |
| **Save?**, **Discard?**, **New match?** | Tap the icon or the arrow | Confirm, or go back |

- Taps on the score only count while recording: not on the pre-start screen, during the warm-up, while paused or in Score Adjust Mode.
- **Disable touchscreen** in the app settings turns all of this off.

### All settings and their defaults

**Garmin Connect app settings** (see [App settings in Garmin Connect](#app-settings-in-garmin-connect))

| Setting | Values | Default | Also on the watch |
|---|---|---|---|
| **Disable touchscreen** | On / off | Off | |
| **Show time of day** | On / off | On | |
| **Temporary exclusions** | On / off | Off | |
| **Exclusion duration (min)** | 1–20 | 2 | |
| **Foul counter** | On / off | Off | **Settings** → **Fouls** |
| **Foul limit per period** | 1–10 | 5 | **Settings** → **Fouls** |
| **Goalie early warning** | **Off**, **15 s**, **30 s**, **1 min**, **2 min** | Off | |
| **Match screen theme** | **Light**, **Dark** | Light | |
| **Match screen layout** | **Large score**, **Large timer** | Large score | **Settings** → **Layout** |
| **Reset goalie timer when my team concedes** | **Off**, **My team: left score**, **My team: right score** | Off | |
| **Left team color**, **Right team color** | **None**, **White**, **Black**, **Red**, **Orange**, **Yellow**, **Green**, **Sky blue**, **Blue**, **Purple**, **Pink** | None | **Settings** → **Colors** |
| **Default match length (min)** | 1–120 | 90 | The **Match duration** question starts from it |
| **Warning before period end (min, 0 = off)** | 0–10 | 2 | |
| **Goal limit (0 = off)** | 0–20 | 0 (off) | **Settings** → **Goal limit** |
| **Winner stays (number of teams)** | **Off**, 3, 4, 5, 6 | Off | **Settings** → **Winner stays** |

Settings changed on the watch are written to these same settings and kept from one session to the next. The colors of teams C to F (winner stays) are chosen on the watch only, and remembered too.

**Setup questions** (each time the app starts; see [Setup questions](#setup-questions))

| Question | Default |
|---|---|
| **Type** | Outdoor |
| **Match timer** | No |
| **Added time?** | Yes the first time, then your last answer |
| **Match duration** | 90 min (the **Default match length** setting) |
| **Half-time** | Yes |
| **Break duration** | Match length ÷ 6 (15 min for 90) |
| **Goalie timer** | Yes |
| **Goalie duration** | 7 min |
| **Warm-up?** | No |

**Watch Settings menu** (pause menu → **Settings**; see [Settings menu](#settings-menu))

| Row | Default | Kept for the next session |
|---|---|---|
| **Colors** | **None** for both teams | Yes |
| **Goalie timer** | The setup answer (Yes, 7 min) | No: it follows the setup questions |
| **Layout** | **Large score** | Yes |
| **Goal limit** | **No** | Yes |
| **Fouls** | **No** (limit 5) | Yes |
| **Winner stays** | **No** | Yes |

### Differences between watch models

Urban Football runs on 71 Garmin watches. The screens adapt to each size; these are the differences you will notice.

| Watches | What differs |
|---|---|
| **Five-button watches** (fēnix, epix, Enduro, Forerunner, MARQ, Descent, D2, Instinct…) | Everything in this guide works with the buttons; touchscreen models also take taps. |
| **Monochrome Instinct** (Instinct E 40/45 mm, Instinct 3 Solar 45 mm) | Black and white screen with a round window in the top right corner, which can cover part of the right team's score. No team colors, no winner stays. The pause menu's **Settings** row opens the goalie timer directly: set the layout, the goal limit and the foul counter in Garmin Connect. No gray undo marks (the vibration is the only cue). Foul lamps at the limit are filled squares, and the right team's lamps move below the round window when it would hide them. A stopped clock shows on a black band. The end-of-match summary leaves out rows that do not fit next to the round window. |
| **Touchscreen watches without UP/DOWN buttons** (Venu, vívoactive, Approach S50/S70/S72, D2 Air X10) | Score by tapping the halves, reset the goalie timer by tapping the bottom of the screen or swiping right, undo by repeating the tap. Open the referee picker by holding the screen, then tap the team's half. During a half with the match timer, hold the scores (upper half) for the picker, and the lower half until it vibrates to [stop or restart the clock](#stopping-the-clock): the top button's hold is the watch's controls menu. Neither hold is available when the touchscreen is disabled. Score Adjust Mode is reached only with the watch's own menu gesture where the watch passes it to the app (a hold of the bottom button on Venu 2), and there it lowers the left score only, with the top button: correct a goal within its 3-second undo window instead. Lists scroll with swipes. |
| **AMOLED watches** (Forerunner 70, 165, 170, 265, 570, 965 and 970, epix, fēnix E, fēnix 8 and 9 except the Solar models, MARQ, Venu, vívoactive, Approach, D2, Descent, Instinct 3 AMOLED) | The [always-on screen](#always-on-screen-amoled-watches) when the watch dims; the dark theme saves battery. The MIP watches (fēnix 7 family, fēnix 8 Solar, fēnix 9 Pro Solar, Enduro 3 and 4, Forerunner 955, Instinct E, Instinct 3 Solar) keep the full screen. |
| **Small round screens** (fēnix 7S, Instinct, 40-42 mm models) | Some lines step down a size; menus show fewer rows at a time and scroll with a small arrow; with **Large timer**, the ball icon may become a dash. |

![Instinct E 45 mm, goalie timer off: the match screen in black and white, 2 – 1 and Game: 00:34; the round window at the top right covers the right team's score](images/guide/instinct-match.png) ![Venu Sq 2: the match screen on a rectangular touchscreen](images/guide/venusq2-match.png)

### FAQ and tips

**I pressed the wrong button.** Press the same button again within 3 seconds (or tap the same half): the goal, exclusion or foul is taken back. Later, use [Score Adjust Mode](#score-adjust-mode) for a goal, or **Foul -1** in the [referee picker](#the-referee-picker) for a foul.

**BACK does nothing.** You probably held it: only a short press (released within 0.7 s) counts. Holds of **BACK** and **DOWN** are left to the watch.

**The goalie timer keeps vibrating.** It is in overtime: short-press **BACK** (or tap the bottom of the screen) for the next goalie. Pausing also stops the pulses.

**Can I stop only the match clock?** Yes, with the match timer on and during a half: hold **START** until it vibrates (watches without UP/DOWN buttons: hold the lower half of the screen). The activity keeps recording. A short **START** pauses everything.

**Do the teams switch sides at half-time on the watch?** No. Left and right stay the sides of the screen for the whole match (see [Left and right](#left-and-right)).

**My Garmin Connect settings do not reach the watch.** Sync the watch with the Garmin Connect app. An app copied to the watch by hand does not receive Garmin Connect settings: use the watch's **Settings** menu for the colors, layout, goal limit, fouls and winner stays.

**I don't see the lap scores in the Garmin Connect app.** They are in the activity file, but the mobile app's laps tab only lists time, distance and average speed by default. The activity summary shows the total score.

**Can I play several matches in one activity?** Yes: pause, **Matches**, **START**, **START** (see [Starting a new match](#starting-a-new-match)). Each match is its own lap.

**Tips**

- Start a new match at its kick-off, not before: until then, stay on the pause menu or keep the previous match running.
- With the match timer, a pause never ends a half: the countdown waits for you.
- To stop only the match clock (injury, lost ball) and keep recording, hold **START** during a half instead of pressing it (watches without UP/DOWN buttons: hold the lower half of the screen).
- A goal limit kept from an earlier session is recalled on the pre-start screen: set it to **No** if today's matches have no limit. The same goes for winner stays, which keeps its number of teams.
- On AMOLED watches, the dark theme is easier on the battery.
