# End-of-Match Summary — Shaping Notes

## Scope

Internal idea (Trello "Écran de fin de match"): before the activity is saved, show a summary of the
match: score, time played, goals per period. Builds on the goal timeline (#11), the final score in
the FIT file (#8), several matches per activity (#14) and the match timer (#13).
Out of scope: exclusion or foul counts, a list of every match of the session (the Matches screen
already has it), a screen that opens by itself at full time.

## Decisions (owner, 20/12/2026)

- **The summary is the "Save?" confirmation** (owner: « À la place de « Enregistrer ? » »): same
  arcs, icons, buttons and tap zones; the question moves to the top and the summary fills the rest.
  Saving still takes 4 presses from the match screen (START, DOWN, START, START) and 1 press + 2 taps
  on touch watches. Nothing opens by itself at full time.
- **Always shown, no setting** (owner: « Toujours affiché »): the "disabled = identical to master"
  rule of new features does not apply to this screen; every other screen stays pixel-identical. An
  activity saved before kick-off (warm-up only) keeps master's plain "Save?".
- **"New match?" shows the same summary** for the match it closes (orchestrator, no extra press).
- **Content**: score; time played (pauses and half-time break excluded: `getPlayedDurationMs`, so a
  full 2 × 45 reads 90:00); with several matches the time line names the match ("Match 3 · 52:13",
  `matchSummaryMatchFormat`); with a match timer of 2 periods, one row per period reached
  ("Period 1  2 - 1"). No rows without a match timer or with a single period (one row would repeat
  the score). Team colors as a bar under each score; none on monochrome builds.
- **Rejected**: a screen that opens at full time (one press to close it each match, hides the match
  screen when a late goal is entered, useless without a match timer); summary then "Save?" (5
  presses); a setting off by default; half-time score in brackets ("3 - 2 (2 - 1)").

## Computation (`UrbanFootballMatchSummaryModel`)

- Snapshot built by `UrbanFootballActivityView.buildMatchSummary()` when the confirmation opens; the
  activity is paused, so it cannot change while shown.
- Period of a goal = stamped game seconds ÷ period length, last period at most. Goals entered during
  the break are stamped at the first half's last minute (P1), after full time at the match's last
  minute (last period), as on the Goals screen.
- Undo and Score Adjust need nothing special: the timeline mirrors the score. New match clears the
  timeline, so the summary covers the match being played (the last lap).
- Safety net: if the timeline does not add up to the score, or a goal falls in a period not reached,
  the period rows are hidden and the score on screen is kept.

## Layout (`UrbanFootballMatchSummaryRenderer`)

- Lines: question, score (numbers either side of a drawn dash), time line, period rows.
- Lines are stacked by their visible glyphs (80 % of the ascent, half the descent), not by font
  cells. Each line forbids the stack tops where it would cross the round edge (the goal timeline's
  `getRadius` / `isRectangleScreen`), the confirmation's action and back icons, or the Instinct
  subscreen, seen as its round window plus the bezel ring around it, which hides the screen up to
  about 1.4 times the window's radius (measured on the simulator's Instinct E / Instinct 3 images:
  43 px for the 31 px window of the 45 mm, 35 px for the 26 px window of the 40 mm). The
  allowed tops are kept as intervals and the highest wins: a few operations per line, no scan of
  every position (watchdog on slow watches).
- Stable layout: room for two period rows is always reserved and the stack is anchored at the top,
  so on one watch the question, the score and the time line keep the same place and fonts on every
  "Save?" summary (count-up match, break, full time, one period, dark theme, 12 - 10, over an hour);
  the reserved rows stay empty when there is nothing to show. Accepted exception (orchestration,
  20/12/2026, option 1 of three): from the second match on, "Match 2 · 00:09" (about 143 px in
  FONT_TINY on fenix 7 Pro) does not fit beside the save icon, so the small lines take FONT_XTINY;
  the question and the score do not move. The alternative left aside: shift that line about 10 px
  to the left to keep FONT_TINY. "New match?" (longer question) also uses FONT_XTINY small lines. The first render centred the stack and sized it for the rows present: the title
  was tiny with two periods, and without periods the stack sat mid-screen next to the save icon.
- Font sets are tried best first ([question, score, small]): the question keeps FONT_TINY longest,
  then the small lines (TINY before XTINY, they carry the period rows), the score shrinking first
  within each (NUMBER_MILD, LARGE, MEDIUM). Gaps scale with the screen below 260 px too. Period rows
  are dropped only when no set fits them; then, on the smallest screens, the time line keeps only
  the time played. If nothing fits even so, the confirmation shows its plain question, never lines
  under an icon or the subscreen.
- Third render (65fb50d): conform on fenix 7 Pro (French), fr965, Venu Sq 2, Instinct E 45 mm,
  Instinct 3 Solar 45 mm and Instinct E 40 mm (everything whole, 7 px from the bezel's hidden zone
  on the 40 mm), identity with master, team colors, undo window, real always-on on fr965 (1.59 %
  luminance); 71/71 targets build with master's warnings. Only the "Match 2" exception above.
- Second render (04dec5d): the time line was sized for "Match 9 · 00:00" so later matches keep the
  first one's fonts; that wider line no longer fitted beside the save icon, which shrank the small
  lines on fenix 7 Pro and dropped the period rows on Venu Sq 2. The template is gone: "Match 2 ·
  00:09" fits beside the icon on the 260 px screens anyway. On the Instinct 45 mm the lines sat
  under the subscreen's bezel (the window alone had been modelled).
- First render (3f7ee2e): on Instinct E and Instinct 3 no set fitted with the bounding box and only
  two positions tried (centred, highest), and the old fallback drew the score and the time line under
  the subscreen. Fixed by the round window, the interval search and the plain-question fallback.
- Always-on (AMOLED low power): the low-power match layout with the score and the time line only,
  shifted every minute; the match view's 1-second refresh tick redraws the confirmation like every
  pause screen, so it needs no timer of its own.

## Contracts with other cards

- **Goal limit (claude/goal-limit)**: ending a match at N goals must reach the same finished state
  as full time (`PHASE_FINISHED`, `onMatchFinished`), also without a match timer, and freeze the time
  played (`getPlayedDurationMs` reads the full planned length in `PHASE_FINISHED` today, and the
  count-up game time keeps running). Goals entered after the end stay in the last period. The
  summary only reads state when the confirmation opens, so a match that resumes after a score
  correction needs nothing from it.
- **Sides**: left and right are the sides of the screen for the whole match (the owner dropped the
  half-time side swap card on 20/12/2026); the summary counts goals by the side stamped in the
  timeline. A future side swap would have to keep the timeline consistent with the scores it moves.
- **Foul counter**: could add one row to the summary later; nothing is reserved for it.

## Standards Applied

- game-logic/match-summary — model, contracts, layout rules
- game-logic/match-timer-state-machine — `getPlayedDurationMs`, `getPeriodSeconds`
- game-logic/save-discard-deferred-exit — the confirmation shows the summary
- app-lifecycle/app-as-coordinator — App builds the snapshot when it opens a confirmation
- ui/renderer-pattern — stateless renderer
- ui/responsive-layout, ui/team-colors — font metrics, round edge, team color bars
- ui/view-caching-strategy — confirmations stay cached; the summary is set on every opening
- resources/localization-scope — `matchSummaryMatchFormat` in all 36 languages
