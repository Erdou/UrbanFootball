using Toybox.Graphics;
using Toybox.Lang;
using Toybox.WatchUi;

// "New match?" confirmation, laid out like the Save and Discard confirmations:
// START (or the "+" icon) confirms, DOWN / BACK (or the arrow) go back to the match list.
// Under the question, the end-of-match summary of the match it closes, as on "Save?".
// With winner stays, a last line names the next match ("Next: A - B", left team first); UP or a tap
// on it swaps the team that goes off.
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
    // Extra height around the next match line that still counts as a tap on it.
    const NEXT_LINE_TAP_MARGIN = 8;
    const PLACEHOLDER = "%1$s";

    var _title = null;
    var _iconRenderer;
    var _summary = null;
    var _teamColors = null;
    var _summaryRenderer;
    // Winner stays: "Next: A - B", or null.
    var _nextText = null;
    var _nextFormat = null;
    // [top, bottom] of the next match line drawn under the plain question (summary too tall).
    var _fallbackNextBounds = null;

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

    // nextLetters: [left, right] letters of the next match (winner stays), or null.
    (:colorDisplay)
    function setNextTeams(nextLetters) as Void {
        _nextText = null;
        if (nextLetters != null) {
            if (_nextFormat == null) {
                _nextFormat = WatchUi.loadResource(Rez.Strings.winnerStaysNextFormat);
            }
            var letters = nextLetters as Lang.Array<Lang.String>;
            var pairing = letters[0] + " - " + letters[1];
            var format = _nextFormat as Lang.String;
            var index = format.find(PLACEHOLDER);
            if (index == null) {
                _nextText = format + " " + pairing;
            } else {
                _nextText = format.substring(0, index) + pairing + format.substring(index + PLACEHOLDER.length(), format.length());
            }
        }
        _summaryRenderer.setNextText(_nextText);
    }

    // Monochrome builds leave winner stays out: never called there.
    (:monochromeDisplay)
    function setNextTeams(nextLetters) as Void {
    }

    function hasNextTeams() {
        return _nextText != null;
    }

    // A tap on the next match line, as last drawn.
    (:colorDisplay)
    function isTapOnNextLine(x, y, width, height) {
        if (_nextText == null) {
            return false;
        }
        var bounds = _summaryRenderer.getNextLineBounds();
        if (bounds == null) {
            bounds = _fallbackNextBounds;
        }
        if (bounds == null) {
            return false;
        }
        var lineBounds = bounds as Lang.Array<Lang.Number>;
        var margin = UrbanFootballLayout.scaleY(NEXT_LINE_TAP_MARGIN, height);
        return y >= lineBounds[0] - margin && y <= lineBounds[1] + margin;
    }

    (:monochromeDisplay)
    function isTapOnNextLine(x, y, width, height) {
        return false;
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
        _fallbackNextBounds = null;
        if (!showSummary || !_summaryRenderer.drawSummary(dc, width, height, _title, _summary, _teamColors, getSummaryObstacles(width, height))) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, getTitleY(height), Graphics.FONT_MEDIUM, _title, width, height);
            if (_nextText != null) {
                // The next match stays under the question: it is what the confirmation decides.
                var nextY = getTitleY(height) + Graphics.getFontHeight(Graphics.FONT_MEDIUM);
                UrbanFootballLayout.drawFittedText(dc, centerX, nextY, Graphics.FONT_SMALL, _nextText, width, height);
                _fallbackNextBounds = [nextY, nextY + Graphics.getFontHeight(Graphics.FONT_SMALL)];
            }
        }

        drawBackIcon(dc, getBackIconCenterX(width), getBackIconCenterY(height), width, height);
    }
}
