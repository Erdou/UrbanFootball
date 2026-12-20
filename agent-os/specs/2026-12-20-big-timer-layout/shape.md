# Large Timer Layout — Shaping Notes

## Scope

Request from a Forerunner 965 user who referees (Connect IQ feedback): "the time could be shown a bit
larger". A match screen layout option: the match time dominant and the score reduced, or the current
layout (score dominant, the default). It must work from 240 px (fenix 7S) to 466 px, on the rectangular
Venu Sq 2 and on the monochrome Instinct watches. Off, the screen stays pixel-identical.
Out of scope: pre-start, warm-up, pause and setup screens; the on-watch settings menu (separate card).

## Decisions

- **Setting `matchLayout`** (list: Large score = 0, default; Large timer = 1), next to the theme in
  Garmin Connect. The owner prefers on-watch settings: the pause menu's Settings entry (other card) adds
  a "Layout" line that writes the same property, so no on-watch menu is built here.
- **Large timer = "timer in the centre"** (variant A): from the top, heart rate header, reduced score
  (ball icon, team panels), exclusion countdowns, small clock label, large time, goalie line, clock.
  The time takes the middle of the screen, where a round screen is widest; the score keeps its band
  under the header, so team panels, exclusion rows and score states keep their logic.
- **Rejected / alternative: "TV scoreboard"** (variant B, mocked up for the owner): `12 | 12:34 | 9`
  on one row. Plenty of height, but on 240–260 px two-digit scores and the time do not fit in the large
  number font side by side, so the time drops to the score's size and no longer dominates; panels turn
  into narrow strips cut by the glass.
- **One clock source**: `getMatchClockParts()` returns `[label, time]`; the score layout joins them
  (`formatTimeLine`), the timer layout draws them apart. The match timer (#13) only has to return its
  period / break / full-time parts there; "Full time" has no time and is drawn in `FONT_LARGE`.
- **Prompts keep the time on screen**: the exclusion picker prompt and the Score Adjust reminder,
  which replace the whole game line in the score layout, replace only the clock label here. A referee
  never loses the time while pressing buttons.
- **Colors**: the time uses the primary text color (black / white), the label the secondary one, like
  the game line; no new palette entry.
- **Always-on (AMOLED)**: the low-power renderer swaps its fonts the same way (time in
  `FONT_NUMBER_MEDIUM`, score in `FONT_NUMBER_MILD`, label `FONT_XTINY`), since a referee glancing at a
  dimmed Forerunner 965 sees that screen most. Four gray digits instead of two: 3.5–3.7 % of the
  luminance at 454 px with exclusions and clock (simulator capture, linear light), against 2.6–2.8 % for
  the score layout, under the 5 % target. That stack is taller: the time tucks under its label, and the
  line gaps go when the score row would come within the burn-in shift of the round edge (it was 2.5 px
  from it on the first render).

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
