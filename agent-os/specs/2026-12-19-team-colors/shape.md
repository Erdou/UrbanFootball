# Team Colors — Shaping Notes

## Scope

Request from a Forerunner 965 user (Connect IQ feedback): make it easier to see which team is on
which side. A color per team in the settings, each half of the screen takes its team's color, the
score stays readable on every color, in the light and dark themes.
Out of scope: match list and goal timeline colors, pre-start screen, half-time side switch (hook only).

## Decisions

- **Team panel behind each score**: the team's half of the score band, from the screen edge to the
  centre icon (which stays on the background, between the two panels), from just above the score
  digits to just below their baseline. Only the score digits sit on the color.
- **Rejected alternatives**:
  - Full half-screen fill: the game line, goalie timer, clock and heart rate value straddle the
    centre line, so no single text color works on two different team colors, and the heart rate zone
    arcs would sit on team colors.
  - Colored score digits only: yellow and white digits are unreadable on the light theme, and the
    digits already use orange (Score Adjust, exclusion picker) and gray (undo).
  - Edge strip along the round bezel: weak signal, and it meets two-digit scores at 260 px.
  - Band under the score: no room on 240–280 px screens with exclusion countdowns.
- **States on an empty panel**: in the undo window, Score Adjust Mode and the exclusion picker the
  panel keeps only its edge and the score keeps its master color on the theme background. The state
  reads as "full → empty" plus the usual color, whatever the team color.
- **Edges**: a fill under 3:1 against the background (white, yellow, sky blue on light; black, blue
  on dark) gets a `secondaryText` edge; the same color frames its empty panel.
- **Settings**: `leftTeamColor`, `rightTeamColor` (list, `0` = None by default), titles aligned with
  the FIT labels ("Left team score"). Values are stable ids, not colors.
- **Monochrome**: Instinct E and Instinct 3 Solar are built without the feature (jungle
  annotations), because the device maps colors to black or white and a black-or-white score could
  land on a panel of the same shade. Instinct 3 AMOLED keeps it.
- **AMOLED always-on (#12)**: the low-power layout returns before the normal renderer, so it never
  draws panels.
- **Half-time side switch (future card)**: colors belong to teams; `getTeamOnSide()` in the
  activity view is the single mapping to flip. The goalie reset on a conceded goal (#7) is set as
  "My team: left / right score" and checked with the side that scored; today left score = team 0 =
  left team color, so both agree. After a switch, that check must also go through `getTeamOnSide()`
  (my team = the team that kicked off on the chosen side), like the FIT "Left / Right team score".

## Colors and contrast

Computed with the WCAG 2 formula (relative luminance, sRGB); all fills are exact colors of the
64-color MIP palette, so MIP and AMOLED show the same values.

| # | Color | Fill | Score digits | Digits contrast | Panel on light bg | Edge (light) | Panel on dark bg | Edge (dark) |
|---|---|---|---|---|---|---|---|---|
| 1 | White | `FFFFFF` | black | 21.00:1 | 1.00:1 | gray `555555` | 21.00:1 | fill |
| 2 | Black | `000000` | white | 21.00:1 | 21.00:1 | fill | 1.00:1 | gray `AAAAAA` |
| 3 | Red | `FF0000` | black | 5.25:1 | 4.00:1 | fill | 5.25:1 | fill |
| 4 | Orange | `FF5500` | black | 6.55:1 | 3.21:1 | fill | 6.55:1 | fill |
| 5 | Yellow | `FFFF00` | black | 19.56:1 | 1.07:1 | gray `555555` | 19.56:1 | fill |
| 6 | Green | `00AA00` | black | 6.75:1 | 3.11:1 | fill | 6.75:1 | fill |
| 7 | Sky blue | `00AAFF` | black | 8.19:1 | 2.56:1 | gray `555555` | 8.19:1 | fill |
| 8 | Blue | `0000FF` | white | 8.59:1 | 8.59:1 | fill | 2.44:1 | gray `AAAAAA` |
| 9 | Purple | `AA00FF` | white | 5.06:1 | 5.06:1 | fill | 4.15:1 | fill |
| 10 | Pink | `FF00FF` | black | 6.70:1 | 3.14:1 | fill | 6.70:1 | fill |

State colors keep their master contrast, since they are always drawn on the theme background.
Closest pair of fills: red / orange (CIE76 ΔE 19). Left out: amber `FFAA00` (goalie color, and Score
Adjust `FF8C00` once rounded on MIP), grays (undo), lime `00FF00` (recording dot, 1.37:1 on white),
navy `0000AA` (1.58:1 on black), and any off-palette shade.

## Geometry

- Top: digit top minus 6 px (260 px reference, scaled), never above the heart rate value and glyph.
  Digit top = baseline minus 70 % of the `FONT_NUMBER_HOT` ascent on fixed layouts, 80 % on scaled
  screens (simulator measurements: 66–67 % on fenix 7S / 7 Pro MIP fonts, 77 % on Forerunner 965).
  When the gauge's lowest point falls in that 6 px band, the panel starts just under the gauge;
  otherwise, above the gauge's lowest point the panel stays inside the gauge ring (clip + `fillCircle`).
- Bottom: baseline plus 6 px, at most up to 2 px above the single exclusion countdown line (when the
  feature is on) or the game line digits. When countdowns have to be stacked (narrow screens) the
  first one may touch the panel edge; that only happens on Instinct, which has no team colors.
- Sides: screen edge to `icon width / 2 + 4 px` from the centre. Round screens: the full shape runs
  to the bounding box and the glass cuts it (on a real fenix 7 Pro, following the computed circle left
  a thin background line along the glass); the inside of an edge follows the circle, so an edged or
  empty panel stays closed along the rim.
- Pause signal (red ring and square): 4 px background-colored border while team colors are on
  (it merged with a Red panel on the owner's fenix 7 Pro). The start signal is drawn on the pre-start
  screen, which has no panels; the status dot sits in the top corner, away from them. On rectangular screens (Venu Sq 2) the gauge ends sit inside the screen, next to
  the panels' outer top corners: when a panel reaches the gauge rows, it is the part inside the
  gauge's inner circle plus the corner below the line that extends each gauge end outwards, 2 px
  below it, down to the screen edge. The gauge end sits in a shallow notch, and two-digit scores keep
  the full width (a concentric arc alone cut up to 3 px of "10" / "12" on Venu Sq 2).
- Known limit: on Venu Sq 2 with clock and exclusions the countdowns already overlap the score and
  the game line (exclusions spec). When the panels have to extend past the countdown line, the
  countdowns on a colored side get a 1 px outline in the background color, so a red countdown stays
  readable on a Red panel; other layouts and screens without team colors are drawn as before.
  With exclusions on, the bottom of the digits is 1–2 px above the panel bottom, so on edged panels
  it touches the edge (no room below the score on 240–280 px screens).
- Edge width: 3 px (scaled). An empty panel with a gray edge keeps a 3 px band of the team color inside it.

## Standards Applied

- ui/team-colors (new) — rules above
- ui/renderer-pattern — stateless `UrbanFootballTeamPanelRenderer`
- ui/responsive-layout — 260 px reference values through `scaleX` / `scaleY`
- resources/string-key-naming, resources/localization-scope — 13 strings in all 36 locales
