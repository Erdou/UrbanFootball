---
name: Match Screen Layouts
description: Score or timer layout of the live match screen; one clock formatter; timer layout stacked from font metrics with font steps
type: standard
---

# Match Screen Layouts

The `matchLayout` setting chooses what the live match screen shows large: `MATCH_LAYOUT_SCORE`
(0, default) or `MATCH_LAYOUT_TIMER` (1). The values are stored in the user's settings: append new
layouts, never renumber, and keep `settings.xml` and the `settingMatchLayout*` strings (all locales) in step.

## One clock source

- `UrbanFootballActivityView.getMatchClockParts(activityInfo)` returns `[label, time or null]`. It is the
  only place that decides what the match clock says: the count-up game time, or whenever
  `showsMatchLine()` (match timer on, or a match ended by the goal limit) `getMatchLineParts()` (period
  countdown under "Period 1/2" or "Game", "Stopped" during a clock stoppage, break countdown under
  "Break", "Full time" with no time). A new clock state changes these functions only. The pre-start screen's
  match line (`formatMatchLine`) joins the same parts.
- The score layout joins the parts with `formatTimeLine(label, time)` ("Game: 12:34", the label alone
  when the time is null); the timer layout and the always-on screen draw the label small and the time
  large from the same parts.
- The time is drawn in number fonts, which only hold digits, `:` and `-`. A clock with no time (null,
  e.g. full time) shows its label in `FONT_LARGE` in the time slot instead.

## Score layout

- `UrbanFootballMainScreenRenderer.drawScreen` gets `timerClock == null` and runs the code and values it
  had before the timer layout existed: the screen stays pixel-identical. Keep it that way: timer-only
  code goes behind `timerClock != null`, and shared helpers take the timer values as arguments
  (`lineFont`, the font of the line under the score, is `FONT_TINY` there).

## Timer layout

- Clock stoppage (owner's choice): `drawScreen` gets `clockStopped` before `timerClock`. In the timer
  layout only the small label ("Stopped") goes on the stoppage band (`drawStoppedClockLine` at the
  label's row, `FONT_XTINY`); the large time keeps the primary text color. A prompt in the label's place
  (exclusion picker, Score Adjust reminder) clears the band, as in the score layout. On the always-on
  screen `gameTimeStopped` turns the label red and the time stays gray
  (`UrbanFootballLowPowerRenderer.drawScreen(..., clockText, gameTimeStopped, bigTimeText)`).

- From the top: heart rate header (unchanged); score with the ball icon and the team panels, reduced;
  exclusion countdowns (the same one-line band as in the score layout); clock label (`FONT_XTINY`,
  secondary text); time (primary text); goalie line (`FONT_SMALL`); time of day.
- Monochrome Instinct screens (166-176 px) have no room for the exclusion countdowns, the goalie line
  and the time of day together (`lacksRoomForExclusionsAndClock`): the countdown line is only reserved
  while an exclusion runs, and the time of day is hidden during that time.
- `getTimerLayout` computes every position from the font metrics, on fixed and scaled screens alike
  (this layout has no hand-tuned 260 px version to preserve). Each line's ink is estimated: digits and
  capitals cover 80 % of the ascent (`UrbanFootballExclusionRenderer.getDigitHeight`), text lines keep
  their descent. Gaps are 260 px reference values through `UrbanFootballLayout.scaleY`.
- The score row stays clear of the header: the score digits stay inside the heart rate gauge's inner
  circle while they are level with it (the gauge ends hang below the heart rate value on the sides),
  and the ball icon, centred on the digits, stays under the header bottom. Then the scores keep the
  score layout's offsets (62 / 80, scaled) unless a score would reach the gauge or come within 8 px
  of the screen edge: they move towards the centre, never onto the icon.
- Fit order, as the responsive-layout standard asks: for each `[time, score]` pair of
  `TIMER_LAYOUT_FONTS` (largest first), first with the ball icon, then with a short dash in its place,
  the gaps shrink to their minimums when the stack is too tall; the first combination that fits, with
  a time that fits across the screen at its own rows, is used and the stack is centred. The icon is
  skipped outright when it is more than 2.5 times as tall as the score digits (Instinct). The time font
  is never a step below the score font.
- When even the last pair does not fit (Instinct with clock, exclusions and goalie timer), the stack
  starts at its highest allowed row with the minimum gaps and the rest runs into the bottom margin.
- With exclusions on, the countdown band gets 3 px (scaled) of extra room above and below, given up
  first when space is short, so the team panels keep their padding under the digits.
- Prompts that replace the game line in the score layout (exclusion picker, Score Adjust reminder)
  replace only the clock label: the time stays on screen.
- Team panels, exclusion countdowns, foul pips, score states (undo, Score Adjust, picker) and the gray
  undo marks of the goalie line and of a new exclusion's countdown (#21) are drawn by the score layout's
  code with the timer layout's positions and fonts (the pips' digit band uses `getDigitHeight`, and
  sit between each score and the ball icon or dash, which the 62 / 80 offsets leave room for with the
  smaller score fonts); the status dot and the pause overlay
  do not move. The ball icon is centred on the score digits.

## Always-on (`UrbanFootballLowPowerRenderer`)

- Timer layout: clock label in `FONT_XTINY`, time in the score layout's score font
  (`FONT_NUMBER_MEDIUM`), score in `FONT_LARGE`. A time wider than "00:00" (game time over one hour,
  a period of 100 minutes or more) takes `FONT_NUMBER_MILD`, so more digits do not light more pixels.
  Same gray text, same burn-in shift, no team colors. The pre-start and warm-up always-on screens
  ignore the layout.
- The stack is taller than in the score layout: the time's empty band above its digits (a fifth of
  the ascent) tucks under the label, and when the score row at the top or the clock at the bottom
  would come within the burn-in shift (4 px) plus 2 px of the screen edge, the line gaps are dropped.
- Luminance: stay under 5 % of the screen's luminance as read by the simulator's Always-On mode
  ("Luminance Usage"; Garmin blanks the app above 10 %). On Forerunner 965 with clock and exclusions
  the score layout reads 3.6–3.7 %; the timer layout read 4.5–4.9 % with the score in
  `FONT_NUMBER_MILD`, 4.2–4.4 % with the score in `FONT_LARGE`, and 4.6–4.8 % with a game time over one
  hour in `FONT_NUMBER_MEDIUM`, hence the smaller font for long times. Measure with the simulator, not
  by counting pixels: pixel averages of captures came out about 1.2 points lower.

## On-watch setting

- `matchLayout` is a plain property read in `UrbanFootballApp.loadSettings()` (`getMatchLayout()`).
  Pause menu → Settings → Layout, the third of six rows (Colors, Goalie timer, Layout, Goal limit, Fouls, Winner stays;
  the menu scrolls when they do not all fit, see team-colors), on color builds, opens `UrbanFootballMatchLayoutView`, the goalie
  timer question's screen (`UrbanFootballGoalieModeView`) with its own title and options, on the
  current layout; its names step down a font until they fit between the markers. START goes through
  `UrbanFootballApp.setMatchLayout()`, which updates the session value and writes **the same
  property** as Garmin Connect with `Application.Properties.setValue("matchLayout", value)` in a
  try/catch; START and BACK return to the Settings menu on its Layout row
  (`returnToSettingsFromMatchLayout`). The match screen reads `getMatchLayout()` on every update.
- Monochrome builds have no Settings menu (their Settings row opens the goalie timer directly), so
  the layout is chosen in Garmin Connect only there; `setMatchLayout`, `openMatchLayoutView` and the
  Layout view and delegate are `(:colorDisplay)`.
