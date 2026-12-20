# Foul counter, simulator re-check of ffc109e (branch claude/foul-counter, master 4e63e93)

SDK 9.3.0, Connect IQ simulator. `f3-*` = head plus the unchanged test patches (pips); `f3n-*` = the same plus the
uncommitted "variant-number" patch (count as a number). `f3-colonly-*` / `f3-m-colonly-*` = head / master with team
colours only (feature off).

## Result
- Compile: 71/71 targets, warnings identical target by target to master 4e63e93.
- Feature off: fenix7pro identical to master apart from running time digits; instincte45mm 4/4 identical.
  Team colours with the feature off: identical to master to the pixel on fenix7pro, fr965 and venusq2.
- fr965, team colours: each panel ends 11 px further from the ball (inner edge x 192 -> 181 of 454). Panel to pips 5 px,
  pips to ball 5 px; over-limit number 5 px from the ball, 4 px from the panel border, also at 12 - 10; number variant 4 to 5 px.
  Score digits to panel edge: 26 px or more.
- Venu Sq 2, team colours: panels did not move (same edges as 50254b9). Pips are 5 px instead of 7 and clear the ball
  by 2 px and the panel by 2 to 3 px. The over-limit number and the number variant still touch the ball or the panel edge (0 px).
- Instinct E 45 / E 40 / 3 Solar 45: right column fully visible below the ring (3 rows; three fouls show three, limit shows
  five squares, over-limit number whole). 1 to 3 px below the ring; 2 px above the right exclusion countdown; far from the game line.
- fenix7pro: positions unchanged from 50254b9; pips are now 7 x 7 rounded squares, filled and outlined the same size.

Not checked: real watch, vibration, Garmin Connect display, languages other than English and French.
