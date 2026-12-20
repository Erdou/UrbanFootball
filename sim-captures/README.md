# Simulator captures (working branch, not meant to be merged)

Screens rendered in the Connect IQ simulator (SDK 9.3.0), cropped to the watch display.

Layout: `<build>/<variant>/<device>/NN-screen.png`, plus one contact sheet `sheet-<device>.png` per device.

- `master-630e095/clock-off`: `master` as is (time of day off).
- `master-630e095/clock-on`: `master` with `showTimeOfDay` defaulted to `true` locally.

Screens, in capture order: 01 Type, 02 Goalie timer, 03 Goalie duration, 04 pre-start (goalie on), 05 match (goalie on),
06 goalie menu after a long BACK press during the match (three options; on watches without that gesture it shows the match),
06b after BACK, 07-09 pause menu with each row selected (button watches only), 10 save confirmation, 10b back to the pause menu,
11 discard confirmation, 12 "Activity discarded", 13 Goalie timer with "No" selected, 14 pre-start (goalie off),
15 match (goalie off), 16 save confirmation, 17 "Activity saved".

Notes: the simulator runs in English with the 12-hour format and no heart rate ("--"). Touch-only watches (venu2, venusq2,
venux1) have no UP/DOWN buttons, so screens 08, 09 and 13 are missing for them. On the Instinct models the red circle is the
simulator's outline of the round sub-display, not something the app draws.

Each run now starts a fresh simulator, because the simulator keeps the app's stored settings between launches. The first
`clock-off` set pushed here was captured with a stale `showTimeOfDay=true` and has been replaced.

Other folders:
- `pr4-goalie-pre-alert/clean-default-off/fenix7pro`: branch `claude/goalie-pre-alert` as is, same 19 screens (pixel-identical to `master-630e095/clock-off/fenix7pro`).
- `pr7-goalie-rotation/pr7-b1-*`: branch `claude/goalie-rotation-on-goal` with its local debug patch (setting forced to "left", 20 s goalie cycle);
  `pr7-cmp-b0` (branch as is) and `pr7-cmp-master` use the same scripted run and are pixel-identical.

`pr10-layout-30b8248/{clock-off,clock-on}`: branch `claude/large-screen-layout`, same scripted run as `master-630e095` on the same
17 watches (fenix7pro, fenix7s, fenix7x, fr955, enduro3, fenix8solar47mm, instinct3solar45mm, instincte40mm, fr965, fenix847mm,
fr165, fr265s, venu2, venu2s, vivoactive5, venux1, venusq2). Crops use one fixed window offset, so the two sets can be compared
pixel by pixel. On touch-only watches the pause menu rows are located on the screenshot before tapping them, and an extra
`15b-pause-nogoalie` capture exists for the branch. `overview-large-screens-clock-on.png` shows seven key screens on the nine
large watches.

Crop note: every per-screen image was re-cropped with the exact display origin (x = json x + 1, y = json y + 26, checked on the
rectangular venusq2). Earlier pushes were 5 px too far left. Only a few composite `overview*.png` / `sheet.png` files under the
PR folders still come from the old crop; the per-screen images are the reference.

`pr-multiple-matches/`: contact sheets for branch `claude/multiple-matches` (several matches in one activity), each scenario
played in a fresh simulator. `three_matches`, `single_branch`, `discard_two`, `long_list`, `tod`, `fr265`, `touch_va5`,
`touch_venu3` and `touch_venusq2` were built from 0b41637 with the branch's local trace patch (`tod` also forces
`showTimeOfDay=true`; `single_branch` is the branch as is); `single_master` is the same script on master 6706fa4.
`fenix7pro-misc.png` gathers the fenix7pro screens of `single_branch`, `single_master`, `discard_two`, `long_list` and `tod`
at native size. `wide-scores.png` was built from be2bcc0 with the score forced to 99-99 (widest match list row) on fenix7pro,
fenix7s, fr265, venusq2 and vivoactive5: first row before a new match, second row after. In `three_matches` and
`discard_two` the last capture shows the simulator launcher because the app has already closed after Save/Discard.
The `*-eb6c46b.png` sheets were built from eb6c46b, after the branch merged master 885893f (PR #9 exclusions):
`excl_new_match` (exclusions enabled, 1 min, forced by the local patch) shows that starting a new match clears a running
exclusion; `three_matches` and `single_branch` are the same scripts as above, replayed as a regression check.

`after-master-6706fa4/`: contact sheets from the re-runs made after `master` reached 6706fa4 (PR #8 and PR #10 merged). Each
file name carries the PR and the branch head it was built from: PR #5 dark theme (01a55a8: heart-rate zones in dark and light,
dark theme on fr965, fenix7pro, venu2, venusq2), PR #6 warm-up (9c38d3f), PR #9 exclusions (6e2a5f9, still with the long-press
DOWN command, which the real fenix 7 Pro reserves for music controls), PR #11 goal timeline (158fca8). Settings were forced
with local, uncommitted patches; every run started a fresh simulator.
The `pr9-exclusions-7bd78a3-new-command-*` sheets show PR #9 after the command change (hold UP for Score Adjust, START opens
the picker, UP/DOWN picks the team) and the "Exclusion: START" hint, including the Estonian strings forced on fenix7pro,
fenix7s and instincte45mm to check the longest hint.

`pr-recent-watches/`: material for the branch `claude/add-recent-watches` (new products in the manifest). `devinfo-output.jsonl`,
`devices-touch-keys.jsonl` and `alldevs-output.txt` are raw read-only dumps of the Connect IQ device files (the single device set
installed here, shipped with the SDK 9.3.0 container image; the SDK 9.3.1 archive carries no device files).

`after-master-885893f/pr5-dark-theme-0402bd5-*.png`: PR #5 (dark theme, head 0402bd5) re-run after `master` reached 885893f
(PR #9 exclusions merged): two running exclusions per team in light and dark on fenix7pro and fr965 and in dark on venusq2, the
Score Adjust reminder, picker and countdowns typed in with the buttons (light and dark), and a native-size zoom on the
countdown rows. Settings and the test exclusions were forced with local, uncommitted patches; every run started a fresh simulator.

`after-master-885893f/` also holds the re-runs of PR #7 (goalie rotation, head 8262b02: scripted B1 run with the option forced
to "left"), PR #6 (warm-up, head 54c2b0b: screen hold and long UP during the warm-up with exclusions enabled, then after
kick-off, and the s1 recording run) and PR #11 (goal timeline, head b292ac9: X1, an exclusion started from Score Adjust with a
2-1 score). `fenix7pro-goalie-menu-then-back.png` shows, row by row, master 885893f, PR #4 (314e1fb), PR #11 (b292ac9) and
master 6706fa4 on three screens of the same scripted run: match, goalie menu after a long BACK, and the match again after BACK.
The goalie timer reads 07:00 on the first and third rows and 06:58 on the others.
The PNG files in `pr-recent-watches/` are contact sheets of scripted simulator runs on the new products, named
`<scenario>-<device>-<commit>.png`: A (default settings), B and C (clock and exclusions on), T (two-button touch watches) on
831728c; M and MT (clock on, two matches in one activity) on 662c9b4; `A-ref-fenix7pro-master-885893f.png` is the same A script
on master for comparison. On `instinctcrossoveramoled` the simulator draws the physical watch hands across the screen centre.

