# Goal Limit — Shaping Notes

## Scope

Internal idea (Trello "Fin de match à N buts"), not a user request. The usual five-a-side rule when
teams rotate: the match stops at the first of the two, N goals scored by a team or time up. A setting
for N, off by default, and a vibration and end screen when it is reached. It blocks the winner-stays
mode (3 teams or more, queue), which is not coded here: the end of a match is made reusable for it.

## Decisions (owner, 20/12/2026, unless marked)

- **Where N is set: the Settings menu of the pause menu** (PR #18), a "Goal limit" row opening the
  goalie duration screen re-titled, values No and 1 to 20. It writes the `goalLimit` property, also in
  the Garmin Connect settings (`Goal limit (0 = off)`, 0–20), so it is kept between sessions. No extra
  press at setup for anyone. Because the value persists, the pre-start screen shows `Goal limit: N`
  while it is on. Alternative set aside: a setup question after "Match timer? Yes" (one more press for
  every match-timer user, nothing without the match timer).
  The row was added once PR #18 was merged: the third row of the Settings menu (color watches), with
  a ball icon and the number (or No) under the label, like the goalie row shows its minutes; "2" alone
  rather than "2 goals" avoids plural forms in 36 languages. Monochrome watches keep their Settings
  row opening the goalie timer directly (no extra press for goalie settings) and set the limit in
  Garmin Connect; alternative left to the owner: a two-row list (Goalie timer, Goal limit) there,
  reusing the setup list screen, at the cost of one press to reach the goalie timer.
- **Changing N during a match** (orchestration proposal, kept): it applies at once. A limit already
  reached ends the match at the next check (from the pause menu, the windows are already closed, so
  the match is over on resume). After a goal-limit end, N raised above the score or set to No puts the
  match back on, like a score correction.
- **The N-th goal ends the match once it can no longer be undone** (orchestration, recommended
  variant): when its 3-second window closes (expiry, pause, exclusion picker), never while Score Adjust
  Mode is open. The match ends at that moment (about 3 s after the goal), so no clock jumps back.
  Alternative set aside: end at the goal and take it back if the goal is undone (a full-time buzz for a
  mistaken goal, then "un-ending" the clocks).
- **Correction after the end: the match goes on** (owner). If a Score Adjust correction leaves both
  teams under N, a goal-limit end is taken back: match timer, goalie timer and exclusions run again from
  where they stopped, with one long pulse; the time spent over is not counted. A time end never
  reopens. Alternative set aside: the end stays, Score Adjust only corrects the score.
- **N applies without the match timer** (orchestration): "first to N goals"; the game line then shows
  `Full time`.
- **N reached during the half-time break ends the match** (orchestration), without a second half.
- **Values No / 1–20 by steps of 1, without plural forms** (orchestration). Nothing shows N during the
  match.
- **End screen: the existing `Full time`** state, through the same `onMatchFinished()` hook as a time
  end. The end-of-match summary (card "Écran de fin de match") builds on it: `getMatchEndReason()`,
  `getPlayedGameTimeMs()` frozen at the end, goals entered after the end in the last minute.
- **New match**: nothing automatic at the end; pause menu → Matches → New match as before. The limit
  stays as set for the next match.
- Two goals reaching N in a row within 3 s cannot happen: while a goal's undo window is open, a goal for
  the other side is ignored (existing behaviour).

- **With the clock stoppage (#24) and period laps (#22)** (orchestration plan, accepted 21/12/2026):
  a goal-limit end during a stoppage ends the stoppage; a reopen never brings it back. The end
  closes the period (or break) lap like full time and the after-match lap follows; an end while
  paused closes its lap at the resume; a reopen adds no lap (set aside: a lap at the reopen, which
  could last 2–3 s) and drops a lap still pending from the same pause.

## Model

- `UrbanFootballGoalLimitModel` (pure): N, `shouldEnd(phase, scores, undoable goal side, Score Adjust
  open)`, `shouldReopen(end reason, scores)`.
- `UrbanFootballMatchTimer`: `finishEarly(now)` (from PLAYING or BREAK, count-up mode included; applies
  due transitions first), `reopen(now)`, `canReopen()`, `getEndReason()`, `EVENT_MATCH_REOPEN`.
- Activity view: `maybeEndMatchAtGoalLimit()` on each tick and when the undo window or Score Adjust
  Mode expires; `maybeReopenMatchAfterCorrection()` after a score goes down; `onMatchReopened()` hook;
  `getUndoableGoalSide()` is the only reader of the undo state (the goal record of
  `UrbanFootballUndoModel`, since #21).

## Compatibility with other branches

- Match clock stoppage (claude/match-clock-stoppage) adds stop/restart functions to the timer and a
  goalie freeze at the exact instant; `finishEarly` / `reopen` are separate functions.
- Undo last action (#21, merged): `getUndoableGoalSide()` reads the goal record of the undo model, and
  the undo timer's expiry (`onUndoTimerTick()`) checks the limit. A goalie reset or an exclusion made
  before a goal-limit end stays undoable after it, as after a time end: the goalie timer keeps the
  restored value frozen.
- Big timer layout (#19): the match line is chosen by `showsMatchLine()`.

## Standards Applied

- game-logic/goal-limit (new), game-logic/match-timer-state-machine, game-logic/score-undo-window,
  game-logic/score-adjust-mode
- app-lifecycle/app-as-coordinator — the App reads and writes the setting and opens the screen
- ui/timer-state-expiration — end checked in the tick and in the expiry callbacks
- resources/string-key-naming, resources/localization-scope — `goalLimitTitle`,
  `settingGoalLimitTitle` in the 36 languages
