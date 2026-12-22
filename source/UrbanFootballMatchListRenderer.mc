using Toybox.Graphics;

// Draws the list of the activity's matches: the match being played first (marked), then the
// finished matches from the latest to the oldest. Optionally draws the "New match" action next to
// START. Holds no state: the view owns the scroll position.
// With winner stays, the list starts with the teams in their playing order (the two on the pitch,
// marked, then the queue, numbered) and their wins, under a "Wins" header; the match rows show the
// team letters on either side of the score.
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
    // Winner stays.
    const WINS_TITLE_COLOR = Graphics.COLOR_LT_GRAY;
    const TEAM_COLOR = Graphics.COLOR_WHITE;
    const MATCH_TEAM_COLOR = Graphics.COLOR_LT_GRAY;
    const NARROW_SCORE = "9 - 9";
    // Kinds of rows of the winner-stays list.
    const ROW_WINS_TITLE = 0;
    const ROW_TEAM = 1;
    const ROW_MATCH = 2;

    function initialize() {
    }

    // winnerStays: the winner-stays model, or null without the mode.
    function getTotalRows(history, winnerStays) {
        var rows = history.getListedCount() + 1;
        if (winnerStays != null) {
            rows += 1 + getTeamRowCount(winnerStays);
        }
        return rows;
    }

    // The two teams on the pitch, then the waiting ones.
    (:colorDisplay)
    function getTeamRowCount(winnerStays) {
        return 2 + (winnerStays as UrbanFootballWinnerStaysModel).getQueueSize();
    }

    // Monochrome builds leave winner stays out: never called there.
    (:monochromeDisplay)
    function getTeamRowCount(winnerStays) {
        return 0;
    }

    // Winner stays: width of the score column with a letter on each side of the score, one space away.
    (:colorDisplay)
    function getWinnerStaysScoreWidth(dc, history, currentLeft, currentRight) {
        var letterWidth = getWidestLetterWidth(dc);
        var letterGap = dc.getTextWidthInPixels(" ", ROW_FONT);
        return dc.getTextWidthInPixels(getWidestScore(history, currentLeft, currentRight), ROW_FONT)
            + (2 * (letterWidth + letterGap));
    }

    (:monochromeDisplay)
    function getWinnerStaysScoreWidth(dc, history, currentLeft, currentRight) {
        return 0;
    }

    // Widest score of the list: two-digit scores widen the column only when the list has one.
    (:colorDisplay)
    function getWidestScore(history, currentLeft, currentRight) {
        if (currentLeft >= 10 || currentRight >= 10) {
            return WIDEST_SCORE;
        }
        for (var i = 0; i < history.getListedCount(); i += 1) {
            if (history.getListedLeftScore(i) >= 10 || history.getListedRightScore(i) >= 10) {
                return WIDEST_SCORE;
            }
        }
        return NARROW_SCORE;
    }

    (:colorDisplay)
    function getWidestLetterWidth(dc) {
        var widest = 0;
        for (var team = 0; team < UrbanFootballWinnerStays.MAX_TEAMS; team += 1) {
            var w = dc.getTextWidthInPixels(UrbanFootballWinnerStays.getLetter(team), ROW_FONT);
            if (w > widest) {
                widest = w;
            }
        }
        return widest;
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

    // Draws the screen and returns the number of rows that fit. winnerStays: the winner-stays model, or
    // null without the mode; winsTitle: header of its team rows.
    function drawScreen(dc, width, height, title, history, currentLeft, currentRight, firstRow, showNewMatchAction, winnerStays, winsTitle) {
        var centerX = width / 2;
        var rowHeight = dc.getFontHeight(ROW_FONT);
        var rowSpacing = rowHeight + UrbanFootballLayout.scaleY(ROW_GAP, height);
        var markerSize = UrbanFootballLayout.scaleX(MARKER_SIZE, width, height);
        var markerGap = UrbanFootballLayout.scaleX(MARKER_GAP, width, height);
        var columnGap = UrbanFootballLayout.scaleX(COLUMN_GAP, width, height);
        var numberWidth = dc.getTextWidthInPixels(WIDEST_NUMBER, ROW_FONT);
        var scoreWidth = dc.getTextWidthInPixels(WIDEST_SCORE, ROW_FONT);
        if (winnerStays != null) {
            scoreWidth = getWinnerStaysScoreWidth(dc, history, currentLeft, currentRight);
        }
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

        var totalRows = getTotalRows(history, winnerStays);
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
        // Winner stays: rows before the match being played (header and teams).
        var leadRows = 0;
        if (winnerStays != null) {
            leadRows = 1 + getTeamRowCount(winnerStays);
        }
        for (var i = 0; i < visibleRows; i += 1) {
            var row = first + i;
            if (row >= totalRows) {
                break;
            }

            var rowY = rowsTop + (i * rowSpacing);
            if (row < leadRows) {
                drawWinnerStaysRow(dc, row, rowY, rowHeight, centerX, markerX, markerSize, numberRightX, scoreCenterX, scoreWidth, currentLeft, currentRight, winnerStays, winsTitle);
                continue;
            }
            row -= leadRows;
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

            if (winnerStays != null) {
                drawMatchTeams(dc, rowY, scoreCenterX, scoreWidth, history, isCurrent ? null : listedCount - row, winnerStays);
            }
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

    // Winner stays: the letters of a match row at the edges of the score column, like the team rows.
    // listedIndex: index of a finished match in the history, or null for the match being played.
    (:colorDisplay)
    function drawMatchTeams(dc, rowY, scoreCenterX, scoreWidth, history, listedIndex, winnerStays) as Void {
        var model = winnerStays as UrbanFootballWinnerStaysModel;
        var leftTeam = model.getLeftTeam();
        var rightTeam = model.getRightTeam();
        if (listedIndex != null) {
            leftTeam = history.getListedLeftTeam(listedIndex);
            rightTeam = history.getListedRightTeam(listedIndex);
        }
        dc.setColor(MATCH_TEAM_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scoreCenterX - (scoreWidth / 2), rowY, ROW_FONT, UrbanFootballWinnerStays.getLetter(leftTeam), Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(scoreCenterX + (scoreWidth / 2), rowY, ROW_FONT, UrbanFootballWinnerStays.getLetter(rightTeam), Graphics.TEXT_JUSTIFY_RIGHT);
    }

    (:monochromeDisplay)
    function drawMatchTeams(dc, rowY, scoreCenterX, scoreWidth, history, listedIndex, winnerStays) as Void {
    }

    // Winner stays: the "Wins" header (row 0), then one row per team in playing order: the two teams on
    // the pitch (left, then right) with the play marker, then the queue numbered from 1. The letter sits
    // at the left edge of the score column and the wins at its right edge, the match being played
    // (currentLeft - currentRight) included.
    (:colorDisplay)
    function drawWinnerStaysRow(dc, row, rowY, rowHeight, centerX, markerX, markerSize, numberRightX, scoreCenterX, scoreWidth, currentLeft, currentRight, model as UrbanFootballWinnerStaysModel, winsTitle) as Void {
        if (row == 0) {
            dc.setColor(WINS_TITLE_COLOR, Graphics.COLOR_TRANSPARENT);
            var titleY = rowY + ((rowHeight - dc.getFontHeight(TITLE_FONT)) / 2);
            dc.drawText(centerX, titleY, TITLE_FONT, winsTitle, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        var position = row - 1;
        var team = 0;
        if (position < 2) {
            team = (position == 0) ? model.getLeftTeam() : model.getRightTeam();
            dc.setColor(CURRENT_COLOR, Graphics.COLOR_TRANSPARENT);
            drawCurrentMarker(dc, markerX, rowY + (rowHeight / 2), markerSize);
        } else {
            team = model.getQueuedTeam(position - 2);
            dc.setColor(NUMBER_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(numberRightX, rowY, ROW_FONT, (position - 1).toString(), Graphics.TEXT_JUSTIFY_RIGHT);
        }

        dc.setColor(TEAM_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(scoreCenterX - (scoreWidth / 2), rowY, ROW_FONT, UrbanFootballWinnerStays.getLetter(team), Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(scoreCenterX + (scoreWidth / 2), rowY, ROW_FONT, model.getWins(team, currentLeft, currentRight).toString(), Graphics.TEXT_JUSTIFY_RIGHT);
    }

    (:monochromeDisplay)
    function drawWinnerStaysRow(dc, row, rowY, rowHeight, centerX, markerX, markerSize, numberRightX, scoreCenterX, scoreWidth, currentLeft, currentRight, model, winsTitle) as Void {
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
