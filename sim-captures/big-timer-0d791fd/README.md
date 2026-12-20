# Big timer layout mock-ups (claude/big-timer-layout at 0d791fd)

Simulator captures, Connect IQ SDK 9.3.0, English simulator.

- `sheets/`: A (timer in the centre) and B (TV scoreboard) side by side, one sheet per watch.
- `raw/<variant>_<profile>_<device>/`: every capture of the 18 requested scenarios.
- `default-layout-walk/`: clean head with the default layout, 21-screen walk used for the pixel comparison with master 379dc40.
- `compile-warnings-71-targets.txt`: warning summary of the clean head on the 71 targets (same as master).

Test patches (forced defaults, forced starting score, variant B renderer) are not committed anywhere.
