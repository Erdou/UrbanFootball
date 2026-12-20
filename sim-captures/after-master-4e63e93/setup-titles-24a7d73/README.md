# Setup title fit — simulator check of 24a7d73 (claude/setup-title-fit, merged with master 4e63e93)

SDK 9.3.0 simulator. `MD` = master 4e63e93 + the uncommitted title demo, `BD` = 24a7d73 + the same demo,
`M` / `B` = the real app without the demo. `sheets/` holds one contact sheet per run, `traces/` the `TT` lines
of the demo (text widths, font and position chosen by the master rule and by the branch rule), `owner/` the
French sheets prepared for the owner.

## Result

| Check | Result |
| --- | --- |
| Compile, 71 targets | 71/71, warnings identical target by target to master 4e63e93 |
| DEMO-EF fenix7pro, fenix7s, fenix7x, fr965 | every capture identical MD/BD except the titles the trace marks CHANGED (fenix7pro ef15, fenix7x ef09) |
| DEMO-EF venusq2 (taps) | 16/16 identical, trace: 0 title changes out of 288 |
| DEMO-CHANGED fenix7pro / fenix7s / fenix7x / fr965 | 24 / 16 / 14 / 27 titles change; none cut; smallest edge margin 1.7 / 2.5 / 3.8 / 1.6 px |
| DEMO-LANG fenix7pro in jpn, kor, tha, zhs, zht | 40/40 captures identical MD/BD, no title of these languages changes |
| FLOW-FR fenix7pro (simulator in French) | f1–f7 identical M/B; f8 « Échauffement ? » TINY → SMALL, 3.8 px (left) and 5.2 px (right) from the round edge |
| FLOW-EN fenix7pro, fr965 | 8/8 identical M/B |
| Instinct E 45 mm, Instinct 3 Solar 45 mm, Instinct E 40 mm | **not as intended**: see below |

## Instinct: the title still ends under the bezel ring

`WatchUi.getSubscreen()` returns the round window itself (x=113, 62 px wide on the 45 mm models, 52 px on
the 40 mm). In the simulator's device image the ring around that window also hides display pixels:

| Device | Subscreen box | Hidden ring on the title rows | Branch limit (box − 4 %) | Overlap |
| --- | --- | --- | --- | --- |
| instincte45mm, instinct3solar45mm (176 px) | x = 113 | x = 101 … 112 | title may reach x = 105 | 5 px |
| instincte40mm (166 px) | x = 113 | x = 104 … 112 | title may reach x = 106 | 3 px |

So every title the branch moves left of the subscreen still loses the end of its last letter (45 mm: 101 of the
168 changed titles, the other 67 overflow in XTINY; 40 mm: 105 of 145, 40 overflow). See
`sheets/zoom-x3-BD-instincte45mm.png` and `owner/instinct-variante-a-*.png` against `owner/instinct-variante-b-*.png`
(master: title centred, one letter under the ring, the rest readable inside the window).
Real usable width left of the ring on the title rows: 88 px on the 45 mm models (x = 13 … 100).

## Not verified

Real watches (fonts, the physical ring of an Instinct), Arabic, Hebrew and Vietnamese rendering, the other
63 targets beyond compilation.
