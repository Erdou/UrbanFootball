# Urban Football - Connect IQ Watch App

![Garmin Connect IQ](https://img.shields.io/badge/Garmin_ConnectIQ-3.4%2B-0A64A4?style=for-the-badge&logo=garmin&logoColor=white)
![Monkey C](https://img.shields.io/badge/Monkey_C-Watch_App-FF8C00?style=for-the-badge)
![Garmin Wearables](https://img.shields.io/badge/Platform-Garmin_Wearables-2E7D32?style=for-the-badge)
![Simulator](https://img.shields.io/badge/Tested-ConnectIQ_Simulator-0057B8?style=for-the-badge)
![Sport](https://img.shields.io/badge/Sport-Football%2FSoccer-1B5E20?style=for-the-badge)

Urban Football is a Garmin Connect IQ watch app for football sessions. It combines match tracking (score + game timer), activity recording, and a configurable goalie timer with overtime vibration alerts.

**[Read the user guide](docs/usage-guide.md)**: how to use the app on the watch, step by step and with screenshots (quick start, match timer, goalie timer, referee tools, several matches, settings).

## Technical Stack
- Monkey C (Toybox APIs)
- Garmin Connect IQ SDK (`monkeybrains.jar`, optional `monkeydo`)
- Garmin wearable targets defined in `manifest.xml` (min API level `3.4.0`)

## Features
- Score for both teams with the buttons or by tapping each half of the screen; 3-second undo and Score Adjust Mode for corrections
- Soccer activity recording (GPS outdoor, or indoor), with the final score saved in Garmin Connect
- Goalie rotation timer with overtime vibration, optional early warning and optional reset when your team concedes
- Optional match timer: countdown with halves and a break, optional added time until you whistle, alerts, clock stoppage, a lap per half
- Optional goal limit ("first to N goals") and optional warm-up recorded as its own lap
- Optional referee tools: temporary exclusions and a foul counter
- Several matches in one activity, each with its own lap, and an optional winner-stays rotation for 3 to 6 teams
- Goal timeline and end-of-match summary on the watch
- On-watch Settings menu (pause menu): team colors, goalie timer, layout, goal limit, fouls, winner stays
- Light or dark theme, large score or large timer layout, optional time of day
- AMOLED always-on screen; 71 watches, 36 languages

Every feature, button and setting is described in the [user guide](docs/usage-guide.md).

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

The [user guide](docs/usage-guide.md) has the full [button](docs/usage-guide.md#buttons) and [touch zone](docs/usage-guide.md#touch-zones) reference. A [Store Listing](docs/store-listing/en.md) is also available in [36 languages](docs/store-listing/). On the match screen:

- `UP` / `DOWN`: +1 for the left / right team (or tap the left / right half); the same press again within 3 s undoes it
- `UP` held: Score Adjust Mode (`UP` selects a score, `DOWN` takes a goal off, `START` opens the referee picker when exclusions or fouls are on)
- `START`: start, then pause (pause menu: Resume, Save, Discard, Goals, Matches, Settings); held during a half with the match timer: stop / restart the match clock, or whistle the end of the period in added time (watches without UP/DOWN buttons: hold the lower half of the screen; the whistle on the screen can be tapped too)
- `ESC` (BACK) short press: reset the goalie timer (pre-start screen: back to the setup questions; warm-up: kick off); tap the bottom of the screen also resets it
- `ESC` and `DOWN` holds are never used: many watches keep them for themselves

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
