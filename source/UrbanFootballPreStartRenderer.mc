using Toybox.Graphics;

class UrbanFootballPreStartRenderer {

    const PRESTART_BG_COLOR = Graphics.COLOR_BLACK;
    const READY_INDICATOR_START_DEG = 40;
    const READY_INDICATOR_END_DEG = 22;
    const OVERLAY_RING_PEN_WIDTH = 6;
    const CLOCK_CLEARANCE = 4;
    const BOTTOM_MARGIN_PERCENT = 8;
    const TOP_MARGIN_PERCENT = 8;

    function initialize() {
    }

    // matchTimeText is null in count-up mode; otherwise it takes the first line under the title
    // and the goalie line moves below it.
    function drawScreen(dc, width, height, footIcon, title, goalieTimerEnabled, goalieTimeText, matchTimeText, showReadyIndicator, clockTop) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var lineFont = Graphics.FONT_SMALL;
        var lineHeight = dc.getFontHeight(lineFont);
        var titleY = centerY + 8;
        var firstLineY = centerY + 44;
        var secondLineY = firstLineY + lineHeight;
        var lift = 0;
        if (matchTimeText != null) {
            // The match line must clear the title whatever the font size.
            var titleBottom = titleY + dc.getFontHeight(Graphics.FONT_MEDIUM);
            if (firstLineY < titleBottom) {
                firstLineY = titleBottom;
                secondLineY = firstLineY + lineHeight;
            }
            var lastLineY = goalieTimerEnabled ? secondLineY : firstLineY;
            lift = getMatchLineLift(dc, height, centerY, lastLineY + lineHeight, clockTop);
        }

        dc.setColor(PRESTART_BG_COLOR, PRESTART_BG_COLOR);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        if (footIcon != null) {
            var iconX = centerX - (footIcon.getWidth() / 2);
            var iconY = centerY - 60 - lift;
            dc.drawBitmap(iconX, iconY, footIcon);
        }

        dc.drawText(centerX, titleY - lift, Graphics.FONT_MEDIUM, title, Graphics.TEXT_JUSTIFY_CENTER);

        var goalieY = firstLineY - lift;
        if (matchTimeText != null) {
            dc.drawText(centerX, firstLineY - lift, lineFont, matchTimeText, Graphics.TEXT_JUSTIFY_CENTER);
            goalieY = secondLineY - lift;
        }

        if (goalieTimerEnabled) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, goalieY, lineFont, goalieTimeText, Graphics.TEXT_JUSTIFY_CENTER);
        }

        if (showReadyIndicator) {
            drawReadyToStartIndicator(dc, width, height);
        }
    }

    // How far the screen content must move up so the extra match line stays above the clock
    // (or the bottom margin); never lifts the icon past the top margin.
    function getMatchLineLift(dc, height, centerY, blockBottom, clockTop) {
        var bottomLimit = height - (height * BOTTOM_MARGIN_PERCENT / 100);
        if (clockTop != null) {
            bottomLimit = clockTop - CLOCK_CLEARANCE;
        }

        var lift = blockBottom - bottomLimit;
        var maxLift = centerY - 60 - (height * TOP_MARGIN_PERCENT / 100);
        if (lift > maxLift) {
            lift = maxLift;
        }
        if (lift < 0) {
            lift = 0;
        }
        return lift;
    }

    function drawReadyToStartIndicator(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var outerRadius = (height / 2) - 8;

        // Arc is intentionally placed near the physical START button area.
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(6);
        dc.drawArc(centerX, centerY, outerRadius, Graphics.ARC_CLOCKWISE, READY_INDICATOR_START_DEG, READY_INDICATOR_END_DEG);
        dc.setPenWidth(1);
    }

    function drawStartAnimationOverlay(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var ringRadius = (minDimension / 2) - (OVERLAY_RING_PEN_WIDTH / 2);
        var playHalfHeight = 36;
        var playLeftX = centerX - 24;
        var playRightX = centerX + 34;

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(OVERLAY_RING_PEN_WIDTH);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);

        dc.fillPolygon([
            [playLeftX, centerY - playHalfHeight],
            [playRightX, centerY],
            [playLeftX, centerY + playHalfHeight]
        ]);
    }
}
