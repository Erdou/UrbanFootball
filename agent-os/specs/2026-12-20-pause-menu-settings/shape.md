# Team Colors on the Watch — Shaping Notes

## Scope

Trello card "Choisir les couleurs des maillots sur la montre (menu pause)". Team colors (#16) could
only be set in the Garmin Connect settings; the owner (fenix 7 Pro, French) finds going through the
phone awkward and chose, on 20/12/2026, a **Colors** row in the pause menu (no extra press at the
start of a session) over a screen at start-up or keeping Garmin Connect only.
Out of scope: colors on the match list, goal timeline or pre-start screens; the store listing.

## Decisions

- **Row placement: last** (index 5), after Matches. Resume, Save and Discard keep their positions;
  Goals and Matches keep their indices. One UP press from Resume reaches Colors, two reach Matches
  (one before), three Goals. Alternative left to the owner: Colors between Discard and Goals keeps
  Matches at one UP press, at the cost of moving Goals and Matches down one row (one-line change).
- **Two levels**: a Colors screen with two rows (Left, Right: swatch, side label, color name), then a
  list of the eleven choices for the chosen side.
- **List**: the current color in the middle, larger, with the white selection bar of the pause menu;
  the colors before and after it above and below in gray, as many whole rows as fit (no row cut by
  the round edge, never the same color twice). It loops (Pink → None), so the farthest color is five
  presses away. START, or a tap on any color shown, confirms; BACK cancels.
- **After a confirmation** the Colors screen comes back with the right side selected: setting both
  teams is START, moves, START, START, moves, START, BACK. After the right side the selection simply
  stays there.
- **Presses** (fenix 7 Pro, from the pause menu with Resume selected): UP, START (Colors), START
  (left side), 1–5 UP/DOWN, START, then BACK to the pause menu — 5 presses plus the moves for one
  color; 7 plus the moves for both. Touch: tap Colors, tap the side, tap a shown color.
- **Storage**: `setTeamColor()` writes `leftTeamColor` / `rightTeamColor` with
  `Application.Properties.setValue`, the properties of the Garmin Connect settings. The color applies
  at once (the match view reads the App each frame), survives the next sessions and shows in the
  phone settings; `onSettingsChanged` keeps working the other way.
- **Sides, not teams**: rows are the sides of the match screen; the team behind each side comes from
  `getTeamOnSide()` (team 0 on the left until a side switch exists).

## Alternatives not kept

- **Change the color in place on the two-row screen** (UP/DOWN change the color of a row in an edit
  mode): only one color visible at a time, UP/DOWN would mean "other side" or "other color" depending
  on a hidden mode, and watches without UP/DOWN would need extra arrow targets.
- **Grid or wheel of eleven swatches**: one tap on touch screens, but names only for the highlighted
  swatch (colors are not named otherwise, which matters for color-blind players), small swatches on
  240–260 px screens, and a separate geometry for rectangular screens.
- **START cycles the color of the selected side**: no list to read, forward only (up to ten presses),
  and no cancel.
- **Native `Menu2` lists**: native look, but every other screen of the app is custom-drawn, and neither
  the pause menu rules nor the AMOLED low-power drawing would apply.
- **A wizard (left, then right) without the two-row screen**: fewer screens, but changing one side
  means going through the other.

## AMOLED always-on (#12)

The Colors screens can stay open when the wrist drops. In low-power mode Garmin blanks the screen of
an app that lights too much of it (10 % limit), and filled swatches plus white text get close to it
on the larger lists. Both views then draw a reduced version: black background, dim gray text (light
gray for the selection), swatches as 2 px rings in their color (dark gray for Black and None), gray
selection bar, everything shifted with the minute like the match screen's always-on layout.

## Monochrome

Instinct E and Instinct 3 Solar build without the feature: the views, delegates and renderer are
`(:colorDisplay)` classes, `openTeamColorsView()` has an empty `(:monochromeDisplay)` twin, and the
pause menu row count comes from `supportsTeamColors()` (five rows there, as before).

## Compatibility with open pull requests

The feature lives in the pause menu only. Any phase that pauses into that menu (a warm-up, #6, or a
half-time break, #13, if they do) offers Colors with no extra code; nothing here depends on either.
A screen that needs it elsewhere calls `openTeamColorsView()`; the BACK target is the pause menu
(`returnToPauseMenuFromTeamColors`).

## Standards Applied

- ui/team-colors — new section "Choosing colors on the watch", monochrome twin listed
- app-lifecycle/app-as-coordinator — the App opens every screen and stores the setting
- ui/view-caching-strategy — both screens created fresh, like the other pause menu screens
- ui/renderer-pattern — stateless `UrbanFootballTeamColorsRenderer`, views keep the drawn rows for taps
- ui/input-state-machine — `_consumeNextOnBack` for the ESC/onBack double fire
- ui/custom-icon-drawing — jersey icon and swatches drawn with primitives
- ui/responsive-layout — pause menu columns (`scaleX`/`scaleY`), font-height stacking, fitted titles
- resources/string-key-naming, resources/localization-scope — `teamColorsTitle`, `teamColorsLeft`,
  `teamColorsRight` in all 36 languages; color names reuse `settingTeamColor*`
