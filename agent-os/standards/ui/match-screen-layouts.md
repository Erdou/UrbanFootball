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
  only place that decides what the match clock says: the game time today, the period countdown, break
  or full time with the match timer. A new clock state changes this function only.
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

- From the top: heart rate header (unchanged); score with the ball icon and the team panels, reduced;
  exclusion countdowns (the same one-line band as in the score layout); clock label (`FONT_XTINY`,
  secondary text); time (primary text); goalie line (`FONT_SMALL`); time of day.
- `getTimerLayout` computes every position from the font metrics, on fixed and scaled screens alike
  (this layout has no hand-tuned 260 px version to preserve). Each line's ink is estimated: digits and
  capitals cover 80 % of the ascent (`UrbanFootballExclusionRenderer.getDigitHeight`), text lines keep
  their descent. Gaps are 260 px reference values through `UrbanFootballLayout.scaleY`.
- Fonts step down through `TIMER_LAYOUT_FONTS`, `[time, score]` pairs from largest to smallest, until
  the stack fits between the header and the bottom margin (or the clock) and the time fits across the
  screen at its own rows. The time font is never a step below the score font. The stack is then
  centred.
- When even the last pair does not fit (Instinct with clock, exclusions and goalie timer), the empty
  gaps shrink, the stack starts right under the header and the rest runs into the bottom margin.
- Prompts that replace the game line in the score layout (exclusion picker, Score Adjust reminder)
  replace only the clock label: the time stays on screen.
- Team panels, exclusion countdowns and score states (undo, Score Adjust, picker) are drawn by the
  score layout's code with the timer layout's positions and fonts; the status dot and the pause overlay
  do not move. The ball icon is centred on the score digits.

## Always-on (`UrbanFootballLowPowerRenderer`)

- Timer layout: clock label in `FONT_XTINY`, time in the score layout's score font
  (`FONT_NUMBER_MEDIUM`), score one step down (`FONT_NUMBER_MILD`). Same gray text, same burn-in
  shift, no team colors. The pre-start and warm-up always-on screens ignore the layout.
- More lit pixels than the score layout (four digits large instead of two): stay under 5 % of the
  screen's luminance (Garmin blanks the app above 10 %).

## On-watch setting

- `matchLayout` is a plain property read in `UrbanFootballApp.loadSettings()` (`getMatchLayout()`).
  An on-watch settings menu writes it with `Application.Properties.setValue("matchLayout", value)` and
  reloads the settings (`onSettingsChanged()`); the match screen follows on its next update.