`after-master-ebc54b4/pr5-dark-theme-fd2a119-dark-match-list.png`: PR #5 (dark theme, head fd2a119) after `master` reached ebc54b4
(PR #14 multiple matches merged), dark theme forced locally: match at 1-1, pause menu with the Matches row, match list,
"New match?", match 2 at 0-0, then Discard, on fenix7pro and fr965.

`after-master-ebc54b4/pr4-*` and `pr6-*`: re-runs after `master` reached ebc54b4 (PR #14, several matches per activity).
PR #4 (goalie pre-alert, head a5a0317): a new match started from the pause menu about 20 s before the end of a 1-minute goalie
cycle. PR #6 (warm-up, head 3c9f8bd): warm-up, match 1 (2-1), new match, match 2 (0-1), save, on fenix7pro and fr965, and the
Matches list opened from the pause menu during the warm-up. The last `13-saved` frame shows the simulator launcher because the
app had already exited.

`after-master-ebc54b4/pr13-match-timer-1f57670-*.png`: PR #13 (match timer, head 1f57670, on-watch setup flow) on top of
`master` ebc54b4. `setup-flow-*`: Match timer / Match duration / Half-time / Break duration screens, BACK from each screen,
90 -> 60 min with the proposed break going 15 -> 10 (buttons on fenix7pro and fr965, taps on venu2).
`defaults-and-back-on-prestart`: default answers up to the pre-start screen, then BACK pressed five times there (the screen
does not change, as on `master`). `match-4min*`: a full match with the default length forced locally to 4 min and the warning
to 1 min (two 2-min periods, 1-min break; clock on for fr965). `single-period-2min`: Half-time answered No.
`new-match-during-break`: pause during the break, Matches, New match. Only `resources/settings/properties.xml` was changed
locally for the short lengths; every run started a fresh simulator.

`after-master-ebc54b4/pr11-goal-timeline-c917af7-*.png`: PR #11 (goal timeline, head c917af7) on top of `master` ebc54b4,
where the pause menu has five rows (Resume, Save, Discard, Goals, Matches). `fenix7pro` and `fenix7s`: three rows plus an
arrow, scrolling with UP/DOWN, the arrow tap and a swipe, the timeline, the match list, a new match and the emptied timeline,
with and without the time of day. `fr965-venu2-venusq2`: four rows plus an arrow on fr965 and venu2, three plus an arrow on
venusq2. `touch`: Goals and Matches opened by taps on venu2 and venusq2 (rows located on the first screenshot).
`clock-zoom`: bottom of the pause menu with the time of day on, at 3x.

`after-master-b51b5e0/pr7-*` and `pr13-*`: re-runs after `master` reached b51b5e0 (PR #4, goalie pre-alert). PR #7 (goalie
rotation, head 0fd5bd5): 60 s goalie cycle, 30 s pre-alert, conceded goals undone before and after the pre-alert. PR #13 (match
timer, head fda066e): a full 4-minute match with half-time (2 x 2 min, 1 min break), and a new match started during the second
period. Durations and options were forced with local, uncommitted patches; every run started a fresh simulator.
`D-*-dc511cc.png` in the same folder: dark theme with clock and exclusions on dc511cc (goalie timer set to 1 min, overtime shown in
shot 08). `H12-*` / `H6-*-c502690-trial.png`: uncommitted trial that parks the Instinct Crossover AMOLED hands from the first
view only; the hands return to the horizontal position on every later screen.

`pr-team-colors/`: team jersey colours (branch `claude/team-jersey-colors`). `mockup-A-*` / `mockup-B-*-e6e3230.png`: red/blue,
yellow/black and green/white in both themes on e6e3230, A = panel emptied during undo, Score Adjust and the exclusion picker,
B = panel always filled (trial patch); `cycle-10-colors-*-eeb42c2.png`: the ten colours in turn. Colours, clock, exclusions and a
display-only 10-12 score were forced with local, uncommitted patches; every run started a fresh simulator.
`*-3d08d7e.png`: the same mock-up and before/after sheets (top row e6e3230, bottom row 3d08d7e; in the corner zoom, left half
e6e3230 and right half 3d08d7e, rows fenix7pro, fenix7s, fr965) after the panels were fitted to the score digits and the emptied
Yellow and Blue panels gained a team-colour band.
`monochrome-no-panels-*-2711f41.png`: fenix7pro on 3d08d7e then 2711f41 (same screens, only the clock differs), then Instinct E 45mm on
2711f41 with the colours forced and on master 2ee56d6 with clock and exclusions on: no panels, pixel-identical to master.
`final-*-8276255.png`: last series on 8276255 (master 19d892d merged, 71 products). `final-10-colors-fenix7pro-light-dark`: the ten
colours on fenix7pro, light (clock, exclusions and a 1-minute goalie timer on) then dark; the `*-full-run` sheets add Score Adjust, the
exclusion picker, undo and the 10-10 / 11-11 scores. Other sheets: fr965, fenix7x, instinct3amoled45mm, fenix9pro47mm, fr70, venu2 and
venusq2. The venusq2 zoom shows the tab-shaped panel outline next to the heart-rate gauge and, below it, master 2ee56d6 with the same
settings: the exclusion countdowns sit at the same place on master and already overlap the score and the Game line there.
`memory-runs-*`: last match screen of the five memory runs (master and branch on instincte45mm and fenix7pro, branch with red/blue).
`venusq2-arc-outline-countdown-outline-9c03692.png`: Venu Sq 2 on 9c03692 (master a1b296f merged): light cycle with clock and exclusions,
dark cycle, red/blue at 1-1 and 10-12, and no colours in dark with exclusions (pixel-identical to master apart from the clock).
`...-zoom-9c03692.png`: the outer panel edge now follows the gauge circle and emptied frames are closed; the same shot on 8276255 for
comparison; the 1 px background outline around countdowns that cross a coloured panel; at 10-12 the flag of the 1 crosses the left arc
by up to 3 px and the 2 touches the right arc.
`venusq2-notch-panels-d011914.png`: Venu Sq 2 on d011914: red/blue at 1-1, undo window and 10-12; light cycle with clock and
exclusions; dark cycle. Below each gauge end the panels now run to the screen edge, with a shallow V notch around the gauge end.
`...-zoom-d011914.png`: the notch, the closed frames of emptied panels, 10-12 inside the panels (9c03692 next to it), and the
countdown outline on red and blue.

## after-master-19d892d

Checks made after #15 (16 recent watches, 71 products) reached master.
`pr11-goal-timeline-243697f-new-*-watches.png`: PR #11 (goal timeline) on six of the new watches, branch as is except the
"pause + clock" column (time of day forced locally, never committed). MIP sheet at x2 (fenix 9 Pro Solar 47mm, Enduro 4; last
column is master 19d892d's pause menu, where the fourth row is cut by the ring), AMOLED sheet at x1 (fenix 9 Pro 51mm,
fenix 9 43mm, Forerunner 70, Approach S72 43mm driven by taps only). Every run started a fresh simulator.

## after-master-a1b296f

Checks made after #11 (goal timeline) reached master.
`pr6-warm-up-question-097b543-*.png`: PR #6 (warm-up phase, head 097b543) with the Connect IQ setting replaced by an on-watch
"Warm-up?" question (last setup question, No preselected); branch as is, no patch, a fresh simulator per run.
`-fenix7pro`: Yes path with pause, kick-off by BACK and save; BACK from the question; goalie settings opened during the warm-up;
goal timeline ("No goals" during a 68 s warm-up, then a goal 5 s after kick-off shown as 1').
`-no-path-same-as-master`: the usual walk with the question answered No on fenix7pro and fr965; every other screen is
pixel-identical to master a1b296f. `-fr965-venu2-instinct`: Yes path on fr965, taps and a right swipe on venu2, Instinct 3 Solar
45mm (setup titles cross the subscreen ring, as the existing titles do).
`-title-languages-fenix7pro`: goalie question (existing title) and warm-up question (new title) with the default strings replaced
locally by eight languages (never committed): on this 260 px screen several titles are cut by the round edge.
`pr13-match-timer-c179bf0-*.png`: PR #13 (match timer, head c179bf0: length in 1-minute steps to 10 then 5-minute steps to 120,
goalie timer frozen at half-time and after full time, goal minutes on cumulative played time); a fresh simulator per run.
`-length-screen-fenix7pro`, `-fr965`, `-venu2-touch`, `-instinct3solar45mm`: branch as is; 90 → 60 → 10 → 9 → 15, floor at 1 and
ceiling at 120 without wrapping, proposed break (120 → 20), pre-start "Period 1/2: 60:00".
`-real-time-2x2-match-fenix7pro`: the two match-timer defaults set locally (length 4, period warning 1 min; never committed),
2 × 2 min with a 1-minute break and a 3-minute goalie timer: goalie stays at 01:00 for the whole break, counts again in the second
period, stays at −01:00 after full time; Goals shows 2' and 3'.
`-late-goals-and-no-timer-fenix7pro`: a goal entered during the break (2') and one after full time (4'); and with "Match timer: No",
goals stamped on the plain game clock (1', 2').
`pr6-setup-titles-*-ab0ed9a-*.png`: PR #6 at ab0ed9a (same tree as dff3fda): setup titles (Type, Goalie timer, Goalie duration,
"Warm-up?") now step down a font size on fixed layouts when they would be cut by the round edge. English is pixel-identical to
master a1b296f on fenix7pro, fenix7s, Instinct 3 Solar 45mm and fr965. The language renders use a diagnostic build (one local
`println` of the chosen font, never committed) with an out-of-repo resource overlay per language; jpn, kor, zhs, zht, tha (and
ara, heb, vie) were rendered with the simulator itself set to that language (Settings > Language), so the device loads its own
fonts. Labels give the font chosen and the smallest margin to the round edge, left/right, in px.
`-36-languages-fenix7pro`, `-33-languages-fenix7s`: no title is cut; Arabic and Hebrew glyphs are missing in the simulator
(not rendered), Vietnamese only partly. `-before-097b543-after-ab0ed9a-fenix7pro`: the eight languages rendered at both heads.
`-instinct3solar45mm`: titles fit the 176 px width; the subscreen ring still covers part of them, as on master. `-fr965`: scaled
layout, unchanged.

