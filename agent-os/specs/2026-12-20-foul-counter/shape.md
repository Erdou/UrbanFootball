# Foul Counter — Shaping Notes

## Scope

Referee mode: count each team's accumulated fouls (futsal style), per period, with an alert at a
configurable limit (5 in futsal). A foul counted by mistake can be taken back. Optional and
invisible by default. Internal idea, no user request.

## Decisions

- **Command (owner, 2026-12-20: "the foul first").** One referee picker for every referee action
  instead of competing paths: hold UP (Score Adjust Mode), START, then UP = left team, DOWN = right
  team (3 actions). The picker opens on `Foul +1`; START moves on to `Exclusion 2:00` (exclusions
  enabled), then `Foul -1` (a team has a foul this period), then back. With a single action START
  closes the picker, so with exclusions alone it is unchanged. An exclusion therefore takes one
  START more when both features are on (4 actions instead of 3): fouls are far more frequent.
  Touch: hold the screen, tap a half (2), the top button moves to the next action.
- **Rejected:** a direct foul gesture outside Score Adjust Mode. Holding BACK or DOWN is taken by
  the watch; holding START is unproven and would move the pause to the key release for everyone;
  a double UP/DOWN press is the goal undo; every Score Adjust key is taken; swipes up/down exist
  only on touch watches (not Instinct, often disabled during activities).
- **Cycle is a list** (`getRefereeActions()`, `REFEREE_ACTION_*`): another action (for instance a
  clock stoppage, if holding START fails) only needs a value and a place in it.
- **Undo:** within 3 s, the same team's control takes the foul back, as for a goal or an
  exclusion: an `UNDO_TEAM_FOUL` record in `UrbanFootballUndoModel`, which replaces the goal or
  exclusion that could still be undone (and a goal or exclusion replaces it). The latest pip is gray
  meanwhile (`showsUndoMarks()`: nothing on monochrome watches). Later, `Foul -1` in the picker. No
  manual reset.
- **Display:** foul lamps between each score and the ball (the band under the scores stays for
  exclusion countdowns): an outlined pip per foul still allowed, a filled pip per foul, filling
  from the bottom; two columns above a limit of 5 (or when the digits are short); every pip red at
  the limit; past it, the count in red. The latest foul is gray during its undo window. With a team
  color, the column goes between the panel and the ball, on the theme background (render of 509888d:
  straddling the panel edge, half the pips sat on the color and a score state's panel frame cut the
  count). Where that space is narrower than a count digit or a full pip plus margins (the ball
  bitmap does not scale: Forerunner 965, Venu Sq 2), the panels end further out, never closer than
  5 px (260 px reference) to the score digits; the fenix 7 family has the room already. Monochrome: filled squares at the limit, no undo mark. Pips are rounded squares (fillCircle at
  5-9 px came out as a square with a spur on MIP screens) with odd sizes, and shrink to 4 px before
  giving way to the number. A column under the subscreen
  (`WatchUi.getSubscreen()`, Instinct E / Instinct 3 Solar) moves down below it and the ring around
  it, which lies outside that box: a fifth of the window's height plus the pip spacing (14 px below the
  box for a ring measured at about 13 px on 176 px screens, 12 px for about 8 px on 166 px).
  Always-on: gray pips outside each score (the space between the scores is the dash's).
- **Alert:** every foul gives one 150 ms buzz; the foul that reaches the limit and every foul after
  it (each one a 10 m free kick in futsal) give 600 ms + 2 × 120 ms. Goalie pulses, match alert
  pulses and exclusion end alerts wait for it. Fallback if a watch ignores patterns: per-tick pulses
  as the match alerts.
- **Periods:** counts restart when the second period kicks off (`onMatchPeriodStarted`); fouls
  counted during the break or after full time belong to the period that ended. Without half-time
  or without the match timer, counts cover the match. New match: zero. Save / discard: cleared.
- **Settings:** Garmin Connect `enableFoulCounter` (default false) and `foulLimit` (1–10, default 5).
  On the watch (color watches): "Fouls", the fifth row of the pause menu's Settings menu (after
  Colors, Goalie timer, Layout and Goal limit; the N-row scrolling list of #19), with a whistle icon
  and its value ("Limit: 5", or No). START opens the foul counter's Yes / No screen (the goalie
  question's screen, titled "Foul counter"), then after Yes the limit (the goalie duration screen,
  1–10, bare number); confirming writes both Garmin Connect properties
  (`Application.Properties.setValue`) and returns to Settings on the Fouls row. No turns the counter
  off at once (same effect as in Garmin Connect, counts kept). BACK changes nothing. Turned on during
  a recording (always the case from the pause menu), the counter works at once but the activity has
  no foul field: FIT fields are created before `Session.start()` and are not added afterwards
  (accepted by the orchestration). Monochrome Instinct watches keep Settings → goalie timer directly
  (no extra press for goalie users); their foul counter is set in Garmin Connect, like the layout and
  the goal limit. No setup question (it would add a press for everyone).
