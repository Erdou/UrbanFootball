# Foul counter, simulator check of 509888d (branch claude/foul-counter, merged with master 4e63e93)

SDK 9.3.0, Connect IQ simulator. Test patches (settings forced, `FOUL` traces) were applied locally and never committed.

## Result
- Compile: 71/71 targets, warnings identical target by target to master 4e63e93.
- Feature off: screens identical to master (fenix7pro and instincte45mm; only running time digits differ). Exclusions alone: 4/4 screens identical.
- Counting, undo within 3 s, removal, limit alert, period reset, new match: traces as expected (`*/foul-traces.txt`).
- Activity file (`fl-fit`): lap 1 fouls 2/0, lap 2 fouls 0/1, session 2/1.
- Real Always-On, fr965 (`fl-aod2.png`, `fl-aod-readout.png`): 3.54 % with pips and two exclusions, 3.30 % for the same screen without the foul counter.

## Defects found
1. Low-power screen: the game line is drawn red when the right team is at or past the limit and no exclusion is running (`fl-aod-fr965/a01-always-on.png`, `fl-aod2.png`).
2. Team colours: the pip column and the over-limit number straddle the edge of the colour panel; red on the red panel loses half of each pip; in Score Adjust the number is cut by the highlight frame (`fl-zoom-fc.png`, `fl-zoom-colors-limit.png`, `fl-zoom-couleurs.png`).
3. Instinct E 45 mm and Instinct 3 Solar 45 mm: the right team's pips are hidden by the sub-screen, one or two of five remain visible (`fl-zoom-instinct-b.png`, `fl-zoom-fautes-instinct.png`).

## Measured gaps, fenix7pro (px)
digit to pips 8, pips to ball 6 (left); ball to pips 15, pips to digit 20 (right, score 9); "6" to ball 5 with 12 - 10; limit 7 (two columns): 2 to 5. Venu Sq 2: pips to ball 2.

Not checked: real watch, vibration, Garmin Connect display, other languages than English and French.
