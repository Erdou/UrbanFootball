# Foul counter, simulator re-check of 50254b9 (branch claude/foul-counter, master 4e63e93)

SDK 9.3.0, Connect IQ simulator. `f2-*` = head plus the unchanged test patches (pips); `f2n-*` = the same plus the
uncommitted "variant-number" patch (the count as a number instead of pips). Test patches were never committed.

## Result
- Compile: 71/71 targets, warnings identical target by target to master 4e63e93.
- Feature off: fenix7pro 1/4 screens identical and 3 differing only by running time digits; instincte45mm 4/4 identical.
- A (low-power game line): fixed. Game line gray with the right team at the limit, forced low power (fr965, venusq2)
  and real Always-On on fr965: 3.44 %, 3.53 % with two exclusions, 3.44 % with the over-limit number (`f2-aod2.png`).
- B (team colours): fixed on fenix7pro. Column fully between panel and ball: panel to pips 2 px, pips to ball 1-2 px;
  over-limit number 1 px from each; whole in Score Adjust and in the picker. Still touching on fr965 (number 0 px from
  the ball) and on Venu Sq 2 (pips 0 px from the ball, number about 3 px over it).
- C (Instinct sub-screen): improved, not fixed. The right column moves below the sub-screen box, but the bezel ring
  around the window is about 13 px thicker (45 mm) or 8 px (40 mm): one row of three stays hidden, the next touches the ring.
  Three right-team fouls read as two (`f2-zoom-instinct-fr.png`).
- Limit 7 with team colours: one column of seven 5 px pips, not the number (`f2-zoom-fc.png`).
- Filled pips are still drawn as 6-7 px squares with a 1 px spur on MIP screens (`f2-zoom-pips.png`); real discs on fr965.

## Pips or number
`compteur-de-fautes-pastilles-ou-nombre-fenix7pro-francais.png` and `...-autres-montres.png` compare both.
Number: 8 x 12 px on fenix7pro (about 1.0 x 1.5 mm), nothing at 0, gray during the undo window, red from the limit.
With team colours it overlaps the ball on fr965 and Venu Sq 2; on Instinct E the right number is half hidden by the bezel.

Not checked: real watch, vibration, Garmin Connect display, languages other than English and French.
