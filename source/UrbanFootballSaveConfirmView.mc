using Toybox.Graphics;
using Toybox.WatchUi;

class UrbanFootballSaveConfirmView extends WatchUi.View {

    const ACTION_INDICATOR_PEN_WIDTH = 6;
    const INDICATOR_GAP_DEG = 22;
    const SAVE_INDICATOR_START_DEG = 40;
    const BACK_INDICATOR_START_DEG = 223;
    const BACK_ICON_TAP_RADIUS = 30;
    const SAVE_ICON_TAP_RADIUS = 30;
    const ACTION_INDICATOR_INSET = 8;
    const TITLE_OFFSET_Y = 16;

    var _title = null;

    function initialize() {
        View.initialize();
        _title = WatchUi.loadResource(Rez.Strings.pauseSaveConfirmTitle);
    }

    function getBackIconCenterX(width) {
        return width / 4.9;
    }

    function getBackIconCenterY(height) {
        return height - (height / 3.3);
    }

    function getSaveIconCenterX(width) {
        return width - (width / 6);
    }

    function getSaveIconCenterY(height) {
        return height / 3;
    }

    function getTitleY(height) {
        return (height / 2) - UrbanFootballLayout.scaleY(TITLE_OFFSET_Y, height);
    }

    function isTapOnBackAction(x, y, width, height) {
        var centerX = getBackIconCenterX(width);
        var centerY = getBackIconCenterY(height);
        var radius = UrbanFootballLayout.scaleX(BACK_ICON_TAP_RADIUS, width, height);
        return (x >= (centerX - radius) && x <= (centerX + radius) && y >= (centerY - radius) && y <= (centerY + radius));
    }

    function isTapOnSaveAction(x, y, width, height) {
        var centerX = getSaveIconCenterX(width);
        var centerY = getSaveIconCenterY(height);
        var radius = UrbanFootballLayout.scaleX(SAVE_ICON_TAP_RADIUS, width, height);
        return (x >= (centerX - radius) && x <= (centerX + radius) && y >= (centerY - radius) && y <= (centerY + radius));
    }

    function drawSaveIcon(dc, centerX, centerY, width, height) as Void {
        var size = UrbanFootballLayout.scaleX(22, width, height);
        var half = size / 2;
        var shaftWidth = UrbanFootballLayout.scaleX(4, width, height);
        var shaftHeight = size - UrbanFootballLayout.scaleX(6, width, height);
        var trayWidth = size + UrbanFootballLayout.scaleX(6, width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(centerX - (shaftWidth / 2), centerY - half, shaftWidth, shaftHeight);
        dc.fillPolygon([
            [centerX - half, centerY + UrbanFootballLayout.scaleX(1, width, height)],
            [centerX + half, centerY + UrbanFootballLayout.scaleX(1, width, height)],
            [centerX, centerY + half]
        ]);
        dc.fillRectangle(centerX - (trayWidth / 2), centerY + half + UrbanFootballLayout.scaleX(2, width, height), trayWidth, UrbanFootballLayout.scaleX(3, width, height));
    }

    function drawBackIcon(dc, centerX, centerY, width, height) as Void {
        var s4 = UrbanFootballLayout.scaleX(4, width, height);
        var s8 = UrbanFootballLayout.scaleX(8, width, height);
        var s10 = UrbanFootballLayout.scaleX(10, width, height);
        var s16 = UrbanFootballLayout.scaleX(16, width, height);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(3, width, height));
        dc.drawLine(centerX + s16, centerY, centerX - s8, centerY);
        dc.drawLine(centerX - s8, centerY, centerX + s4, centerY - s10);
        dc.drawLine(centerX - s8, centerY, centerX + s4, centerY + s10);
        dc.setPenWidth(1);
    }

    function drawActionIndicators(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var outerRadius = (minDimension / 2) - UrbanFootballLayout.scaleX(ACTION_INDICATOR_INSET, width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(ACTION_INDICATOR_PEN_WIDTH, width, height));
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, SAVE_INDICATOR_START_DEG, SAVE_INDICATOR_START_DEG - INDICATOR_GAP_DEG);
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, BACK_INDICATOR_START_DEG, BACK_INDICATOR_START_DEG - INDICATOR_GAP_DEG);
        dc.setPenWidth(1);
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawActionIndicators(dc, width, height);
        drawSaveIcon(dc, getSaveIconCenterX(width), getSaveIconCenterY(height), width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        UrbanFootballLayout.drawFittedText(dc, centerX, getTitleY(height), Graphics.FONT_MEDIUM, _title, width, height);

        drawBackIcon(dc, getBackIconCenterX(width), getBackIconCenterY(height), width, height);
    }
}
