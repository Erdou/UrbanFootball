# Foul counter (pips), light check of a3b9669 after master cc16787

SDK 9.3.0. Head a3b9669 = da1a1a5 (Venu Sq 2 fix) merged with master cc16787. Warning reference `mcc1-sdk930` (master
cc16787, 71 targets, itself identical to a101fb0): head 71/71, warnings identical target by target.

- `fc4-id-*`: counter disabled, head vs master on fenix 7 Pro and Instinct E 45: 6/6 and 6/6 identical to the pixel.
- `fc4-fr-fautes-excl` (display patch rebuilt as display-colors without the two colour lines, the display patch received
  was corrupt; French overlay): foul, grey pip, exclusion with the extra START, remove a foul, close: as expected.
- `fc4-couleurs` (fenix 7 Pro) and `fc4-couleurs-tactile` (Venu Sq 2): pips between the colour panel and the ball; the red
  6 does not touch: fenix 7 Pro 1 px from the ball and 1 px from the panel, Venu Sq 2 1 px from the ball outline and 3 px
  from the panel.
- `fc4-instinct`: right column below the subscreen ring, 6 outside it (the right score under the subscreen is a master
  defect with a two-digit score forced).
- `fc4-back23`: BACK on the pre-start screen opens Warm-up?; BACK closes the referee selector without goalie reset; a second
  BACK resets the goalie timer once.
- `aod-fc4*`: real Always-On on fr965, Save? summary with the counter enabled vs master cc16787: identical (0 px) after the
  per-minute burn-in shift (-6, 0 and -4, -4), see `aod-cmp.png`.
- `fc4-owner-check`: owner build (fouls and exclusions enabled) start-up.
