# Light rechecks after master cc16787 (PRs #26, #23 and #27 merged)

SDK 9.3.0. Warning reference: `ma10-sdk930` (master a101fb0, 71 targets); #26, #23 and #27 each compiled 71/71 with
warnings identical to it, and a partial build of master e5a6253 (41 targets) is identical too. See
`warnings-vs-master-a101fb0.txt`.

- `stoppage-f6fe230` (PR #24, merge of cc16787 plus the drawScreen fix for the #27 always-on summary): 71/71, warnings
  identical. Branch-own changes = those of 2ce5eaf plus the one announced argument. `st4-enreg-arret`: Save? opened during a
  stoppage shows Game 00:07 (el at STOP = 7816 ms, stoppage time excluded), back to the match still stopped, after restart
  Game 00:12. `st4-avant-back-arret`: BACK on the pre-start screen opens Warm-up?, kick-off normal, hold START stops at
  el=6121 and restarts at el=6121; no START trace before kick-off. `st4-recap-lp-*`: forced low-power summary (TL patch of
  #27 on both sides) vs master cc16787: identical after the per-minute burn-in shift (-1, -3 px), see `recap-lp-cmp.png`.
  `st4-owner-check`: owner build start-up (10-minute match, trace line).
- `period-laps-0c81a33` (PR #22): 71/71, warnings identical; branch-own changes identical to a47759e. `lp3-s1-recap`: 5 laps
  0/0, 2/1, 2/2, 3/2, 3/2, session 3/2 (`fit-laps.txt`); the #27 Save? summary reads 3 - 2, Game 01:00 (2 x 30 s, break
  excluded), Period 1 2 - 2, Period 2 1 - 0. `lp3-owner-check`: owner build start-up (4 min, half-time, 1-minute break).
