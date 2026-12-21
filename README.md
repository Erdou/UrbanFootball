# Urban Football - Connect IQ Watch App

![Garmin Connect IQ](https://img.shields.io/badge/Garmin_ConnectIQ-3.4%2B-0A64A4?style=for-the-badge&logo=garmin&logoColor=white)
![Monkey C](https://img.shields.io/badge/Monkey_C-Watch_App-FF8C00?style=for-the-badge)
![Garmin Wearables](https://img.shields.io/badge/Platform-Garmin_Wearables-2E7D32?style=for-the-badge)
![Simulator](https://img.shields.io/badge/Tested-ConnectIQ_Simulator-0057B8?style=for-the-badge)
![Sport](https://img.shields.io/badge/Sport-Football%2FSoccer-1B5E20?style=for-the-badge)

Urban Football is a Garmin Connect IQ watch app for football sessions. It combines match tracking (score + game timer), activity recording, and a configurable goalie timer with overtime vibration alerts.

## Technical Stack
- Monkey C (Toybox APIs)
- Garmin Connect IQ SDK (`monkeybrains.jar`, optional `monkeydo`)
- Garmin wearable targets defined in `manifest.xml` (min API level `3.4.0`)

## Features
- Indoor/Outdoor mode, match timer and goalie timer selection before session start; `BACK` on the pre-start screen goes back through these questions, answers preselected, to change one before starting
- GPS mode toggle based on selected environment
- Live score tracking for both teams
- Game timer display tied to recording state
- Optional match timer, chosen at setup: total match duration counting down, optional half-time with a break, a warning before each half ends and vibration alerts at half-time and full time (off by default; the game time then counts up as before). With half-time, each half, the break and the time after full time are their own laps in Garmin Connect, for heart rate and distance per half
- Clock stoppage with the match timer: hold START during a half to stop the match clock while the activity keeps recording (exclusions and goalie timer stop too), hold it again to restart
- Goalie timer: enable/disable, custom duration (1-99 min), quick reset; can be changed during the match from the pause menu (**Settings**)
- Overtime pulse vibration alerts when goalie time is exceeded
- Optional goalie early warning: one short double vibration 15 s to 2 min before goalie time runs out (off by default)
- Optional goalie timer reset when your team concedes (app setting, off by default; undoing the goal restores the timer)
- Pre-start screen and start transition overlay
- Optional time-of-day clock on the pre-start, live match, and pause screens (off by default; follows the watch's 12/24-hour format)
- Final score saved with the activity (FIT developer fields shown in the Garmin Connect activity summary)
- Optional temporary exclusions (off by default): timed sin-bin countdowns per team, up to 2 per team, with an end-of-exclusion vibration
- Optional foul counter (off by default, on the watch from **Settings** → **Fouls** in the pause menu or in the settings): each team's accumulated fouls per period, shown as lamps beside its score, with a vibration and red lamps when the foul limit (5 by default) is reached; saved per lap and per activity in Garmin Connect
- Several matches in one activity: **Matches** in the pause menu lists the scores of the session's matches and starts a new match (score back to 0 – 0, game time and goalie timer restarted, recording kept); each match is its own lap with its score in Garmin Connect
- Light or dark theme for the live match screen (light by default)
- Optional large-timer layout: the game time large in the middle of the match screen and the score smaller, on the watch from **Settings** → **Layout** in the pause menu or with the **Match screen layout** setting (large score by default, unchanged)
- Goal timeline: every goal is stamped with the game time (undo and score corrections included) and listed by minute, with the running score, from the pause menu (**Goals**)
- End-of-match summary on the **Save?** confirmation (and on **New match?** for the match it closes): score, time played and, with a two-half match timer, the goals of each half; same buttons, no extra press
- AMOLED always-on support: when an AMOLED watch dims the screen into its low-power mode, the match screen switches to a reduced black layout that stays within Garmin's burn-in limits (MIP watches are unaffected)
- Optional team colors: each team's half of the score area takes the color chosen for it, on the watch from **Settings** → **Colors** in the pause menu or in the settings (none by default, remembered between sessions; color watches only)
- Undo for 3 seconds, by repeating the same press: a goal, an exclusion started by mistake, or a goalie timer reset (shown in gray meanwhile)
- Optional goal limit ("first to N goals", off by default), set on the watch (pause menu → Settings → Goal limit) or in the app settings: the match ends as soon as a team reaches N goals (1–20), or at full time with the match timer, whichever comes first; the goal still in its 3-second undo window does not count yet, and a correction that leaves both teams under N puts the match back on
- Optional winner-stays mode for 3 to 6 teams (off by default, color watches): set on the watch (pause menu → Settings → Winner stays) or in the app settings; at each new match the loser goes to the back of the queue and the next team comes on in its place, the match screen shows the team letters, **Matches** shows the queue and the wins, and **New match?** shows the next match (`UP` swaps the team that goes off)
- Optional warm-up phase before kick-off, chosen on the watch with the **Warm-up?** setup question (No by default): recording starts with START, `BACK` kicks off the match, and the warm-up gets its own lap in Garmin Connect

## Quick Start
1. Install prerequisites: Java, Garmin Connect IQ SDK, developer key.
2. Set SDK path:
   ```bash
   export CIQ_SDK="$HOME/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-<version>"
   ```
3. Build and run in simulator:
   ```bash
   java -jar "$CIQ_SDK/bin/monkeybrains.jar" \
     -o bin/UrbanFootball.prg -f monkey.jungle -y <path-to-dev-key> \
     -d fenix7pro_sim -w
   ```
4. Optional simulator run command:
   ```bash
   monkeydo bin/UrbanFootball.prg fenix7pro
   ```

## Changelog

See [docs/CHANGELOG.md](docs/CHANGELOG.md) for a summary of changes across releases.

## Controls

See the full [Usage Guide](docs/usage-guide.md) for detailed instructions including touchscreen tap zones, undo, and score adjust mode. A [Store Listing](docs/store-listing/en.md) is also available in [36 languages](docs/store-listing/).

- Tap left/right half: increment left/right score (after activity start)
- Same press again within 3 s of a goal, an exclusion or a goalie timer reset: undo it
- `UP` short press: +1 left score
- `UP` long press: enter Score Adjust Mode
- `DOWN` short press: +1 right score
- `START` in Score Adjust Mode (exclusions or foul counter enabled): open the referee picker, then `UP` = left team, `DOWN` = right team; with both enabled the picker opens on a foul and `START` moves on to an exclusion, then to taking a foul back
- `DOWN` in Score Adjust Mode: -1 selected score
- `START` or `ENTER`: start/stop activity recording
- `START` held about 1 s during a half (match timer on): stop / restart the match clock, recording continues
- Pause menu → `Matches`: match list; `START` there, then `START` again to confirm, starts a new match (winner stays: `UP` on the confirmation makes the other team go off; once a match is over, the pause menu opens on `Matches`)
- `ESC` short press: reset goalie timer (during the optional warm-up: kick off the match; on the pre-start screen, before START: back to the setup questions to change an answer)
- `ESC` long press: nothing (some watches use a BACK hold themselves); goalie timer settings are in the pause menu (Settings → Goalie timer)
- Pause menu → **Goals**: goal timeline (`UP`/`DOWN` or swipe to scroll, `BACK` to return)
- Pause menu → **Settings** → **Colors**: `UP`/`DOWN` choose the left or right team, `START` opens its colors, `UP`/`DOWN` then `START` (or a tap) picks one, `BACK` returns without change
- Pause menu → **Settings** → **Goalie timer**: turn the goalie timer on or off and change its duration during the match or the warm-up (monochrome Instinct: **Settings** opens it directly)
- Pause menu → **Settings** → **Layout**: `UP`/`DOWN` choose **Large score** or **Large timer**, `START` keeps it (applies when you resume), `BACK` returns without change (color watches; monochrome Instinct: **Match screen layout** setting only)
- Pause menu → **Settings** → **Fouls**: turn the foul counter on or off and set its limit (1–10); color watches only (monochrome Instinct: in the app settings)

## Project Structure
- `source/`: app logic (`UrbanFootballApp`, views, delegates, renderers)
- `resources/`: strings, layouts, menus, and drawables
- `manifest.xml`: app metadata, products, permissions
- `monkey.jungle`: project manifest reference
- `bin/`, `build/`: generated artifacts

## Development Notes
- Do not edit generated outputs in `bin/` or `build/`.
- Keep naming consistent with existing files: `UrbanFootball<Feature><Role>.mc`.
- Validate behavior in Connect IQ Simulator before opening a PR.

## Contribution Workflow
- Use focused, imperative commit messages (for example, `Add pre-start transition overlay`).
- Include simulator/device and manual test notes in pull requests.
- Add screenshots when changing visuals or interaction flows.
