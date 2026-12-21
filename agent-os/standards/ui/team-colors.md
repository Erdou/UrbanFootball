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

- Colors belong to team ids (`getTeamColor(team)`, `getTeamOnSide(isLeft)`): 0 and 1 use the
  `leftTeamColor` / `rightTeamColor` settings; with winner stays, teams 2–5 (C–F) use the hidden
  properties `teamCColor` … `teamFColor`, set on the watch only (see winner-stays).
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
  lines, exclusion countdowns, foul pips (between the panel and the centre icon), clock, status dot
  and pause overlay stay on the theme background. With the foul counter on, the panels end further
  from the icon where the pips need the room (scaled screens), never closer than 5 px to the digits.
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
- The panels follow the score in both match screen layouts (see match-screen-layouts): with the timer
  layout the score is smaller and sits under the header, and the line under it is the clock label
  (`FONT_XTINY`), passed to `drawTeamPanels` as `lineFont`.

## Choosing colors on the watch

- **Settings** is the last row of the pause menu (index 5). On color builds it opens
  `UrbanFootballSettingsView` (Colors, with the two swatches under it, Goalie timer, with its
  duration or No, Layout, with Large score or Large timer, see match-screen-layouts, Goal limit,
  with its number or No, see game-logic/goal-limit, Fouls, with "Limit: N" or No, see the
  foul-counter spec, and Winner stays, with its number of teams or No, see game-logic/winner-stays;
  UP/DOWN and vertical swipes move through the six rows in a loop, a tap
  picks the nearest row shown). Colors opens `UrbanFootballTeamColorsView`: one row per side (Left / Right of the match screen) with the swatch
  and color name; UP/DOWN or a vertical swipe moves to the other side. START or a tap opens
  `UrbanFootballTeamColorPickerView` for that side: the eleven
  choices in `TEAM_COLOR_*` order, the current one in the middle, neighbors above and below as whole
  rows only, looping (UP/DOWN, vertical swipes). START or a tap on any shown color confirms (a tap
  away from the rows, on the title for example, does nothing); BACK cancels. Swipes follow the
  "Disable touchscreen" setting, like the match list and goal timeline. After a confirmation the Colors screen comes back with the right side selected; BACK goes up
  one level each time (list → Colors → Settings → pause menu). Every view is created fresh; the App
  opens them and owns every return (`openPauseMenuSettings`, `openSettingsView`, `openTeamColorsView`,
  `openTeamColorPickerView`, `chooseTeamColor`, `returnToTeamColorsFromPicker`,
  `returnToSettingsFromTeamColors`, `returnToPauseMenuFromSettings`).
- A choice always goes through `UrbanFootballApp.setTeamColor(team, colorId)`: it updates the
  session value and writes **the same property** as Garmin Connect (`leftTeamColor` for team 0,
  `rightTeamColor` for team 1) with `Application.Properties.setValue`, in a try/catch. Never add a
  separate storage: the phone reads the property from the watch, and `onSettingsChanged` reloads it.
- Rows are sides; the team behind a side is resolved with `getTeamOnSide()` when the list opens and
  when the choice is confirmed, so a future side switch keeps colors attached to teams.
- These screens are dark like the other pause screens: swatches come from a `MATCH_THEME_DARK`
  palette (`getTeamFill`, `isTeamPanelOutlined`, `getTeamEdge`: Black and Blue get a light gray ring).
  None is a slashed gray ring. Color names are the `settingTeamColor*` strings, shared with the
  Garmin Connect list, so a new color adds one string used in both places.
- The Settings menu's rows reuse the Colors screen's row (name over an XTINY value), centred on the
  screen. `getMenuLayout(..., rowCount)` tries all rows with the Colors screen's gap, then a tighter
  one, then smaller names (MEDIUM, SMALL, TINY), until the selection markers of the first and last
  rows lie inside the screen and its round edge; when no font fits them all, it tries one row fewer
  with room for the pause menu's "the list continues" arrow under them (sized from the name font, as
  the pause menu sizes it from its row font), then the same rows touching (no gap), which Venu Sq 2
  needs for three rows. The rows shown follow the
  selection as in the pause menu (`getMenuScrollOffset`: the selected row is the last one shown unless
  near the top), the arrow is drawn while rows follow, and a tap on it only selects the next row
  (the list scrolls), as in the pause menu. The draw returns the rows shown for taps. The Colors
  screen keeps `getSidesLayout()` (two rows). Values are always drawn in XTINY, even when a long one
  runs into the edge.
- Titles (`SETTINGS`, `COLORS`, `LEFT`, `RIGHT`) start at the 260 px reference height and move down
  until they fit `getVisibleLineWidth()` (they are XTINY already, so `drawFittedTitle` could not shrink
  them); row texts step down a font size on every screen size, never past the edge.
- AMOLED low power: the three views check `requiresBurnInProtection` and `DISPLAY_MODE_LOW_POWER`, like the
  match view, and the renderer then draws dim gray text, 2 px ring swatches (a filled disc lights far
  more pixels) and the same minute shift as `UrbanFootballLowPowerRenderer`. The activity view's
  1-second refresh keeps redrawing them.

## Devices

- Monochrome products are built without the feature: `monkey.jungle` sets
  `excludeAnnotations = colorDisplay` for them (and `monochromeDisplay` for every other product), which
  selects the variant of `UrbanFootballMatchPalette.supportsTeamColors()` returning `false`.
  **Add every new monochrome product of `manifest.xml` to that list.** There, the settings are shown
  by Garmin Connect but have no effect, and `UrbanFootballTeamPanelRenderer` and the palette's contrast
  code are left out of the build (`(:colorDisplay)`), since these watches have a 128 KB app memory limit.
  Every call into excluded code must itself sit in `(:colorDisplay)` code, with a `(:monochromeDisplay)`
  twin when the caller is shared (`drawTeamPanels`, `initTeamStyles`, `openPauseMenuSettings`,
  `returnFromPauseGoalieSettings`): the compiler rejects a method symbol that no longer exists in the
  build, even on a branch that never runs. The Settings, Colors, color list and Layout views, the foul counter's
  Yes / No and limit screens, their delegates and `UrbanFootballSettingsRenderer` are `(:colorDisplay)`
  classes. Monochrome builds keep the Settings row, which opens the goalie timer settings directly
  (their only on-watch setting; the match screen layout, the goal limit and the foul counter are set in
  Garmin Connect there).
- Monochrome = `bitsPerPixel` 1 in the SDK's `compiler.json`. Today: instincte40mm, instincte45mm and
  instinct3solar45mm (complete for the 55 and 71-product manifests). Other 1 bpp devices to list if they
  join the manifest: descentg1, edge130, edge130plus, instinct2, instinct2s, instinct2x, instinctcrossover.

## Teams and sides

- Colors belong to teams, not sides. Team 0 kicks off on the left. `UrbanFootballActivityView.getTeamOnSide()`
  is the only side-to-team mapping: a half-time side switch changes it (and moves the scores) so the
  colors follow the teams. Other side-based settings must then go through the same mapping: the goalie
  reset on a conceded goal (#7, `goalieResetOnConcede`, "My team: left / right score") is checked
  with the side that scored (`doesGoalResetGoalieTimer(scorerIsLeft)`), and the FIT fields are "Left /
  Right team score". Without a side switch, left score = team 0 = left team color, so all agree.
- The match list, goal timeline and pre-start screens do not use team colors yet; if they do, reuse
  `getTeamFill()` / `getTeamText()` / `getTeamEdge()` from the palette instead of new values.
