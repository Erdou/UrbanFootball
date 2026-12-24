using Toybox.Application;
using Toybox.Attention;
using Toybox.Position;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

class UrbanFootballApp extends Application.AppBase {

    const DISCARD_EXIT_DELAY_MS = 2000;
    const EXCLUSION_DEFAULT_MINUTES = 2;
    const EXCLUSION_MAX_MINUTES = 20;
    // Foul counter: fouls per team and period before the limit alert (5 in futsal).
    const FOUL_LIMIT_DEFAULT = 5;
    const FOUL_LIMIT_MAX = 10;
    // Settings of the foul counter, shared by Garmin Connect and the watch's Settings menu.
    const FOUL_COUNTER_PROPERTY = "enableFoulCounter";
    const FOUL_LIMIT_PROPERTY = "foulLimit";
    // Settings that store the color of team 0 (left at kick-off) and team 1 (right at kick-off).
    const TEAM0_COLOR_PROPERTY = "leftTeamColor";
    const TEAM1_COLOR_PROPERTY = "rightTeamColor";
    // Pause menu rows of Matches and Settings (last row).
    const PAUSE_MENU_MATCHES_INDEX = 4;
    const PAUSE_MENU_SETTINGS_INDEX = 5;
    // Rows of the Settings menu (color watches).
    const SETTINGS_ROW_COLORS = 0;
    const SETTINGS_ROW_GOALIE = 1;
    const SETTINGS_ROW_LAYOUT = 2;
    const SETTINGS_ROW_GOAL_LIMIT = 3;
    const SETTINGS_ROW_FOULS = 4;
    const SETTINGS_ROW_WINNER_STAYS = 5;
    // Values of the goalieResetOnConcede setting: which score is the wearer's team.
    const GOALIE_RESET_ON_CONCEDE_OFF = 0;
    const GOALIE_RESET_ON_CONCEDE_MY_TEAM_LEFT = 1;
    const GOALIE_RESET_ON_CONCEDE_MY_TEAM_RIGHT = 2;
    // Application.Storage key of the last confirmed answer to "Added time?" (no Garmin Connect setting).
    const ADDED_TIME_STORAGE_KEY = "matchAddedTime";