## after-master-f16ef07

Re-runs after `master` reached f16ef07 (PR #7, goalie rotation on a conceded goal); a fresh simulator per run.

`pr16-team-colors-*.png`: PR #16 (team colours) at b8b590a (panels drawn out to the edge of round screens; STOP signal bordered in
the background colour when a team colour is set), and at 9cb840b (the head before that change) where noted.
`-start-stop-signals-fenix7pro`: red/blue and green/blue, light and dark (colours set locally, never committed): the red STOP ring
and 68 px square get a 4 px white (light) or black (dark) border; the green start/resume signal is drawn on the dark pre-start
screen, with no panel; without colours the STOP signal is pixel-identical to master. The simulator shakes the watch image when the
app vibrates, so some STOP shots are offset by 5 px.
`-stop-signal-before-9cb840b-after-b8b590a-fenix7pro`: the same STOP shot at both heads (the 9cb840b one re-cropped by 5 px).
`-round-edge-zoom-before-9cb840b-after-b8b590a-fenix7pro`: ×10 zoom on the outer end of the panels: the white sliver between
panel and bezel is gone; the only pixels that differ are the outermost ring (within 1 px of the round edge).
`-fr965`: emptied Blue panel closed along the glass, pause menu, 10-12 with exclusions.
`-9cb840b-goalie-rotation-contact-fenix7pro`: red/blue with "My team: left score" set locally: a right goal resets the goalie timer
(07:00) and empties the right panel for the undo window; undoing it restores the timer (06:46) and both panels; a left goal does
not reset it.

## after-master-314d9c6

`pr6-warm-up-fa6017f-*`: PR #6 (warm-up, head fa6017f) after `master` reached 314d9c6 (PR #7 goalie reset on conceded goal and
PR #12 AMOLED always-on merged), SDK 9.3.0, one fresh simulator per run, app logs empty.
`-french-fenix7pro` and `-french-fr965`: the whole flow with the French strings (out-of-repo resource overlay, branch as is
otherwise): setup questions, "Échauffement ?" question, pre-start, warm-up, pause in warm-up, goalie settings from the warm-up,
kick-off, match, pause menu, Goals, save. No text is cut by the round edge on these screens; the brief "Activité enregistrée"
screen (not changed by the PR) reaches the green ring on both sides.
`-french-time-of-day-fenix7pro`: the same flow with the time of day shown (property set locally, never committed).
`-rotation-contact-fenix7pro`: with "My team: left score" set locally: DOWN during the warm-up changes nothing; after kick-off a
conceded goal resets the goalie timer (06:51 -> 07:00), undoing it restores it (06:49), a goal for the left team leaves it running.
`-always-on-fr965`: simulator Always-On mode with the Screen Heat Map read-out: branch in English, branch in French with the time
of day, and master 314d9c6 for comparison. Luminance: pre-start 1.84 %, warm-up 0.92 % (French + time of day 1.61 %), match
2.72 % at 0-0 and 2.15 % at 1-1; master gives the same figures for pre-start and match; burn-in state NO everywhere.
Not shown: the "No" path, pixel-identical to master 314d9c6 on fenix7pro (18/19 screens) and fr965 (17/19) apart from the
brief saved/discarded screens and the known goalie-timer digit after leaving the goalie settings.

`back-goalie-reset-*`: branch `claude/back-goalie-reset-fix` (card "BACK resets the goalie timer by mistake"). Instrumented runs
compare master 314d9c6 with the fix f2ee730, both with the sub-session's `instr` probe applied locally (never committed); the
branch head e2ff6ad (master f5123aa merged) has the same match delegate. SDK 9.3.0, one fresh simulator per run.
`-f2ee730-fenix7pro-score-adjust-picker-goalie-menu`: short BACK, Score Adjust + BACK, exclusion picker + BACK, three long BACK
presses with BACK out of the goalie menu. Master resets the goalie timer four times (the intended short BACK, leaving Score
Adjust, the first long press, the first return from the goalie menu); the fix resets it once, on the short BACK only.
`-f2ee730-fenix7pro-pause-menu`: BACK from the pause menu, the match list and Goals. On master the first BACK out of the pause
menu resets the goalie timer (06:58 on resume); with the fix it keeps counting (06:51).
`-f2ee730-venu2-venusq2`: right swipe (one reset on both builds), bottom button short press (one reset on both), bottom button
held. On venusq2 master resets at the long press before opening the goalie menu; the fix opens it without a reset. On venu2 the
held button raises onMenu instead (Score Adjust opens and closes on the same press, on master and on the fix alike).
`-f2ee730-extra-checks-fenix7pro`: fix only: picker closed with BACK while an exclusion runs; goalie menu, duration sub-screen,
BACK twice, then Cancel; with "My team: left score" set locally, conceded goal (07:00), undo (06:49), Score Adjust + BACK (no reset).
`-f2ee730-logs/`: the complete probe logs of each run (`DBG <ms>` lines: MAIN onKeyPressed / onBack / onKeyReleased, GOALIE_RESET,
OPEN_GOALIE_CONFIG, the synthetic bench SYNTH_* that replays both callback orders). The simulator only ever delivered the order
pressed, onBack, released for a real button press; the other order is covered by the synthetic bench (master 7/12, fix 12/12).
`-e2ff6ad-walk-after-long-back-master-f5123aa-vs-fix`: screen 06b of the 19-screen walk (long BACK, then BACK out of the goalie
menu): match before, master f5123aa (06:58, reset at the long press), fix e2ff6ad (06:51, no reset). The other 18 screens are
pixel-identical. This is the "known goalie-timer digit" difference noted in earlier comparisons.

## after-master-f5123aa

`pr6-warm-up-1c7c70b-*`: PR #6 (warm-up phase) after its merge of master f5123aa (PR #16 team colors). SDK 9.3.0, one fresh
simulator per run, all app logs empty.
`-yes-path-fenix7pro`: branch as is: "Warm-up?" answered Yes, warm-up, pause and Resume, short BACK (kick-off), 2-1, Save. The
FIT file has 2 laps (manual 18.3 s at 0/0, session_end 13.1 s at 2/1), session 2/1, sport soccer.
`-red-blue-pause-signals-light-fenix7pro` / `-dark-fenix7pro`: team colors forced locally to Red (left) and Blue (right), never
committed; dark adds `matchTheme` 1. START during the warm-up: red ring and red square with no outline on the dark warm-up
screen. After kick-off the red and blue panels appear, the left panel empties during the undo window, and START gives the PR #16
stop signal with a 4 px border in the background color (white in light, black in dark). The two signal shots are shifted 5 px by
the simulator's vibration shake.
`-red-blue-always-on-fr965`: the same Red/Blue build in the simulator's Always-On mode with the Screen Heat Map read-out:
pre-start 1.84 %, warm-up 0.92 % (title and duration only), match 2.72 % at 0-0 and 2.15 % at 1-1, burn-in state NO, no team
color drawn in low power; back in High Power the red and blue panels are shown.
Not shown: the "No" path, pixel-identical to master f5123aa on fenix7pro (18/19 screens, only the brief "Activity discarded"
screen differs) and on fr965 (19/19).

