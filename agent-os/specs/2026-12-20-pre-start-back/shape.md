# BACK on the Pre-start Screen — Shaping Notes

## Scope

Once the setup questions are answered (environment, match timer and its sub-questions, goalie timer,
warm-up), the pre-start screen waits for START. A wrong answer could only be fixed by leaving the app:
BACK there reset a goalie timer that was not running (one vibration) and nothing else. Found by the
"Match timer" work, accepted by the owner (19/12/2026).

Out of scope: anything after START (warm-up, match, pause menu); the in-activity settings (pause menu).

## Decisions

- **BACK on the pre-start screen opens the last setup question ("Warm-up?")**, its answer
  preselected. BACK keeps going up the questions from there (unchanged chain, every question shows the
  answer given); BACK on the first question (Environment) closes the app, as before.
- **Same input rules as the match screen**: the pre-start screen is the match view before the first
  START, so the action is one more branch of `handleBackCommand()` (first, under `isPreStart()`: no
  session, no warm-up, no kick-off). A short press acts once on release, a hold (>= 700 ms) does
  nothing, a swipe right acts like a short press. No kick-off, no goalie reset, no vibration.
- **No double step back**: on watches where a press's `onBack` follows its release, the rest of the
  press reaches the question that just opened. `UrbanFootballWarmUpModeDelegate` ignores, for 500 ms,
  a BACK that did not go down on it (`ignoreBackPressInProgress()`); a new press going down there
  (`onKeyPressed(ESC)`) acts normally.
- **Answers applied**: confirming the questions again goes through `openMainView()`, which already
  applies the goalie timer (`configureGoalieTimer`) and the match format (`applyMatchTimerSettings`;
  `UrbanFootballMatchTimer.configure` is accepted before kick-off) to the cached main view. The warm-up
  answer is read at the first START, the environment when the session is created.
- **Environment preselected**: going back to the first question used to show Outdoor whatever the
  answer; it now shows the environment chosen (`UrbanFootballEnvironmentView(initialIsOutdoor)`), so a
  START out of habit does not switch an indoor session to GPS.
- **GPS**: positioning follows the Environment question (`selectEnvironment()` → `applyGpsMode()`,
  on or off at once), and the app's `onStop` turns it off when BACK on the first question closes the
  app. No sensor is started before START.

## Alternatives considered

- Quitting the app from the pre-start screen with BACK: the card, accepted by the owner, asks for going
  back to the questions; quitting stays on BACK from the first question.
- A dedicated "Change settings" item: needs a new text and a key the two-button watches lack.
- Acting on `onBack` instead of the release on the pre-start screen: in the simulator `onBack` comes
  with the key-down, so a hold could not be told from a short press.

## Standards Applied

- ui/input-state-machine — one action per short BACK press through `handleBackCommand`; leftover of a
  press that left the match screen.
- app-lifecycle/config-flow-return-flag — the flag is cleared when the pre-start screen reopens setup.
- app-lifecycle/app-as-coordinator — the App owns the answers and `returnToSetupFromPreStart()`.
- ui/view-caching-strategy — config screens are created fresh from the App's current answer.
- game-logic/activity-session-lifecycle — no session yet, so there is nothing to undo.
