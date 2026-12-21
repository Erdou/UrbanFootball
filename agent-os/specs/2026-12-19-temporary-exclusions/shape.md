# Temporary Exclusions — Shaping Notes

## Scope

Referee mode: start a sin-bin countdown for the left or right team, configurable duration,
several at once, distinct vibration when each one ends. Optional and invisible by default.

## Decisions

- **Settings (Garmin Connect):** `enableExclusions` (boolean, default `false`) and
  `exclusionDurationMinutes` (numeric 1–20, default 2). With the feature off, input handling,
  layout and vibrations are unchanged (`exclusionRows` is `null`, DOWN long press still scores).
- **Command (buttons only):** hold UP (Score Adjust Mode, the long press that reaches the app on
  every 5-button watch), then START opens a modal picker for 5 s. In the picker UP = left team,
  DOWN = right team (same mapping as scoring), BACK or START close it (START never pauses there).
  With the feature enabled, START in Score Adjust Mode no longer decreases the score (DOWN still
  does) and the game line shows the reminder `Exclusion: START`. With it disabled, Score Adjust Mode
  is unchanged.
- **Rejected: holding DOWN.** On the owner's fenix 7 Pro it opens the watch's music controls before
  the app gets the key (a ~0.5 s press reaches the app as a short press, ~1 s opens music). The
  simulator does not reproduce this firmware hot key, and the SDK guidelines only document the
  LIGHT and UP holds on 5-button watches.
- **Shared with the foul counter (2026-12-20):** the picker is the referee picker. With the foul
  counter on it opens on `Foul +1` and START moves on to the exclusion (see
  `2026-12-20-foul-counter`); with exclusions alone it is unchanged (START closes it).
- **Touch:** holding the screen opens the same picker, then a tap on a half picks the team.
  This is the only path on two-button watches; it is disabled with the touchscreen setting.
- **Limit:** 2 running exclusions per team (a five-a-side team keeps three players; two
  countdowns fit on one line per team on 240–280 px screens). A third is refused with a double buzz.
- **Display:** red `m:ss` countdowns (rounded up) between each score and the game line, soonest
  first, kept inside the team's half; stacked one per line when the line is too wide (Instinct).
  While the feature is on, the score moves up just enough (2 px on fenix 7 Pro) for that line; on
  scaled screens (> 280 px) it may rise as far as the scaled block allows. When neither one line nor
  one per line fits (Venu Sq 2), the soonest countdown is shown with a count, e.g. `0:32 +1`.
  Known limit: Venu Sq 2 with time of day + goalie timer leaves no free band (about 6 px overlap).
- **Pause:** countdowns stop when the activity is paused and resume with it, like the goalie timer.
- **End alert:** three 350 ms buzzes; alerts for exclusions ending close together are queued and
  spaced, and goalie overtime pulses are skipped while an exclusion alert plays.
- **Save/discard or feature turned off:** running exclusions and pending alerts are cleared.

## Model interface (`UrbanFootballExclusionModel`)

| Method | Use |
|---|---|
| `add(isLeft, durationMs, nowMs)` | Start one exclusion; `false` when the team is full |
| `canAdd(isLeft)`, `count(isLeft)`, `size()` | Capacity checks |
| `getLastAddedId()`, `remove(id)` | Undo: identifier of the exclusion just started; drop that one if still running, returns its side or `null` |
| `getListIndex(id, nowMs)` | Position of that exclusion in its team's `list()`, or -1 (gray countdown while it can be undone) |
| `removeLast()` | Drop the most recently started running exclusion, returns its side or `null` |
| `pauseAll(nowMs)`, `resumeAll(nowMs)`, `isPaused()` | Freeze/restart every countdown (idempotent) |
| `list(isLeft, nowMs)` | Remaining ms for one team, soonest first |
| `collectEnded(nowMs)` | Remove finished exclusions, returns how many ended |
| `clear()` | Drop everything |

The activity view owns the model (`getExclusions()`) and decides when it runs in
`shouldExclusionClockRun()`; call `syncExclusionClock()` after changing any condition
(a match clock stoppage only needs to be added there).

## Standards Applied

- ui/input-state-machine — release-measured long press, ESC handled on release
- ui/timer-state-expiration — picker expiry checked in the 1 s heartbeat and in `onUpdate()`
- game-logic/goalie-timer-state-machine — absolute `System.getTimer()` references
- game-logic/score-adjust-mode — same modal pattern, 5 s timeout
- app-lifecycle/haptic-feedback-conventions — `Attention has :vibrate` checks
- resources/string-key-naming, resources/localization-scope — 3 strings in all locales
