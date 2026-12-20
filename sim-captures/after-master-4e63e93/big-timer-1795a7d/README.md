# Big timer layout, full check before merge (claude/big-timer-layout at 1795a7d, master 4e63e93)

Simulator captures, Connect IQ SDK 9.3.0.

- `sheets/chrono-en-grand-fenix7pro-francais.png`: owner sheet, fenix 7 Pro, French, timer layout with the match timer.
- `sheets/review-*.png`: review sheets (G = gray undo marks, MT = match timer, lp = forced low-power screen,
  W = low-power geometry, own-undo = owner build start and undo contacts, back = BACK contacts).
- `raw/<scenario>/`: every capture. `I4_*` is the first pass of the gray-mark identity check, `I4b_*` the second pass
  with 1.2 s before each capture (the first pass caught the vibration shake and one late goal under machine load).
- `default-layout-walk/`: 22-screen walk in the default layout, head and master, fenix 7 Pro and Forerunner 965.
- `always-on-real-mode/`: Forerunner 965 in the simulator's real Always-On mode with the Screen Heat Map window.
- `compile-warnings-71-targets.txt`: warning summary of the clean head on the 71 targets.

Luminance Usage read on the heat map window (Burn-in State: NO everywhere), score 12-10, time of day on:

| screen | timer layout | score layout |
|---|---|---|
| pre-start "Period 1/2: 00:30" | 2.95 % | 2.93 % |
| Period 1/2 | 4.29 % | 3.68 % |
| Break | 4.26 % | 3.54 % |
| Period 2/2 with two exclusions | 3.89 % | 3.77 % |
| Full time | 3.42 % | 3.40 % |

Timer layout, no match timer, game time over one hour: pre-start 2.08 %, match 3.63 %, with three exclusions 3.80 %,
one minute later 3.45 %.

Test patches (forced defaults, forced scores, accelerated match clock, French overlay, forced low-power mode) are not
committed anywhere.
