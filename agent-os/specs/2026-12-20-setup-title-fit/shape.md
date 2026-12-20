# Setup Title Fit — Shaping Notes

## Scope

Setup question titles (Type, Match timer and its sub-questions, Goalie timer, Goalie duration, Warm-up?)
are drawn by `UrbanFootballLayout.drawFittedTitle`. PR #6 made a title that would be cut by the round
edge step down a font size. Long translations still fell to a much smaller font than needed. The
subscreen of Instinct watches, which hides part of every title there, was looked at and left as it is
(see Instinct below).

## Measurements (simulator, fēnix 7 Pro, title at y = 20)

- Font heights read in the simulator (`dc.getFontHeight`, XTINY/TINY/SMALL/MEDIUM): fēnix 7 Pro
  19/29/32/37 (Roboto Condensed 13, 18, 20 and 24 pt); fēnix 7S 19/26/29/34; fēnix 7X 19/31/34/40;
  Forerunner 965 37/47/53/61; Instinct E 45 mm 23/23/24/27. Garmin's device reference lists slightly
  different sizes for some of them (fēnix 7 Pro TINY 28, SMALL 31).
- Capitals start a quarter of the line height below its top, within one row, in every font:
  MEDIUM drawn at 20 has its cap line at row 29, SMALL centred at 22 at row 30, TINY at 24 at row 31,
  XTINY at 29 at row 34. `getVisibleLineWidth` checks that row, so the MEDIUM limit of 162 px is the
  chord at the cap line less about 1.5 px.
- The visible width at the x-height (about 177 px) is not usable: every title starts with a capital
  whose stem or bar reaches the cap line at its left edge. "Torwart-Timer" and "Timer portiere" drawn
  in MEDIUM touch the edge (0.5 px), "Aquecimento?" too on the "?" side.
- What was too prudent: every smaller font was checked at MEDIUM's rows, although it is drawn lower,
  where the chord is wider (SMALL +4 px, TINY +6 px, XTINY +10 px at the centred position).

## Decisions

- **Check each smaller font where it is drawn.** The preferred font is checked exactly as before
  (title that fits = pixel-identical, English included). A smaller font is tried centred in the
  preferred font's slot, then lower in the slot, one row at a time, never below the slot (so never
  closer to the divider than a MEDIUM descender). The first font that fits wins, at the highest row
  where it fits. A title that keeps its font keeps its position, with one exception: an XTINY title
  too wide at the centre (drawn there anyway before, as the last resort) now goes down to the first
  row where it fits (Forerunner 965: four titles 2 to 10 px lower, with more room to the edge).
- **Fixed and scaled layouts share the rule**: on scaled screens `drawFittedTitle` used to call
  `drawFittedText`, which has the same over-prudence.
- **No extra margin**: the row estimate and the whole-pixel rounding leave about 1 px at the cap line
  for the smaller fonts (1.2 px for MEDIUM at its limit), plus the side bearing of the end glyphs.
- **Instinct: unchanged (decision of 20/12/2026).** Watches with a subscreen draw their titles as
  before: on a semi-octagonal screen the visible width is the full width at every row, so the rule
  picks the same font at the same, centred row.
- The gap between TINY and XTINY stays: a title too wide for TINY even lower in the slot gets XTINY
  with room on both sides ("Cronômetro do goleiro" needs about 210 px in TINY on a fēnix 7 Pro,
  where at most 178 px are visible at the lowest TINY position).

## Instinct: what was tried and why it was dropped

- In the simulator the subscreen window (`getSubscreen()`: 113,0,62,62 on 176 px watches, 113,0,52,52
  on the Instinct E 40 mm) shows the main screen's pixels: a title running into it stays readable,
  only the ring around the window hides a band of about 12 px (45 mm) or 9 px (40 mm), so one or two
  letters disappear ("Match t▮ner").
- Tried (commit 7c689c1, reverted): move the title left of the subscreen, in a smaller font if
  needed. With the clearance of the goal timeline title (4 % of the width) titles still ended 5 to
  10 px under the ring. With the ring measured, the width left of it on the title rows is about
  88 px on a 45 mm: "Match timer" (88 px) and "Goalie timer" (90 px) do not fit even in XTINY, and 75
  of 140 list titles (Latin, Cyrillic, Greek) would not either. The cut only moved to the end of the
  title, in a smaller font.
- Not tried: shrink only, kept centred (about 36 px free around the centre); an ellipsis before the
  ring; a title below the subscreen, which needs a separate Instinct layout (ring down to row 74,
  divider at 60, option rows already at the bottom edge).

## Related

- PR #18 (pause menu "Settings"): its long row label steps down with its own rule, a left-aligned
  label ending at the ring (`fitFontToWidth`). The geometry differs (fixed start, one limit on the
  right), so `drawFittedTitle` cannot replace it; only the step-down loop could be shared. Its
  screens reuse the goalie setup views and get this title rule as they are.

## Standards Applied

- ui/responsive-layout — title fit and visible width.
