# Match Clock Stoppage — Shaping Notes

## Scope

Stop and restart the match timer's clock without pausing the activity recording (injury, lost
ball, discussion). Internal idea, no user request. Needs the match timer (#13).

## Decisions

- **Gesture (owner's choice): hold START.** At 0.7 s, while START is still held, the clock stops
  with one long buzz (so you know when to let go); the same again restarts it; a short press still
  pauses the activity. Checked on the owner's fēnix 7 Pro with a test build: the hold reaches the
  app (key pressed, then key released, nothing in between, no system menu even after 10 s) — « ça
  m'a l'air nickel ». Watches without UP/DOWN buttons (detected with `inputButtons`), whose
  top-button hold opens the controls menu, keep START exactly as before in this change; their
  stoppage will be a "Stop" entry at the end of the referee picker's START cycle (fouls card),
  confirmed by a tap, added by whichever of the two branches is merged second.
- **Rejected:**
  - Score Adjust Mode then START (first proposal): START there is taken by the referee picker
    (fouls and exclusions) and its hint is invisible once the picker is open.
  - A pause menu row: the recording stops for 2–3 s at each stop and restart.
  - A touch swipe: none on Instinct or with the touchscreen off, easy to trigger by accident.
  - A double START press: the first press already pauses.
  - Holding BACK or DOWN: taken by the watch.
- **START acts on release only while a period is played or stopped** (recording, no Score Adjust
  Mode, no exclusion picker, no overlay), like BACK since #17. Elsewhere START acts on its onKey
  action as before, so without the match timer the app is unchanged, a slow press included.
- **What stops:** the match clock (to the millisecond), the exclusion countdowns (served in
  effective play time, as in futsal) and the goalie timer (it already follows the ball at
  half-time and full time; no overtime pulse while a player is treated). Alerts of the period
  come later by the length of the stoppage. Goal minutes follow the time played: a goal entered
  during a stoppage takes the minute at which the clock stopped. The recording goes on.
- **Not possible:** during the half-time break, after full time, before kick-off or the
  warm-up, and without the match timer (the count-up game time is the activity timer; making it
  diverge would make goal minutes disagree with Garmin Connect).
- **During a stoppage:** a goal counts and does not restart the clock; a short START pauses and
  the stoppage survives the pause; a new match, save or discard ends it.
- **Display:** the match line reads "Stopped" (FR « Arrêt ») with the frozen time, on an orange
  band with black text (Score Adjust orange, 9:1); monochrome: text-colored band, background-colored
  text; always-on: the line in red, no fill (luminance). A prompt in its place keeps its look.
  With the large-timer layout (#19, not merged yet): the small label on the band, the large time
  frozen.
- **Feedback:** 500 ms buzz on stop, 250 ms on restart, the double short refusal buzz when the
  period ended while START was held.
- **No setting:** available whenever the match timer is on (itself off by default).

## Model

`UrbanFootballMatchTimer`: `stopClock` / `restartClock` / `isClockStopped` / `canStopClock` /
`getStoppageMs`; the activity pause and the stoppage are two independent holds. The view's
`stopMatchClock` / `restartMatchClock` settle a due transition first, then freeze or release the
goalie timer and sync the exclusions at the instant of the command; `isMatchInPlay()` is false
during a stoppage.

## Standards Applied

- game-logic/match-timer-state-machine — stoppage section, hooks, display and haptics
- ui/input-state-machine — START on release during a timed period
- game-logic/goalie-timer-state-machine — freeze and release at exact instants
- app-lifecycle/haptic-feedback-conventions — `Attention has :vibrate` checks
- resources/string-key-naming, resources/localization-scope — 1 string in all 36 locales
