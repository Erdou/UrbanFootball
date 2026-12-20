# Big timer layout, always-on fix (claude/big-timer-layout at 11d41f3)

Simulator captures, Connect IQ SDK 9.3.0.

- `review-low-power.png`: the five requested scenarios (forced low-power screen), three captures each.
- `raw/<scenario>/`: the same captures at full size.
- `always-on-real-mode/timer/` and `always-on-real-mode/score/`: Forerunner 965 in the simulator's real Always-On
  mode with the Screen Heat Map window (Luminance Usage read-out), timer layout and score layout, same forced
  settings (time of day, exclusions, score 12-10).
- `compile-warnings-71-targets.txt`: warning summary of the clean head on the 71 targets (same as master).

Luminance Usage read on the heat map window (Burn-in State: NO everywhere):

| screen | timer layout | score layout |
|---|---|---|
| pre-start | 2.11 % | 2.13 % |
| match 12-10 | 4.84 % | 3.56 % |
| match with three exclusions | 4.93 % | 3.72 % |
| one minute later | 4.53 % | 3.66 % |

Test patches (forced defaults, forced scores, forced low-power mode) are not committed anywhere.