`pr13-match-timer-abace01-*`: PR #13 (match timer) after its merges of master f16ef07, 314d9c6 and f5123aa (PRs #7, #12, #16).
SDK 9.3.0, one fresh simulator per run. All 71 manifest targets compile with master f5123aa's warnings, target by target.
`-goalie-freeze-conceded-reset-A-fenix7pro` / `-B-fenix7pro`: the sub-session's test patch applied locally, never committed
("My team: left score", one "minute" = 15 s so 30 s halves and a 15 s break, goalie 2:00, `[MT …]` traces). A: goal conceded
1.6 s before half-time and undone 0.9 s into the break (goalie frozen at 1:30); goal during the break (frozen 2:00) then undone
(1:30); goal during the break kept (2:00 frozen, then 120, 119, 118… from the restart with no skipped or repeated second); the
same three around full time; new match from the pause menu (one RESET, goalie 2:00 running). B: goal kept at 12.0 s, frozen at
1:42 in the break, goal 1.2 s before the restart, undone 1.3 s after it: the goalie runs on from the earlier cycle (1:40 at the
next tick) and is frozen at 1:11 at full time, one second less than without that goal because the freeze is taken at the tick.
`-goalie-overtime-frozen-C-fenix7pro`: same patch, match "10" (75 s halves, 30 s break), goalie 1 min: goalie overtime pulses
every second from 62 s to 75 s, none during the break (frozen at -00:15), again from 107 s to 180 s, none after full time
(frozen at -01:30).
`-logs/`: the complete traces of runs A, B and C.
`-real-time-2x2-red-blue-fenix7pro`: no instrumentation; `matchLengthMinutes` 4, `matchPreAlertMinutes` 1 and Red/Blue team
colors forced locally. 2 x 2 min with a 1 min break, goalie 3 min: goalie frozen at 01:00 during the break and at -01:00 after
full time; Goals shows 2' 1-0 and 1-1 3'; FIT: 1 lap, 315.5 s, 1/1, soccer. The period, break and full-time lines start 15 px
below the team panels.
`-dark-red-blue-fenix7pro`: the same with `matchTheme` 1.
`-always-on-fr965`: Always-On with the Screen Heat Map read-out, match timer on: pre-start 2.68 %, period 1 2.79 % (0-0) and
2.52 % (1-0), break 2.48 % and 2.42 %, period 2 2.61 %, full time 2.24 %, burn-in state NO.
`-always-on-no-vs-master-fr965`: match timer answered No, branch and master f5123aa: same content and the same read-outs
(pre-start 1.84 %, match 2.72 % at 0-0, 2.15 % at 1-1); the block is shifted by the per-minute anti-burn-in offset.
Not shown: the "No" path walk, pixel-identical to master f5123aa on fenix7pro (19/19 screens) and on fr965 (17/19; the goalie
digit after leaving the goalie settings and the brief "Activity saved" screen differ).

`back-goalie-reset-21da376-*` (in `after-master-f5123aa/`): second round of the BACK fix, head 21da376 with the sub-session's
`instr2` probe applied locally. `-venu2-back-hold`: holding the bottom button on venu2 raises onMenu; Score Adjust now stays open
after the release (v4), the picker opens (v5), a left exclusion starts (v6), a second hold reopens Score Adjust (v7) and a short
BACK closes it without a goalie reset (v8); two resets in all (swipe, short press). `-venusq2-fenix7pro`: venusq2 (two resets,
hold opens the goalie menu without a reset), the fenix7pro main scenario (one reset, the intended short BACK) and BACK out of the
pause menu (no reset). `-logs/`: the complete probe logs; the synthetic bench gives 12/12. The clean 19-screen walk of 21da376 on
fenix7pro is pixel-identical to e2ff6ad (19/19).

## after-master-379dc40

