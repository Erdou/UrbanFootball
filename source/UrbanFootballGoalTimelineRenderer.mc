using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

// Draws a goal timeline: one row per goal, the running score in the centre column and the
// minute of the goal on the scoring side (left team on the left, as on the match screen).
//
// Stateless and independent of the screen around it, so another screen (for example an
// end-of-match summary) can reuse it: the caller passes the vertical band to fill and the
// first row to show, and gets back how many rows fit. Every position comes from the real
// font metrics and, on round screens, from the width of the display at that height.
class UrbanFootballGoalTimelineRenderer {

    const MIN_VISIBLE_ROWS = 3;
    const ROW_FONT_COUNT = 3;
    const SCORER_COLOR = Graphics.COLOR_WHITE;
    const OTHER_COLOR = Graphics.COLOR_LT_GRAY;
    const SCROLL_TRACK_COLOR = Graphics.COLOR_DK_GRAY;
    const SCROLL_THUMB_COLOR = Graphics.COLOR_WHITE;
    const MIN_THUMB_DEGREES = 3;

    function initialize() {
    }

    // Largest font first; the first one that shows MIN_VISIBLE_ROWS rows is used.
    function getRowFont(index) {
        if (index == 0) {
            return Graphics.FONT_SMALL;
        } else if (index == 1) {
            return Graphics.FONT_TINY;
        }
        return Graphics.FONT_XTINY;
    }

    function isRectangleScreen() {
        return System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE;
    }

    function getRadius(width, height) {
        if (width < height) {
            return width / 2;
        }
        return height / 2;
    }

    // Keeps content off the bezel; scales with the screen.
    function getEdgeMargin(height) {
        var margin = height * 6 / 100;
        if (margin < 4) {
            margin = 4;
        }
        return margin;
    }

    // Horizontal clearance from the edge; also keeps rows off the scroll indicator.
    function getSidePadding(width) {
        var padding = width * 4 / 100;
        if (padding < 3) {
            padding = 3;
        }
        return padding;
    }

    // Subscreen area (Instinct), or null when the device has none.
    function getSubscreen() {
        if (WatchUi has :getSubscreen) {
            var subscreen = WatchUi.getSubscreen();
            if (subscreen != null && subscreen.x != null && subscreen.y != null && subscreen.height != null) {
                return subscreen;
            }
        }
        return null;
    }

    // Half-height of the band around the screen centre where content reaching halfWidth
    // from the centre stays inside a round display. -1 when it never fits.
    function getRoundBandHalfHeight(width, height, halfWidth) {
        var radius = getRadius(width, height);
        if (halfWidth >= radius) {
            return -1;
        }
        return Math.sqrt((radius * radius) - (halfWidth * halfWidth)).toNumber();
    }

    // Half of the display width at height y (the chord of a round display).
    function getHalfWidthAt(width, height, y) {
        if (isRectangleScreen()) {
            return width / 2;
        }
        var radius = getRadius(width, height);
        var offset = y - (height / 2);
        if (offset < 0) {
            offset = -offset;
        }
        if (offset >= radius) {
            return 0;
        }
        return Math.sqrt((radius * radius) - (offset * offset)).toNumber();
    }

    // Football convention: the minute being played, so a goal at 12:03 of game time is 13'. A goal in
    // the added time of a period adds the added minute being played to the period's last minute:
    // 1:30 into the added time of a 45-minute first half is 45+2'.
    function formatGoalMinute(gameSeconds, addedSeconds) {
        var text = ((gameSeconds / 60) + 1).toString();
        if (addedSeconds != null) {
            text = text + "+" + ((addedSeconds / 60) + 1).toString();
        }
        return text + "'";
    }

    function formatGoalMinuteAt(model, index) {
        return formatGoalMinute(model.getGameSeconds(index), model.getAddedSeconds(index));
    }

    // Width of the widest minute: the latest goal's, unless an earlier goal in added time (45+2')
    // is wider than it.
    function getWidestMinuteWidth(dc, model, font) {
        var count = model.getCount();
        if (count == 0) {
            return dc.getTextWidthInPixels(formatGoalMinute(0, null), font);
        }
        var widest = dc.getTextWidthInPixels(formatGoalMinuteAt(model, count - 1), font);
        for (var i = 0; i < count - 1; i += 1) {
            if (model.getAddedSeconds(i) != null) {
                var width = dc.getTextWidthInPixels(formatGoalMinuteAt(model, i), font);
                if (width > widest) {
                    widest = width;
                }
            }
        }
        return widest;
    }

