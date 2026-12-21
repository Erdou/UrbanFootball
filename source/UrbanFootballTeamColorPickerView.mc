import Toybox.Lang;
using Toybox.Application;
using Toybox.System;
using Toybox.WatchUi;

// Color list for the team on one side, opened from the "Colors" screen. It opens on the team's
// current color; UP/DOWN (or a swipe) move through the eleven choices, in a loop. Nothing is stored
// until the choice is confirmed: BACK leaves the color as it was.
(:colorDisplay)
class UrbanFootballTeamColorPickerView extends WatchUi.View {

    var _renderer;
    var _palette;
    var _lowPowerRenderer;
    var _isLeftSide;
    var _title = null;
    var _colorNames as Array<String> = [] as Array<String>;
    var _focusId = TEAM_COLOR_NONE;
    var _burnInProtected = false;
    // Rows of the last draw, for taps: [colorId, top, bottom, ...].
    var _drawnRows as Array<Number> = [] as Array<Number>;

    function initialize(isLeftSide, currentColorId) {
        View.initialize();
        _isLeftSide = isLeftSide;
        _focusId = currentColorId;
        _renderer = new UrbanFootballSettingsRenderer();
        _palette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        _lowPowerRenderer = new UrbanFootballLowPowerRenderer();
        var app = Application.getApp() as UrbanFootballApp;
        _title = app.getSideLabel(WatchUi.loadResource(isLeftSide ? Rez.Strings.teamColorsLeft : Rez.Strings.teamColorsRight), isLeftSide).toUpper();
        _colorNames = UrbanFootballSettingsRenderer.loadColorNames();

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            _burnInProtected = deviceSettings.requiresBurnInProtection;
        }
    }

    function isLeftSide() {
        return _isLeftSide;
    }

    function getFocusColor() {
        return _focusId;
    }

    // Moves to the next (1) or previous (-1) color; the list loops.
    function moveFocus(step) as Void {
        _focusId = (_focusId + step + TEAM_COLOR_COUNT) % TEAM_COLOR_COUNT;
        WatchUi.requestUpdate();
    }

    // Color of the drawn row under y (or the nearest one within half a row), or null when the tap is
    // away from the list (on the title, for example) or before the first draw.
    function getColorAt(y) {
        var closestId = null;
        var closestDistance = 9999;
        for (var i = 0; i + 2 < _drawnRows.size(); i += 3) {
            var top = _drawnRows[i + 1];
            var bottom = _drawnRows[i + 2];
            var distance = 0;
            if (y < top) {
                distance = top - y;
            } else if (y > bottom) {
                distance = y - bottom;
            }
            if (distance < closestDistance && distance <= (bottom - top) / 2) {
                closestDistance = distance;
                closestId = _drawnRows[i];
            }
        }
        return closestId;
    }

    // True only while an AMOLED watch shows the app in its low-power (always-on) mode.
    function isLowPowerDisplay() {
        if (!_burnInProtected || !(System has :getDisplayMode)) {
            return false;
        }
        return System.getDisplayMode() == System.DISPLAY_MODE_LOW_POWER;
    }

    function onUpdate(dc) {
        var lowPower = isLowPowerDisplay();
        var shiftX = 0;
        var shiftY = 0;
        if (lowPower) {
            var minute = System.getClockTime().min;
            shiftX = _lowPowerRenderer.getShiftX(minute);
            shiftY = _lowPowerRenderer.getShiftY(minute);
        }

        _drawnRows = _renderer.drawPickerScreen(
            dc,
            dc.getWidth(),
            dc.getHeight(),
            _palette,
            _title,
            _colorNames,
            _focusId,
            lowPower,
            shiftX,
            shiftY
        );
    }
}
