# Changelog

## [Unreleased]

### Added
- **Optional time-of-day clock** — enable **Show time of day** in app settings to see the watch's local time before kickoff, during the match, and while paused. Disabled by default; respects the watch's 12/24-hour setting.
- **Final score in Garmin Connect** — saving a match now records the left and right team scores in the activity, where they appear in the activity summary on Garmin Connect. Score undo and Score Adjust Mode corrections are included; discarded activities record nothing. The app now requests the FIT contributor permission.
- **Optional temporary exclusions** — enable **Temporary exclusions** in app settings to time sin-bin exclusions: hold UP (Score Adjust Mode), press START, then UP (left team) or DOWN (right team). Duration is configurable (1–20 min, default 2), up to 2 exclusions per team run at once, each countdown is shown under the team's score, and three long buzzes mark the end of each one. Disabled by default.
- **Several matches in one activity** — **Matches** in the pause menu lists the scores of the matches played in the activity and starts a new match after a confirmation: the score goes back to 0 – 0, the game time and the goalie timer restart, and the recording continues. Each match is saved as its own lap, with its left and right team score in the Garmin Connect laps; the activity summary adds up the goals of all matches. An activity with a single match keeps a single lap and the same summary score as before.
- **Goalie early warning** — choose **15 s**, **30 s**, **1 min** or **2 min** under **Goalie early warning** in app settings to get one short double vibration before the goalie timer runs out, distinct from the overtime pulse. Off by default.
- **Dark match screen** — set **Match screen theme** to **Dark** in app settings for a black background with light text during the match. **Light** stays the default and looks exactly as before; the time-of-day clock follows the chosen theme.
- **More supported watches** — fēnix 9, fēnix 9 Pro and fēnix 9 Pro Solar, Enduro 4, Forerunner 70, 170 and 170 Music, D2 Mach 2 Pro, Approach S72, MARQ (Gen 3) and MARQ Aviator (Gen 2).
- **Goal timeline** — every goal is stamped with the game time and the scoring side. Open **Goals** from the pause menu to review the goals by minute (13'), with the running score after each goal. Undone goals and goals removed in Score Adjust Mode disappear from it.
- **Goalie timer reset on conceded goal** — set **Reset goalie timer when my team concedes** in app settings to say which score is your team's; the goalie countdown then restarts by itself each time the other side scores. Undoing that goal within the 3-second window brings the previous countdown back. Off by default.
- **Always-on screen on AMOLED watches** — when an AMOLED watch (Forerunner 965/265/165, epix, Venu, fēnix 8 AMOLED, …) dims the screen into its low-power always-on mode, the pre-start and match screens switch to a reduced black layout (score, running exclusion countdowns, game time, goalie timer, optional clock) whatever the match screen theme, that stays under Garmin's 10% luminance limit and shifts a few pixels every minute against burn-in. Watches with a MIP screen are unchanged.
- **Team colors** — choose a **Left team color** and a **Right team color** in app settings (**None** by default, ten colors) to color each team's half of the score area on the match screen, in both themes. The score stays black or white for contrast, and a score in the undo window, Score Adjust Mode or the exclusion picker keeps its usual gray or orange. With **None** the screen looks exactly as before. Not available on monochrome Instinct watches.
- **Optional warm-up phase** — answer **Yes** to the new **Warm-up?** question at the end of the setup on the watch: START then begins recording (GPS, heart rate) without starting the match, and a short press on **BACK** kicks off. The warm-up is saved as its own lap, so the match lap in Garmin Connect only covers the match. **No** is preselected; with it, START kicks off directly as before.
- **Match timer** — a new setup question before the goalie timer lets you count the match down instead of up: pick the total duration (default 90 min, up to 120, 5-minute steps above 10), whether to play two halves, and the half-time break (in proportion to the match, 15 min for 90). A warning a few minutes before each half ends and vibration alerts at half-time and full time follow; the warning and the default duration are in app settings. Temporary exclusions and the goalie timer stop during the break and after full time, goal minutes count play time only, and a new match in the same activity starts the timer again. Off by default, which keeps the count-up game time.
- **One lap per half** — with the match timer's half-time, the activity is split into laps at every whistle: first half, break, second half, and the time after full time until you save or start a new match. Garmin Connect then shows the time, distance and heart rate of each half on its own, and each lap carries the match score at its end. Nothing changes on the watch screen; without half-time the match stays a single lap.

### Changed
- **Holding BACK no longer opens the goalie timer settings** — on some watches (fēnix 7 Pro) the watch itself uses a BACK hold to show its glances, so Urban Football no longer uses a long BACK press at all: a BACK hold that reaches the app does nothing, during the match and the warm-up. The goalie timer settings are reached from the pause menu (**Settings** → **Goalie**).

### Fixed
- **Goalie timer stays still while paused right after half-time** — with the match timer, pausing the activity within a second after the half-time break ended could leave the goalie countdown running during the pause, so the second half resumed with less goalie time than shown before the pause. The match timer now catches up before the recording pauses.
- **BACK no longer resets the goalie timer by mistake** — leaving Score Adjust Mode with BACK, and coming back to the match from the goalie timer settings or the pause menu with BACK, could also restart the goalie countdown. Only a short BACK press on the match screen itself resets it now.
- **Score Adjust Mode stays open on Venu 2-style watches** — on two-button watches where holding the bottom button opens Score Adjust Mode, releasing that same button no longer closes it straight away.

## [1.0.2] - 2026-04-06

### Added
- **Disable Touchscreen setting** — new option to turn off tap-to-score during gameplay, preventing accidental score changes from wrist contact.
- **Multi-language support** — store listing and in-app strings now available in 36 languages (Arabic, Bulgarian, Czech, Danish, Dutch, Estonian, Finnish, French, German, Greek, Hebrew, Croatian, Hungarian, Indonesian, Italian, Japanese, Korean, Latvian, Lithuanian, Norwegian, Polish, Portuguese, Romanian, Russian, Slovak, Slovenian, Spanish, Swedish, Thai, Turkish, Ukrainian, Vietnamese, Chinese Simplified, Chinese Traditional, Malay, and English).
- **Usage guide** — detailed instructions covering app setup, scoring, goalie timer, score undo, and score adjust mode.
- **Button control cheat sheets** — quick-reference sheets for watch controls in multiple languages.

### Improved
- **Responsive layout** — game time and goalie timer positioning now adapts to different screen heights for better readability on all supported devices.
