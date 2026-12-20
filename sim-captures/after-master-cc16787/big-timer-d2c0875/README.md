# PR #19 (big timer), head d2c0875 — light check after master cc16787

d2c0875 merges master cc16787 (#26, #23, #27) and fixes the semantic conflict with #27 (the summary's low-power call passes null for #19's extra argument of UrbanFootballLowPowerRenderer.drawScreen).

- Compile: 71/71, no error; warnings identical target by target to fb43bf5 (bt8-head) and to master a101fb0.
- R4 (FR, fenix7pro): Settings → Layout → Big timer and back, as on fb43bf5.
- S1: Big timer layout, match timer to full time, then pause → Save?: the #27 summary is pixel-identical to master cc16787 with the same forced settings (`bt9-S1-head` vs `bt9-S1-master`).
- Real Always-On on fr965 with matchLayout forced to Big timer: the Save? summary (02, 03) and the pause menu (04) are identical to master cc16787 once the minute burn-in shift is aligned (0 differing pixels after a 0..6 px offset).
- Owner build d2c0875 as is: starts (`bt9-owner-start`).
