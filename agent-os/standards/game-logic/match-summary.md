---
name: Match Summary
description: End-of-match summary snapshot (score, time played, goals per period) shown by the Save and New match confirmations
type: standard
---

# Match Summary

The **Save?** and **New match?** confirmations show the summary of the match they close: score,
time played and, with a match timer split into periods, the goals of each period. Data and drawing
are separate:

- `UrbanFootballMatchSummaryModel`: pure data, built once by `UrbanFootballActivityView.buildMatchSummary()`
  when the App opens a confirmation (`openSaveConfirmView`, `openNewMatchConfirmView`), while the
  activity is paused. No reference to the timeline is kept.
- `UrbanFootballMatchSummaryRenderer`: stateless drawing; the confirmation views keep their arcs,
  icons, buttons and tap zones and pass the icon rectangles as obstacles.

## Data

| Value | Source |
|---|---|
| Score | `scoreA` / `scoreB` (the screen, not the timeline) |
| Time played | period mode: `UrbanFootballMatchTimer.getPlayedDurationMs(now)` (breaks excluded, not held 1 ms short); count-up: `getCurrentGameTimeMs()` |
| Goals per period | goal timeline: `getGameSeconds(i) / periodSeconds`, last period at most |
| Rows | periods reached (`getPeriodIndex()`), only with 2 periods or more |
| Match number | `matchHistory.getCurrentMatchNumber()`; named only when > 1 |
| Kicked off | `activityStarted`; false (warm-up only) shows the plain question |

- Goals entered during a break count in the period just ended, after full time in the last period:
  the stamping (`getPlayedMs`) already caps them there.
- If the per-side totals of the timeline differ from the score, or a goal falls in a period not yet
  reached, no period row is shown (`isConsistent()`), and the score stays the screen's.

## Rules

- A match end other than the clock (goal limit) must use the same finished state and freeze the time
  played; the summary never listens to match events, it reads state when the confirmation opens.
- Left and right are the screen sides for the whole match: goals are counted by the side stamped in the timeline. A future side swap would have to keep the timeline consistent with the scores it moves.
- Lines are stacked by visible glyphs. Each line forbids the stack tops where it would cross the
  round edge, an icon or the Instinct subscreen (a circle of 1.4 times the window's radius: its bezel
  hides the screen too; not its bounding box); the allowed tops are
  intervals, and the highest wins. Never scan every position: it runs in one onUpdate on slow watches.
- Keep the layout stable: always reserve two period rows and anchor the stack at the top, so a
  watch shows the question, score and time line at the same place and in the same fonts on every
  summary. One accepted exception: from the second match on, "Match N · mm:ss" can be too wide for
  FONT_TINY beside the save icon (fenix 7 Pro: about 143 px, icon at x = 195); the small lines (time
  line and period rows) then take FONT_XTINY while the question and the score keep their place and
  font. Do not size lines for texts wider than the ones shown: a wider time line no longer fits
  beside the save icon and costs the period rows.
- Period rows go first when space runs out, then the time line's label (time played alone). If even
  the smallest fonts do not fit, draw the plain question (the master screen): never a line under an
  icon or the subscreen.
- Team colors: a bar under each score, colors from `UrbanFootballMatchPalette(MATCH_THEME_DARK)` (black
  and blue get the light gray edge); `(:colorDisplay)` only, with a `(:monochromeDisplay)` twin.
- AMOLED low power: reuse `UrbanFootballLowPowerRenderer` (score and time line only); the view redraws
  every minute while a summary is shown, for the burn-in shift.
- New texts only through string resources; the time line uses `gameTimeLabel` + `gameTimeSeparator`,
  or `matchSummaryMatchFormat` (`%1$s` = match number) + " · ".
