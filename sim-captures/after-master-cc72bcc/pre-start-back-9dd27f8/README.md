# BACK on the pre-start screen — branch claude/pre-start-back at 9dd27f8

Simulator check (Connect IQ SDK 9.3.0) against master cc72bcc, 20 Dec 2026.

- Compile: 71/71 targets, warnings identical to master target by target (`logs/warnings-71-*.txt`).
- `ID_branche-fenix7pro.png`: reference path without BACK on the pre-start screen; 9 of 10 screens pixel-identical to master, the 10th differs only by a running timer digit.
- `C_master-C_branche-S3_inject-fenix7pro.png`: left to right, master before/after BACK on the pre-start screen (unchanged), branch before/after (opens "Warm-up?"), then the injected leftover press (still "Warm-up?") and a real BACK (goalie duration).
- `S1_aller_retour_en/fr`: full round trip with changed answers, English and French.
- `S2_durees`: BACK presses of 0.05 to 0.6 s each go back exactly one question; a 1 s hold does nothing.
- `S4_combinaisons`: match timer / half-time / goalie combinations, down to the first question, then BACK closes the app.
- `S5_balayage-venusq2.png`: swipe right on a two-button touch watch.
- `S6_fr965-S7_instincte45mm-X2_echauffement.png`: fr965, Instinct E 45 mm, and warm-up (one kick-off, one goalie reset, 1 s hold ignored).
- `X1_format_apres_aller_retour`: after going back and changing the answers to a 1 min match with half-time, the match played is 2 x 0:30 with a 1 min break and a 3 min goalie timer.
- `parcours-ecarts-branche-vs-master-fenix7pro.png`: the reference walk screens that differ from master (branch above, master below): timer digits and the position of the "Activity saved" animation only.
- `planche-proprietaire-francais.png`: owner sheet, French, time of day shown.
- `logs/*.trace.txt`: `UF` trace lines of the test builds; `scenarios/`: the scripts played.

Not checked: a real watch, the 67 other targets beyond compiling, Arabic/Hebrew/Thai rendering, the dark theme and always-on (no drawing changed).
