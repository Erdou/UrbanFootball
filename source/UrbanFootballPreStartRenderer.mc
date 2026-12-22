using Toybox.Graphics;

class UrbanFootballPreStartRenderer {

    const PRESTART_BG_COLOR = Graphics.COLOR_BLACK;
    const READY_INDICATOR_START_DEG = 40;
    const READY_INDICATOR_END_DEG = 22;
    const READY_INDICATOR_PEN_WIDTH = 6;
    const READY_INDICATOR_INSET = 8;
    const OVERLAY_RING_PEN_WIDTH = 6;
    const ICON_TOP_OFFSET = 60;
    const ICON_TITLE_GAP = 12;
    const TITLE_OFFSET = 8;
    const GOALIE_OFFSET = 44;
    const CLOCK_CLEARANCE = 4;
    const MATCH_LINE_BOTTOM_MARGIN = 20;

    function initialize() {
    }

    // Whether the lines must make room for the time of day even on the smallest screens: true on
    // monochrome Instinct watches (166-176 px), where the goalie line runs into it.
    (:colorDisplay)
    function clearsClockOnSmallScreens() {
        return false;
    }

    (:monochromeDisplay)
    function clearsClockOnSmallScreens() {
        return true;
    }

    // clockTop is null when the time of day is hidden. matchTimeText is null in count-up mode;
    // otherwise the match line takes the goalie line's slot and the goalie line moves below it.
    // goalLimitText is null while the goal limit is off; otherwise it comes next, in the same way.
    function drawScreen(dc, width, height, footIcon, title, goalieTimerEnabled, goalieTimeText, matchTimeText, goalLimitText, showReadyIndicator, clockTop) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var titleY = centerY + TITLE_OFFSET;
        var goalieY = centerY + GOALIE_OFFSET;
        var iconY = centerY - ICON_TOP_OFFSET;
        var lineHeight = dc.getFontHeight(Graphics.FONT_SMALL);

        if (UrbanFootballLayout.isScaled(height)) {
            titleY = centerY + UrbanFootballLayout.scaleY(TITLE_OFFSET, height);
            // The reference lets the goalie line start where the title line ends.
            goalieY = centerY + UrbanFootballLayout.scaleY(GOALIE_OFFSET, height);
            var titleBottom = titleY + dc.getFontHeight(Graphics.FONT_MEDIUM) - UrbanFootballLayout.scaleY(1, height);
            if (goalieY < titleBottom) {
                goalieY = titleBottom;
            }

            var iconHeight = 0;
            if (footIcon != null) {
                iconHeight = footIcon.getHeight();
            }
            iconY = titleY - UrbanFootballLayout.scaleY(ICON_TITLE_GAP, height) - iconHeight;
        }

        var matchY = null;
        if (matchTimeText != null) {
            matchY = goalieY;
            goalieY = matchY + lineHeight;
        }
        var goalLimitY = null;
        if (goalLimitText != null) {
            goalLimitY = goalieY;
            goalieY = goalLimitY + lineHeight;
        }
        var hasExtraLine = (matchY != null) || (goalLimitY != null);

        var lowest = titleY + dc.getFontHeight(Graphics.FONT_MEDIUM);
        if (goalieTimerEnabled) {
            lowest = goalieY + lineHeight;
        } else if (goalLimitY != null) {
            lowest = goalLimitY + lineHeight;
        } else if (matchY != null) {
            lowest = matchY + lineHeight;
        }

        // Count-up mode keeps the fixed layout on small screens; the extra match and goal limit lines
        // may need room everywhere.
        var clearsClock = clockTop != null && clearsClockOnSmallScreens();
        var lift = 0;
        if (clockTop != null && (hasExtraLine || clearsClock || UrbanFootballLayout.isScaled(height))) {
            lift = lowest + CLOCK_CLEARANCE - clockTop;
        } else if (hasExtraLine) {
            lift = lowest - (height - UrbanFootballLayout.scaleY(MATCH_LINE_BOTTOM_MARGIN, height));
        }
        // The icon stops at the top of the screen. When the goal limit line still leaves the lines
        // running into the clock or the bottom edge (smallest screens: Instinct with the time of day),
        // the title gives its place to them; without that line the layout stays as it always was, except
        // on monochrome Instinct watches with the time of day, where the match line needs it too.
        var linesLift = lift;
        var showTitle = true;
        if (lift > iconY) {
            if (goalLimitY != null || (clearsClock && matchY != null)) {
                var firstLineY = (matchY != null) ? matchY : goalLimitY;
                var maxLinesLift = iconY + (firstLineY - titleY);
                if (linesLift > maxLinesLift) {
                    linesLift = maxLinesLift;
                }
                showTitle = false;
            } else {
                linesLift = iconY;
            }
            lift = iconY;
        }
        if (lift > 0) {
            iconY -= lift;
            titleY -= lift;
        }
        if (linesLift > 0) {
            goalieY -= linesLift;
            if (matchY != null) {
                matchY -= linesLift;
            }
            if (goalLimitY != null) {
                goalLimitY -= linesLift;
            }
        }

        dc.setColor(PRESTART_BG_COLOR, PRESTART_BG_COLOR);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        if (footIcon != null) {
            var iconX = centerX - (footIcon.getWidth() / 2);
            dc.drawBitmap(iconX, iconY, footIcon);
        }

        if (showTitle) {
            UrbanFootballLayout.drawFittedText(dc, centerX, titleY, Graphics.FONT_MEDIUM, title, width, height);
        }

        if (matchY != null) {
            UrbanFootballLayout.drawFittedText(dc, centerX, matchY, Graphics.FONT_SMALL, matchTimeText, width, height);
        }

        if (goalLimitY != null) {
            UrbanFootballLayout.drawFittedText(dc, centerX, goalLimitY, Graphics.FONT_SMALL, goalLimitText, width, height);
        }

        if (goalieTimerEnabled) {
            dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, goalieY, Graphics.FONT_SMALL, goalieTimeText, width, height);
        }

        if (showReadyIndicator) {
            drawReadyToStartIndicator(dc, width, height);
        }
    }

    function drawReadyToStartIndicator(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var outerRadius = (height / 2) - UrbanFootballLayout.scaleX(READY_INDICATOR_INSET, width, height);

        // Arc is intentionally placed near the physical START button area.
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(READY_INDICATOR_PEN_WIDTH, width, height));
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
        var penWidth = UrbanFootballLayout.scaleX(OVERLAY_RING_PEN_WIDTH, width, height);
        var ringRadius = (minDimension / 2) - (penWidth / 2);
        var playHalfHeight = UrbanFootballLayout.scaleX(36, width, height);
        var playLeftX = centerX - UrbanFootballLayout.scaleX(24, width, height);
        var playRightX = centerX + UrbanFootballLayout.scaleX(34, width, height);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(penWidth);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);

        dc.fillPolygon([
            [playLeftX, centerY - playHalfHeight],
            [playRightX, centerY],
            [playLeftX, centerY + playHalfHeight]
        ]);
    }
}