`back-goalie-reset-7f02801-*`: third round of the BACK fix after `master` reached 379dc40 (PR #6 warm-up merged): head 7f02801
against master 379dc40, both with the sub-session's `instr3` probe applied locally (never committed). SDK 9.3.0, one fresh
simulator per run, app logs without errors.
`-warm-up-stray-kick-off-fenix7pro`: warm-up, long BACK (goalie menu), then BACK held 0.25 s like a human press. On master the
release lands on the warm-up screen after the menu has closed and kicks off by itself (`KICKOFF n=1`, match screen at k2); the
same press out of the goalie menu during the match resets the goalie timer. With the fix the release is ignored: the warm-up
keeps running (00:10, 00:13, 00:20, 00:23), no kick-off, no reset.
`-warm-up-fenix7pro`: the sub-session's scenario with instant BACK clicks: goalie menu and pause menu from the warm-up, kick-off,
short BACK, Score Adjust + BACK, goalie menu + BACK. Master: one kick-off, three goalie resets, and one kickOff() call without
effect on the release that follows the pause-menu BACK; fix: one kick-off, one reset (the intended short BACK).
`-warm-up-venu2`: on both builds a right swipe during the warm-up does nothing, the bottom button kicks off once and a swipe during
the match resets once; after the bottom-button hold Score Adjust stays open only with the fix (master closes it on the release and
the next short BACK then resets).
`-extra-checks-fenix7pro`: fix only: warm-up, pause, Resume, short BACK (one kick-off); with "My team: left score" set locally,
conceded goal (07:00), undo (restored), Score Adjust + BACK (no reset).
`-logs/`: the complete probe logs (`KICKOFF`, `GOALIE_RESET`, `OPEN_GOALIE_CONFIG`, MAIN callbacks with the warm-up state, and the
19-case synthetic bench: master 12/19, fix 19/19). A real button press was always delivered as pressed, onBack, released.
Not shown: the clean walk with the "Warm-up?" question answered No (21 screens, fenix7pro) is pixel-identical between master
379dc40 and 7f02801 except the goalie digit after leaving the goalie menu (master 06:58, fix 06:51: the bug itself) and the brief
"Activity discarded" screen; the sub-session's PIXEL scenario is identical on 10/10 screens.

`back-goalie-reset-53a4967-*`: fourth round of the BACK fix, head 53a4967 on master 379dc40, after the rule "never use a long
BACK press" (the system takes that hold on a real fenix 7 Pro). A BACK press released before 700 ms acts once, on release; a
longer one does nothing; the goalie settings are no longer opened from the match screen. Instrumented runs use the sub-session's
`instr5` probe applied locally (never committed). SDK 9.3.0, one fresh simulator per run, app logs without errors. All 71
manifest targets compile with master 379dc40's warnings, target by target.
`-warm-up-and-holds-fenix7pro`: warm-up: BACK held 1.2 s does nothing, BACK out of the pause menu does not kick off, one short
BACK kicks off once; match: one short BACK resets the goalie timer, Score Adjust + short BACK closes it without a reset, BACK held
1.2 s does nothing. Second strip: holds of 0.5 s (logged 508 ms: reset), 1.2 s and 6 s (nothing), then a short press (reset).
Third strip, around the 700 ms limit: 0.6 s (logged 607 ms) resets, 0.8 s (811 ms) does nothing, 0.25 s resets.
`-score-adjust-pause-finger-presses-fenix7pro`: Score Adjust and the exclusion picker closed by a short BACK without a reset; a
BACK hold leaves Score Adjust open (it closes on its own 5 s timeout); pause menu, Matches and Goals left with BACK without a
reset. Third strip: every BACK press held 0.25 s like a finger: the release that follows a pause-menu BACK is ignored in the
warm-up and in the match; one kick-off, one reset in total. Last strip: with "My team" set locally (never committed), conceded
goal (07:00), undo (restored), Score Adjust + short BACK (no reset).
`-venu2-venusq2`: venu2: a right swipe during the warm-up does nothing, the bottom button kicks off, a swipe during the match
resets once, the bottom-button hold opens Score Adjust and it stays open after the release. venusq2: swipe and bottom button
reset once each, the bottom-button hold does nothing; holding the top button opens Score Adjust, a top-button press there opens
the exclusion picker, a screen hold opens it too: Score Adjust and exclusions stay reachable, without any goalie reset.
`-walk-06-06b-master-vs-fix-fenix7pro`: the only two screens of the 21-screen clean walk ("Warm-up?" answered No) that differ
from master 379dc40, on fenix7pro and on fr965: after the long BACK master shows the goalie menu and the fix stays on the match
screen; the short BACK that follows is then an intended reset with the fix (07:00) and closes the menu on master (06:58).
`-french-clock-owner-sheet-fenix7pro`: clean build with the French strings (out-of-repo overlay) and the time of day forced
locally: warm-up, BACK held (nothing), short BACK (kick-off), BACK held in the match (nothing), Score Adjust + short BACK (no
reset), then a short BACK that restarts the goalie timer (06:58 on the capture).
`-logs/`: the complete probe logs (`KICKOFF`, `GOALIE_RESET`, `OPEN_GOALIE_MENU`, MAIN callbacks with the press-to-release gap).
`SYNTH_F5`: 28-case synthetic bench, 28 pass. `HOLD_M5` is master 379dc40 for reference: a 0.5 s press resets twice, a 1.2 s
hold resets and then opens the goalie menu. Venu Sq 2 touch events are not logged by the probe; they were read from the
captures. The sub-session's PIXEL scenario is identical on 10/10 screens.

`team-colors-pause-menu-4d946b6-*` (in `after-master-f5123aa/`): the "choose team colors on the watch" branch
(`claude/team-colors-pause-menu`, head 4d946b6, based on master f5123aa; no PR yet when captured). SDK 9.3.0, one fresh simulator per
run, all app logs empty. All 71 targets compile with master's warnings only.
`-fenix7pro-english-and-french`: pause menu with the sixth row "Colors", the COLORS screen (Left / Right with swatch and name), the
color list (11 choices, wraps, BACK cancels), then the match screen with Red / Blue; in English, in French with the time of day, and
in French with the dark theme (French strings through an out-of-repo resource overlay, properties forced locally, never committed).
`-pause-menu-walk-fenix7pro-branch-clock-master`: DOWN through the six rows and the wrap, branch, branch with the time of day, then
master f5123aa with the same script (five rows there, so the script lands one row off from b12 on; b01-b10 and b17 are
pixel-identical, b11 differs only by the arrow).
`-fenix7s-fr965-instinct3amoled`: the same two scenarios on fenix7s (French), fr965 and instinct3amoled45mm.
`-instincte45mm-branch-then-master`: monochrome Instinct: no "Colors" row; pixel-identical to master apart from one running-clock digit.
`-touch-venu2-venusq2`: touch flow (swipes in the pause menu, taps on rows and colors, right swipe = back) in English and in French
with the time of day, plus two extra runs: vertical swipes on the COLORS screen change side, a tap on the list title picks nothing; on
venusq2 a tap at (160,340), 23 px under the last row, picks that row (Black).
`-forced-low-power-fr965-venu2`: the sub-session's test patch forces the low-power drawing of both screens: black background, grey
text, swatches reduced to thin rings; mean luminance computed from the captures 1.7-2.1 %, lit pixels 4-5.5 %.
`-persistence-after-relaunch-fenix7pro`: Red / Blue chosen, activity discarded, app relaunched in the same simulator: the match
screen and the COLORS screen still show Red / Blue.

`pr13-match-timer-4e1ae6b-*`: PR #13 (match timer) after its merge of master 379dc40 (PR #6 warm-up). SDK 9.3.0, one fresh
simulator per run, app logs empty. All 71 manifest targets compile with master 379dc40's warnings, target by target.
`-warm-up-combined-fenix7pro`: no instrumentation; `matchLengthMinutes` 4 and `matchPreAlertMinutes` 1 forced locally, never
committed. Match timer Yes, 4 min, half-time Yes, break 1, goalie 3 min, warm-up Yes: pre-start "Period 1/2: 02:00"; warm-up
(00:04, 00:19, no match-timer line), pause, Goals "No goals", Resume; short BACK: period 1 from 02:00 and goalie from 03:00;
goalie frozen at 01:00 during the break and at -01:00 after full time; Goals shows 2' 1-0 and 1-1 3', counted from kick-off.
FIT: lap 1 manual, timer 24.3 s, 0/0; lap 2 session_end, 321.1 s, 1/1; session 2 laps, 345.5 s, 1/1, soccer.
`-warm-up-combined-french-fenix7pro`: the same flow with the French strings (out-of-repo overlay).
`-back-navigation-timer-yes-fenix7pro`: answers changed (duration 5, break 2, goalie 6), then BACK from "Warm-up?": Goalie
duration 6, Goalie timer, Break duration 2, Half-time, Match duration 5, Match timer, Type; forward again every value is kept and
"Warm-up?" is back on No (Yes had been highlighted, not confirmed); pre-start "Period 1/2: 02:30", goalie 06:00.
`-back-navigation-timer-no-goalie-no-fenix7pro`: BACK from "Warm-up?": Goalie timer (No), Match timer (No), Type; forward again
both answers are kept.
`pr13-match-timer-french-titles-abace01-vs-4e1ae6b-fenix7pro`: French titles of the setup screens before and after the merge.
On abace01 "Chrono de match" is cut by the round edge on both sides and "Chrono gardien" reaches it; on 4e1ae6b the shared title
fit that came with PR #6 draws both in a smaller font, about 13 px from the edge. "Mi-temps" and the three duration screens are
pixel-identical.
`-always-on-warm-up-fr965`: Always-On with the Screen Heat Map read-out, match timer Yes and warm-up Yes: pre-start 2.68 %,
warm-up 0.90 % and 0.92 % (title and duration only), period 1 after kick-off 2.85 % at 0-0 and 2.59 % at 1-0, burn-in state NO.
Not shown: the walk with match timer No and warm-up No, pixel-identical to master 379dc40 with warm-up No on fenix7pro and on
fr965 (21/21 screens each).

`team-colors-settings-9e4ec93-*`: branch `claude/team-colors-pause-menu` at 9e4ec93 (pause-menu row "Settings" grouping Colors and
Goalie timer; master 379dc40 merged in). SDK 9.3.0, one fresh simulator per run. All 71 manifest targets compile with master
379dc40's warnings, target by target.
`-head-crash-french-clock-fenix7pro`: the head as is. The SETTINGS screen crashes the app as soon as the goalie timer is on
("Invalid Value", `UrbanFootballSettingsView.mc:92`, `Lang.format` on the string "%1$s min"): first two captures with the goalie on
at set-up, then the goalie off at set-up (the screen draws, "Non"), then enabled from the screen (crash on return). Logs in `-logs`.
Sheets named `-diagfix-*` were made with one local, never committed change that replaces that `Lang.format` call by a plain
substitution, to look at everything behind the crash.
`-diagfix-french-clock-fenix7pro`: French, clock shown. Settings row and RÉGLAGES title whole; Couleurs and Chrono gardien with
their values; Oui / Non without Cancel; "Non" removes the goalie line; "Oui" then 5 min restarts the goalie from 5:00; BACK out of
the goalie screens changes nothing (04:53 then 04:50); Couleurs opens and BACK returns to RÉGLAGES.
`-diagfix-warm-up-fenix7pro`: colours and goalie duration set from the pause menu during the warm-up; Resume returns to the warm-up;
after kick-off the panels are red and blue and the goalie starts from 03:00.
`-diagfix-goalie-extras-french-fenix7pro`: `goaliePreAlertSeconds` 30 and `goalieResetOnConcede` 1 forced locally, with trace
lines (logs in `-logs`). New duration while in overtime: pulses stop, goalie restarts from the new duration. Disabled before the
pre-alert then re-enabled: no alert while off, one at 0:30 of the new countdown. A conceded goal resets to the new duration.
`-diagfix-dark-theme-french-fenix7pro`: the same flow with `matchTheme` 1.
`-diagfix-touch-venu2`, `-diagfix-touch-french-venusq2`: taps on the rows and right swipes, at the coordinates of the request.
`-diagfix-always-on-fr965`: top, low-power drawing forced by a local patch (lit pixels 5.2-6.0 %, mean luminance 2.2-2.8 %,
computed from the captures); bottom, real Always-On with the Screen Heat Map: 1.91 %, 1.55 %, 1.60 %, burn-in state NO.
`-pause-menu-walk-vs-master-*`: branch above, master below, unpatched builds. fenix7pro and fr965: rows 1-4 pixel-identical, then
only the sixth row and the scrolling differ. German fenix7s: "Verwerfen" in the third row is one font size smaller than on master,
"Einstellungen" fits inside the ring in a smaller font than its neighbours. instincte45mm (wider crop of the raw screenshots): the
second visible row is one font size smaller than on master for "Discard", "Goals" and "Matches"; on master as on the branch only
two rows are visible in the simulator, so a selected third row, "Settings" included, is drawn off screen.
`-settings-row-instincte45mm`: on the monochrome watch the Settings row opens the Yes / No question directly.
`-pause-menu-walk-french-clock-fenix7pro`: the walk in French with the clock, unpatched build.

`team-colors-settings-51f66ae-*`: the same branch at 51f66ae, after the fix of the SETTINGS crash (7e7ac85) and of the row font
(51f66ae). Same scenarios as for 9e4ec93, builds without any diagnostic change, app logs free of errors in every run. All 71
manifest targets compile with master 379dc40's warnings, target by target.
`-french-clock-fenix7pro`, `-warm-up-fenix7pro`, `-dark-theme-french-fenix7pro`, `-touch-venu2`, `-touch-french-venusq2`: as
their `9e4ec93-diagfix-*` counterparts; the screens are pixel-identical apart from the clock and the running timers.
`-french-clock-owner-sheet-fenix7pro`: the ten steps of the French flow, enlarged.
`-goalie-extras-french-fenix7pro`: pre-alert 30 s and rotation forced locally, with trace lines (logs in `-logs`): same results
as on 9e4ec93 with the diagnostic change.
`-always-on-fr965`: top, low-power drawing forced by a local patch (lit pixels 5.2-6.0 %, mean luminance 2.2-2.8 %, computed
from the captures); bottom, real Always-On on the unpatched build with the Screen Heat Map: 1.91 %, 1.55 %, 1.60 %, burn-in NO.
`-pause-menu-walk-vs-master-*`: branch above, master below. instincte45mm: b01-b11 pixel-identical to master. German fenix7s:
b01-b10 pixel-identical, b11 differs by the "more rows" arrow only, "Einstellungen" is reduced in b12 and b14 only. fenix7pro and
fr965: b01-b10 pixel-identical, then the arrow, the sixth row and the scrolling.
`-settings-row-instincte45mm`: the Settings row on the monochrome watch; "Matches" is back at master's size.

## after-master-eff6742

Master eff6742 = PR #17 (a short BACK acts once, on release; a BACK of 0.7 s or more does nothing; the long-BACK goalie menu is gone).

`pr18-settings-dee40bc-*`: PR #18 (pause-menu Settings: Colors and Goalie timer) at dee40bc, its merge of master eff6742. SDK 9.3.0,
one fresh simulator per run, no error in any app log. All 71 manifest targets compile with master eff6742's warnings, target by
target. The merge leaves the two source files changed by #17 exactly as on master and touches no source file of the branch; the
hand-merged files are README, CHANGELOG, usage guide and two agent-os standards.
`-french-clock-fenix7pro`, `-warm-up-fenix7pro`, `-touch-french-venusq2`: the scenarios of 51f66ae again, unpatched builds; the
screens are pixel-identical to 51f66ae apart from the clock and the running timers.
`-pause-menu-walk-vs-master-eff6742-fenix7pro`: branch above, master below: b01-b10 and b17 pixel-identical, then the "more rows"
arrow, the sixth row and the scrolling.
`-back-press-contact-french-fenix7pro`: four runs on a build with trace lines only (never committed; scripts and traces in `-logs`).
K1: from the goalie duration screen, the color list, the Colors screen, Settings and the pause menu, each short BACK goes up exactly
one screen, and the goalie timer is not reset on the way back to the match. K2: five returns from the pause menu to the match with
BACK held 0.05, 0.2, 0.35, 0.5 and 0.6 s: the match resumes each time and the goalie timer keeps running (06:50, 06:44, 06:38, 06:32,
06:26), no reset in the trace. K3: after a new duration (5 min) set from Settings and Resume, one short BACK gives one reset (one
trace line); BACK held 1 s then does nothing. K4: during the warm-up, Settings then BACK twice returns to the warm-up without
kick-off; after Settings and Resume, one short BACK gives a single kick-off (one trace line) and no goalie reset after it.

`undo-fdc6274/`: "Undo the last action" branch (not a PR yet) at fdc6274, its merge of master eff6742 plus the delegate wiring
(the team's control again within 3 s takes an exclusion back; BACK, bottom tap or right swipe again within 3 s takes a goalie
reset back). SDK 9.3.0, one fresh simulator per run, no error in any app log. All 71 targets compile with master eff6742's
warnings, target by target. Builds carry test-only patches (exclusions forced on, trace lines, 40 s goalie timer with a 30 s
pre-alert and rotation, dark theme), never committed; `logs/` holds the TRACE lines of each run.
`a` buttons fenix7pro, `b` touch venusq2 (the simulator's right swipe does arrive as onBack), `c` pre-alert and rotation,
`e` dark theme fr965: every capture and every trace line as the branch expected, apart from three goalie values one second off
its estimates. `d_identity-head`: unpatched head against master eff6742, 8/8 captures pixel-identical.
`x12`: a goal scored inside a reset's window leaves the reset undoable by BACK; a BACK inside an exclusion's window resets the
goalie timer and leaves the exclusion undoable by its team's control (two independent records, as the branch's standard says).
`x3`: during the warm-up one short BACK gives a single kick-off, no reset or undo trace; reset and undo work after it.
`master-walk-*`: the 21-screen reference walk on master eff6742 (the long-BACK goalie menu screen is now the match screen).

## after-master-cc72bcc

Master cc72bcc = PR #13 (match timer). The set-up now has five screens when the match timer is declined (type, "Match timer?",
goalie, duration, "Warm-up?"); `master-walk-scenario.txt` is the reference walk with the extra press, `master-walk-*` its 22
screens on master cc72bcc.

