using Toybox.Graphics;
using Toybox.WatchUi;

class UrbanFootballGoalieDurationView extends WatchUi.View {

    const MIN_MINUTES = 1;
    const MAX_MINUTES = 99;
    const CONTROL_SIZE = 30;
    const CONTROL_THICKNESS = 6;
    const CONTROL_HIT_RADIUS = 26;
    const VALUE_TAP_HALF_WIDTH = 94;
    const VALUE_TAP_HALF_HEIGHT = 34;
    const CONFIRM_ICON_TAP_RADIUS = 28;
    const ACTION_INDICATOR_PEN_WIDTH = 6;
    const CONFIRM_INDICATOR_START_DEG = 40;
    const CONFIRM_INDICATOR_END_DEG = 22;
    const CONTROL_OFFSET_X = 78;
    const VALUE_CONTROL_GAP = 6;
    const CONFIRM_INDICATOR_INSET = 8;
    const CHECK_PEN_WIDTH = 4;

    var _minutes = 7;
    var _title = null;
    var _durationValueSuffix = null;

    function initialize(defaultMinutes) {
        View.initialize();

        _title = WatchUi.loadResource(Rez.Strings.goalieDurationTitle);
        _durationValueSuffix = WatchUi.loadResource(Rez.Strings.goalieDurationValueSuffix);

        if (defaultMinutes < MIN_MINUTES) {
            _minutes = MIN_MINUTES;
        } else if (defaultMinutes > MAX_MINUTES) {
            _minutes = MAX_MINUTES;
        } else {
            _minutes = defaultMinutes;
        }
    }

    function getMinutes() {
        return _minutes;
    }

    function incrementMinutes() as Void {
        if (_minutes < MAX_MINUTES) {
            _minutes += 1;
            WatchUi.requestUpdate();
        }
    }

    function decrementMinutes() as Void {
        if (_minutes > MIN_MINUTES) {
            _minutes -= 1;
            WatchUi.requestUpdate();
        }
    }

    function getControlOffsetX(width, height) {
        return UrbanFootballLayout.scaleX(CONTROL_OFFSET_X, width, height);
    }

    function getMinusCenterX(width, height) {
        return (width / 2) - getControlOffsetX(width, height);
    }

    function getPlusCenterX(width, height) {
        return (width / 2) + getControlOffsetX(width, height);
    }

    function getTitleY(height) {
        if (UrbanFootballLayout.isScaled(height)) {
            return UrbanFootballLayout.scaleY(96, height);
        }
        if (height < 280) {
            return 96;
        }
        return 104;
    }

    function getValueCenterY(height) {
        if (UrbanFootballLayout.isScaled(height)) {
            return (height / 2) + UrbanFootballLayout.scaleY(44, height);
        }
        if (height < 280) {
            return (height / 2) + 44;
        }
        return (height / 2) + 46;
    }

    function getControlCenterY(height) {
        return getValueCenterY(height);
    }

    function getConfirmIconCenterX(width, height) {
        return (width - (width / 6)) - UrbanFootballLayout.scaleX(6, width, height);
    }

    function getConfirmIconCenterY(height) {
        return (height / 5) + UrbanFootballLayout.scaleY(22, height);
    }

    function isWithin(x, y, centerX, centerY, halfWidth, halfHeight) {
        return (x >= (centerX - halfWidth) && x <= (centerX + halfWidth) && y >= (centerY - halfHeight) && y <= (centerY + halfHeight));
    }

    function isTapOnMinus(x, y, width, height) {
        var radius = UrbanFootballLayout.scaleX(CONTROL_HIT_RADIUS, width, height);
        return isWithin(x, y, getMinusCenterX(width, height), getControlCenterY(height), radius, radius);
    }

    function isTapOnPlus(x, y, width, height) {
        var radius = UrbanFootballLayout.scaleX(CONTROL_HIT_RADIUS, width, height);
        return isWithin(x, y, getPlusCenterX(width, height), getControlCenterY(height), radius, radius);
    }