    // [x, top] for a title: centred, low enough to fit inside a round edge and, when a
    // subscreen (Instinct) is in the way, between the edge and the subscreen or below it.
    function getTitlePosition(dc, width, height, text, font) as Lang.Array<Lang.Number> {
        var centerX = width / 2;
        var top = getEdgeMargin(height);
        var textWidth = dc.getTextWidthInPixels(text, font);
        var padding = getSidePadding(width);
        var halfWidth = (textWidth / 2) + padding;

        if (!isRectangleScreen()) {
            var halfBand = getRoundBandHalfHeight(width, height, halfWidth);
            if (halfBand >= 0 && (height / 2) - halfBand > top) {
                top = (height / 2) - halfBand;
            }
        }

        var subscreen = getSubscreen();
        if (subscreen != null && centerX + halfWidth > subscreen.x && top < subscreen.y + subscreen.height) {
            var subscreenBottom = subscreen.y + subscreen.height;
            var rightLimit = subscreen.x - padding;
            while (top < subscreenBottom) {
                // The title's top edge is its narrowest point in the upper half of the screen.
                var leftLimit = centerX - getHalfWidthAt(width, height, top) + padding;
                if (rightLimit - leftLimit >= textWidth) {
                    return [(leftLimit + rightLimit) / 2, top] as Lang.Array<Lang.Number>;
                }
                top += 2;
            }
        }

        return [centerX, top] as Lang.Array<Lang.Number>;
    }

    // Row geometry for one font (see getRowFont):
    // [fontIndex, rowHeight, rowsTop, rowsBottom, visibleRows, numberOffset, timeOffset].
    function computeLayoutForFont(dc, width, height, top, bottom, model, fontIndex) as Lang.Array<Lang.Number> {
        var font = getRowFont(fontIndex);
        var centerX = width / 2;
        var centerY = height / 2;
        var rowHeight = dc.getFontHeight(font);
        var dashWidth = dc.getTextWidthInPixels("-", font);
        var spaceWidth = dc.getTextWidthInPixels(" ", font);
        if (spaceWidth < 2) {
            spaceWidth = rowHeight / 6;
        }

        // Running scores never exceed the current totals, and entries are chronological,
        // so the latest goal has the widest minute, unless an earlier one is in added time.
        var leftTotal = model.countLeftGoalsThrough(model.getCount() - 1);
        var rightTotal = model.getCount() - leftTotal;
        var numberWidth = dc.getTextWidthInPixels(leftTotal.toString(), font);
        var rightNumberWidth = dc.getTextWidthInPixels(rightTotal.toString(), font);
        if (rightNumberWidth > numberWidth) {
            numberWidth = rightNumberWidth;
        }
        var timeWidth = getWidestMinuteWidth(dc, model, font);

        var numberOffset = (dashWidth / 2) + spaceWidth;
        var timeOffset = numberOffset + numberWidth + (rowHeight / 3);
        var halfRowWidth = timeOffset + timeWidth;
        var reach = halfRowWidth + getSidePadding(width);

        var rowsTop = top;
        var rowsBottom = bottom;
        if (isRectangleScreen()) {
            if (reach > centerX) {
                rowsBottom = rowsTop;
            }
        } else {
            var halfBand = getRoundBandHalfHeight(width, height, reach);
            if (halfBand < 0) {
                rowsBottom = rowsTop;
            } else {
                if (centerY - halfBand > rowsTop) {
                    rowsTop = centerY - halfBand;
                }
                if (centerY + halfBand < rowsBottom) {
                    rowsBottom = centerY + halfBand;
                }
            }
        }

        var subscreen = getSubscreen();
        if (subscreen != null && centerX + halfRowWidth > subscreen.x && rowsTop < subscreen.y + subscreen.height) {
            rowsTop = subscreen.y + subscreen.height;
        }

        var visibleRows = 0;
        if (rowsBottom > rowsTop) {
            visibleRows = (rowsBottom - rowsTop) / rowHeight;
        }

        return [fontIndex, rowHeight, rowsTop, rowsBottom, visibleRows, numberOffset, timeOffset] as Lang.Array<Lang.Number>;
    }

