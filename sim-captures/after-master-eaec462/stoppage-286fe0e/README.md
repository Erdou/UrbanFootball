# PR #24 (match clock stoppage) — light check after #22, head 286fe0e

Master: eaec462 (#22 period laps merged). Simulator SDK 9.3.0, fenix 7 Pro unless noted.

- Diff: the branch's own changes (source/, resources*, manifest) are line for line those of f6fe230 against cc16787. The ActivityView conflict keeps #24's stoppage hooks next to #22's `requestPeriodLap()`.
- Compile: 71/71, warnings identical target by target to master eaec462 (`warnings-head.txt`, `warnings-master-eaec462.txt`).
- `st5-arret-tours` (stop patch 19b1058b3f8ceb8f, 2 × 1-min halves): STOP and RESTART at the same el=10814, no LAP line between them. FIT: 3 laps, 83.9 s (60 s play + 23.1 s stoppage) 1/0 · 60.0 s 1/0 · 17.0 s 1/0, session 1/0. Save? summary: Game 01:17 (stoppage excluded).
- `st5-enreg-arret`: Save? during the stoppage shows Game 00:07 (el at STOP), 00:12 after the restart.
- `st5-fr-arret2` (French): "Arrêt : 00:53", goal during the stoppage, time and goalie frozen, restart.
- Identity without a stoppage vs master eaec462: short path 5/5 and match timer 5/5 pixel-identical.
- `st5-s1-*` (#22's short patch 38094e32300c95d0): 5 laps 0/0 · 2/1 · 2/2 · 3/2 · 3/2 on both, durations within 0.1 s.
- `st5-owner-check`: owner build (head + montre patch + 10-minute match) starts at "Period 1/2: 05:00", stop, goal, restart.
- No error or exception line in any log.