    function isTapOnValue(x, y, width, height) {
        var halfWidth = UrbanFootballLayout.scaleX(VALUE_TAP_HALF_WIDTH, width, height);
        var halfHeight = UrbanFootballLayout.scaleY(VALUE_TAP_HALF_HEIGHT, height);
        return isWithin(x, y, width / 2, getValueCenterY(height), halfWidth, halfHeight);
    }

    function isTapOnConfirm(x, y, width, height) {
        var radius = UrbanFootballLayout.scaleX(CONFIRM_ICON_TAP_RADIUS, width, height);
        return isWithin(x, y, getConfirmIconCenterX(width, height), getConfirmIconCenterY(height), radius, radius);
    }

    function drawMinus(dc, centerX, centerY, size, thickness) as Void {
        var half = size / 2;
        var halfThickness = thickness / 2;
        dc.fillRectangle(centerX - half, centerY - halfThickness, size, thickness);
    }

    function drawPlus(dc, centerX, centerY, size, thickness) as Void {
        var half = size / 2;
        var halfThickness = thickness / 2;
        dc.fillRectangle(centerX - half, centerY - halfThickness, size, thickness);
        dc.fillRectangle(centerX - halfThickness, centerY - half, thickness, size);
    }

    function drawConfirmIndicatorArc(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var outerRadius = (minDimension / 2) - UrbanFootballLayout.scaleX(CONFIRM_INDICATOR_INSET, width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(ACTION_INDICATOR_PEN_WIDTH, width, height));
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, CONFIRM_INDICATOR_START_DEG, CONFIRM_INDICATOR_END_DEG);
        dc.setPenWidth(1);
    }

    function drawCheckIcon(dc, centerX, centerY, width, height) as Void {
        var s2 = UrbanFootballLayout.scaleX(2, width, height);
        var s4 = UrbanFootballLayout.scaleX(4, width, height);
        var s10 = UrbanFootballLayout.scaleX(10, width, height);
        var s12 = UrbanFootballLayout.scaleX(12, width, height);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(CHECK_PEN_WIDTH, width, height));
        dc.drawLine(centerX - s10, centerY + s2, centerX - s2, centerY + s10);
        dc.drawLine(centerX - s2, centerY + s10, centerX + s12, centerY - s4);
        dc.setPenWidth(1);
    }

    function getDurationText() {
        var valueText = _minutes.toString();
        var suffixText = " min";

        if (_durationValueSuffix != null) {
            suffixText = _durationValueSuffix;
        }

        return valueText + suffixText;
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var controlSize = UrbanFootballLayout.scaleX(CONTROL_SIZE, width, height);
        var controlThickness = UrbanFootballLayout.scaleX(CONTROL_THICKNESS, width, height);
        var minuteText = getDurationText();
        // Keep the value clear of the - and + controls on each side.
        var valueMaxWidth = 2 * (getControlOffsetX(width, height) - (controlSize / 2) - UrbanFootballLayout.scaleX(VALUE_CONTROL_GAP, width, height));
        var valueFont = UrbanFootballLayout.fitFont(dc, minuteText, Graphics.FONT_LARGE, valueMaxWidth, height);
        var valueTopY = getValueCenterY(height) - (dc.getFontHeight(valueFont) / 2);
        var controlY = getControlCenterY(height);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawConfirmIndicatorArc(dc, width, height);
        drawCheckIcon(dc, getConfirmIconCenterX(width, height), getConfirmIconCenterY(height), width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        UrbanFootballLayout.drawFittedTitle(dc, centerX, getTitleY(height), Graphics.FONT_MEDIUM, _title, width, height);

        dc.drawText(centerX, valueTopY, valueFont, minuteText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawMinus(dc, getMinusCenterX(width, height), controlY, controlSize, controlThickness);
        drawPlus(dc, getPlusCenterX(width, height), controlY, controlSize, controlThickness);
    }
}