    // Largest font showing MIN_VISIBLE_ROWS rows, else the one showing the most rows.
    function computeLayout(dc, width, height, top, bottom, model) as Lang.Array<Lang.Number> {
        var best = computeLayoutForFont(dc, width, height, top, bottom, model, 0);
        for (var i = 1; i < ROW_FONT_COUNT && best[4] < MIN_VISIBLE_ROWS; i += 1) {
            var layout = computeLayoutForFont(dc, width, height, top, bottom, model, i);
            if (layout[4] >= MIN_VISIBLE_ROWS || layout[4] > best[4]) {
                best = layout;
            }
        }

        if (best[4] < 1) {
            // Nothing fits inside the edge: use the whole band rather than show nothing.
            var rowHeight = best[1];
            best[2] = top;
            best[3] = bottom;
            best[4] = (bottom - top) / rowHeight;
            if (best[4] < 1) {
                best[4] = 1;
            }
        }
        return best;
    }

    function clampFirstIndex(firstIndex, count, visibleRows) {
        var maxIndex = count - visibleRows;
        if (maxIndex < 0) {
            maxIndex = 0;
        }
        if (firstIndex > maxIndex) {
            return maxIndex;
        }
        if (firstIndex < 0) {
            return 0;
        }
        return firstIndex;
    }

    // Draws the rows that fit in [top, bottom] starting at firstIndex and returns how many
    // rows fit, so the caller can scroll by pages.
    function drawTimeline(dc, width, height, top, bottom, model, firstIndex) {
        var count = model.getCount();
        if (count == 0) {
            return 0;
        }

        var layout = computeLayout(dc, width, height, top, bottom, model);
        var font = getRowFont(layout[0]);
        var rowHeight = layout[1];
        var rowsTop = layout[2];
        var rowsBottom = layout[3];
        var visibleRows = layout[4];
        var numberOffset = layout[5];
        var timeOffset = layout[6];
        if (visibleRows < 1) {
            return 0;
        }

        var centerX = width / 2;
        var first = clampFirstIndex(firstIndex, count, visibleRows);
        var shown = count - first;
        if (shown > visibleRows) {
            shown = visibleRows;
        }

        // Centre the rows in the band; a short list sits in the middle of the screen.
        var blockHeight = shown * rowHeight;
        var blockTop = rowsTop + ((rowsBottom - rowsTop - blockHeight) / 2);

        var leftScore = model.countLeftGoalsThrough(first - 1);
        var rightScore = first - leftScore;

        for (var row = 0; row < shown; row += 1) {
            var index = first + row;
            var isLeft = model.isLeftGoal(index);
            if (isLeft) {
                leftScore += 1;
            } else {
                rightScore += 1;
            }

            var rowY = blockTop + (row * rowHeight);
            dc.setColor(isLeft ? SCORER_COLOR : OTHER_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX - numberOffset, rowY, font, leftScore.toString(), Graphics.TEXT_JUSTIFY_RIGHT);
            dc.setColor(OTHER_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, rowY, font, "-", Graphics.TEXT_JUSTIFY_CENTER);
            dc.setColor(isLeft ? OTHER_COLOR : SCORER_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX + numberOffset, rowY, font, rightScore.toString(), Graphics.TEXT_JUSTIFY_LEFT);

            var timeText = formatGoalMinuteAt(model, index);
            dc.setColor(SCORER_COLOR, Graphics.COLOR_TRANSPARENT);
            if (isLeft) {
                dc.drawText(centerX - timeOffset, rowY, font, timeText, Graphics.TEXT_JUSTIFY_RIGHT);
            } else {
                dc.drawText(centerX + timeOffset, rowY, font, timeText, Graphics.TEXT_JUSTIFY_LEFT);
            }
        }

        if (count > visibleRows) {
            drawScrollIndicator(dc, width, height, blockTop, blockTop + blockHeight, first, visibleRows, count);
        }

        return visibleRows;
    }

    function getScrollPenWidth(width) {
        var penWidth = width / 65;
        if (penWidth < 3) {
            penWidth = 3;
        }
        return penWidth;
    }

    function normalizeDegrees(degrees) {
        if (degrees < 0) {
            return degrees + 360;
        }
        return degrees;
    }

