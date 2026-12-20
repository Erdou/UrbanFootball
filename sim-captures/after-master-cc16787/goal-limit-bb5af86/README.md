# PR #25 (goal limit), head bb5af86 — light check after master cc16787

bb5af86 = merge of master cc16787 (#26, #23, #27) + the summary fix (time played stops at a goal-limit end). Branch-own source changes = those of 2745441 + bb5af86, nothing else.

- Compile: 71/71, no error; warnings identical target by target to 2745441.
- r1 (count-up): GL END played=16049 → Save? and New match? show 2 – 0, Game 00:16 (not the 15 s waited after the end).
- r2 (FR, 2 × 1:00): GL END in period 1, played=16050 → Enregistrer ? 2 – 0, Jeu 00:16, one line « Période 1 2 - 0 ».
- r3: second goal during the break, EV 3 alone then GL END, played=59999 → Save? 2 – 0, Game 01:00, Period 1 2 - 0.
- Identity with master cc16787, limit off: id-countup 3/3 and Save? at 2 – 1 2/2 pixel-identical.
