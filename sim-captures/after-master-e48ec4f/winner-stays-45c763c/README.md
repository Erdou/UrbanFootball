# Winner stays — first render, head 45c763c (base master e48ec4f)

Test patches from the sub-session's request no. 1 (21/12 09:55 UTC): ws3 f96f934537d41f29, ws3n 38d4bb38c3ce0859, ws3c 459b572ad155dfd1; ws4dx regenerated 6d2de465cd165429 (the first copy failed its gzip CRC).

- Compile: 71/71, warnings identical target by target to master e48ec4f. Instinct .prg size: E 40 399 852 → 411 948 bytes, E 45 400 012 → 412 108 bytes (file size, not runtime memory).
- Mode off, identity vs master e48ec4f: fenix 7 Pro EN 11/11 and FR 11/11, fr965 11/11, Instinct E 45 8/8, Venu Sq 2 4/4; the only differing pixels are ticking clock digits. Instinct with ws3n (3 teams forced): 8/8 identical, trace "WS fit team fields=false".
- ws-run: every capture and WS trace as expected (rotate 1, 2, 3; swap and back). FIT (`fit-ws-run.txt`): 4 laps, lap fields match_left/right_team_score and match_left/right_team: 2/0 1/2 · 0/2 1/3 · 0/0 2/3 · 0/0 2/1; session 2/2.
- ws-fr (French, colours), ws-965, ws-dx-f7, ws-dx-965 (dark, 4 teams, exclusions), ws-vsq2 (tap at y 241 from "WS next line bounds [222, 261]"): as expected.
- ws-10: the request's alternating presses 0.5 s apart fall inside the 3-s undo window and cancel goals (master behaviour), so it was replayed as `ws1-10b` with 3.5 s between goals: letters at 9-9, none at 10-10 and 11-11, nothing outside the screen.
- Gaps (fenix 7 Pro, 260 px): light theme letter A x 29-45, digit from 51 (5 px), right digit to B 14 px, B to the round edge about 25 px; on colour panels A sits fully on its panel, 10 px from the digit; at 9-9, 12 px and 11 px. The exclusion countdown sits below the panels (y 157+), the letters at y 115-133, no contact. The cardio gauge ends about 35 px above the letters.
- `le-gagnant-reste-planche-fenix7pro-fr.png`: owner sheet.
