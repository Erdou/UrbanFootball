# Warm-up Phase — Shaping Notes

## Scope

Optional warm-up before kick-off, requested by a user through the feedback form. While warming up, the
session records (GPS, heart rate) but the game clock and goalie timer do not run and the score cannot
change. One explicit press kicks off: it closes the warm-up lap in the FIT file and starts the match.

## Decisions

- **Entry: a Garmin Connect setting, off by default** (`enableWarmUp`, "Warm-up before kick-off").
  With it off, nothing changes: pre-start → START → match. With it on, the same START begins the
  warm-up, so nobody gets an extra screen or question.
- **Kick-off: short press on the physical BACK key.** START keeps its job everywhere (pause menu), BACK
  is the only other key on every supported watch (two-button Venu/vívoactive, Instinct without touch),
  and it is Garmin's LAP key. Swipes (`onBack` on touch watches) and taps are ignored during the
  warm-up so a wrist or ball contact cannot kick off. Long-press BACK still opens the goalie settings.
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
- A setup question ("Warm-up? Yes/No"): adds a step for everyone.
- Kick-off by tap: unsafe while stretching or juggling; unavailable with the touchscreen disabled.

## Standards Applied

- app-lifecycle/app-as-coordinator — App owns the setting (`isWarmUpEnabled()`).
- game-logic/activity-session-lifecycle — warm-up state, kick-off and the lap entry point documented there.
- ui/renderer-pattern — stateless warm-up renderer.
- ui/input-state-machine — kick-off on the physical key release, `onBack` de-duplicated after kick-off.
- resources/string-key-naming, resources/localization-scope — `settingWarmUpTitle`, `warmUpTitle`,
  `warmUpKickOffHint` in all 36 languages.
