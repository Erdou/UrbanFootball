# Large Timer Layout — Shaping Notes

## Scope

Request from a Forerunner 965 user who referees (Connect IQ feedback): "the time could be shown a bit
larger". A match screen layout option: the match time dominant and the score reduced, or the current
layout (score dominant, the default). It must work from 240 px (fenix 7S) to 466 px, on the rectangular
Venu Sq 2 and on the monochrome Instinct watches. Off, the screen stays pixel-identical.
Out of scope: pre-start, warm-up, pause and setup screens. The on-watch setting came after the pause
menu's Settings entry (#18) was merged: a third row, Layout.

## Decisions

- **Setting `matchLayout`** (list: Large score = 0, default; Large timer = 1), next to the theme in
  Garmin Connect. The owner prefers on-watch settings: pause menu → Settings → **Layout**, a third row
  modelled on Colors and Goalie timer (current value under the name), opens the goalie question's
  screen with Large score / Large timer and writes the same property, so the phone shows the choice
  and the next session keeps it. Three rows do not fit the Colors screen's row spacing on round
  260 px screens: the menu tightens the gap, then uses smaller names. Monochrome Instinct watches
  keep their Settings row opening the goalie timer directly (#18): a menu for one more row would cost
  memory on the 128 KB watches, and the layout stays available in Garmin Connect there.
- **With the goal limit (#25) and the clock stoppage (#24)**, merged before this branch: the Settings
  menu has four rows (Colors, Goalie timer, Layout, Goal limit) and scrolls like the pause menu when
  they do not all fit. During a stoppage the timer layout puts only the small "Stopped" label on the
  orange band and keeps the large time in its color (owner's choice "A"; always-on: label red, time
  gray). A match ended by the goal limit shows "Full time" in the time slot, and the time comes back
  when a correction reopens it.
- **Large timer = "timer in the centre"** (variant A): from the top, heart rate header, reduced score
  (ball icon, team panels), exclusion countdowns, small clock label, large time, goalie line, clock.
  The time takes the middle of the screen, where a round screen is widest; the score keeps its band
  under the header, so team panels, exclusion rows and score states keep their logic.
- **Rejected / alternative: "TV scoreboard"** (variant B, mocked up for the owner): `12 | 12:34 | 9`
  on one row. Plenty of height, but on 240–260 px two-digit scores and the time do not fit in the large
  number font side by side, so the time drops to the score's size and no longer dominates; panels turn
  into narrow strips cut by the glass.
- **One clock source**: `getMatchClockParts()` returns `[label, time]`; the score layout joins them
  (`formatTimeLine`), the timer layout draws them apart. With the match timer (#13, merged before this
  card) it returns the period / break / full-time parts of `getMatchLineParts()`; "Full time" has no
  time and is drawn in `FONT_LARGE`. Longest labels in the 36 languages: "Abschnitt 1/2",
  "Játékrész 1/2", "Περίοδος 1/2" (label, `FONT_XTINY`); "Rungtynių pabaiga", "Final del partido"
  (full time, `FONT_LARGE`, stepped down when too wide).
- **Prompts keep the time on screen**: the exclusion picker prompt and the Score Adjust reminder,
  which replace the whole game line in the score layout, replace only the clock label here. A referee
  never loses the time while pressing buttons.
- **Colors**: the time uses the primary text color (black / white), the label the secondary one, like
  the game line; no new palette entry.
- **Always-on (AMOLED)**: the low-power renderer swaps its fonts too (time in `FONT_NUMBER_MEDIUM`,
  label `FONT_XTINY`), since a referee glancing at a dimmed Forerunner 965 sees that screen most. With
  the score one number font down (`FONT_NUMBER_MILD`), the simulator's real Always-On mode read 4.5–4.9 %
  "Luminance Usage" on Forerunner 965 with clock and exclusions, against 3.6–3.7 % for the score layout:
  under 5 %, but with no margin. The score therefore uses `FONT_LARGE` there: 4.2–4.4 %, the time
  staying clearly dominant. A game time over one hour ("1:00:26", six digits) still read 4.6–4.8 %, so a
  time wider than "00:00" steps down to `FONT_NUMBER_MILD`. The stack is taller than in the score layout: the time tucks under its label, and the line
  gaps go when the score row (top) or the clock (bottom) would come within the burn-in shift (4 px) plus
  2 px of the screen edge (the score was 2.5 px from the round edge on the first render, the clock 5 px
  from the bottom of Venu Sq 2 on the second).

## Geometry

- All positions from the font metrics, on fixed and scaled screens; reference gaps (260 px, scaled):
  score baseline → label capitals 8 (or one exclusion row band: XTINY digits + 2 × 5), label descent →
  time digits 2, time baseline → goalie capitals 8; edge margin 4 for the time width check.
- Font pairs `[time, score]`: (HOT, MEDIUM), (HOT, MILD), (MEDIUM, MILD), (MILD, text MEDIUM), each
  tried with the ball icon then with a 9 × 3 px dash (reference size) in its place. Gaps shrink to 3 px
  before the next combination is tried; the first combination whose stack fits between
  `header bottom + 2 % of the height` and the bottom margin (24, scaled) or the clock, and whose time
  fits across the screen at its rows, is used; the stack is centred.
- Score row (mock-up feedback, 0d791fd): with the stack centred under the header, the "1" of a left "12"
  touched the gauge end on fenix 7 Pro / 7S and overlapped it on Forerunner 965, and on Instinct E the
  fixed 62 / 80 px offsets put the scores off screen. Now the digits stay inside the gauge's inner circle
  (2 px clearance) while level with it, the 56 px ball icon (centred on the digits) stays under the
  header bottom, and the offsets shrink towards the centre when a score would reach the gauge or come
  within 8 px of the screen edge. Instinct gets the dash (icon > 2.5 × the digits).
- Exclusion band: one countdown line plus 3 px (scaled) above and below, given up first when space is
  short (the countdowns were 1 px from the panels on Venu Sq 2).
- Team panels: same renderer; their bottom limit is the clock label (or the exclusion row).

## Standards Applied

- ui/match-screen-layouts (new) — rules above
- ui/responsive-layout — font-derived layout on every screen for a new layout; 260 px reference gaps
- ui/team-colors — panels follow the reduced score
- ui/renderer-pattern — stateless renderers, layout computed in `UrbanFootballMainScreenRenderer`
- resources/string-key-naming, resources/localization-scope — 3 strings in all 36 locales
