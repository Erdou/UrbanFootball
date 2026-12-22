---
name: Winner Stays
description: 3 to 6 teams rotate at each New match (loser to the back of the queue, winner keeps its side); pure model, color builds only
type: standard
---

# Winner Stays

Three to six teams (A to F) share the pitch. At each **New match** the loser goes to the back of the
queue and the first waiting team comes on in its place, on its side of the screen; the winner keeps its
side. Off by default (0 teams). With the mode off every new path is inert and the app is identical to
the version without it (screens, FIT, pause menu).

## Ownership

- `UrbanFootballWinnerStaysModel` (pure: no drawing, haptics, session or navigation) holds the team
  count, the team on each side, the queue, the match in which each side's team came on, and the wins.
  Team ids: 0 = A … 5 = F; `UrbanFootballWinnerStays.getLetter(id)` gives the letter ("" for none).
- The activity view owns one instance, created by `configureWinnerStays(teams)` the first time the mode
  is turned on (`_winnerStays`, null until then). It writes the history and rotates the teams in
  `startNewMatch(leftLeaves)` (`finishMatchInHistory()`), and answers `getTeamOnSide()`,
  `getSideTeamLetters()`, `isWinnerStaysOn()`, `getWinnerStays()` (the model, or null when off).
- The App reads the `winnerStaysTeams` property (0, 3–6; Garmin Connect list) and pushes it with
  `applyWinnerStays()` (main view opened, settings changed, value set on the watch). The Settings row
  (sixth and last, `SETTINGS_ROW_WINNER_STAYS`, podium icon, value = number of teams or No) opens
  `UrbanFootballWinnerStaysView`, the goalie duration screen re-titled (No, 3–6); confirming writes
  the same property (`setWinnerStaysTeams()`), so the value is kept between sessions. The App
  also holds the choice of the **New match?** confirmation (`_newMatchLeftLeaves`, `swapNewMatchLeaver()`).
- Monochrome builds leave the mode out: the model, the module and every call to them are
  `(:colorDisplay)`, with `(:monochromeDisplay)` stubs (`isWinnerStaysOn()` false, `getTeamOnSide()`
  0/1, `finishMatchInHistory()` without teams, renderer stubs). The compiler rejects a call to a
  method of an excluded class even on an untyped variable, so shared code never calls the model.

## Rotation

```
isLeftDefaultLeaver(left, right):
    left != right   -> the side with fewer goals
    draw            -> the side whose team came on earlier (on the pitch the longest)
    same match      -> the lower letter (A at the first match)

getNextTeams(leftLeaves):
    leaver's side  <- queue[0]
    stayer's side  <- queue[1] only if the stayer's letter was removed (team count lowered)

rotate(left, right, leftLeaves, nextMatchNumber):
    winner by the score gets a win (a draw gives none)
    teams that come on leave the queue; the leaver joins its back (a removed letter never does)
    "came on" match number updated for each side whose team changed
```

- The rotation runs in `startNewMatch()`, after `matchHistory.finishMatch(score, teams)` and before the
  score is reset, whatever ended the match (full time, goal limit, or none). Nothing happens at full time
  itself.
- The **New match?** confirmation shows the pairing `getNextTeams()` gives for the default leaver; UP or a
  tap on the line swaps the leaver. The choice is passed to `startNewMatch()`; null means the default.
- Wins are stored at the rotation only. `getWins(team, left, right)` adds the match being played from its
  current score (leader +1, draw nothing), so the last match of the session counts, corrections move the
  win, and nothing is counted twice. It does not wait for `isMatchFinished()`: without the match timer or
  a goal limit, no match is ever finished for the app.

## Team count changes

- Off → N (or N → off): the match being played becomes A (left) against B (right), the other letters wait
  in order, every win back to 0, both sides "came on" at the current match number.
- N → more: the new letters join the back of the queue with 0 wins (a letter still on the pitch after an
  earlier reduction just stays).
- N → fewer: the highest letters leave the queue; one on the pitch plays on, then goes off at the next
  rotation (even as winner) and does not come back.

## Screens

- Match screen: `getSideTeamLetters()` is passed to `drawScreen()`; null keeps the screen identical.
  `drawTeamLetters()` puts each letter (`FONT_SMALL`) beside the outer edge of its score, centred on
  the digits, or else level with their baseline (the timer layout's smaller score sits close to the
  gauge); a letter that would still cross the round edge or reach the heart rate gauge is left out
  (two-digit scores on 260 px screens). Same code in both layouts (see match-screen-layouts): it reads
  the layout's score font, position and offset. The foul pips sit on the inner side, between the
  score and the ball, so they never meet a letter. On a filled team panel it takes the team text color, otherwise
  `secondaryText`. The always-on screen shows no letters.
- Matches list: a "Wins" header row, one row per team in playing order (pitch with the play marker,
  then the queue numbered from 1) with the wins, then the matches with their letters at the edges of a
  wider score column (narrow "9 - 9" sample when no score of the list has two digits).
- **New match?**: `setNextTeams()` adds the "Next: A - B" line (`winnerStaysNextFormat`) to the summary,
  under the time line, kept when the period rows are dropped; the summary layout is recomputed when the
  line changes. If the summary does not fit, the line is drawn under the plain question. **Save?** never
  shows it.
- Pause menu: with the mode on and the match over (`isMatchFinished()`), it opens on **Matches**.
- Colors screens: `getSideLabel()` adds the letter ("Left · C"). Colors follow the team ids
  (`getTeamColor(team)`): A and B use `leftTeamColor` / `rightTeamColor`, C–F the hidden properties
  `teamCColor` … `teamFColor`, set on the watch only.

## FIT

- Lap fields 8/9 (`match_left_team`, `match_right_team`, uint8, 1 = A … 6 = F, 0 = mode turned off
  since) are created only when the mode is on as the recording is created
  (`UrbanFootballFitContributor(session, withTeams)`), and follow the lap score fields, held 2 s with them
  after a lap closes. Ids 4–7 are kept for the foul counter.
- The session score fields still add up each side of the screen.
- With the match timer's half-time, a match has several laps (period laps): each carries the teams of
  the match. Foul fields (ids 4–7, foul counter) are separate: the foul counts belong to the two teams
  of the match being played (`getMatchTeamOnSide()`, 0 kicked off on the left), not to the rotating
  team ids, so the foul counter works the same with or without the mode.
