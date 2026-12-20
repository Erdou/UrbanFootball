import Toybox.Lang;
using Toybox.Application;
using Toybox.System;
using Toybox.WatchUi;

// Settings menu opened from the pause menu's last row: team colors and goalie timer, each with its
// current value. Values are read from the app on each draw.
(:colorDisplay)
class UrbanFootballSettingsView extends WatchUi.View {

    // Rows, top to bottom.
    const ROW_COLORS = 0;
    const ROW_GOALIE = 1;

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
        _selectedIndex = (selectedIndex == ROW_GOALIE) ? ROW_GOALIE : ROW_COLORS;
        _renderer = new UrbanFootballSettingsRenderer();
        _palette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        _lowPowerRenderer = new UrbanFootballLowPowerRenderer();
        _title = WatchUi.loadResource(Rez.Strings.settingsMenuTitle).toUpper();
        _labels = [
            WatchUi.loadResource(Rez.Strings.teamColorsTitle),
            WatchUi.loadResource(Rez.Strings.goalieModeTitle)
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

    // Two rows: UP and DOWN both move to the other one.
    function toggleSelection() as Void {
        _selectedIndex = (_selectedIndex == ROW_COLORS) ? ROW_GOALIE : ROW_COLORS;
        WatchUi.requestUpdate();
    }

    // Selects the row nearest to y (row centres of the last draw).
    function selectFromTap(y) as Void {
        if (_rowLayout == null) {
            return;
        }
        var layout = _rowLayout as Array<Number>;
        var firstCenter = layout[0] + (layout[2] / 2);
        var firstDistance = y - firstCenter;
        if (firstDistance < 0) {
            firstDistance = -firstDistance;
        }
        var secondDistance = y - (firstCenter + layout[1]);
        if (secondDistance < 0) {
            secondDistance = -secondDistance;
        }
        _selectedIndex = (firstDistance <= secondDistance) ? ROW_COLORS : ROW_GOALIE;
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
            goalieValue,
            _selectedIndex,
            lowPower,
            shiftX,
            shiftY
        );
    }
}
