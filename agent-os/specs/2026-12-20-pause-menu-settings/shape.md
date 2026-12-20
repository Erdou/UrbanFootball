# Pause Menu Settings (Team Colors and Goalie Timer) — Shaping Notes

## Scope

Two Trello cards:
- "Choisir les couleurs des maillots sur la montre (menu pause)": team colors (#16) could only be set
  in the Garmin Connect settings; the owner (fenix 7 Pro, French) finds going through the phone
  awkward and chose, on 20/12/2026, a row in the pause menu (no extra press at the start of a
  session) over a screen at start-up or keeping Garmin Connect only.
- "Réglages du gardien inaccessibles pendant le match": on a real fenix 7 Pro, holding BACK opens the
  watch's own glance list, so the goalie timer settings (only reachable by holding BACK) cannot be
  opened once the activity runs. The owner's rule: never rely on a long BACK press. He accepted one
  **Settings** row grouping Colors and Goalie timer (six rows, one press more for a color) rather than
  a seventh row.
Out of scope: colors on the match list, goal timeline or pre-start screens; removing the long BACK
press from the match screen (another branch rewrites BACK handling); the store listing.

## Decisions

- **Settings row: last** (index 5), after Matches. Resume, Save and Discard keep their positions;
  Goals and Matches keep their indices. One UP press from Resume reaches Settings, two reach Matches
  (one before), three Goals. Alternative left to the owner: Settings between Discard and Goals keeps
  Matches at one UP press, at the cost of moving Goals and Matches down one row (one-line change).
- **Settings menu** (color watches): two rows, Colors (jersey icon, the two current colors as small
  swatches under it) and Goalie timer (stopwatch icon, "7 min" or "No" under it), so the values read
  without opening anything. Labels reuse `teamColorsTitle` and `goalieModeTitle` (the title of the
  screen it opens); only `settingsMenuTitle` is new.
- **Colors**: a screen with two rows (Left, Right: swatch, side label, color name), then a list of
  the eleven choices for the chosen side: the current color in the middle, larger, with the white
  selection bar of the pause menu; the colors before and after it above and below in gray, as many
  whole rows as fit (no row cut by the round edge, never the same color twice). It loops (Pink →
  None), so the farthest color is five presses away. START, or a tap on any color shown, confirms;
  BACK cancels. After a confirmation the Colors screen comes back with the right side selected.
- **Goalie timer**: the setup's Yes / No and duration screens, reused as they are (no Cancel row:
  BACK is the cancel). Confirming applies `configureGoalieTimer(enabled, minutes, reset)`, exactly
  what the in-activity settings did when they reopened the match view: the countdown restarts from
  the full duration (frozen until Resume), overtime pulses stop, the early warning is re-armed, and a
  goal undone afterwards no longer restores the previous countdown (#7). During the warm-up the
  activity has not started, so the setting simply applies from kick-off. Confirming the same values
  still resets the countdown, as before; the row shows the value, so there is no need to open it to
  look.
- **BACK goes up one level** everywhere: list → Colors → Settings → pause menu; duration → Yes / No
  → Settings. Nothing depends on a long press.
- **Presses** (fenix 7 Pro, from the pause menu with Resume selected): one color is UP, START
  (Settings), START (Colors), START (left side), 1–5 UP/DOWN, START, then BACK, BACK to the pause
  menu; the goalie duration is UP, START, DOWN, START, START (Yes), UP/DOWN, START, then BACK.
  Touch: tap Settings, tap Colors, tap the side, tap a shown color.
- **Storage**: `setTeamColor()` writes `leftTeamColor` / `rightTeamColor` with
  `Application.Properties.setValue`, the properties of the Garmin Connect settings, so colors survive
  sessions and show in the phone settings. The goalie timer stays a session setting, as in the setup.
- **Sides, not teams**: rows are the sides of the match screen; the team behind each side comes from
  `getTeamOnSide()` (team 0 on the left until a side switch exists).

## Alternatives not kept

- **A separate Goalie row next to Colors** (seven rows): one press less for each, but a longer menu
  on 240–280 px screens, where only three rows show at once. The owner chose Settings.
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

## Monochrome

Instinct E and Instinct 3 Solar have no team colors, so their **Settings** row opens the goalie timer
settings directly: a one-entry menu would only add a press, and the row keeps the same name on every
watch (one set of instructions). The Settings, Colors and list views, their delegates and the
renderer are `(:colorDisplay)` classes; `openPauseMenuSettings()` and `returnFromPauseGoalieSettings()`
have `(:monochromeDisplay)` twins. Monochrome builds gain the sixth row, as intended.

## Fixed-layout pause rows

Some translations of "Settings" are long ("Einstellungen", "Configurações"), and fixed-layout screens
keep the row font even when a label runs under the ring. On fixed-layout round screens (fenix 7
family) the Settings row alone steps down a font size when its label would be cut
(`fitFontToWidth`); every other row keeps master's drawing. A first version applied the rule to all
rows: on fenix 7S in German it shrank "Verwerfen", and on the semi-octagon Instinct screens (where
the ring circle is narrower than the glass) it shrank Discard, Goals and Matches that master draws
whole, so it was narrowed to the new row. Extending it to the other rows is left to the owner.

## AMOLED always-on (#12)

The Settings, Colors and list screens can stay open when the wrist drops. In low-power mode Garmin
blanks the screen of an app that lights too much of it (10 % limit), and filled swatches plus white
text add up on the larger lists. These views then draw a reduced version: black background, dim gray
text (light gray for the selection), swatches as 2 px rings in their color (dark gray for Black and
None), gray selection bar, everything shifted with the minute like the match screen's always-on
layout. The goalie timer screens are the setup's, unchanged.

## Warm-up (#6) and match timer (#13)

The warm-up pauses into the same pause menu, so Settings is available before kick-off: colors show
on the match screen from kick-off (the warm-up screen has no panels), and Resume goes back to the
warm-up. Nothing here depends on the match timer (#13); a half-time break that pauses into this menu
gets Settings with no extra code.

## Standards Applied

- ui/team-colors — section "Choosing colors on the watch", monochrome twins listed
- app-lifecycle/config-flow-return-flag — third entry point (pause menu) and its flag
- app-lifecycle/app-as-coordinator — the App opens every screen, stores the setting, applies the goalie timer
- ui/view-caching-strategy — every screen created fresh, like the other pause menu screens
- ui/renderer-pattern — stateless `UrbanFootballSettingsRenderer`, views keep the drawn rows for taps
- ui/input-state-machine — `_consumeNextOnBack` for the ESC/onBack double fire
- ui/custom-icon-drawing — gear, jersey and stopwatch icons and swatches drawn with primitives
- ui/responsive-layout — pause menu columns (`scaleX`/`scaleY`), font-height stacking, fitted titles
- resources/string-key-naming, resources/localization-scope — `settingsMenuTitle`, `teamColorsTitle`,
  `teamColorsLeft`, `teamColorsRight` in all 36 languages; color names reuse `settingTeamColor*`