    var _gpsEnabled = false;
    var _goalieTimerEnabled = true;
    var _goalieTimerDurationMinutes = 7;
    var _mainView = null;
    var _mainDelegate = null;
    var _pauseMenuView = null;
    var _pauseMenuDelegate = null;
    var _saveConfirmView = null;
    var _saveConfirmDelegate = null;
    var _discardConfirmView = null;
    var _discardConfirmDelegate = null;
    var _newMatchConfirmView = null;
    var _newMatchConfirmDelegate = null;
    var _savedView = null;
    var _savedDelegate = null;
    var _discardedView = null;
    var _discardedDelegate = null;
    var _saveExitTimer = null;
    var _discardExitTimer = null;
    var _goalieSettingsReturnToMain = false;
    // Goalie settings opened from the pause menu (Settings): confirming or BACK returns there.
    var _goalieSettingsFromPause = false;
    var _touchscreenDisabled = false;
    var _timeOfDayVisible = true;
    var _exclusionsEnabled = false;
    var _exclusionDurationMinutes = EXCLUSION_DEFAULT_MINUTES;
    var _foulsEnabled = false;
    var _foulLimit = FOUL_LIMIT_DEFAULT;
    var _goaliePreAlertSeconds = 0;
    var _matchTheme = MATCH_THEME_LIGHT;
    var _matchLayout = MATCH_LAYOUT_SCORE;
    var _goalieResetOnConcede = GOALIE_RESET_ON_CONCEDE_OFF;
    // TEAM_COLOR_* of team 0 (left at kick-off) and team 1 (right at kick-off).
    var _team0Color = TEAM_COLOR_NONE;
    var _team1Color = TEAM_COLOR_NONE;
    // TEAM_COLOR_* of teams C to F (winner stays; color watches only, see loadExtraTeamColors).
    var _extraTeamColors as Toybox.Lang.Array<Toybox.Lang.Number> = [] as Toybox.Lang.Array<Toybox.Lang.Number>;
    // Answer to the "Warm-up?" setup question (No by default); read at the first START.
    var _warmUpEnabled = false;
    // Match timer: chosen on the watch before the goalie timer, off by default (count-up game time).
    // The duration screen starts from the Garmin Connect default and the break screen from a share of
    // the match length; the warning before a period ends comes from settings.
    var _matchTimerEnabled = false;
    var _matchDurationMinutes = null;
    var _matchHalfTimeEnabled = true;
    // Answer to "Added time?" (match timer on): a period goes on past its length until its end is
    // whistled. Unlike the other setup answers, the last confirmed one is remembered between sessions;
    // Yes until one is.
    var _matchAddedTimeEnabled = true;
    // Null while the break follows the match length; set once the user picks another value.
    var _matchBreakMinutes = null;
    var _matchDefaultMinutes = 90;
    var _matchPreAlertMinutes = 2;
    // "First to N goals": goals a team needs to end the match, 0 = off (default).
    var _goalLimit = 0;
    // Winner stays: number of teams taking turns, 0 = off (default). Always 0 on monochrome builds.
    var _winnerStaysTeams = 0;
    // "New match?" with winner stays: true when the left team goes off (UP swaps it).
    var _newMatchLeftLeaves = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        loadSettings();
        _matchAddedTimeEnabled = loadMatchAddedTimeEnabled();
    }

    function loadMatchAddedTimeEnabled() {
        try {
            var stored = Application.Storage.getValue(ADDED_TIME_STORAGE_KEY);
            if (stored instanceof Toybox.Lang.Boolean) {
                return stored;
            }
        } catch (ex) {
            // Nothing readable stored: the default answer.
        }
        return true;
    }

    function loadSettings() as Void {
        try {
            var value = Application.Properties.getValue("disableTouchscreen");
            if (value != null && value instanceof Toybox.Lang.Boolean) {
                _touchscreenDisabled = value;
            } else {
                _touchscreenDisabled = false;
            }
        } catch (ex) {
            _touchscreenDisabled = false;
        }

        try {
            var showTime = Application.Properties.getValue("timeOfDayVisible");
            _timeOfDayVisible = !(showTime instanceof Toybox.Lang.Boolean) || showTime;
        } catch (ex) {
            _timeOfDayVisible = true;
        }

        try {
            var exclusions = Application.Properties.getValue("enableExclusions");
            _exclusionsEnabled = (exclusions instanceof Toybox.Lang.Boolean) && exclusions;
        } catch (ex) {
            _exclusionsEnabled = false;
        }

        _exclusionDurationMinutes = EXCLUSION_DEFAULT_MINUTES;
        try {
            var minutes = Application.Properties.getValue("exclusionDurationMinutes");
            if (minutes instanceof Toybox.Lang.Number) {
                if (minutes < 1) {
                    _exclusionDurationMinutes = 1;
                } else if (minutes > EXCLUSION_MAX_MINUTES) {
                    _exclusionDurationMinutes = EXCLUSION_MAX_MINUTES;
                } else {
                    _exclusionDurationMinutes = minutes;
                }
            }
        } catch (ex) {
            _exclusionDurationMinutes = EXCLUSION_DEFAULT_MINUTES;
        }

        try {
            var fouls = Application.Properties.getValue(FOUL_COUNTER_PROPERTY);
            _foulsEnabled = (fouls instanceof Toybox.Lang.Boolean) && fouls;
        } catch (ex) {
            _foulsEnabled = false;
        }
        _foulLimit = readNumberSetting(FOUL_LIMIT_PROPERTY, FOUL_LIMIT_DEFAULT, 1, FOUL_LIMIT_MAX);

        try {
            var preAlert = Application.Properties.getValue("goaliePreAlertSeconds");
            _goaliePreAlertSeconds = ((preAlert instanceof Toybox.Lang.Number) && preAlert > 0) ? preAlert : 0;
        } catch (ex) {
            _goaliePreAlertSeconds = 0;
        }

        try {
            var theme = Application.Properties.getValue("matchTheme");
            _matchTheme = (theme == MATCH_THEME_DARK) ? MATCH_THEME_DARK : MATCH_THEME_LIGHT;
        } catch (ex) {
            _matchTheme = MATCH_THEME_LIGHT;
        }

        try {
            var layout = Application.Properties.getValue("matchLayout");
            _matchLayout = (layout == MATCH_LAYOUT_TIMER) ? MATCH_LAYOUT_TIMER : MATCH_LAYOUT_SCORE;
        } catch (ex) {
            _matchLayout = MATCH_LAYOUT_SCORE;
        }

        try {
            var resetOnConcede = Application.Properties.getValue("goalieResetOnConcede");
            if ((resetOnConcede instanceof Toybox.Lang.Number)
                && resetOnConcede >= GOALIE_RESET_ON_CONCEDE_OFF
                && resetOnConcede <= GOALIE_RESET_ON_CONCEDE_MY_TEAM_RIGHT) {
                _goalieResetOnConcede = resetOnConcede;
            } else {
                _goalieResetOnConcede = GOALIE_RESET_ON_CONCEDE_OFF;
            }
        } catch (ex) {
            _goalieResetOnConcede = GOALIE_RESET_ON_CONCEDE_OFF;
        }

        _team0Color = loadTeamColor(TEAM0_COLOR_PROPERTY);
        _team1Color = loadTeamColor(TEAM1_COLOR_PROPERTY);
        loadExtraTeamColors();
        _winnerStaysTeams = loadWinnerStaysTeams();

        _matchDefaultMinutes = readNumberSetting("matchLengthMinutes", 90, 1, 120);
        _matchPreAlertMinutes = readNumberSetting("matchPreAlertMinutes", 2, 0, 10);
        _goalLimit = readNumberSetting("goalLimit", 0, 0, UrbanFootballGoalLimit.MAX_GOALS);
    }

    // Monochrome watches ignore the setting: they cannot show the colors.
    function loadTeamColor(propertyKey) {
        if (!UrbanFootballMatchPalette.supportsTeamColors()) {
            return TEAM_COLOR_NONE;
        }
        try {
            var colorId = Application.Properties.getValue(propertyKey);
            if ((colorId instanceof Toybox.Lang.Number) && colorId > TEAM_COLOR_NONE && colorId < TEAM_COLOR_COUNT) {
                return colorId;
            }
        } catch (ex) {
            // Missing or unreadable setting: no team color.
        }
        return TEAM_COLOR_NONE;
    }

    // 0 (off) or 3 to 6 teams; anything else turns the mode off.
    (:colorDisplay)
    function loadWinnerStaysTeams() {
        var teams = readNumberSetting("winnerStaysTeams", 0, 0, UrbanFootballWinnerStays.MAX_TEAMS);
        return (teams < UrbanFootballWinnerStays.MIN_TEAMS) ? 0 : teams;
    }

    // Monochrome watches leave the mode out and ignore the setting.
    (:monochromeDisplay)
    function loadWinnerStaysTeams() {
        return 0;
    }

    // Settings that store the colors of teams C to F (winner stays; A and B use the two above).
    (:colorDisplay)
    function getExtraTeamColorProperties() as Toybox.Lang.Array<Toybox.Lang.String> {
        return ["teamCColor", "teamDColor", "teamEColor", "teamFColor"] as Toybox.Lang.Array<Toybox.Lang.String>;
    }

    (:colorDisplay)
    function loadExtraTeamColors() as Void {
        var keys = getExtraTeamColorProperties();
        _extraTeamColors = [] as Toybox.Lang.Array<Toybox.Lang.Number>;
        for (var i = 0; i < keys.size(); i += 1) {
            _extraTeamColors.add(loadTeamColor(keys[i]));
        }
    }

    // Monochrome watches have no team colors.
    (:monochromeDisplay)
    function loadExtraTeamColors() as Void {
    }

    function readNumberSetting(key, defaultValue, minValue, maxValue) {
        try {
            var value = Application.Properties.getValue(key);
            if (value instanceof Toybox.Lang.Number || value instanceof Toybox.Lang.Long || value instanceof Toybox.Lang.Float || value instanceof Toybox.Lang.Double) {
                var number = value.toNumber();
                if (number < minValue) {
                    return minValue;
                }
                if (number > maxValue) {
                    return maxValue;
                }
                return number;
            }
        } catch (ex) {
            // Fall back to the default when the property is missing or has another type.
        }
        return defaultValue;
    }

    function onSettingsChanged() as Void {
        loadSettings();
        applyMatchTimerSettings();
        applyGoalLimit();
        applyWinnerStays();
        if (!_exclusionsEnabled && _mainView != null) {
            // Turning the feature off mid-match drops running exclusions and their alerts.
            _mainView.clearExclusions();
        }
        if (!_foulsEnabled && _mainView != null) {
            // The counts are kept (turning the feature back on shows them again); the picker and
            // the undo of the latest foul end.
            _mainView.onFoulCounterDisabled();
        }
        WatchUi.requestUpdate();
    }

    function areExclusionsEnabled() {
        return _exclusionsEnabled;
    }

    function areFoulsEnabled() {
        return _foulsEnabled;
    }

    // Fouls per team and period that trigger the limit alert.
    function getFoulLimit() {
        return _foulLimit;
    }

    function getExclusionDurationMs() {
        return _exclusionDurationMinutes * 60000;
    }

    // AMOLED watches only (API 5.0.0): redraw at once when the screen enters or
    // leaves its low-power always-on mode, so the match view swaps layouts immediately.
    function onDisplayModeChanged() as Void {
        WatchUi.requestUpdate();
    }

    // The view ignores a new format once the match has kicked off.
    function applyMatchTimerSettings() as Void {
        if (_mainView == null) {
            return;
        }

        var periodCount = 0;
        var breakMinutes = 0;
        if (_matchTimerEnabled) {
            periodCount = 1;
            if (_matchHalfTimeEnabled) {
                periodCount = 2;
                breakMinutes = getMatchBreakMinutes();
            }
        }
        _mainView.configureMatchTimer(periodCount, getMatchDurationMinutes(), breakMinutes, _matchPreAlertMinutes, _matchTimerEnabled && _matchAddedTimeEnabled && canUseMatchAddedTime());
    }

    // Unlike the match format, the goal limit applies to the match being played at once.
    function applyGoalLimit() as Void {
        if (_mainView != null) {
            _mainView.configureGoalLimit(_goalLimit);
        }
    }

    function getGoalLimit() {
        return _goalLimit;
    }

    // Like the goal limit, winner stays applies to the activity at once (see configureWinnerStays).
    (:colorDisplay)
    function applyWinnerStays() as Void {
        if (_mainView != null) {
            _mainView.configureWinnerStays(_winnerStaysTeams);
        }
    }

    (:monochromeDisplay)
    function applyWinnerStays() as Void {
    }

    function getWinnerStaysTeams() {
        return _winnerStaysTeams;
    }

    // Winner stays screen (No, 3 to 6 teams), opened from the Settings menu of the pause menu (color
    // watches only: monochrome builds leave the mode out).
    (:colorDisplay)
    function openWinnerStaysView() as Void {
        var view = new UrbanFootballWinnerStaysView(_winnerStaysTeams);
        var delegate = new UrbanFootballWinnerStaysDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // After a confirmation or BACK on the winner stays screen: back to its row of the Settings menu.
    (:colorDisplay)
    function returnFromWinnerStaysView() as Void {
        openSettingsView(SETTINGS_ROW_WINNER_STAYS);
    }

    // Number of teams chosen on the watch (0 = off): applied at once and written to the same setting as
    // Garmin Connect, so it is kept for the next sessions.
    (:colorDisplay)
    function setWinnerStaysTeams(teams) as Void {
        if (!(teams instanceof Toybox.Lang.Number) || teams < UrbanFootballWinnerStays.MIN_TEAMS) {
            teams = 0;
        } else if (teams > UrbanFootballWinnerStays.MAX_TEAMS) {
            teams = UrbanFootballWinnerStays.MAX_TEAMS;
        }
        _winnerStaysTeams = teams;
        try {
            Application.Properties.setValue("winnerStaysTeams", teams);
        } catch (ex) {
            // The mode still applies to this session if the setting cannot be stored.
        }
        applyWinnerStays();
    }

    // Goal limit chosen on the watch: applied to the match being played at once and written to the
    // same setting as Garmin Connect, so it is kept for the next sessions.
    function setGoalLimit(goals) as Void {
        if (!(goals instanceof Toybox.Lang.Number) || goals < 0) {
            goals = 0;
        } else if (goals > UrbanFootballGoalLimit.MAX_GOALS) {
            goals = UrbanFootballGoalLimit.MAX_GOALS;
        }
        _goalLimit = goals;
        try {
            Application.Properties.setValue("goalLimit", goals);
        } catch (ex) {
            // The limit still applies to this session if the setting cannot be stored.
        }
        applyGoalLimit();
    }

    // Goal limit screen (No, 1 to 20), opened from the Settings menu of the pause menu (color watches;
    // monochrome watches, whose Settings row opens the goalie timer directly, use Garmin Connect).
    (:colorDisplay)
    function openGoalLimitView() as Void {
        var view = new UrbanFootballGoalLimitView(_goalLimit);
        var delegate = new UrbanFootballGoalLimitDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // After a confirmation or BACK on the goal limit screen: back to its row of the Settings menu.
    (:colorDisplay)
    function returnFromGoalLimitView() as Void {
        openSettingsView(SETTINGS_ROW_GOAL_LIMIT);
    }

    // Settings → Fouls (color watches; monochrome watches, whose Settings row opens the goalie timer
    // directly, use Garmin Connect): the foul counter's Yes / No screen, then its limit (Yes only).
    // Opens on the current choice, or on Yes when coming back from the limit screen.
    (:colorDisplay)
    function openFoulModeView(yesSelected) as Void {
        var view = new UrbanFootballFoulModeView((yesSelected == true) || _foulsEnabled);
        var delegate = new UrbanFootballFoulModeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    (:colorDisplay)
    function openFoulLimitView() as Void {
        var view = new UrbanFootballFoulLimitView(_foulLimit, FOUL_LIMIT_MAX);
        var delegate = new UrbanFootballFoulLimitDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // BACK from the Yes / No screen: nothing changes.
    (:colorDisplay)
    function returnToSettingsFromFouls() as Void {
        openSettingsView(SETTINGS_ROW_FOULS);
    }

    // Foul counter set on the watch: applied at once and written to the same settings as Garmin
    // Connect, so it is kept for the next sessions. The limit is left as it was when the counter is
    // turned off (limit null). Turning it off has the same effect as in Garmin Connect (counts kept).
    // Turned on during a recording, it counts fouls on the screen at once, but that activity has no
    // foul field: FIT fields are created with the recording.
    (:colorDisplay)
    function setFoulCounterFromWatch(enabled, limit) as Void {
        _foulsEnabled = enabled;
        if (limit instanceof Toybox.Lang.Number) {
            _foulLimit = (limit < 1) ? 1 : ((limit > FOUL_LIMIT_MAX) ? FOUL_LIMIT_MAX : limit);
        }
        try {
            Application.Properties.setValue(FOUL_COUNTER_PROPERTY, _foulsEnabled);
            Application.Properties.setValue(FOUL_LIMIT_PROPERTY, _foulLimit);
        } catch (ex) {
            // The choice still applies to this session if the settings cannot be stored.
        }
        if (!_foulsEnabled && _mainView != null) {
            _mainView.onFoulCounterDisabled();
        }
        returnToSettingsFromFouls();
    }


    function setMatchTimerEnabled(enabled) as Void {
        _matchTimerEnabled = enabled;
    }

    // Confirmed answer to "Added time?": used for this session's matches and remembered for the next sessions.
    function setMatchAddedTimeEnabled(enabled) as Void {
        _matchAddedTimeEnabled = enabled;
        try {
            Application.Storage.setValue(ADDED_TIME_STORAGE_KEY, enabled);
        } catch (ex) {
            // The answer still applies to this session if it cannot be stored.
        }
    }

    // False when no gesture could whistle the end of a period: two-button watches use the screen for it,
    // and "Disable touchscreen" turns it off. The periods then end on their own and the question is skipped.
    function canUseMatchAddedTime() {
        var buttons = System.getDeviceSettings().inputButtons;
        return !_touchscreenDisabled
            || (((buttons & System.BUTTON_INPUT_UP) != 0) && ((buttons & System.BUTTON_INPUT_DOWN) != 0));
    }

    function openMatchAddedTimeView() as Void {
        var view = new UrbanFootballAddedTimeView(_matchAddedTimeEnabled);
        var delegate = new UrbanFootballAddedTimeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function setMatchDurationMinutes(minutes) as Void {
        if (minutes < 1) {
            _matchDurationMinutes = 1;
        } else if (minutes > 120) {
            _matchDurationMinutes = 120;
        } else {
            _matchDurationMinutes = minutes;
        }
    }

    // Total match length; halves split it equally.
    function getMatchDurationMinutes() {
        if (_matchDurationMinutes == null) {
            return _matchDefaultMinutes;
        }
        return _matchDurationMinutes;
    }

    function setMatchHalfTimeEnabled(enabled) as Void {
        _matchHalfTimeEnabled = enabled;
    }

    // Keeping the proposed value leaves the break proportional, so a later change of match length
    // updates it; any other value is the user's choice and is kept.
    function setMatchBreakMinutes(minutes) as Void {
        if (minutes < 1) {
            minutes = 1;
        } else if (minutes > 30) {
            minutes = 30;
        }
        _matchBreakMinutes = (minutes == getProportionalBreakMinutes()) ? null : minutes;
    }

    function getMatchBreakMinutes() {
        if (_matchBreakMinutes != null) {
            return _matchBreakMinutes;
        }
        return getProportionalBreakMinutes();
    }

    // Half-time break: 15 min for a 90 min match, in proportion otherwise (match / 6, nearest minute, 1 to 30).
    function getProportionalBreakMinutes() {
        var minutes = (getMatchDurationMinutes() + 3) / 6;
        if (minutes < 1) {
            minutes = 1;
        } else if (minutes > 30) {
            minutes = 30;
        }
        return minutes;
    }

    function openMatchModeView() as Void {
        var view = new UrbanFootballMatchModeView(_matchTimerEnabled);
        var delegate = new UrbanFootballMatchModeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openMatchDurationView() as Void {
        var view = new UrbanFootballMatchDurationView(getMatchDurationMinutes());
        var delegate = new UrbanFootballMatchDurationDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openHalfTimeView() as Void {
        var view = new UrbanFootballHalfTimeView(_matchHalfTimeEnabled);
        var delegate = new UrbanFootballHalfTimeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openBreakDurationView() as Void {
        var view = new UrbanFootballBreakDurationView(getMatchBreakMinutes());
        var delegate = new UrbanFootballBreakDurationDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function isTimeOfDayVisible() {
        return _timeOfDayVisible;
    }

    function isTouchscreenDisabled() {
        return _touchscreenDisabled;
    }

    function getGoaliePreAlertSeconds() {
        return _goaliePreAlertSeconds;
    }

    function getMatchTheme() {
        return _matchTheme;
    }

    // MATCH_LAYOUT_SCORE (default) or MATCH_LAYOUT_TIMER: what the live match screen shows large.
    function getMatchLayout() {
        return _matchLayout;
    }

    // Layout chosen on the watch (Settings → Layout): applied at once and written to the same setting
    // as Garmin Connect, so it is kept for the next sessions and shown in the phone's settings.
    (:colorDisplay)
    function setMatchLayout(layout) as Void {
        _matchLayout = (layout == MATCH_LAYOUT_TIMER) ? MATCH_LAYOUT_TIMER : MATCH_LAYOUT_SCORE;
        try {
            Application.Properties.setValue("matchLayout", _matchLayout);
        } catch (ex) {
            // The layout still applies to this session if the setting cannot be stored.
        }
    }

    // Goalie rotation rule: the wearer's team changes goalie after each goal it concedes,
    // so only a goal for the other side restarts the goalie countdown.
    function doesGoalResetGoalieTimer(scorerIsLeft) {
        if (_goalieResetOnConcede == GOALIE_RESET_ON_CONCEDE_MY_TEAM_LEFT) {
            return !scorerIsLeft;
        }
        if (_goalieResetOnConcede == GOALIE_RESET_ON_CONCEDE_MY_TEAM_RIGHT) {
            return scorerIsLeft;
        }
        return false;
    }

    // TEAM_COLOR_* chosen for a team (0 = left at kick-off, 1 = right at kick-off; with winner
    // stays, 0 = A, 1 = B, 2 to 5 = C to F).
    function getTeamColor(team) {
        if (team == 0) {
            return _team0Color;
        }
        if (team == 1) {
            return _team1Color;
        }
        if (team >= 2 && team - 2 < _extraTeamColors.size()) {
            return _extraTeamColors[team - 2];
        }
        return TEAM_COLOR_NONE;
    }

    function isWarmUpEnabled() {
        return _warmUpEnabled;
    }

    function setWarmUpEnabled(enabled) as Void {
        _warmUpEnabled = enabled;
    }

    function openWarmUpModeView() as Void {
        var view = new UrbanFootballWarmUpModeView(_warmUpEnabled);
        var delegate = new UrbanFootballWarmUpModeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // BACK on the pre-start screen (before the first START): back to the last setup question, with
    // the answers given so far preselected. BACK keeps going up the questions from there, and the
    // answers confirmed on the way forward again are the ones the match uses (openMainView()).
    function returnToSetupFromPreStart() as Void {
        // Setup entry point: the goalie questions on the way back belong to the setup, never to the
        // in-activity or pause menu settings (finishGoalieSettings / handleBackFromGoalieMode).
        _goalieSettingsReturnToMain = false;
        _goalieSettingsFromPause = false;
        var view = new UrbanFootballWarmUpModeView(_warmUpEnabled);
        var delegate = new UrbanFootballWarmUpModeDelegate(self, view);
        delegate.ignoreBackPressInProgress();
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // Back to the previous setup question.
    function handleBackFromWarmUpMode() as Void {
        if (_goalieTimerEnabled) {
            openGoalieDurationView();
        } else {
            openGoalieModeView(false);
        }
    }

    // Goalie settings confirmed: the initial setup goes on to the warm-up question, while settings
    // opened from the activity (long-press BACK) return straight to it.
    function finishGoalieSettings() as Void {
        if (_goalieSettingsFromPause) {
            applyGoalieSettingsFromPause();
            return;
        }
        if (_goalieSettingsReturnToMain) {
            openMainView();
        } else {
            openWarmUpModeView();
        }
    }

    // Color chosen on the watch: applied at once and written to the same setting as Garmin Connect,
    // so it is kept for the next sessions and shown in the phone's settings.
    (:colorDisplay)
    function setTeamColor(team, colorId) as Void {
        if (!(colorId instanceof Toybox.Lang.Number) || colorId < TEAM_COLOR_NONE || colorId >= TEAM_COLOR_COUNT) {
            return;
        }
        var propertyKey = TEAM1_COLOR_PROPERTY;
        if (team == 0) {
            _team0Color = colorId;
            propertyKey = TEAM0_COLOR_PROPERTY;
        } else if (team == 1) {
            _team1Color = colorId;
        } else if (team >= 2 && team - 2 < _extraTeamColors.size()) {
            _extraTeamColors[team - 2] = colorId;
            propertyKey = getExtraTeamColorProperties()[team - 2];
        } else {
            return;
        }
        try {
            Application.Properties.setValue(propertyKey, colorId);
        } catch (ex) {
            // The color still applies to this session if the setting cannot be stored.
        }
    }

    // Team playing on a side of the match screen (see UrbanFootballActivityView.getTeamOnSide).
    (:colorDisplay)
    function getTeamOnSide(isLeft) {
        ensureMainActivityComponents();
        return _mainView.getTeamOnSide(isLeft);
    }

    // Label of a side on the Colors screens: "Left", or "Left · C" with winner stays (the team there).
    (:colorDisplay)
    function getSideLabel(label, isLeft) {
        ensureMainActivityComponents();
        if (!_mainView.isWinnerStaysOn()) {
            return label;
        }
        return label + " · " + UrbanFootballWinnerStays.getLetter(_mainView.getTeamOnSide(isLeft));
    }

    function onStop(state) {
        if (Position has :enableLocationEvents) {
            try {
                Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
            } catch (ex) {
                // Keep stop flow safe even if location state is already invalid.
            }
        }
    }

    function getInitialView() {
        _goalieSettingsReturnToMain = false;
        var selectorView = new UrbanFootballEnvironmentView(true);
        return [ selectorView, new UrbanFootballEnvironmentDelegate(self, selectorView) ];
    }

    // Back from the next question: the environment already chosen is preselected.
    function openEnvironmentView() as Void {
        _goalieSettingsReturnToMain = false;
        var selectorView = new UrbanFootballEnvironmentView(_gpsEnabled);
        var selectorDelegate = new UrbanFootballEnvironmentDelegate(self, selectorView);
        WatchUi.switchToView(selectorView, selectorDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function selectEnvironment(isOutdoor) as Void {
        _gpsEnabled = isOutdoor;
        applyGpsMode();
    }

    function isGpsEnabled() {
        return _gpsEnabled;
    }

    function setGoalieTimerEnabled(enabled) as Void {
        _goalieTimerEnabled = enabled;
    }

    function isGoalieTimerEnabled() {
        return _goalieTimerEnabled;
    }

    function setGoalieTimerDurationMinutes(minutes) as Void {
        if (minutes < 1) {
            _goalieTimerDurationMinutes = 1;
        } else if (minutes > 99) {
            _goalieTimerDurationMinutes = 99;
        } else {
            _goalieTimerDurationMinutes = minutes;
        }
    }

    function getGoalieTimerDurationMinutes() {
        return _goalieTimerDurationMinutes;
    }

    function applyGpsMode() as Void {
        if (!(Position has :enableLocationEvents)) {
            return;
        }

        try {
            if (_gpsEnabled) {
                Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPositionUpdate));
            } else {
                Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
            }
        } catch (ex) {
            // Keep the app usable even if positioning configuration fails.
        }
    }

    function onPositionUpdate(info as Position.Info) as Void {
    }

    function openGoalieModeView(showCancelOption) as Void {
        _goalieSettingsReturnToMain = (showCancelOption != null) && showCancelOption;
        _goalieSettingsFromPause = false;
        showGoalieModeView(showCancelOption);
    }

    // Pause menu → Settings → Goalie timer (monochrome watches: pause menu → Settings): the same
    // Yes / No and duration screens as the setup, without Cancel since BACK leaves them unchanged.
    function openGoalieSettingsFromPause() as Void {
        _goalieSettingsReturnToMain = false;
        _goalieSettingsFromPause = true;
        showGoalieModeView(false);
    }

    // Confirmed from the pause menu. A changed setting has the same effect as the in-activity settings,
    // which reopen the match view with configureGoalieTimer(..., reset): the countdown restarts from the
    // full duration (kept frozen until Resume), the early warning is re-armed and a goal undone afterwards
    // no longer brings the previous countdown back. During the warm-up the new duration simply applies
    // from kick-off. Confirming the values already in use leaves the countdown where it is.
    function applyGoalieSettingsFromPause() as Void {
        ensureMainActivityComponents();
        if (_goalieTimerEnabled != _mainView.goalieTimerEnabled
            || _goalieTimerDurationMinutes * 60 != _mainView.goalieTimerDurationSeconds) {
            _mainView.configureGoalieTimer(_goalieTimerEnabled, _goalieTimerDurationMinutes, true);
        }
        _goalieSettingsFromPause = false;
        returnFromPauseGoalieSettings();
    }

    function showGoalieModeView(showCancelOption) as Void {
        var view = new UrbanFootballGoalieModeView(_goalieTimerEnabled, showCancelOption);
        var delegate = new UrbanFootballGoalieModeDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openGoalieDurationView() as Void {
        var view = new UrbanFootballGoalieDurationView(_goalieTimerDurationMinutes);
        var delegate = new UrbanFootballGoalieDurationDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function handleBackFromGoalieMode() as Void {
        if (_goalieSettingsFromPause) {
            // Nothing changes: "Yes" already set the flag before the duration screen, so it goes
            // back to what the match view uses.
            ensureMainActivityComponents();
            _goalieTimerEnabled = _mainView.goalieTimerEnabled;
            _goalieSettingsFromPause = false;
            returnFromPauseGoalieSettings();
            return;
        }
        if (_goalieSettingsReturnToMain) {
            openMainViewPreservingGoalieTimer();
            return;
        }

        // Back to the previous setup question.
        if (!_matchTimerEnabled) {
            openMatchModeView();
        } else if (_matchHalfTimeEnabled) {
            openBreakDurationView();
        } else {
            openHalfTimeView();
        }
    }

    function handleBackFromGoalieDuration() as Void {
        showGoalieModeView(_goalieSettingsReturnToMain);
    }

    function openMainViewPreservingGoalieTimer() as Void {
        openMainViewInternal(true);
    }

    function openMainView() as Void {
        openMainViewInternal(false);
    }

    function openMainViewInternal(preserveGoalieTimer) as Void {
        ensureMainActivityComponents();

        var shouldResetTimer = true;
        if (preserveGoalieTimer != null && preserveGoalieTimer) {
            shouldResetTimer = false;
        }

        _mainView.configureGoalieTimer(_goalieTimerEnabled, _goalieTimerDurationMinutes, shouldResetTimer);
        applyMatchTimerSettings();
        applyGoalLimit();
        applyWinnerStays();
        WatchUi.switchToView(_mainView, _mainDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // With winner stays, a pause once the match is over (full time or goal limit), or during the added
    // time of its last period (a pause there ends it as well as the whistle), opens on Matches, where the
    // next match starts: START, START, START instead of going up the menu first.
    function openPauseMenuView() as Void {
        if (_mainView != null && _mainView.isWinnerStaysOn() && (_mainView.isMatchFinished() || _mainView.isInFinalAddedTime())) {
            openPauseMenuViewWithSelection(PAUSE_MENU_MATCHES_INDEX);
            return;
        }
        openPauseMenuViewWithSelection(null);
    }

    function openPauseMenuViewWithSelection(selectionIndex) as Void {
        if (_pauseMenuView == null || _pauseMenuDelegate == null) {
            _pauseMenuView = new UrbanFootballPauseMenuView();
            _pauseMenuDelegate = new UrbanFootballPauseMenuDelegate(self, _pauseMenuView);
        }
        if (selectionIndex == null) {
            _pauseMenuView.resetSelection();
        } else {
            _pauseMenuView.setSelectionIndex(selectionIndex);
        }

        WatchUi.switchToView(_pauseMenuView, _pauseMenuDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openDiscardConfirmView() as Void {
        if (_discardConfirmView == null || _discardConfirmDelegate == null) {
            _discardConfirmView = new UrbanFootballDiscardConfirmView();
            _discardConfirmDelegate = new UrbanFootballDiscardConfirmDelegate(self, _discardConfirmView);
        }

        WatchUi.switchToView(_discardConfirmView, _discardConfirmDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function openSaveConfirmView() as Void {
        if (_saveConfirmView == null || _saveConfirmDelegate == null) {
            _saveConfirmView = new UrbanFootballSaveConfirmView();
            _saveConfirmDelegate = new UrbanFootballSaveConfirmDelegate(self, _saveConfirmView);
        }

        // The confirmation shows the summary of the match being saved (taken now: the activity is paused).
        _saveConfirmView.setSummary(buildMatchSummary(), getSummaryTeamColors());
        WatchUi.switchToView(_saveConfirmView, _saveConfirmDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // Summary of the match being played, for the Save? and New match? confirmations; null without a match view.
    function buildMatchSummary() {
        if (_mainView == null) {
            return null;
        }
        return _mainView.buildMatchSummary();
    }

    // [left, right] team colors for the summary, or null when neither team has one or the screen is monochrome.
    function getSummaryTeamColors() {
        if (_mainView == null || !UrbanFootballMatchPalette.supportsTeamColors()) {
            return null;
        }
        return _mainView.getSideTeamColors(self);
    }

    function returnToPauseMenuFromSaveConfirm() as Void {
        openPauseMenuViewWithSelection(1);
    }

    function returnToPauseMenuFromDiscardConfirm() as Void {
        openPauseMenuViewWithSelection(2);
    }

    function openGoalTimelineView() as Void {
        ensureMainActivityComponents();
        // Fresh view each time: the list opens at the first goal.
        var view = new UrbanFootballGoalTimelineView(_mainView.goalTimeline);
        var delegate = new UrbanFootballGoalTimelineDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function returnToPauseMenuFromGoalTimeline() as Void {
        openPauseMenuViewWithSelection(3);
    }

    function openMatchListView() as Void {
        ensureMainActivityComponents();
        // Fresh view each time: the list opens on the match being played. The score cannot change
        // while the activity is paused, so the view takes a snapshot of it.
        var view = new UrbanFootballMatchListView(
            _mainView.matchHistory,
            _mainView.scoreA,
            _mainView.scoreB,
            _mainView.canStartNewMatch(),
            _mainView.getWinnerStays()
        );
        var delegate = new UrbanFootballMatchListDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function returnToPauseMenuFromMatchList() as Void {
        openPauseMenuViewWithSelection(PAUSE_MENU_MATCHES_INDEX);
    }

    // Pause menu → Settings. Color watches: a menu with Colors, Goalie timer and Goal limit, Colors selected.
    (:colorDisplay)
    function openPauseMenuSettings() as Void {
        openSettingsView(SETTINGS_ROW_COLORS);
    }

    // Monochrome watches have no team colors: Settings opens the goalie timer settings directly.
    (:monochromeDisplay)
    function openPauseMenuSettings() as Void {
        openGoalieSettingsFromPause();
    }

    // Back from the goalie timer settings opened from the pause menu, to the row that opened them.
    (:colorDisplay)
    function returnFromPauseGoalieSettings() as Void {
        openSettingsView(SETTINGS_ROW_GOALIE);
    }

    (:monochromeDisplay)
    function returnFromPauseGoalieSettings() as Void {
        openPauseMenuViewWithSelection(PAUSE_MENU_SETTINGS_INDEX);
    }

    // Fresh view each time, like the other screens of the pause menu.
    (:colorDisplay)
    function openSettingsView(selectedRow) as Void {
        var view = new UrbanFootballSettingsView(selectedRow);
        var delegate = new UrbanFootballSettingsDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function returnToPauseMenuFromSettings() as Void {
        openPauseMenuViewWithSelection(PAUSE_MENU_SETTINGS_INDEX);
    }

    // Settings → Colors: the team on each side with its color, left side selected.
    (:colorDisplay)
    function openTeamColorsView() as Void {
        openTeamColorsViewWithSelection(true);
    }

    (:colorDisplay)
    function openTeamColorsViewWithSelection(leftSelected) as Void {
        var view = new UrbanFootballTeamColorsView(leftSelected);
        var delegate = new UrbanFootballTeamColorsDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    (:colorDisplay)
    function returnToSettingsFromTeamColors() as Void {
        openSettingsView(SETTINGS_ROW_COLORS);
    }

    // Settings → Layout: Large score / Large timer, opening on the current one.
    (:colorDisplay)
    function openMatchLayoutView() as Void {
        var view = new UrbanFootballMatchLayoutView(_matchLayout == MATCH_LAYOUT_TIMER);
        var delegate = new UrbanFootballMatchLayoutDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    (:colorDisplay)
    function returnToSettingsFromMatchLayout() as Void {
        openSettingsView(SETTINGS_ROW_LAYOUT);
    }

    // Color list of the team on one side, opening on its current color.
    (:colorDisplay)
    function openTeamColorPickerView(isLeftSide) as Void {
        var view = new UrbanFootballTeamColorPickerView(isLeftSide, getTeamColor(getTeamOnSide(isLeftSide)));
        var delegate = new UrbanFootballTeamColorPickerDelegate(self, view);
        WatchUi.switchToView(view, delegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // Confirmed color: stored at once, then back to the Colors screen on the right side, so setting
    // both teams reads left then right (after the right side, the selection simply stays there).
    (:colorDisplay)
    function chooseTeamColor(isLeftSide, colorId) as Void {
        setTeamColor(getTeamOnSide(isLeftSide), colorId);
        openTeamColorsViewWithSelection(false);
    }

    (:colorDisplay)
    function returnToTeamColorsFromPicker(isLeftSide) as Void {
        openTeamColorsViewWithSelection(isLeftSide);
    }

    function openNewMatchConfirmView() as Void {
        if (_mainView == null || !_mainView.canStartNewMatch()) {
            return;
        }

        if (_newMatchConfirmView == null || _newMatchConfirmDelegate == null) {
            _newMatchConfirmView = new UrbanFootballNewMatchConfirmView();
            _newMatchConfirmDelegate = new UrbanFootballNewMatchConfirmDelegate(self, _newMatchConfirmView);
        }

        // Summary of the match this confirmation closes.
        _newMatchConfirmView.setSummary(buildMatchSummary(), getSummaryTeamColors());
        prepareNewMatchNextTeams();
        WatchUi.switchToView(_newMatchConfirmView, _newMatchConfirmDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    // Winner stays: the loser goes off (after a draw, the team on the pitch the longest); UP swaps it.
    (:colorDisplay)
    function prepareNewMatchNextTeams() as Void {
        _newMatchLeftLeaves = null;
        var winnerStays = _mainView.getWinnerStays();
        if (winnerStays != null) {
            _newMatchLeftLeaves = (winnerStays as UrbanFootballWinnerStaysModel).isLeftDefaultLeaver(_mainView.scoreA, _mainView.scoreB);
        }
        updateNewMatchNextTeams();
    }

    (:monochromeDisplay)
    function prepareNewMatchNextTeams() as Void {
        _newMatchLeftLeaves = null;
        _newMatchConfirmView.setNextTeams(null);
    }

    // "Next: A - B" on the New match? confirmation, or nothing without winner stays.
    (:colorDisplay)
    function updateNewMatchNextTeams() as Void {
        var winnerStays = _mainView.getWinnerStays();
        if (winnerStays == null || _newMatchLeftLeaves == null) {
            _newMatchConfirmView.setNextTeams(null);
            return;
        }
        var next = (winnerStays as UrbanFootballWinnerStaysModel).getNextTeams(_newMatchLeftLeaves);
        _newMatchConfirmView.setNextTeams([
            UrbanFootballWinnerStays.getLetter(next[0]),
            UrbanFootballWinnerStays.getLetter(next[1])
        ]);
    }

    // UP (or a tap on the "Next" line) on New match?: the other team goes off instead.
    (:colorDisplay)
    function swapNewMatchLeaver() as Void {
        if (_mainView == null || _newMatchLeftLeaves == null || _mainView.getWinnerStays() == null) {
            return;
        }
        _newMatchLeftLeaves = !_newMatchLeftLeaves;
        updateNewMatchNextTeams();
        WatchUi.requestUpdate();
    }

    // Never called: monochrome builds show no "Next" line.
    (:monochromeDisplay)
    function swapNewMatchLeaver() as Void {
    }

    function returnToMatchListFromNewMatchConfirm() as Void {
        openMatchListView();
    }

    // Confirmed "New match": the recording resumes, the finished match keeps its own lap, and the
    // next match starts at 0-0 with the game clock and the goalie timer restarted.
    function startNewMatchFromPauseMenu() as Void {
        if (_mainView == null || _mainDelegate == null || !_mainView.canStartNewMatch()) {
            return;
        }

        if (!_mainView.isRecording) {
            _mainView.session.start();
            _mainView.isRecording = true;
        }
        _mainView.startNewMatch(_newMatchLeftLeaves);
        _newMatchLeftLeaves = null;
        _mainDelegate.playStartFeedback();

        WatchUi.switchToView(_mainView, _mainDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function playConfirmationFeedback(tone, vibeDurationMs, vibeStrength) as Void {
        if (Attention has :playTone) {
            try {
                Attention.playTone(tone);
            } catch (ex) {
                // Keep flow safe if a given tone is unavailable on this device.
            }
        }

        if (Attention has :vibrate) {
            try {
                Attention.vibrate([new Attention.VibeProfile(vibeDurationMs, vibeStrength)]);
            } catch (ex) {
                // Keep flow safe if haptics are unavailable on this device.
            }
        }
    }

    function saveFromPauseMenu() as Void {
        if (_mainView != null && _mainView.session != null) {
            // Push the final score once more so the saved FIT session and last lap match the screen.
            _mainView.releaseLapFields();

            try {
                if (_mainView.isRecording) {
                    _mainView.session.stop();
                }
            } catch (ex) {
                // Continue with save attempt even if stop fails.
            }

            try {
                _mainView.session.save();
            } catch (ex) {
                // Keep exit flow safe even if session state is already invalid.
            }

            _mainView.clearRecordingSession();
            _mainView.clearExclusions();
            _mainView.resetMatchTimer();
        }

        if (_savedView == null || _savedDelegate == null) {
            _savedView = new UrbanFootballSavedView();
            _savedDelegate = new UrbanFootballSavedDelegate();
        }

        if (_saveExitTimer == null) {
            _saveExitTimer = new Timer.Timer();
        }

        WatchUi.switchToView(_savedView, _savedDelegate, WatchUi.SLIDE_IMMEDIATE);
        playConfirmationFeedback(Attention.TONE_SUCCESS, 22, 62);
        _saveExitTimer.start(method(:onSaveExitTimer), DISCARD_EXIT_DELAY_MS, false);
    }

    function discardFromPauseMenu() as Void {
        if (_mainView != null && _mainView.session != null) {
            try {
                if (_mainView.isRecording) {
                    _mainView.session.stop();
                }
            } catch (ex) {
                // Continue with discard attempt even if stop fails.
            }

            try {
                _mainView.session.discard();
            } catch (ex) {
                // Keep exit flow safe even if session state is already invalid.
            }

            _mainView.clearRecordingSession();
            _mainView.clearExclusions();
            _mainView.resetMatchTimer();
        }

        if (_discardedView == null || _discardedDelegate == null) {
            _discardedView = new UrbanFootballDiscardedView();
            _discardedDelegate = new UrbanFootballDiscardedDelegate();
        }

        if (_discardExitTimer == null) {
            _discardExitTimer = new Timer.Timer();
        }

        WatchUi.switchToView(_discardedView, _discardedDelegate, WatchUi.SLIDE_IMMEDIATE);
        playConfirmationFeedback(Attention.TONE_FAILURE, 22, 62);
        _discardExitTimer.start(method(:onDiscardExitTimer), DISCARD_EXIT_DELAY_MS, false);
    }

    function onSaveExitTimer() as Void {
        System.exit();
    }

    function onDiscardExitTimer() as Void {
        System.exit();
    }

    function resumeFromPauseMenu() as Void {
        if (_mainView == null || _mainDelegate == null) {
            return;
        }

        if (_mainView.session != null) {
            _mainView.session.start();
        }
        _mainView.isRecording = true;
        _mainView.resumeGoalieTimer();
        _mainView.syncExclusionClock();
        _mainView.resumeMatchTimer();
        _mainView.triggerStartAnimation();
        _mainDelegate.playStartFeedback();

        WatchUi.switchToView(_mainView, _mainDelegate, WatchUi.SLIDE_IMMEDIATE);
    }

    function ensureMainActivityComponents() as Void {
        if (_mainView == null || _mainDelegate == null) {
            // Keep one activity view instance so score/session state survives settings round-trips.
            _mainView = new UrbanFootballActivityView();
            _mainDelegate = new UrbanFootballActivityDelegate(_mainView);
        }
    }
}
