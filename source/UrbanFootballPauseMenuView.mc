using Toybox.Activity;
using Toybox.Application;
using Toybox.Graphics;
using Toybox.System;
using Toybox.WatchUi;

class UrbanFootballPauseMenuView extends WatchUi.View {

    const RING_COLOR = Graphics.COLOR_RED;
    const RING_PEN_WIDTH = 6;
    const RING_EDGE_BLEED = 2;
    const CLOCK_RING_CLEARANCE = 2;
    const MENU_ITEM_COUNT = 4;
    const ITEM_START_Y = 98;
    const ITEM_SPACING = 40;
    const VISIBLE_ITEM_COUNT = 3;
    const PEEK_ICON_SIZE = 18;

    var _selectedIndex = 0;
    var _resumeLabel = null;
    var _saveLabel = null;
    var _discardLabel = null;
    var _goalsLabel = null;
    var _timerTitle = null;
    var _nextItemShownAsArrow = false;
    var _clockRenderer;

    function initialize() {
        View.initialize();

        _resumeLabel = WatchUi.loadResource(Rez.Strings.pauseMenuResume);
        _saveLabel = WatchUi.loadResource(Rez.Strings.pauseMenuSave);
        _discardLabel = WatchUi.loadResource(Rez.Strings.pauseMenuDiscard);
        _goalsLabel = WatchUi.loadResource(Rez.Strings.goalTimelineTitle);
        _timerTitle = WatchUi.loadResource(Rez.Strings.pauseMenuTimerTitle);
        _clockRenderer = new UrbanFootballClockRenderer();
    }

    function moveSelection(step) as Void {
        _selectedIndex += step;
        if (_selectedIndex < 0) {
            _selectedIndex = MENU_ITEM_COUNT - 1;
        } else if (_selectedIndex >= MENU_ITEM_COUNT) {
            _selectedIndex = 0;
        }

        WatchUi.requestUpdate();
    }

    function resetSelection() as Void {
        _selectedIndex = 0;
    }

    // Selects the row nearest to y. Returns false when the tap landed on the "more" arrow:
    // the next item is then only selected (the list scrolls), not opened unseen.
    function selectFromTap(y) {
        var scrollOffset = getScrollOffset();
        var maxOffset = MENU_ITEM_COUNT - VISIBLE_ITEM_COUNT;
        var closestIndex = 0;
        var closestDistance = 9999;
        for (var i = 0; i < VISIBLE_ITEM_COUNT; i += 1) {
            var rowY = ITEM_START_Y + (i * ITEM_SPACING);
            var distance = y - rowY;
            if (distance < 0) {
                distance = -distance;
            }
            if (distance < closestDistance) {
                closestDistance = distance;
                closestIndex = scrollOffset + i;
            }
        }

        if (scrollOffset < maxOffset) {
            var peekY = ITEM_START_Y + (VISIBLE_ITEM_COUNT * ITEM_SPACING);
            var peekDistance = y - peekY;
            if (peekDistance < 0) {
                peekDistance = -peekDistance;
            }
            if (peekDistance < closestDistance) {
                closestDistance = peekDistance;
                closestIndex = scrollOffset + VISIBLE_ITEM_COUNT;
            }
        }

        if (closestIndex >= MENU_ITEM_COUNT) {
            closestIndex = MENU_ITEM_COUNT - 1;
        }
        var tappedArrow = _nextItemShownAsArrow && closestIndex == scrollOffset + VISIBLE_ITEM_COUNT;
        _selectedIndex = closestIndex;
        WatchUi.requestUpdate();
        return !tappedArrow;
    }

    function isResumeSelection() {
        return _selectedIndex == 0;
    }

    function isSaveSelection() {
        return _selectedIndex == 1;
    }

    function isDiscardSelection() {
        return _selectedIndex == 2;
    }

    function isGoalsSelection() {
        return _selectedIndex == 3;
    }

    function setSelectionIndex(index) as Void {
        if (index == null || index < 0) {
            _selectedIndex = 0;
        } else if (index >= MENU_ITEM_COUNT) {
            _selectedIndex = MENU_ITEM_COUNT - 1;
        } else {
            _selectedIndex = index;
        }
    }