`undo-399eec2/`: "Undo the last action" branch at 399eec2 (not a PR yet). Its previous head 18a0e69, the merge of master cc72bcc,
did not compile: a stray closing brace at line 558 of UrbanFootballActivityView.mc, removed by 399eec2 (the only change). Every
run below used a tree identical to 399eec2, plus the branch's regenerated test-only patches. SDK 9.3.0, one fresh simulator per
run, no error in any app log. All 71 targets compile; warnings identical target by target to a 71-target build of the same source
tree as master cc72bcc.
`m1`, `m1b` (match build: 2 x 30 s, 15 s break): a goalie reset before the half-time whistle undone during the break gives
remaining=390 and a frozen 06:30; reset and undo during the break return to 06:30; a reset in the break undone after the second
kick-off gives 388 and a running timer; reset and undo after full time return to a frozen 06:00. In `m1` the last reset before the
final whistle landed after it (press delays); `m1b` moves it 2.4 s earlier: reset, periodEnded 2, undoReset remaining=360.
`m2`: a conceded goal just before the whistle undone during the break (goalieRemaining=390); an exclusion started and undone
during the break; a second one stays frozen at 2:00 until the kick-off; conceded goal, reset, undo of the reset (420), undo of the
goal (390) during the break; in the second half the goalie timer and the exclusion both run.
`d_identity-head`: unpatched head against master cc72bcc, 8/8 pixel-identical. `a`, `b`, `c`, `e`, `x12`, `x3`: same scenarios
as on fdc6274 with the fifth set-up press; same trace lines, captures pixel-identical apart from running digits.
`fr` and `owner-sheet-fenix7pro-francais.png`: French with the clock, fenix7pro (French strings through a second jungle file).

