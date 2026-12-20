# Warm-up Phase — Shaping Notes

## Scope

Optional warm-up before kick-off, requested by a user through the feedback form. While warming up, the
session records (GPS, heart rate) but the game clock and goalie timer do not run and the score cannot
change. One explicit press kicks off: it closes the warm-up lap in the FIT file and starts the match.

## Decisions

- **Entry: a "Warm-up?" Yes/No question on the watch**, the last setup question (after the goalie
  timer), with No preselected. The owner chose this after testing a first version driven by a Garmin
  Connect setting: going through the phone to switch it was impractical. With No, the flow is the
  previous one plus one confirm press; with Yes, the same START on the pre-start begins the warm-up.
  The question reuses the goalie timer question's screen and delegate (subclasses, like the match
  timer questions), and only the initial setup asks it: goalie settings opened from the activity
  return straight to it (`finishGoalieSettings()`).
- **Kick-off: short press on the physical BACK key.** START keeps its job everywhere (pause menu), BACK
  is the only other key on every supported watch (two-button Venu/vívoactive, Instinct without touch),
  and it is Garmin's LAP key. Swipes (`onBack` on touch watches) and taps are ignored during the
  warm-up so a wrist or ball contact cannot kick off. Long-press BACK still opens the goalie settings (later removed: the app never uses a BACK hold, see ui/input-state-machine).
- **State:** `activityStarted` keeps meaning "match kicked off", so the existing guards (scoring, goalie
  timer, game clock) already keep the warm-up idle. The view adds `_warmUpActive` and
  `_kickOffTimerMs`; the game clock is the session timer minus the timer value at kick-off.
- **Laps:** `UrbanFootballActivityView.addSessionLap()` is the single place that calls
  `session.addLap()`. Kick-off uses it; "One lap per period" and "Several matches" are meant to reuse it.
- **Screen:** a dedicated stateless `UrbanFootballWarmUpRenderer` (black background like the pre-start,
  heart-rate header, "Warm-up" title, warm-up duration, "BACK: kick-off" hint and a green arc next to
  BACK, mirroring the START arc of the pre-start screen). Existing renderers are untouched.

## Alternatives considered

- Choice on the pre-start screen (another key starts the warm-up): no key other than START and BACK
  exists on every watch, BACK on that screen reads as "go back", and it needs a new hint on a screen
  another change is re-laying out.
- A Garmin Connect setting, off by default (first version): no extra step, but needs the phone to
  switch, which the owner found impractical after testing on the watch.
- Kick-off by tap: unsafe while stretching or juggling; unavailable with the touchscreen disabled.

## Standards Applied

- app-lifecycle/app-as-coordinator — App owns the answer (`setWarmUpEnabled()` / `isWarmUpEnabled()`) and the navigation.
- app-lifecycle/config-flow-return-flag — the question only follows the initial goalie setup.
- game-logic/activity-session-lifecycle — warm-up state, kick-off and the lap entry point documented there.
- ui/renderer-pattern — stateless warm-up renderer.
- ui/input-state-machine — kick-off on the physical key release, as one branch of the single BACK command (one action per press, so no separate `onBack` de-duplication after kick-off).
- resources/string-key-naming, resources/localization-scope — `warmUpModeTitle`, `warmUpTitle`,
  `warmUpKickOffHint` in all 36 languages; Yes/No reuse the goalie question's labels.
