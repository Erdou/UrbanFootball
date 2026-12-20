# Match clock stoppage — branch claude/match-clock-stoppage at 8aa17f1

Simulator check (Connect IQ SDK 9.3.0) against master 4e63e93, 20 Dec 2026. Hold START (0.7 s) stops or restarts the match clock.

- Compile: 71/71 targets, warnings identical target by target to 399eec2, the second parent of master 4e63e93 (the two differ only by `docs/usage-guide.md`); see `logs/warnings-71-*.txt`.
- `identite-compte-*`, `identite-chrono-*`: unpatched branch against master 4e63e93 on fenix7pro, without and with the match timer and no stoppage. Screens are pixel-identical except running time digits (`*-head-vs-master-*.png` side by side).
- `arret-fenix7pro.png`: stop, goal during the stoppage, restart, activity pause during a stoppage, half-time, goal list. `logs/arret-fenix7pro.trace.txt`: elapsed time and goalie time constant between STOP and RESTART, same to the millisecond at RESTART, stopped time not growing while the activity is paused.
- `arret-fenix7pro-fr*.png`: French, without and with the time of day ("Arrêt : 00:5x" on the orange band; band 14 px below the score and 7 px above the goalie line with the clock).
- `arret-fr965.png`, `arret-always-on-fr965.png`: AMOLED, and always-on (red text, no fill).
- `arret-venusq2.png`: two-button touch watch, `startHold=false`, never a band; holding the top button opens Score Adjust exactly as on master (`ref-master-cc72bcc-venusq2.png`, `ref-head-sans-chrono-venusq2.png`: pixel-identical).
- `arret-annulations-fenix7pro.png`: goalie reset and exclusions started, undone and frozen during a stoppage (values in the trace).
- `arret-sombre-exclusions-*.png`: dark theme, team colours, clock, exclusions. On fenix7pro the top row of the band touches the bottom row of the exclusion countdown (`zoom-bandeau-exclusion-fenix7pro.png`), digits not cut.
- `arret-instincte45mm.png`, `zoom-instincte45mm.png`: on Instinct E 45 mm the goalie line overlaps the period line, and therefore the band. The same overlap exists on master without this branch (`zoom-ref-master-instincte45mm.png`, master cc72bcc).
- `X1-*`: a 0.5 s hold pauses the activity at release (no stoppage); a 3 s hold stops once; 70 s stopped on a 60 s period does not end the period.
- `X2-*`: "New match" and "Save" during a stoppage clear it, no crash.
- `build-proprietaire-fr-fenix7pro.png`, `planche-proprietaire-francais.png`: owner test build (branch + on-screen START trace line, 10 min match), French with the clock.
- `captures/`: raw screens per scenario; `logs/*.trace.txt`: console lines of the test builds; `scenarios/`: the scripts played.

Not checked: a real watch, the 67 other targets beyond compiling, Venu Sq 2 and Instinct against master 4e63e93 itself (reference cc72bcc), Arabic/Hebrew/Thai rendering, the number of active timers (no "Too Many Timers" in any log).
