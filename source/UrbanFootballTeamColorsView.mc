import Toybox.Lang;
using Toybox.Application;
using Toybox.System;
using Toybox.WatchUi;

// "Colors" screen opened from the pause menu: the team on each side of the match screen with its
// color. START (or a tap) on a side opens the color list for it. Colors are read from the app on each
// draw, so a change made in Garmin Connect while the screen is open shows at once.
// With winner stays, each side also names its team ("Left · C"): the color belongs to that team.
(:colorDisplay)
class UrbanFootballTeamColorsView extends WatchUi.View {

    var _renderer;
    var _palette;
    var _lowPowerRenderer;
    var _title = null;
    var _sideLabels as Array<String> = [] as Array<String>;
    var _colorNames as Array<String> = [] as Array<String>;
    var _leftSelected = true;
    var _burnInProtected = false;
    // Side rows of the last draw, for taps: [firstRowTop, rowSpacing, rowHeight].
    var _rowLayout = null;

    function initialize(leftSelected) {
        View.initialize();
        _leftSelected = leftSelected;
        _renderer = new UrbanFootballSettingsRenderer();
        // Pause screens are always dark: swatches use the dark theme edges.
        _palette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        _lowPowerRenderer = new UrbanFootballLowPowerRenderer();
        _title = WatchUi.loadResource(Rez.Strings.teamColorsTitle).toUpper();
        _sideLabels = [
            WatchUi.loadResource(Rez.Strings.teamColorsLeft),
            WatchUi.loadResource(Rez.Strings.teamColorsRight)
        ] as Array<String>;
        _colorNames = UrbanFootballSettingsRenderer.loadColorNames();

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            _burnInProtected = deviceSettings.requiresBurnInProtection;
        }
    }

    function isLeftSelected() {
        return _leftSelected;
    }

    // Two rows: UP and DOWN both move to the other one.
    function toggleSelection() as Void {
        _leftSelected = !_leftSelected;
        WatchUi.requestUpdate();
    }

    // Selects the side row nearest to y (row centres of the last draw).
    function selectFromTap(y) as Void {
        if (_rowLayout == null) {
            return;
        }
        var layout = _rowLayout as Array<Number>;
        var leftCenter = layout[0] + (layout[2] / 2);
        var rightCenter = leftCenter + layout[1];
        var leftDistance = y - leftCenter;
        if (leftDistance < 0) {
            leftDistance = -leftDistance;
        }
        var rightDistance = y - rightCenter;
        if (rightDistance < 0) {
            rightDistance = -rightDistance;
        }
        _leftSelected = leftDistance <= rightDistance;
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
        var lowPower = isLowPowerDisplay();
        var shiftX = 0;
        var shiftY = 0;
        if (lowPower) {
            // Same burn-in shift as the match screen's always-on layout.
            var minute = System.getClockTime().min;
            shiftX = _lowPowerRenderer.getShiftX(minute);
            shiftY = _lowPowerRenderer.getShiftY(minute);
        }

        _rowLayout = _renderer.drawSidesScreen(
            dc,
            dc.getWidth(),
            dc.getHeight(),
            _palette,
            _title,
            [app.getSideLabel(_sideLabels[0], true), app.getSideLabel(_sideLabels[1], false)] as Array<String>,
            _colorNames,
            sideColors,
            _leftSelected,
            lowPower,
            shiftX,
            shiftY
        );
    }
}