- **Timer layout (#19):** the pips stay between each score and the ball icon (or dash): with the
  timer layout's smaller score fonts, the 62 / 80 offsets leave more room there than in the score
  layout (measured on #19's renders: about 35 px on fenix 7 Pro with a two-digit score, 38 on
  fenix 7S, 50 on Venu Sq 2, 70 on Forerunner 965). The digit band comes from
  `getDigitHeight(scoreFont)`. Always-on timer layout: pips outside each score, sized on its score font.
- **Period laps (#22):** a lap per period and per break; the lap foul fields hold the fouls counted
  during each of them (a foul during the break shows with the first period but is recorded in the
  break's lap).
- **FIT:** four uint8 developer fields, created only when the counter is on as the session is
  created: activity totals (session) and fouls counted during each lap (lap). Turned off, the
  activity has no foul field and Garmin Connect is unchanged.
- **Disabled:** no pips, no prompt change, START in Score Adjust Mode and the picker as on master,
  no FIT field.

## Model interface (`UrbanFootballFoulModel`)

| Method | Use |
|---|---|
| `add(team)` | One foul for team 0 / 1 in the current period; returns its period count |
| `getCount(team)`, `hasFouls()` | Current period counts |
| `getLimitState(team, limit)`, `isLimitAlert(team, limit)` | `FOUL_LIMIT_BELOW` / `_REACHED` / `_OVER` |
| `undoLast(team)` | Take back the latest foul, from the period and lap it was counted in |
| `remove(team)` | Late correction in the current period |
| `startPeriod(index)` | A later period kicks off: its counts start from zero |
| `startLap()` | Called by `addSessionLap()`: lap counts start from zero |
| `getMatchCount`, `getLapCount`, `getActivityCount` | FIT fields |
| `finishMatch()`, `clear()` | New match; save, discard |

Counts are per team (0 = the team that kicked off on the left); the view maps sides through
`getTeamOnSide()`.

## Lap field and period laps

On master a lap is a match (and the warm-up), so the lap fields hold that match's fouls. If
`claude/period-laps` splits the match into [warm-up] | P1 | Break | P2 | after the match, the lap
fields keep counting the fouls entered during each lap: P1 and P2 get their period's fouls; the
Break and after-match laps get the fouls entered there (late entries that count for the period
that just ended on screen), usually 0.

## Standards Applied

- ui/input-state-machine — BACK closes the referee picker through `handleBackCommand()`
- ui/timer-state-expiration — foul undo expiry in the 1 s heartbeat, `onUpdate()` and the shared undo timer
- game-logic/match-timer-state-machine — per-period reset in `onMatchPeriodStarted`
- game-logic/score-undo-window — foul undo window
- ui/team-colors — pips on a filled panel take the digit color; `(:colorDisplay)` / `(:monochromeDisplay)` twins
- ui/responsive-layout — sizes scaled from the 260 px reference
- resources/string-key-naming, resources/localization-scope — 7 strings in all 36 languages
