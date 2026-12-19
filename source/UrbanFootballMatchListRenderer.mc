using Toybox.Graphics;

// Draws the list of the activity's matches: the match being played first (marked), then the
// finished matches from the latest to the oldest. Optionally draws the "New match" action next to
// START. Holds no state: the view owns the scroll position.
class UrbanFootballMatchListRenderer {

    // 260 px reference values, scaled on tall screens.
    const TITLE_Y = 18;
    const TITLE_GAP = 12;
    const ROW_GAP = 2;
    const COLUMN_GAP = 12;
    const MARKER_SIZE = 10;
    const MARKER_GAP = 6;
    const EDGE_MARGIN = 6;
    const ARROW_SIZE = 5;
    const ARROW_AREA = 12;
    const ACTION_INDICATOR_START_DEG = 40;
    const ACTION_INDICATOR_END_DEG = 22;
    const ACTION_INDICATOR_PEN_WIDTH = 6;
    const ACTION_INDICATOR_INSET = 8;
    const PLUS_ICON_SIZE = 22;
    const PLUS_ICON_STROKE = 4;
    const ACTION_ICON_TAP_RADIUS = 30;
    const ACTION_ICON_CLEARANCE = 8;

    const TITLE_FONT = Graphics.FONT_XTINY;
    const ROW_FONT = Graphics.FONT_SMALL;
    // Widest texts a row can show: scores are clamped to 99 and the list to 99 finished matches.
    const WIDEST_NUMBER = "100";
    const WIDEST_SCORE = "99 - 99";

    const TITLE_COLOR = Graphics.COLOR_WHITE;
    const CURRENT_COLOR = Graphics.COLOR_GREEN;
    const NUMBER_COLOR = Graphics.COLOR_LT_GRAY;
    const SCORE_COLOR = Graphics.COLOR_WHITE;
    const ARROW_COLOR = Graphics.COLOR_LT_GRAY;
    const ACTION_COLOR = Graphics.COLOR_GREEN;

    function initialize() {
    }

    function getTotalRows(history) {
        return history.getListedCount() + 1;
    }

    // First visible row that keeps the last page full.
    function clampFirstRow(firstRow, totalRows, visibleRows) {
        var maxFirstRow = totalRows - visibleRows;
        if (maxFirstRow < 0) {
            maxFirstRow = 0;
        }
        if (firstRow > maxFirstRow) {
            return maxFirstRow;
        }
        if (firstRow < 0) {
            return 0;
        }
        return firstRow;
    }

    function formatScore(left, right) {
        return left.toString() + " - " + right.toString();
    }

