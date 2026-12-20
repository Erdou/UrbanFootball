---
name: Team Colors
description: Team panels behind the scores from a closed list of MIP-exact colors; text and edge colors derived from WCAG contrast; score states drawn on an empty panel
type: standard
---

# Team Colors

The live match screen can show each team's color as a panel behind its score: the team's half of the
score band, from the screen edge to the centre icon. Colors come from `UrbanFootballMatchPalette`
like every other match screen color; renderers never hard-code them.

## Colors

- `TEAM_COLOR_*` values are stored by the `leftTeamColor` / `rightTeamColor` settings: append new
  colors at the end, never renumber, and keep `TEAM_COLOR_COUNT`, `TEAM_COLOR_FILLS`,
  `settings.xml` and the `settingTeamColor*` strings (all locales) in step.
- Every fill uses only `0x00`, `0x55`, `0xAA` or `0xFF` per channel: the 64-color MIP screens
  (fenix 7 family and other MIP watches) then show exactly the AMOLED color. Any other value is
  rounded by the device (`0x87CEEB` sky blue becomes `0xAAAAFF` lavender).
- A new fill must reach **4.5:1** (WCAG) with black or white, stay clearly distinct from the other
  fills (CIE76 ΔE ≥ 15 on the device colors) and not be a state color itself: amber `0xFFAA00` is the
  goalie color and the MIP rendering of Score Adjust orange, grays are the undo colors. Lime
  (recording dot, 1.4:1 on white) and navy (1.6:1 on black, near black on MIP) are left out too.
- Never pick the text or edge color by hand: the palette computes them from the WCAG contrast.
  Score digits are black or white, whichever contrasts more. The panel edge is the fill itself when
  the fill reaches **3:1** against the theme background, otherwise `secondaryText` (white, yellow,
  sky blue on light; black, blue on dark).

## Drawing

- `teamColors == null` (both teams `None`) means no extra drawing call: the screen must stay
  pixel-identical to the screen without the feature. A side set to `None` is drawn as before.
- Only the score digits sit on a team color. The heart rate header, centre icon, game and goalie
  lines, exclusion countdowns, clock, status dot and pause overlay stay on the theme background.
  Panels are drawn before the header, stay inside the gauge ring above `getGaugeBottom()`, and end
  above the exclusion countdown line (or the game line when exclusions are off).
- A score in a state (undo window, Score Adjust Mode, team highlighted in the exclusion picker) gets
  an **empty panel** (edge only, theme background inside) and keeps its usual state color. States are
  therefore always read on the theme background, whatever the team color (an orange team never hides
  Score Adjust orange). A color with a gray edge keeps a band of the team color inside that edge.
- The panel top follows the score digits, estimated from the score font ascent: digits cover about
  2/3 of it with the MIP fonts of the fixed layouts and 4/5 on scaled screens (measured on fenix 7S,
  fenix 7 Pro and Forerunner 965). Keep the estimate on the high side: too high only adds space above
  the digits, too low cuts them. When the gauge bottom falls inside the space above the digits, the
  panel starts just under it (no notch at the gauge ends). On rectangular screens, where the gauge
  ends sit inside the screen, a panel that reaches the gauge rows is the part inside the gauge's
  inner circle plus the corner below the line extending each gauge end outwards (no step, full width
  for the digits). Edged and empty panels shrink the whole shape, steps included, so the
  edge is always closed.
- If a layout leaves no room between the score and the exclusion countdowns (Venu Sq 2 with the
  clock), `drawPanels` reports it and the countdowns on a colored side are outlined in the background
  color; never recolor them (red is their meaning).
- On round screens the full panel shape runs to the bounding box and lets the glass cut it (the
  visible edge of a real screen lies slightly outside the computed circle); only the inside of an
  edge follows the circle. Rectangular screens keep straight edges.
- Signals drawn over the match screen (the red pause ring and square) get a background-colored
  border while team colors are on, so they never merge with a panel of the same hue.
- Low-power (AMOLED always-on) layouts never draw team panels.

## Devices

- Monochrome products are built without the feature: `monkey.jungle` sets
  `excludeAnnotations = colorDisplay` for them (and `monochromeDisplay` for every other product), which
  selects the variant of `UrbanFootballMatchPalette.supportsTeamColors()` returning `false`.
  **Add every new monochrome product of `manifest.xml` to that list.** There, the settings are shown
  by Garmin Connect but have no effect, and `UrbanFootballTeamPanelRenderer` and the palette's contrast
  code are left out of the build (`(:colorDisplay)`), since these watches have a 128 KB app memory limit.
  Every call into excluded code must itself sit in `(:colorDisplay)` code, with a `(:monochromeDisplay)`
  twin when the caller is shared (`drawTeamPanels`, `initTeamStyles`): the compiler rejects a method
  symbol that no longer exists in the build, even on a branch that never runs.
- Monochrome = `bitsPerPixel` 1 in the SDK's `compiler.json`. Today: instincte40mm, instincte45mm and
  instinct3solar45mm (complete for the 55 and 71-product manifests). Other 1 bpp devices to list if they
  join the manifest: descentg1, edge130, edge130plus, instinct2, instinct2s, instinct2x, instinctcrossover.

## Teams and sides

- Colors belong to teams, not sides. Team A (team 0, `scoreA`) kicks off on the left.
  `UrbanFootballActivityView.isTeamAOnSide(isLeftSide)` is the only side-to-team mapping, driven by
  `_sidesSwitched`; `getTeamOnSide()` (0 / 1, for colors) and `getScoreOnSide()` are built on it.
- Everything that belongs to a team is stored by team: scores, exclusions (the model's `isLeft` means
  team A), goal timeline entries, the undo window, the Score Adjust selection, and the goalie reset on a
  conceded goal (#7, `goalieResetOnConcede`, "My team: left / right score" = the team that kicks off on
  that side, checked with `doesGoalResetGoalieTimer(scorerIsTeamA)`). Only the edges deal with sides:
  buttons, taps and the exclusion picker convert the side they name with `isTeamAOnSide()` before
  acting, and the match and always-on screens draw each team's data on its current side. A new
  team-based feature (fouls, undo records) stores teams the same way and needs nothing at a side switch.
- Without a side switch, left score = team A = left team color, so all agree, pixel for pixel.
- The match list, goal timeline and pre-start screens do not use team colors yet; if they do, reuse
  `getTeamFill()` / `getTeamText()` / `getTeamEdge()` from the palette instead of new values.
