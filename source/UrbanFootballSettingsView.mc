import Toybox.Lang;
using Toybox.Application;
using Toybox.System;
using Toybox.WatchUi;

// Settings menu opened from the pause menu's last row: team colors, goalie timer, match screen layout,
// goal limit, foul counter and winner stays, each with its current value. Values are read from the app on each draw.
// When the rows do not all fit, the list scrolls like the pause menu's.
(:colorDisplay)
class UrbanFootballSettingsView extends WatchUi.View {

    // Rows, top to bottom.
    const ROW_COLORS = 0;
    const ROW_GOALIE = 1;
    const ROW_LAYOUT = 2;
    const ROW_GOAL_LIMIT = 3;
    const ROW_FOULS = 4;
    const ROW_WINNER_STAYS = 5;
    const ROW_COUNT = 6;

    var _renderer;
    var _palette;
    var _lowPowerRenderer;
    var _title = null;
    var _labels as Array<String> = [] as Array<String>;
    var _goalieOffText = null;
    var _goalieMinutesSuffix = null;
    // Value of the Fouls row when the counter is on: "Limit: $1$".
    var _foulLimitFormat = null;
    // Values of the Layout row: [Large score, Large timer].
    var _layoutNames as Array<String> = [] as Array<String>;
    var _selectedIndex = ROW_COLORS;
    var _burnInProtected = false;
    // Rows of the last draw, for taps: [firstRowTop, rowSpacing, rowHeight, firstShownRow,
    // shownRowCount, arrow (1 when more rows follow)].
    var _rowLayout = null;

    function initialize(selectedIndex) {
        View.initialize();
        _selectedIndex = ROW_COLORS;
        if (selectedIndex != null && selectedIndex >= 0 && selectedIndex < ROW_COUNT) {
            _selectedIndex = selectedIndex;
        }
        _renderer = new UrbanFootballSettingsRenderer();
        _palette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        _lowPowerRenderer = new UrbanFootballLowPowerRenderer();
        _title = WatchUi.loadResource(Rez.Strings.settingsMenuTitle).toUpper();
        _labels = [
            WatchUi.loadResource(Rez.Strings.teamColorsTitle),
            WatchUi.loadResource(Rez.Strings.goalieModeTitle),
            WatchUi.loadResource(Rez.Strings.matchLayoutTitle),
            WatchUi.loadResource(Rez.Strings.goalLimitTitle),
            WatchUi.loadResource(Rez.Strings.foulsSettingsLabel),
            WatchUi.loadResource(Rez.Strings.winnerStaysTitle)
        ] as Array<String>;
        _layoutNames = [
            WatchUi.loadResource(Rez.Strings.settingMatchLayoutScore),
            WatchUi.loadResource(Rez.Strings.settingMatchLayoutTimer)
        ] as Array<String>;
        _goalieOffText = WatchUi.loadResource(Rez.Strings.goalieModeNo);
        // Same text as the goalie duration screen: the number, then " min".
        _goalieMinutesSuffix = WatchUi.loadResource(Rez.Strings.goalieDurationValueSuffix);
        _foulLimitFormat = WatchUi.loadResource(Rez.Strings.foulLimitSettingsValue);

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            _burnInProtected = deviceSettings.requiresBurnInProtection;
        }
    }

    function isColorsSelected() {
        return _selectedIndex == ROW_COLORS;
    }

    function isGoalieSelected() {
        return _selectedIndex == ROW_GOALIE;
    }

    function isLayoutSelected() {
        return _selectedIndex == ROW_LAYOUT;
    }

    function isWinnerStaysSelected() {
        return _selectedIndex == ROW_WINNER_STAYS;
    }

    function isGoalLimitSelected() {
        return _selectedIndex == ROW_GOAL_LIMIT;
    }

    // UP moves up (step -1), DOWN moves down (step 1); the list loops.
    function moveSelection(step) as Void {
        _selectedIndex = (_selectedIndex + step + ROW_COUNT) % ROW_COUNT;
        WatchUi.requestUpdate();
    }

    // Selects the row shown nearest to y (row centres of the last draw). Returns false when the tap
    // landed on the "the list continues" arrow: as in the pause menu, the next row is then only
    // selected (the list scrolls), not opened unseen; and when nothing has been drawn yet.
    function selectFromTap(y) {
        if (_rowLayout == null) {
            return false;
        }
        var layout = _rowLayout as Array<Number>;
        var firstRow = layout[3];
        var slots = layout[4] + layout[5];
        var bestSlot = 0;
        var bestDistance = null;
        // With the arrow, the slot under the last row shown stands for the next row.
        for (var slot = 0; slot < slots; slot += 1) {
            var distance = y - (layout[0] + (slot * layout[1]) + (layout[2] / 2));
            if (distance < 0) {
                distance = -distance;
            }
            if (bestDistance == null || distance < bestDistance) {
                bestDistance = distance;
                bestSlot = slot;
            }
        }
        _selectedIndex = firstRow + bestSlot;
        WatchUi.requestUpdate();
        return bestSlot < layout[4];
    }

    // True only while an AMOLED watch shows the app in its low-power (always-on) mode.
    function isLowPowerDisplay() {
        if (!_burnInProtected || !(System has :getDisplayMode)) {
            return false;
        }
        return System.getDisplayMode() == System.DISPLAY_MODE_LOW_POWER;
    }

    function onUpdate(dc) {
        var app = Application.getApp() as UrbanFootballApp;
        var sideColors = [
            app.getTeamColor(app.getTeamOnSide(true)),
            app.getTeamColor(app.getTeamOnSide(false))
        ] as Array<Number>;
        var goalieValue = _goalieOffText;
        if (app.isGoalieTimerEnabled()) {
            goalieValue = app.getGoalieTimerDurationMinutes().toString() + _goalieMinutesSuffix;
        }
        // The number alone under "Goal limit", as on its screen: no plural form needed in any language.
        var goalLimitValue = _goalieOffText;
        if (app.getGoalLimit() > 0) {
            goalLimitValue = app.getGoalLimit().toString();
        }
        var layoutValue = _layoutNames[(app.getMatchLayout() == MATCH_LAYOUT_TIMER) ? 1 : 0];
        // The limit under "Fouls" ("Limit: 5"): unlike "Goal limit", the label alone does not say it.
        var foulsValue = _goalieOffText;
        if (app.areFoulsEnabled()) {
            foulsValue = Lang.format(_foulLimitFormat, [app.getFoulLimit()]);
        }
        // The number of teams alone, or No, like the goal limit.
        var winnerStaysValue = _goalieOffText;
        if (app.getWinnerStaysTeams() > 0) {
            winnerStaysValue = app.getWinnerStaysTeams().toString();
        }
        var lowPower = isLowPowerDisplay();
        var shiftX = 0;
        var shiftY = 0;
        if (lowPower) {
            var minute = System.getClockTime().min;
            shiftX = _lowPowerRenderer.getShiftX(minute);
            shiftY = _lowPowerRenderer.getShiftY(minute);
        }

        _rowLayout = _renderer.drawSettingsScreen(
            dc,
            dc.getWidth(),
            dc.getHeight(),
            _palette,
            _title,
            _labels,
            sideColors,
            [null, goalieValue, layoutValue, goalLimitValue, foulsValue, winnerStaysValue] as Array<String or Null>,
            _selectedIndex,
            lowPower,
            shiftX,
            shiftY
        );
    }
}
