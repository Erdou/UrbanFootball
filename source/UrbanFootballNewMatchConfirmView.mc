using Toybox.Graphics;
using Toybox.Lang;
using Toybox.WatchUi;

// "New match?" confirmation, laid out like the Save and Discard confirmations:
// START (or the "+" icon) confirms, DOWN / BACK (or the arrow) go back to the match list.
// Under the question, the end-of-match summary of the match it closes, as on "Save?".
class UrbanFootballNewMatchConfirmView extends WatchUi.View {

    const ACTION_INDICATOR_PEN_WIDTH = 6;
    const INDICATOR_GAP_DEG = 22;
    const NEW_MATCH_INDICATOR_START_DEG = 40;
    const BACK_INDICATOR_START_DEG = 223;
    const BACK_ICON_TAP_RADIUS = 30;
    const NEW_MATCH_ICON_TAP_RADIUS = 30;
    const ACTION_INDICATOR_INSET = 8;
    const TITLE_OFFSET_Y = 16;
    const PLUS_ICON_SIZE = 22;
    const PLUS_ICON_STROKE = 4;

    var _title = null;
    var _iconRenderer;
    var _summary = null;
    var _teamColors = null;
    var _summaryRenderer;

    function initialize() {
        View.initialize();
        _title = WatchUi.loadResource(Rez.Strings.newMatchConfirmTitle);
        _iconRenderer = new UrbanFootballMatchListRenderer();
        // Redrawn every second by the match view's refresh tick, like the pause menu: the always-on
        // layout follows the minute shift without a timer of its own.
        _summaryRenderer = new UrbanFootballMatchSummaryRenderer();
    }

    // summary: UrbanFootballMatchSummaryModel of the match being closed, or null.
    // teamColors: [left, right] TEAM_COLOR_* or null.
    function setSummary(summary, teamColors) as Void {
        _summary = summary;
        _teamColors = teamColors;
    }

    function hasSummary() {
        return _summary != null && _summary.hasKickedOff();
    }

    // "+" and back icons, [left, top, right, bottom], kept clear by the summary lines.
    function getSummaryObstacles(width, height) as Lang.Array<Lang.Array<Lang.Number> > {
        var plusX = getNewMatchIconCenterX(width).toNumber();
        var plusY = getNewMatchIconCenterY(height).toNumber();
        var plusHalf = UrbanFootballLayout.scaleX(PLUS_ICON_SIZE, width, height) / 2;
        var backX = getBackIconCenterX(width).toNumber();
        var backY = getBackIconCenterY(height).toNumber();
        var pen = UrbanFootballLayout.scaleX(2, width, height);
        return [
            [plusX - plusHalf, plusY - plusHalf, plusX + plusHalf, plusY + plusHalf] as Lang.Array<Lang.Number>,
            [
                backX - UrbanFootballLayout.scaleX(8, width, height) - pen,
                backY - UrbanFootballLayout.scaleX(10, width, height) - pen,
                backX + UrbanFootballLayout.scaleX(16, width, height) + pen,
                backY + UrbanFootballLayout.scaleX(10, width, height) + pen
            ] as Lang.Array<Lang.Number>
        ] as Lang.Array<Lang.Array<Lang.Number> >;
    }

    function getBackIconCenterX(width) {
        return width / 4.9;
    }

    function getBackIconCenterY(height) {
        return height - (height / 3.3);
    }

    function getNewMatchIconCenterX(width) {
        return width - (width / 6);
    }

    function getNewMatchIconCenterY(height) {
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

    function isTapOnNewMatchAction(x, y, width, height) {
        var centerX = getNewMatchIconCenterX(width);
        var centerY = getNewMatchIconCenterY(height);
        var radius = UrbanFootballLayout.scaleX(NEW_MATCH_ICON_TAP_RADIUS, width, height);
        return (x >= (centerX - radius) && x <= (centerX + radius) && y >= (centerY - radius) && y <= (centerY + radius));
    }

    function drawNewMatchIcon(dc, centerX, centerY, width, height) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        _iconRenderer.drawPlusIcon(
            dc,
            centerX,
            centerY,
            UrbanFootballLayout.scaleX(PLUS_ICON_SIZE, width, height),
            UrbanFootballLayout.scaleX(PLUS_ICON_STROKE, width, height)
        );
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
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, NEW_MATCH_INDICATOR_START_DEG, NEW_MATCH_INDICATOR_START_DEG - INDICATOR_GAP_DEG);
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, BACK_INDICATOR_START_DEG, BACK_INDICATOR_START_DEG - INDICATOR_GAP_DEG);
        dc.setPenWidth(1);
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var showSummary = hasSummary();

        if (showSummary && _summaryRenderer.isLowPowerDisplay()) {
            _summaryRenderer.drawLowPower(dc, width, height, _summary);
            return;
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawActionIndicators(dc, width, height);
        drawNewMatchIcon(dc, getNewMatchIconCenterX(width), getNewMatchIconCenterY(height), width, height);

        // A summary that does not fit beside the icons (very tall fonts) leaves the plain question.
        if (!showSummary || !_summaryRenderer.drawSummary(dc, width, height, _title, _summary, _teamColors, getSummaryObstacles(width, height))) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, getTitleY(height), Graphics.FONT_MEDIUM, _title, width, height);
        }

        drawBackIcon(dc, getBackIconCenterX(width), getBackIconCenterY(height), width, height);
    }
}
