# Undo the Last Action — Shaping Notes

## Scope

Extend the 3-second goal undo to the other actions that can be made by mistake during a match:
an exclusion started on the wrong team or by accident, and a goalie timer reset. Prepare the
hook for the foul counter (not built yet). Out of scope: undoing a Score Adjust correction (a
normal +1 repairs it), a new match, the kick-off after the warm-up.

## Decisions (owner, 2026-12-20)

- **Gesture: repeat the same press within the window** (variant A). The exclusion is taken back
  by its team's control (UP / DOWN, or a tap on that half), the goalie reset by the reset control
  again (BACK short press, bottom tap, swipe right). One press; nothing extra when unused; works
  the same on touch watches with two buttons and on Instinct.
- **3 seconds for everything**, like the goal undo.
- **Signal: gray**, the color of a goal under undo: the new exclusion countdown (only that one,
  when the team's countdowns share a line) and the goalie line. Monochrome Instinct watches show
  no mark (gray comes out black there, and the goalie line would cover the game line): the
  vibration is the cue. An inverse-video mark for the countdown alone is possible later.
- **New match is not undoable**: its FIT lap is already closed (a lap cannot be removed or
  merged) and its confirmation screen already protects it.
- **Pause closes every window**, as it closed the goal undo.

## Alternatives set aside

- **"Undo: <last action>" row in the pause menu** (no time limit): 4–5 presses and the game
  clock stops; no good place for the row (first = default selection, so START START would undo;
  after Resume it moves Save and Discard; last, it moves Matches and Goals away from "one UP from
  Resume"), and it competes with the Settings row.
- **An entry in Score Adjust Mode**: no free key left on 5-button watches (UP side, DOWN −1,
  START picker, BACK exit); it would take START in the picker away from "close", and it does not
  fit the goalie reset. No free gesture on two-button touch watches.

## Interplay

- Two records: the team record (goal or exclusion, later foul) and the goalie reset record. A
  goal followed by a reset keeps both undoable, as on master.
- Rotation (reset on conceded goal): a manual reset after that goal takes the goal's goalie
  cycle (the goal undo keeps the new countdown, as before) and holds it; undoing the reset gives
  it back; undoing the goal first chains the offsets. A conceded-goal reset after a manual one
  drops the manual reset's undo.
- Exclusions are found by identifier, so ending or other exclusions never make the undo remove
  the wrong one.

## Foul counter hook

`UNDO_TEAM_FOUL` is reserved in `UrbanFootballUndoModel`: record each foul with
`recordTeamAction(UNDO_TEAM_FOUL, isLeft, expiresAt)`, check `isTeamAction(UNDO_TEAM_FOUL, side, now)`
on that team's control, and take one foul back. The foul counter's own gesture decides which
control that is.

## Standards Applied

- game-logic/score-undo-window — rewritten for the three actions and the model
- game-logic/goalie-timer-state-machine, game-logic/goalie-pre-alert — offsets, manual reset undo
- ui/input-state-machine — the undo goes through `handleBackCommand()` like the reset
- ui/timer-state-expiration — one shared undo timer plus the `onUpdate()` check
- ui/team-colors — monochrome builds: `(:colorDisplay)` / `(:monochromeDisplay)` twins
