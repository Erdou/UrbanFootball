# Setup title fit — short check of b2b623b (variant b: Instinct left as on master)

claude/setup-title-fit at b2b623b, which contains master 4e63e93. SDK 9.3.0 simulator. `MD` = master 4e63e93 +
the uncommitted title demo v2, `BD` = b2b623b + the same demo, `M` / `B` = the real app. The full render of the
previous head is in `../setup-titles-24a7d73/`; what it showed on round and rectangular screens still holds, as
the layout code of b2b623b decides the same there (see fr965 below).

| Check | Result |
| --- | --- |
| Source diff | `source/UrbanFootballLayout.mc` equals dd026b5 except one comment line; nothing else in `source/` differs from master; `docs/store-listing/` untouched |
| Compile, 71 targets | 71/71, warnings identical target by target to master 4e63e93 |
| INSTINCT-ID instincte45mm, instincte40mm, instinct3solar45mm | 16/16 captures identical MD/BD on each; trace `changed=0` out of 288 titles on each |
| FLOW-EN-I instincte45mm (real app) | g1–g8 identical M/B |
| XTINY-DOWN fr965 | same 27 changed titles as for 24a7d73, 30/30 captures identical to that render, `TT` lines identical |
| FLOW-FR fenix7pro (simulator in French, real app) | 8/8 identical to the render of 24a7d73: f1–f7 identical to master, f8 « Échauffement ? » TINY → SMALL, 3.8 px (left) and 5.2 px (right) from the round edge |

Not verified: real watches, Arabic, Hebrew and Vietnamese rendering, the other targets beyond compilation.