    // Scroll position along the right edge, spanning the height of the rows: an arc on round
    // screens, a bar on rectangular ones. It stays clear of a subscreen.
    function drawScrollIndicator(dc, width, height, trackTop, trackBottom, firstIndex, visibleRows, count) as Void {
        var penWidth = getScrollPenWidth(width);
        var subscreen = getSubscreen();
        if (subscreen != null && width - penWidth > subscreen.x && trackTop < subscreen.y + subscreen.height) {
            trackTop = subscreen.y + subscreen.height;
        }
        if (trackBottom - trackTop < penWidth * 2) {
            return;
        }

        if (isRectangleScreen()) {
            var barX = width - penWidth - (penWidth / 2);
            var trackHeight = trackBottom - trackTop;
            var thumbTop = trackTop + ((trackHeight * firstIndex) / count);
            var thumbHeight = (trackHeight * visibleRows) / count;
            if (thumbHeight < penWidth * 2) {
                thumbHeight = penWidth * 2;
            }
            if (thumbTop + thumbHeight > trackBottom) {
                thumbTop = trackBottom - thumbHeight;
            }

            dc.setColor(SCROLL_TRACK_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(barX, trackTop, penWidth, trackHeight);
            dc.setColor(SCROLL_THUMB_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(barX, thumbTop, penWidth, thumbHeight);
            return;
        }

        var centerX = width / 2;
        var centerY = height / 2;
        var radius = getRadius(width, height) - (penWidth / 2) - 1;
        var topRatio = (centerY - trackTop).toFloat() / radius;
        var bottomRatio = (trackBottom - centerY).toFloat() / radius;
        if (topRatio > 1.0) {
            topRatio = 1.0;
        }
        if (bottomRatio > 1.0) {
            bottomRatio = 1.0;
        }

        // Angles grow counter-clockwise from 3 o'clock; the track runs clockwise downwards.
        var startDegrees = Math.toDegrees(Math.asin(topRatio)).toNumber();
        var endDegrees = -Math.toDegrees(Math.asin(bottomRatio)).toNumber();
        var span = startDegrees - endDegrees;
        if (span < MIN_THUMB_DEGREES * 2) {
            return;
        }

        var thumbStart = startDegrees - ((span * firstIndex) / count);
        var thumbEnd = startDegrees - ((span * (firstIndex + visibleRows)) / count);
        if (thumbStart - thumbEnd < MIN_THUMB_DEGREES) {
            thumbEnd = thumbStart - MIN_THUMB_DEGREES;
        }
        if (thumbEnd < endDegrees) {
            thumbEnd = endDegrees;
            thumbStart = endDegrees + MIN_THUMB_DEGREES;
        }

        dc.setPenWidth(penWidth);
        dc.setColor(SCROLL_TRACK_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius, Graphics.ARC_CLOCKWISE, normalizeDegrees(startDegrees), normalizeDegrees(endDegrees));
        dc.setColor(SCROLL_THUMB_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius, Graphics.ARC_CLOCKWISE, normalizeDegrees(thumbStart), normalizeDegrees(thumbEnd));
        dc.setPenWidth(1);
    }

    // Message for an empty timeline, centred in [top, bottom] in the largest font that fits.
    function drawEmptyMessage(dc, width, height, top, bottom, text) as Void {
        var centerY = height / 2;
        var font = Graphics.FONT_XTINY;
        var textY = top + ((bottom - top - dc.getFontHeight(font)) / 2);
        for (var i = 0; i < ROW_FONT_COUNT; i += 1) {
            var candidate = getRowFont(i);
            var fontHeight = dc.getFontHeight(candidate);
            var candidateY = top + ((bottom - top - fontHeight) / 2);
            var halfWidth = (dc.getTextWidthInPixels(text, candidate) / 2) + getSidePadding(width);

            var fits = halfWidth <= width / 2;
            if (fits && !isRectangleScreen()) {
                var reachY = centerY - candidateY;
                if (candidateY + fontHeight - centerY > reachY) {
                    reachY = candidateY + fontHeight - centerY;
                }
                fits = getRoundBandHalfHeight(width, height, halfWidth) >= reachY;
            }
            if (fits) {
                font = candidate;
                textY = candidateY;
                break;
            }
        }

        dc.setColor(OTHER_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, textY, font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