    // Draws the screen and returns the number of rows that fit.
    function drawScreen(dc, width, height, title, history, currentLeft, currentRight, firstRow, showNewMatchAction) {
        var centerX = width / 2;
        var rowHeight = dc.getFontHeight(ROW_FONT);
        var rowSpacing = rowHeight + UrbanFootballLayout.scaleY(ROW_GAP, height);
        var markerSize = UrbanFootballLayout.scaleX(MARKER_SIZE, width, height);
        var markerGap = UrbanFootballLayout.scaleX(MARKER_GAP, width, height);
        var columnGap = UrbanFootballLayout.scaleX(COLUMN_GAP, width, height);
        var numberWidth = dc.getTextWidthInPixels(WIDEST_NUMBER, ROW_FONT);
        var scoreWidth = dc.getTextWidthInPixels(WIDEST_SCORE, ROW_FONT);
        var rowWidth = markerSize + markerGap + numberWidth + columnGap + scoreWidth;
        var rowLeft = centerX - (rowWidth / 2);
        if (showNewMatchAction) {
            // Rows move left rather than run into the "+" icon (narrow screens, two-digit scores).
            var maxRowRight = getActionIconCenterX(width)
                - (UrbanFootballLayout.scaleX(PLUS_ICON_SIZE, width, height) / 2)
                - UrbanFootballLayout.scaleX(ACTION_ICON_CLEARANCE, width, height);
            if (rowLeft + rowWidth > maxRowRight) {
                rowLeft = maxRowRight - rowWidth;
            }
        }
        // Farthest row point from the centre, to keep rows inside the round edge.
        var rowReach = centerX - rowLeft;
        if (rowLeft + rowWidth - centerX > rowReach) {
            rowReach = rowLeft + rowWidth - centerX;
        }
        var markerX = rowLeft + (markerSize / 2);
        var numberRightX = rowLeft + markerSize + markerGap + numberWidth;
        var scoreCenterX = numberRightX + columnGap + (scoreWidth / 2);

        var titleY = UrbanFootballLayout.scaleY(TITLE_Y, height);
        var arrowArea = UrbanFootballLayout.scaleY(ARROW_AREA, height);
        var rowsTop = titleY + dc.getFontHeight(TITLE_FONT) + UrbanFootballLayout.scaleY(TITLE_GAP, height);
        var rowsBottom = height - UrbanFootballLayout.scaleY(EDGE_MARGIN, height);
        if (UrbanFootballLayout.isRoundScreen()) {
            // Rows stay where the round edge leaves room for the whole row.
            var radius = (width / 2) - UrbanFootballLayout.scaleX(EDGE_MARGIN, width, height);
            rowsBottom = UrbanFootballLayout.getCircleBottomAt(height, radius, rowReach);
            var rowsTopLimit = height - rowsBottom;
            if (rowsTop < rowsTopLimit) {
                rowsTop = rowsTopLimit;
            }
        }
        rowsBottom -= arrowArea;

        var totalRows = getTotalRows(history);
        var visibleRows = 1;
        if (rowsBottom - rowsTop > rowHeight) {
            visibleRows = ((rowsBottom - rowsTop - rowHeight) / rowSpacing) + 1;
        }
        var first = clampFirstRow(firstRow, totalRows, visibleRows);

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(TITLE_COLOR, Graphics.COLOR_TRANSPARENT);
        UrbanFootballLayout.drawFittedText(dc, centerX, titleY, TITLE_FONT, title, width, height);

        var listedCount = history.getListedCount();
        for (var i = 0; i < visibleRows; i += 1) {
            var row = first + i;
            if (row >= totalRows) {
                break;
            }

            var rowY = rowsTop + (i * rowSpacing);
            var isCurrent = (row == 0);
            var number = history.getCurrentMatchNumber();
            var left = currentLeft;
            var right = currentRight;
            if (!isCurrent) {
                var index = listedCount - row;
                number = history.getListedMatchNumber(index);
                left = history.getListedLeftScore(index);
                right = history.getListedRightScore(index);
            }

            if (isCurrent) {
                dc.setColor(CURRENT_COLOR, Graphics.COLOR_TRANSPARENT);
                drawCurrentMarker(dc, markerX, rowY + (rowHeight / 2), markerSize);
            } else {
                dc.setColor(NUMBER_COLOR, Graphics.COLOR_TRANSPARENT);
            }
            dc.drawText(numberRightX, rowY, ROW_FONT, number.toString(), Graphics.TEXT_JUSTIFY_RIGHT);

            dc.setColor(SCORE_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(scoreCenterX, rowY, ROW_FONT, formatScore(left, right), Graphics.TEXT_JUSTIFY_CENTER);
        }

        // Arrows show that more rows are above or below.
        var arrowSize = UrbanFootballLayout.scaleY(ARROW_SIZE, height);
        dc.setColor(ARROW_COLOR, Graphics.COLOR_TRANSPARENT);
        if (first > 0) {
            drawArrow(dc, centerX, rowsTop - (arrowSize * 2), arrowSize, true);
        }
        if (first + visibleRows < totalRows) {
            var lastRowBottom = rowsTop + ((visibleRows - 1) * rowSpacing) + rowHeight;
            drawArrow(dc, centerX, lastRowBottom + ((arrowArea - arrowSize) / 2), arrowSize, false);
        }

        if (showNewMatchAction) {
            drawNewMatchAction(dc, width, height);
        }

        return visibleRows;
    }

    // Play triangle: this match is the one being played.
    function drawCurrentMarker(dc, centerX, centerY, size) as Void {
        var half = size / 2;
        dc.fillPolygon([
            [centerX - half, centerY - half],
            [centerX + half, centerY],
            [centerX - half, centerY + half]
        ]);
    }

    function drawArrow(dc, centerX, top, size, pointsUp) as Void {
        if (pointsUp) {
            dc.fillPolygon([
                [centerX - size, top + size],
                [centerX + size, top + size],
                [centerX, top]
            ]);
        } else {
            dc.fillPolygon([
                [centerX - size, top],
                [centerX + size, top],
                [centerX, top + size]
            ]);
        }
    }

    function drawPlusIcon(dc, centerX, centerY, size, stroke) as Void {
        var half = size / 2;
        dc.fillRectangle(centerX - half, centerY - (stroke / 2), size, stroke);
        dc.fillRectangle(centerX - (stroke / 2), centerY - half, stroke, size);
    }

    function getActionIconCenterX(width) {
        return width - (width / 6);
    }

    function getActionIconCenterY(height) {
        return height / 3;
    }

    // Green arc by the START button and a "+" icon, like the pre-start START indicator.
    function drawNewMatchAction(dc, width, height) as Void {
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var outerRadius = (minDimension / 2) - UrbanFootballLayout.scaleX(ACTION_INDICATOR_INSET, width, height);

        dc.setColor(ACTION_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(ACTION_INDICATOR_PEN_WIDTH, width, height));
        dc.drawArc(width / 2, height / 2, outerRadius, Graphics.ARC_CLOCKWISE, ACTION_INDICATOR_START_DEG, ACTION_INDICATOR_END_DEG);
        dc.setPenWidth(1);

        drawPlusIcon(
            dc,
            getActionIconCenterX(width),
            getActionIconCenterY(height),
            UrbanFootballLayout.scaleX(PLUS_ICON_SIZE, width, height),
            UrbanFootballLayout.scaleX(PLUS_ICON_STROKE, width, height)
        );
    }

    function isTapOnNewMatchAction(x, y, width, height) {
        var centerX = getActionIconCenterX(width);
        var centerY = getActionIconCenterY(height);
        var radius = UrbanFootballLayout.scaleX(ACTION_ICON_TAP_RADIUS, width, height);
        return (x >= (centerX - radius) && x <= (centerX + radius) && y >= (centerY - radius) && y <= (centerY + radius));
    }
}