`period-laps-0c74f2b/`: "One lap per period" branch at 0c74f2b (not a PR yet). The builds were made from f341ed0, whose source/ and
resources/ are identical to 0c74f2b (the two later commits only touch the guide and the changelog). SDK 9.3.0, one fresh simulator
per run, no error in any app log. All 71 targets compile; warnings identical target by target to a 71-target build of the same
source tree as master cc72bcc (`compile-warnings-71-targets.txt`). `fit-laps.txt` lists, for every run, the laps decoded from the
FIT file the simulator saved (timer time, elapsed time, lap score fields, session score); `traces/` holds the TEST lines of the
test-only builds; `scenarios/` the scripts as played.
`s1` (30 s halves, 20 s break, warm-up): 5 laps, warm-up 0/0, first half 2/1, break 2/2, second half 3/2, after the match 3/2,
session 3/2; same laps on fr965 and instincte45mm. `q2`: 4 laps on venusq2 (touch). `s2`: a goal undone just after the whistle
stays in the first-half lap (2/1), the break lap carries 1/1. `s3`, `s3b`: no half-time or no match timer, a single lap as on
master. `s4`: "new match" during the break and during a half closes the lap in progress. `s5`: activity pauses across both
whistles, lap timer times 30 s and 20 s, no lap added while paused. `s7`: Save during the break, 2 laps.
`s6` (refresh slowed to 8 s): the refresh saw the whistle 0.26 s before the press, so it does not show the race; `s6b` waits 3 s
longer on the pre-start screen and shows it: PAUSE settle in phase 1, period end, lap added, then the recording stops.
`s8a` / `s8b` (same slowed refresh): START pressed 1.1 s after the end of the break. On master cc72bcc the goalie timer keeps
counting while the activity is paused (386, 378, resume at 377, 06:16 on screen); on the branch it stays at 389 (06:28).
`id-*-en`, `id-*-fr`: unpatched head against master, real durations (2 x 0:30, 1 min break). Screens pixel-identical in English;
in French two captures differ by one running digit (`id-fr-differing-digits.png`). FIT: 1 lap on master, 4 on the branch.
`walk-*`: reference walk without the match timer, 21/22 pixel-identical, the other differs by a running digit; 1 lap on both.
`owner-check`: the owner build (head with a 4 min match by default) offers 4 min, half-time, a 1 min break, then "Period 1/2: 02:00".

`after-master-cc72bcc/full-time-screen-3f7ee2e/`: "End-of-match summary" branch (not a PR yet) at 3f7ee2e: the Save and New match
confirmations show the score, the time played and the goals per period. SDK 9.3.0, one fresh simulator per run, no error in any
app log. All 71 targets compile; warnings identical target by target to a 71-target build of master cc72bcc's source tree.
Test-only patches from the branch (2-minute match, self-test, layout trace; never committed); `logs/` holds every SUMMARY line
and the scenarios.
Not conforming on the Instinct watches: `s9-venusq2-s10-s11-instinct` and `instinct-master-vs-head-save` show the summary drawn
beside the round sub-screen on instincte45mm and instinct3solar45mm, with the right score and the end of the game time hidden
under it; master draws "Save?" alone, whole, below the sub-screen.
Conforming elsewhere: `s1`-`s3` French on fenix7pro (full match with half-time 3-3, during the break, without a match timer,
"New match?", second match with its middle dot), `s4` team color marks, `s5`/`s6` unpatched head against master (5/5 and 10/11
pixel-identical, the 11th differs by the pause-menu timer digit), `s7` fr965, `s8` forced low-power drawing, `s9` venusq2.
`x1`: 12-10 and 1:02:13 played (forced), nothing closer than 12 px to an icon. `x2`: single period (no rows) and dark theme (the
confirmation stays black). `x3`: real Always-On on fr965 with Save? shown: head 1.59 % (score and game time in gray, no icons),
master 2.21 %; the pause menu reads 5.45 % / 5.37 % on both (unchanged by the branch). `owner-sheet`: before / after in French.

## after-master-4e63e93

Master 4e63e93 = PR #20 (docs) and PR #21 (undo of an exclusion or a goalie reset by repeating the press).

