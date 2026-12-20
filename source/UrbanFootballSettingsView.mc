import Toybox.Lang;
using Toybox.Application;
using Toybox.System;
using Toybox.WatchUi;

// Settings menu opened from the pause menu's last row: team colors, goalie timer and goal limit, each
// with its current value. Values are read from the app on each draw.
(:colorDisplay)
class UrbanFootballSettingsView extends WatchUi.View {

    // Rows, top to bottom.
    const ROW_COLORS = 0;
    const ROW_GOALIE = 1;
    const ROW_GOAL_LIMIT = 2;
    const ROW_COUNT = 3;

    var _renderer;
    var _palette;
    var _lowPowerRenderer;
    var _title = null;
    var _labels as Array<String> = [] as Array<String>;
    var _goalieOffText = null;
    var _goalieMinutesSuffix = null;
    var _selectedIndex = ROW_COLORS;
    var _burnInProtected = false;
    // Rows of the last draw, for taps: [firstRowTop, rowSpacing, rowHeight].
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
            WatchUi.loadResource(Rez.Strings.goalLimitTitle)
        ] as Array<String>;
        _goalieOffText = WatchUi.loadResource(Rez.Strings.goalieModeNo);
        // Same text as the goalie duration screen: the number, then " min".
        _goalieMinutesSuffix = WatchUi.loadResource(Rez.Strings.goalieDurationValueSuffix);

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

    // UP moves up (step -1), DOWN moves down (step 1); the list loops.
    function moveSelection(step) as Void {
        _selectedIndex = (_selectedIndex + step + ROW_COUNT) % ROW_COUNT;
        WatchUi.requestUpdate();
    }

    // Selects the row nearest to y (row centres of the last draw).
    function selectFromTap(y) as Void {
        if (_rowLayout == null) {
            return;
        }
        var layout = _rowLayout as Array<Number>;
        var bestRow = ROW_COLORS;
        var bestDistance = null;
        for (var row = 0; row < ROW_COUNT; row += 1) {
            var distance = y - (layout[0] + (row * layout[1]) + (layout[2] / 2));
            if (distance < 0) {
                distance = -distance;
            }
            if (bestDistance == null || distance < bestDistance) {
                bestDistance = distance;
                bestRow = row;
            }
        }
        _selectedIndex = bestRow;
        WatchUi.requestUpdate();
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
            [null, goalieValue, goalLimitValue] as Array<String or Null>,
            _selectedIndex,
            lowPower,
            shiftX,
            shiftY
        );
    }
}