    function getLabelForIndex(index) {
        if (index == 0) {
            return _resumeLabel;
        } else if (index == 1) {
            return _saveLabel;
        } else if (index == 2) {
            return _discardLabel;
        }
        return _goalsLabel;
    }

    function getScrollOffset() {
        var offset = _selectedIndex - (VISIBLE_ITEM_COUNT - 1);
        if (offset < 0) {
            return 0;
        }

        var maxOffset = MENU_ITEM_COUNT - VISIBLE_ITEM_COUNT;
        if (offset > maxOffset) {
            return maxOffset;
        }
        return offset;
    }

    function formatActivityTime() {
        var info = Activity.getActivityInfo();
        var totalMs = 0;
        if (info != null) {
            if (info.timerTime != null) {
                totalMs = info.timerTime;
            } else if (info.elapsedTime != null) {
                totalMs = info.elapsedTime;
            }
        }

        var totalSeconds = totalMs / 1000;
        if (totalSeconds < 0) {
            totalSeconds = 0;
        }

        var hours = totalSeconds / 3600;
        var minutes = (totalSeconds % 3600) / 60;
        var seconds = totalSeconds % 60;

        if (hours > 0) {
            return hours.toString() + ":" + minutes.format("%02d") + ":" + seconds.format("%02d");
        }

        return minutes.toString() + ":" + seconds.format("%02d");
    }

    function drawPlayIcon(dc, x, y, size) as Void {
        var half = size / 2;
        dc.fillPolygon([
            [x - (half / 2), y - half],
            [x + half, y],
            [x - (half / 2), y + half]
        ]);
    }

    function drawSaveIcon(dc, x, y, size) as Void {
        var half = size / 2;
        var shaftHeight = size - 6;
        var shaftWidth = 4;
        var trayWidth = size + 6;

        dc.fillRectangle(x - (shaftWidth / 2), y - half, shaftWidth, shaftHeight);
        dc.fillPolygon([
            [x - half, y + 2],
            [x + half, y + 2],
            [x, y + half]
        ]);
        dc.fillRectangle(x - (trayWidth / 2), y + half + 2, trayWidth, 3);
    }

    function drawDiscardIcon(dc, x, y, size) as Void {
        var half = size / 2;
        dc.setPenWidth(3);
        dc.drawLine(x - half, y - half, x + half, y + half);
        dc.drawLine(x - half, y + half, x + half, y - half);
        dc.setPenWidth(1);
    }

    // Timeline glyph: a spine with goals ticked on alternating sides.
    function drawGoalsIcon(dc, x, y, size) as Void {
        var half = size / 2;
        var tickLength = half - 1;
        var step = size / 3;
        dc.fillRectangle(x - 1, y - half, 3, size);
        dc.fillRectangle(x - tickLength - 1, y - half + 1, tickLength, 3);
        dc.fillRectangle(x + 2, y - half + 1 + step, tickLength, 3);
        dc.fillRectangle(x - tickLength - 1, y - half + 1 + (step * 2), tickLength, 3);
    }

    function drawMenuRow(dc, textX, iconX, rowY, rowFont, rowHeight, label, isSelected, iconType) as Void {
        if (isSelected) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(34, rowY - 2, 4, rowHeight + 4);
        } else {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        }

        var iconCenterY = rowY + (rowHeight / 2) + 1;
        if (iconType == 0) {
            drawPlayIcon(dc, iconX, iconCenterY, 18);
        } else if (iconType == 1) {
            drawSaveIcon(dc, iconX, iconCenterY, 18);
        } else if (iconType == 2) {
            drawDiscardIcon(dc, iconX, iconCenterY, 16);
        } else {
            drawGoalsIcon(dc, iconX, iconCenterY, 18);
        }

