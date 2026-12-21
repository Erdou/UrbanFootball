# Winner Stays — Shaping Notes

## Scope

Internal idea (Trello "Mode « le gagnant reste »", brainstorm of 28/11/2026): three teams or more with
a queue; at the end of a match the loser goes off and the next team comes on; wins counted per team
over the session. Built on several matches per activity (#14), the goal limit (#25), the end-of-match
summary (#27), period laps (#22) and team colors (#16, #18).

## Decisions (owner, 21/12/2026: "R partout", i.e. every recommendation below)

1. **Activation: a "Winner stays" row at the end of pause menu → Settings** (after Layout #19 and
   Fouls #28, in the scrolling list #19 introduces): No (default), 3, 4, 5, 6, the number alone like
   the goal limit. Remembered between sessions and shared with a Garmin Connect list setting
   (`winnerStaysTeams`). Changeable during the warm-up or a match. Set aside: a setup question (one press
   more for everyone at every session).
2. **3 to 6 teams** (A to F). More teams: new letters at the back of the queue with no win. Fewer: the
   highest letters leave the queue; one on the pitch finishes its match, then goes off for good. No:
   the rotation stops; New match works as without the mode.
3. **Letters A, B, C…**, fixed for the activity: A on the left at the first kick-off, B on the right,
   C, D… waiting in order. **Colors follow the teams** (the #16 model: `getTeamOnSide()` gives a team
   id): A and B keep the two existing colors, C–F get one each (None by default), chosen on the watch in
   Settings → Colors while the team plays, and remembered. Set aside: colors tied to the sides (bibs
   handed over).
4. **The winner keeps its side, the team that comes on takes the loser's side** (as on the pitch). Set
   aside: winner always on the left. The loser goes to the back of the queue.
5. **Draw: the team on the pitch the longest goes off** (the one that stayed from the previous match),
   A at the first match; **UP (or a tap on the "Next" line) on New match? swaps the team that goes off**
   (penalties, another house rule). No third "nobody goes off" state. Wins count by the score only: a
   draw gives none. Set aside: a "Who goes off?" screen on draws; both teams off from 4 teams.
6. **Screens**: the team letter beside the outer edge of each score on the match screen (always-on
   unchanged); a "Next: A - B" line (left team first) on New match?, kept over the period rows of #27;
   at the top of Matches, the teams in playing order (on the pitch, then the queue numbered) with their
   wins, then the matches with their letters ("3  A 2 - 1 B"). Save? unchanged. Pre-start unchanged (the
   letters on the match screen are the reminder). Set aside: a "Teams" pause-menu row; a final standings
   line on Save?; a pre-start line.
7. **Shortcut**: with the mode on and the match over (full time or goal limit), START opens the pause
   menu on Matches: START ×4 to the next match instead of START, UP, UP, START ×3. A pause during play
   still opens on Resume. Set aside: START opening New match? directly (one press more to save at the
   end of the session).
8. **FIT: two lap fields only**, left and right team (uint8, 1 = A … 6 = F), next to the lap scores,
   created only when the mode is on as the recording is created (createField after start is avoided).
   Session totals per side unchanged. Set aside: session "Wins A…F" fields (up to 6 more fields; the
   developer-field budget is shared with the foul counter).
9. **Mode off**: every screen, the FIT and the pause menu identical to master; only the Settings row and
   the Garmin Connect setting are new.
10. **Not on monochrome Instinct watches** (no Settings menu there, limited memory): the code is
    `(:colorDisplay)`, the Garmin Connect setting is ignored there, like team colors. Set aside:
    activation through Garmin Connect only on Instinct.
11. **Goalie timer reset on conceded goal** stays tied to a side ("My team: left/right score"):
    documented. Set aside: "my team" = A in this mode.

Input constraints kept: no long press on BACK or DOWN, UP hold and START hold already taken; only short
UP and taps are added.

## Model

- `UrbanFootballWinnerStaysModel` (pure): team count, left / right team, "came on" match number per
  side, queue, wins; `isLeftDefaultLeaver()`, `getNextTeams()`, `rotate()`, `setTeamCount()`.
- `UrbanFootballMatchHistoryModel`: each entry also packs the two team ids (3 bits each).
- Activity view: `configureWinnerStays()`, `finishMatchInHistory()` in `startNewMatch(leftLeaves)`,
  `getTeamOnSide()`, `getSideTeamLetters()`, `syncTeamsToFit()`.
- App: `winnerStaysTeams` property, `applyWinnerStays()`, `setWinnerStaysTeams()`, the New match?
  choice (`_newMatchLeftLeaves`, `swapNewMatchLeaver()`), Matches preselected in `openPauseMenuView()`,
  extra team colors (`teamCColor` … `teamFColor`).

## Standards Applied

- game-logic/winner-stays (new), game-logic/match-history-model, game-logic/match-summary,
  ui/team-colors, ui/input-state-machine, resources/localization-scope
