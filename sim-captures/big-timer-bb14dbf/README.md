# Big timer layout, lower always-on luminance (claude/big-timer-layout at bb14dbf)

Simulator captures, Connect IQ SDK 9.3.0.

- `review-low-power.png`: the three requested scenarios (forced low-power screen), three captures each.
- `raw/<scenario>/`: the same captures at full size.
- `always-on-real-mode/`: Forerunner 965 in the simulator's real Always-On mode with the Screen Heat Map window,
  timer layout, forced settings (time of day, exclusions, score 12-10); `timer-one-hour` adds one hour of game time.
- `compile-warnings-71-targets.txt`: warning summary of the clean head on the 71 targets (same as master).

Luminance Usage read on the heat map window (Burn-in State: NO everywhere):

| screen | timer layout, bb14dbf | timer layout, game time over 1 h | timer layout, 11d41f3 | score layout |
|---|---|---|---|---|
| pre-start | 2.12 % | 2.13 % | 2.11 % | 2.13 % |
| match 12-10 | 4.28 % | 4.69 % | 4.84 % | 3.56 % |
| match with three exclusions | 4.37 % | 4.77 % | 4.93 % | 3.72 % |
| one minute later | 4.18 % | 4.61 % | 4.53 % | 3.66 % |

Test patches (forced defaults, forced scores, forced low-power mode) are not committed anywhere.