`period-laps-74aa8dc/`: PR #22 "one lap per period" at 74aa8dc = 0c74f2b + merge of master 4e63e93. Apart from what master
brings, the branch's own changes are line for line those of 0c74f2b (README, agent-os, guide, changelog entries, resources,
source); in UrbanFootballActivityDelegate.mc the difference with master is still only pauseMatchTimer() moved before
session.stop(), plus comments. Light recheck, SDK 9.3.0, one simulator at a time, no error in any app log. All 71 targets compile,
same warnings as usual (71 x fitScoreUnitLabel, 54 x launcher icon, same targets); identical target by target on the 14 targets
of master 4e63e93 available at the time and on the 71 of the cc72bcc tree. The test-only patches apply unchanged.
`s1` (30 s halves, 20 s break, warm-up): 5 laps 0/0, 2/1, 2/2, 3/2, 3/2, session 3/2. `s8b`: START pressed 1.1 s after the end of
the break, goalie timer stays at 389 while paused. `id-head` / `id-master`: same walk without the match timer on the unpatched
head and on master 4e63e93, played one after the other on a loaded machine: goal undo window, goalie reset in gray, second BACK
within 3 s restoring the countdown (PR #21), later reset kept, Score Adjust, pause menu, "Save?". 4/10 captures pixel-identical;
5 differ only inside the two running time lines (0 px elsewhere) and the reset capture by the simulator's 5 px shift while it
vibrates. One lap on both. `owner-check`: the owner build offers 4 min, half-time, a 1 min break, then "Period 1/2: 02:00".

`pr18-settings-d0fe145/`: PR #18 (pause-menu Settings: Colors and Goalie timer) at d0fe145, its merge of master 4e63e93 (PRs
#13, #20, #21 since the last check). SDK 9.3.0, one fresh simulator per run, no error in any app log. All 71 manifest targets
compile with master 4e63e93's warnings, target by target. Both merges (cc72bcc, then 4e63e93) leave the branch's source diff
against master unchanged (11 files, +1234 -6); hand-merged: the 36 strings files (no string lost on either side), one block of
`UrbanFootballApp.mc`, README, CHANGELOG, usage guide.
`half-time-and-full-time-french-short-match-fenix7pro`: `matchLengthMinutes` 2 forced locally (1 min halves, 1 min break), French
overlay. Goalie duration changed from Settings during the half-time break: frozen at 05:00 (Pause 00:52, then 00:42), running from
05:00 in the second half (04:51 at 00:51); changed again after full time: frozen at 03:00. No sleep had to be shifted.
`undo-window-french-clock-fenix7pro`: reset (gray 07:00), pause within 3 s, Resume: orange 06:57, not undoable, the next short
BACK is a new reset; then 9 min set from Settings: 08:58 after Resume, BACK = reset (gray 09:00), BACK within 3 s = undo of that
reset only (08:54). `logs/undo-window-traced.log`: the same script on a build with trace lines (never committed): one undo applied.
`match-timer-contact-french-fenix7pro` (trace build, script in `logs/`): new duration during period 1 restarts from 05:00 on
Resume; at half-time a short BACK out of the pause menu leaves the goalie frozen at 04:12 (no reset line in the trace); at full
time the pause menu still has its six rows and Settings opens.
`french-clock-fenix7pro`, `warm-up-fenix7pro`: the earlier Settings scenarios with the fifth start-up question ("Match timer?").
`pause-menu-walk-vs-master-4e63e93-fenix7pro`: branch above, master below: b01-b10 and b17 pixel-identical, then the "more rows"
arrow, the sixth row and the scrolling.
`always-on-fr965`: top, low-power drawing forced by a local patch (lit pixels 5.2-6.0 %, mean luminance 2.2-2.8 %, computed from the
captures); bottom, real Always-On on the unpatched build with the Screen Heat Map: 1.91 %, 1.55 %, 1.60 %, burn-in NO.
`french-clock-owner-sheet-fenix7pro`: twelve steps in French, enlarged, the last two from the short timed match.

`goal-limit-e3c0da8/`: "Goal limit" branch (claude/goal-limit, not a PR yet) at e3c0da8, up to date with master 4e63e93: the match
ends when a team reaches N goals (No or 1 to 20, off by default). SDK 9.3.0, fresh simulator per run, no error in any app log.
The four test-only patches (2-goal limit with traces, dark/low-power variant, limit screen at launch, owner default; never
committed) match their checksums and each applies alone. All 71 targets compile; warnings 71 x fitScoreUnitLabel and 54 x launcher
icon, identical target by target to the 71-target build of master 4e63e93 (checked after publication; at the time only against
master eff6742's tree and 4 targets of 4e63e93). `logs/` holds the scenarios as played and the condensed traces.
Not conforming on instincte45mm (176 px) with the time of day shown: `instinct-pre-start-with-and-without-limit` shows the
pre-start with 2 periods, the limit and the goalie timer (three lines plus the clock): the clock is drawn over the limit and goalie
lines. With the limit alone (count-up) the goalie line and the clock touch, as they already do with 2 periods and the limit off;
with the limit off in count-up the clock already overlaps the goalie line. instincte40mm and instinct3solar45mm were not rendered.
Conforming elsewhere. `s1` (English and French): "Goal limit: 2" on the pre-start, 2nd goal gray for 3 s, then "Full time" with
the goalie timer frozen, a goal entered after the end stamped at the end time, Score Adjust bringing both teams under 2 reopens
the match (goalie resumes from its frozen value), next 2nd goal ends it again. `s2`: 2nd goal undone in its window, no end.
`s3` (replayed as `s3c` with a shorter delay so that the second capture falls inside Score Adjust): no end while Score Adjust is
open, end right after it closes; `s3b`: goal removed there, no end. `s4` (2 x 1:00, English and French): the reopened period
resumes at 00:46 (finished time not counted), break, a goal during the break ends the match, no 2nd period afterwards. `s5`: time
runs out inside the undo window: end by time, never reopened (first run: the goal landed 35 ms after the 60 s mark; replayed as
`s5b` with the goal at 58.0 s). `s6`: pausing closes the window, the end arrives during the pause. `s7`: "New match" after the
end restarts at 0-0 and ends again at 2-0. `s8`: the limit screen (same layout as "Goalie duration"; No, 1..20, floor and
ceiling, START stores, BACK does not, value reloaded) on fenix7pro English/French, fr965, instincte45mm and by touch on venusq2.
`s9`: fr965, venusq2, fenix7s (four lines plus the clock fit on 240 px). `s10`: dark theme; forced low-power drawing on fr965
(no limit line on the pre-start, "Full time" in gray). `s11` (replayed as `s11c`: the request's delays put the second BACK 3.4 s
after the first, outside the 3 s window): goalie reset undone across the end restores 408 s, frozen, then resumes after reopening.
`id-*`: unpatched head against master 4e63e93, runs started together: fenix7pro and fr965 3/3 pixel-identical, 2 periods 2/2;
instincte45mm and venusq2 2/3, the match capture differing only in the running seconds (`id-countup-differing-seconds`); `idg`:
Goals and Matches screens after two goals, 3/3 in count-up and with 2 periods.
`x1`: "Save?" opened during "Full time" and left: nothing resumes. `x2`: a 3rd goal for the team at the limit, then one removed
(still 2): no reopening; a second removal reopens. `x3`: limit reached 2.4 s before the end of the 1st period: the break starts
at 60 s, then the match ends 0.7 s later when the window closes. `x4` (vibration trace added locally, 1 min goalie timer): five
600 ms pulses once after the end, no goalie overtime pulse during "Full time", one 800 ms pulse and the overtime pulses back
after reopening. `owner-sheet`: French walk on fenix7pro for the owner build (head + limit 2 by default).

`after-master-4e63e93/full-time-screen-04dec5d/`: "End-of-match summary" branch (not a PR yet) at 04dec5d, its merge of master
4e63e93, second rendering. SDK 9.3.0, one fresh simulator per run, no error in any app log; the branch's test-only patches
(2-minute match, self-test, layout trace) and one local patch (`logs/x-two-digit-scores-local-test.patch`), never committed.
`logs/` holds every SUMMARY line, the scenarios and the measured text positions.
Not conforming: on instincte45mm and instinct3solar45mm (`s10-s11-s12-instinct`, `instinct-master-vs-head-save`) the summary is
drawn beside the round sub-screen and its bezel hides the "?" of "Save?" and part of the right score; the simulator hides about
43 px around the sub-screen centre, 12 px more than the 31 px radius the app reads. On instincte40mm everything is whole, 2-3 px
from that zone. On venusq2 (`s7-fr965-s9-venusq2-s4-colors`) the two period rows are no longer drawn.
Conforming: fenix7pro in French (`s1-s3-s13-fenix7pro`, `x-break-single-period-...`): question, score and time line at the same
place and in the same fonts on every "Enregistrer ?" (y 23-44, 50-74, 80-91), smaller than in the first rendering (time and
period lines 12 px high instead of 18); a goal still inside its undo window shows in white and is no longer undoable after the
pause (`s13`); 12-10 and 1:02:13 fit; the dark theme keeps the black confirmation; team color marks (`s4`); fr965 with both
period rows. `s5`/`s6`: unpatched head against master 4e63e93, 5/5 and 11/11 captures pixel-identical.
Real Always-On on fr965 with Save? shown: head 1.59 %, master 2.21 %, pause menu 5.45 % on both.
`owner-*`: before / after sheet and "what to test" sheet in French; the owner build (head with a 4 min match by default) starts
with "Durée du match 4 min" and "Période 1/2 : 02:00".
Compilation of the 71 targets was still running when this was published (25 done, all successful, warnings identical to master
4e63e93 target by target).

`goal-limit-4eb2066/`: same branch at 4eb2066 (only UrbanFootballPreStartRenderer changed since e3c0da8: when the limit line
is shown and the lines still reach the clock with the icon already at the top, the title is dropped and the lines move up).
Short recheck, SDK 9.3.0, no error in any app log; the three test-only patches apply unchanged (same checksums). All 71 targets
compile, warnings identical target by target to the 71-target build of master 4e63e93.
`instinct-pre-start-limit-2-three-watches`: instincte45mm, instincte40mm (166 px) and instinct3solar45mm with the clock shown:
limit + goalie, and period + limit + goalie, nothing overlaps. Measured between glyphs: last line to clock 13-14 px, and 8 px
on instincte40mm with three lines (lines are 8-9 px apart); top line 5 / 16 / 3 px below the round sub-screen.
`instinct-limit-off-master-vs-4eb2066`: with the limit off the pre-start is pixel-identical to master 4e63e93 on the three
Instinct watches (2 periods), and to e3c0da8 on instincte45mm with the clock shown (2 periods and count-up; the clock over the
goalie line in count-up is master's own drawing). `identity-pre-start-*`: with the limit at 2, pre-start pixel-identical to e3c0da8
on fenix7pro (English, French, 2 periods), fr965, venusq2 and fenix7s (runs started together, 6/6).
`owner-sheet`: French walk replayed on 4eb2066 (trace in `logs/`), with the limit screen captured on e3c0da8.

`after-master-4e63e93/full-time-screen-65fb50d/`: "End-of-match summary" branch (not a PR yet) at 65fb50d, third rendering, after
the fix for the Instinct bezel and the period rows. Same method and patches (regenerated by the branch) as for 04dec5d. All 71
targets compile; warnings identical to master 4e63e93 target by target. No error in any app log; self-test 30 OK, 0 FAIL.
One deviation from the branch's own expectation: on fenix7pro the second match of an activity draws its time line
("Match 2 · 00:09") in the smaller font, 2 px lower (12 px high at y 90-101 instead of 18 px at y 91-108); the question and the
score keep their place and fonts (`s1-s3-s13-fenix7pro`).
Conforming: fenix7pro in French, question y 23-44, score y 54-83, time line y 91-108, period rows y 119-137 and 144-162 on the
full match, during the break, with a single period, at 12-10 with 1:02:13 played and in the dark theme; 8-9 px from the save
icon and from the back arrow, 5.5 px from the round edge. venusq2 draws both period rows again, 11 px from the icon and 25 px
from the arrow; fr965 12 px and 37 px. Instinct (`s10-s11-s12-instinct`, `logs/instinct-hidden-zone-distances.txt`): on
instincte45mm and instinct3solar45mm the whole summary is below the sub-screen, 28 px from the zone its bezel hides and 11 px
from the back arrow; on instincte40mm it stays beside the sub-screen, whole, 7 px from that zone. `s5`/`s6`: unpatched head
against master 4e63e93, 5/5 and 11/11 pixel-identical. `s13`: a goal inside its undo window shows in white and is not undoable
after the pause. Team colors (`s4`): marks under the score, which then uses the next smaller font.
Real Always-On on fr965 with Save? shown: head 1.59 %, master 2.21 %, pause menu 5.45 % on both.
`owner-*`: before / after sheet and "what to test" sheet in French for the owner build (head with a 4 min match by default),
which starts with "Durée du match 4 min" and "Période 1/2 : 02:00".