        dc.drawText(textX, rowY, rowFont, label, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function isInsideRadius(x, y, width, height, radius) {
        var dx = x - (width / 2);
        var dy = y - (height / 2);
        return (dx * dx) + (dy * dy) <= radius * radius;
    }

    // Small downward arrow centred in [top, bottom]; skipped when there is no room.
    function drawMoreArrow(dc, centerX, top, bottom, rowHeight) as Void {
        var arrowHeight = rowHeight / 4;
        if (arrowHeight < 4) {
            arrowHeight = 4;
        }
        if (bottom - top < arrowHeight) {
            return;
        }

        var arrowTop = top + ((bottom - top - arrowHeight) / 2);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [centerX - arrowHeight, arrowTop],
            [centerX + arrowHeight, arrowTop],
            [centerX, arrowTop + arrowHeight]
        ]);
    }

    function getRingRadius(width, height) {
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        return (minDimension / 2) - (RING_PEN_WIDTH / 2) + RING_EDGE_BLEED;
    }

    function drawOuterRing(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var ringRadius = getRingRadius(width, height);

        dc.setColor(RING_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(RING_PEN_WIDTH);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var rowFont = Graphics.FONT_MEDIUM;
        var rowHeight = dc.getFontHeight(rowFont);
        var scrollOffset = getScrollOffset();
        var maxOffset = MENU_ITEM_COUNT - VISIBLE_ITEM_COUNT;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var timerText = formatActivityTime();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, 18, Graphics.FONT_XTINY, _timerTitle, Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, 36, Graphics.FONT_LARGE, timerText, Graphics.TEXT_JUSTIFY_CENTER);

        var app = Application.getApp() as UrbanFootballApp;
        var timeText = null;
        var clockTop = null;
        if (app.isTimeOfDayVisible()) {
            timeText = _clockRenderer.formatClockTime(System.getClockTime(), System.getDeviceSettings().is24Hour);
            var clockRadius = getRingRadius(width, height) - (RING_PEN_WIDTH / 2) - CLOCK_RING_CLEARANCE;
            clockTop = _clockRenderer.getTopInsideCircle(dc, height, clockRadius, timeText);
        }

        var iconX = 52;
        var textX = 78;
        for (var i = 0; i < VISIBLE_ITEM_COUNT; i += 1) {
            var itemIndex = scrollOffset + i;
            if (itemIndex >= MENU_ITEM_COUNT) {
                break;
            }
            var rowY = ITEM_START_Y + (i * ITEM_SPACING);
            drawMenuRow(dc, textX, iconX, rowY, rowFont, rowHeight, getLabelForIndex(itemIndex), _selectedIndex == itemIndex, itemIndex);
        }

        // Preview the next item so users can see the list continues: the full row when it fits
        // inside the ring and above the time of day, otherwise a small arrow (no cut-off text).
        _nextItemShownAsArrow = false;
        if (scrollOffset < maxOffset) {
            var peekIndex = scrollOffset + VISIBLE_ITEM_COUNT;
            var peekY = ITEM_START_Y + (VISIBLE_ITEM_COUNT * ITEM_SPACING);
            var peekLabel = getLabelForIndex(peekIndex);
            var innerRadius = getRingRadius(width, height) - (RING_PEN_WIDTH / 2) - CLOCK_RING_CLEARANCE;
            var limitY = (height / 2) + innerRadius;
            if (clockTop != null && clockTop - CLOCK_RING_CLEARANCE < limitY) {
                limitY = clockTop - CLOCK_RING_CLEARANCE;
            }

            var rowLeft = iconX - (PEEK_ICON_SIZE / 2);
            var rowRight = textX + dc.getTextWidthInPixels(peekLabel, rowFont);
            var rowBottom = peekY + rowHeight;
            var rowFits = rowBottom <= limitY
                && isInsideRadius(rowLeft, peekY, width, height, innerRadius)
                && isInsideRadius(rowRight, peekY, width, height, innerRadius)
                && isInsideRadius(rowLeft, rowBottom, width, height, innerRadius)
                && isInsideRadius(rowRight, rowBottom, width, height, innerRadius);

            if (rowFits) {
                drawMenuRow(dc, textX, iconX, peekY, rowFont, rowHeight, peekLabel, false, peekIndex);
            } else {
                _nextItemShownAsArrow = true;
                var lastRowBottom = ITEM_START_Y + ((VISIBLE_ITEM_COUNT - 1) * ITEM_SPACING) + rowHeight;
                drawMoreArrow(dc, centerX, lastRowBottom, limitY, rowHeight);
            }
        }

        if (clockTop != null) {
            _clockRenderer.drawFooter(dc, width, clockTop, timeText, Graphics.COLOR_WHITE);
        }

        // Draw the ring last so it stays visually on top, like Garmin pause UI.
        drawOuterRing(dc, width, height);
    }
}
