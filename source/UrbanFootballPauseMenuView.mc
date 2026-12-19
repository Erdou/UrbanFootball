using Toybox.Activity;
using Toybox.Application;
using Toybox.Graphics;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

class UrbanFootballPauseMenuView extends WatchUi.View {

    const RING_COLOR = Graphics.COLOR_RED;
    const RING_PEN_WIDTH = 6;
    const RING_EDGE_BLEED = 2;
    const CLOCK_RING_CLEARANCE = 2;
    const MENU_ITEM_COUNT = 4;
    const TIMER_TITLE_Y = 18;
    const TIMER_Y = 36;
    const ITEM_START_Y = 98;
    const ITEM_SPACING = 40;
    const VISIBLE_ITEM_COUNT = 3;
    // 260 px reference gaps used on scaled screens.
    const TIMER_TO_FIRST_ITEM_GAP = 22;
    const TIGHT_TIMER_TO_FIRST_ITEM_GAP = 6;
    const ITEM_GAP = 3;
    const ITEM_ICON_X = 52;
    const ITEM_TEXT_X = 78;
    const ITEM_MARKER_X = 34;
    const ITEM_ICON_SIZE = 18;
    const DISCARD_ICON_SIZE = 16;
    const MATCHES_ICON_SIZE = 18;
    const CLOCK_CLEARANCE = 4;

    var _selectedIndex = 0;
    // Last drawn layout, also used to map taps to rows.
    var _timerTitleY = TIMER_TITLE_Y;
    var _timerY = TIMER_Y;
    var _itemStartY = ITEM_START_Y;
    var _itemSpacing = ITEM_SPACING;
    var _visibleItemCount = VISIBLE_ITEM_COUNT;
    var _itemBottomLimit = null;
    var _timerFont = Graphics.FONT_LARGE;
    var _rowFont = Graphics.FONT_MEDIUM;
    var _resumeLabel = null;
    var _saveLabel = null;
    var _discardLabel = null;
    var _matchesLabel = null;
    var _timerTitle = null;
    var _clockRenderer;

    function initialize() {
        View.initialize();

        _resumeLabel = WatchUi.loadResource(Rez.Strings.pauseMenuResume);
        _saveLabel = WatchUi.loadResource(Rez.Strings.pauseMenuSave);
        _discardLabel = WatchUi.loadResource(Rez.Strings.pauseMenuDiscard);
        _matchesLabel = WatchUi.loadResource(Rez.Strings.matchListTitle);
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

    function selectFromTap(y) as Void {
        var scrollOffset = getScrollOffset();
        var maxOffset = MENU_ITEM_COUNT - _visibleItemCount;
        var closestIndex = 0;
        var closestDistance = 9999;
        // Compare with row centres so a tap lands on the row drawn under the finger.
        var halfRowHeight = Graphics.getFontHeight(_rowFont) / 2;
        for (var i = 0; i < _visibleItemCount; i += 1) {
            var rowY = _itemStartY + (i * _itemSpacing) + halfRowHeight;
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
            var peekY = _itemStartY + (_visibleItemCount * _itemSpacing) + halfRowHeight;
            var peekDistance = y - peekY;
            if (peekDistance < 0) {
                peekDistance = -peekDistance;
            }
            if (peekDistance < closestDistance) {
                closestDistance = peekDistance;
                closestIndex = scrollOffset + _visibleItemCount;
            }
        }

        if (closestIndex >= MENU_ITEM_COUNT) {
            closestIndex = MENU_ITEM_COUNT - 1;
        }
        _selectedIndex = closestIndex;
        WatchUi.requestUpdate();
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

    function isMatchesSelection() {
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
        return _matchesLabel;
    }

    function getScrollOffset() {
        var offset = _selectedIndex - (_visibleItemCount - 1);
        if (offset < 0) {
            return 0;
        }

        var maxOffset = MENU_ITEM_COUNT - _visibleItemCount;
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

    // Proportions match the 18 px reference icon: 4 px shaft, 2 px offsets, 3 px tray.
    function drawSaveIcon(dc, x, y, size) as Void {
        var half = size / 2;
        var offset = size / 9;
        var shaftHeight = size - (size / 3);
        var shaftWidth = (size * 4) / 18;
        var trayWidth = size + (size / 3);

        dc.fillRectangle(x - (shaftWidth / 2), y - half, shaftWidth, shaftHeight);
        dc.fillPolygon([
            [x - half, y + offset],
            [x + half, y + offset],
            [x, y + half]
        ]);
        dc.fillRectangle(x - (trayWidth / 2), y + half + offset, trayWidth, size / 6);
    }

    // 3 px strokes on the 16 px reference icon.
    function drawDiscardIcon(dc, x, y, size) as Void {
        var half = size / 2;
        dc.setPenWidth((size * 3) / 16);
        dc.drawLine(x - half, y - half, x + half, y + half);
        dc.drawLine(x - half, y + half, x + half, y - half);
        dc.setPenWidth(1);
    }

    // List glyph: three bars, one per match played.
    function drawMatchesIcon(dc, x, y, size) as Void {
        var half = size / 2;
        var barHeight = (size * 3) / 18;
        if (barHeight < 2) {
            barHeight = 2;
        }
        var step = (size - barHeight) / 2;
        for (var i = 0; i < 3; i += 1) {
            dc.fillRectangle(x - half, y - half + (i * step), size, barHeight);
        }
    }

    function drawMenuRow(dc, width, height, rowY, rowFont, rowHeight, label, isSelected, iconType) as Void {
        var iconX = UrbanFootballLayout.scaleX(ITEM_ICON_X, width, height);
        var textX = UrbanFootballLayout.scaleX(ITEM_TEXT_X, width, height);
        if (isSelected) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(
                UrbanFootballLayout.scaleX(ITEM_MARKER_X, width, height),
                rowY - UrbanFootballLayout.scaleY(2, height),
                UrbanFootballLayout.scaleX(4, width, height),
                rowHeight + UrbanFootballLayout.scaleY(4, height)
            );
        } else {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        }

        var iconCenterY = rowY + (rowHeight / 2) + UrbanFootballLayout.scaleY(1, height);
        var iconSize = UrbanFootballLayout.scaleX(ITEM_ICON_SIZE, width, height);
        if (iconType == 0) {
            drawPlayIcon(dc, iconX, iconCenterY, iconSize);
        } else if (iconType == 1) {
            drawSaveIcon(dc, iconX, iconCenterY, iconSize);
        } else if (iconType == 2) {
            drawDiscardIcon(dc, iconX, iconCenterY, UrbanFootballLayout.scaleX(DISCARD_ICON_SIZE, width, height));
        } else {
            drawMatchesIcon(dc, iconX, iconCenterY, UrbanFootballLayout.scaleX(MATCHES_ICON_SIZE, width, height));
        }

        // Long labels step down a font size rather than run under the ring.
        var maxTextWidth = (width / 2) + getRingInnerHalfWidth(width, height, rowY + rowHeight) - textX;
        var labelFont = UrbanFootballLayout.fitFont(dc, label, rowFont, maxTextWidth, height);
        var labelY = rowY + ((rowHeight - dc.getFontHeight(labelFont)) / 2);
        dc.drawText(textX, labelY, labelFont, label, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function getRingPenWidth(width, height) {
        return UrbanFootballLayout.scaleX(RING_PEN_WIDTH, width, height);
    }

    function getRingRadius(width, height) {
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        return (minDimension / 2) - (getRingPenWidth(width, height) / 2) + UrbanFootballLayout.scaleX(RING_EDGE_BLEED, width, height);
    }

    function getRingInnerRadius(width, height) {
        return getRingRadius(width, height) - (getRingPenWidth(width, height) / 2);
    }

    // Half width inside the ring at row y.
    function getRingInnerHalfWidth(width, height, y) {
        var radius = getRingInnerRadius(width, height);
        var dy = y - (height / 2);
        if (dy < 0) {
            dy = -dy;
        }
        if (dy >= radius) {
            return 0;
        }
        return Math.sqrt((radius * radius) - (dy * dy)).toNumber();
    }

    function hasHiddenItems() {
        return _visibleItemCount < MENU_ITEM_COUNT;
    }

    // Tries a timer font, row font and gap set; keeps it when all rows stay above the limit.
    function tryLayout(height, timerFont, rowFont, tightGaps) {
        var rowHeight = Graphics.getFontHeight(rowFont);
        var timerBottom = _timerY + Graphics.getFontHeight(timerFont);
        var itemStartY = timerBottom + UrbanFootballLayout.scaleY(TIGHT_TIMER_TO_FIRST_ITEM_GAP, height);
        var itemSpacing = rowHeight + UrbanFootballLayout.scaleY(ITEM_GAP, height);
        if (!tightGaps) {
            itemStartY = UrbanFootballLayout.scaleY(ITEM_START_Y, height);
            if (itemStartY < timerBottom + UrbanFootballLayout.scaleY(TIMER_TO_FIRST_ITEM_GAP, height)) {
                itemStartY = timerBottom + UrbanFootballLayout.scaleY(TIMER_TO_FIRST_ITEM_GAP, height);
            }
            if (itemSpacing < UrbanFootballLayout.scaleY(ITEM_SPACING, height)) {
                itemSpacing = UrbanFootballLayout.scaleY(ITEM_SPACING, height);
            }
        }

        if ((itemStartY + (itemSpacing * (MENU_ITEM_COUNT - 1)) + rowHeight) > _itemBottomLimit) {
            return false;
        }
        _timerFont = timerFont;
        _rowFont = rowFont;
        _itemStartY = itemStartY;
        _itemSpacing = itemSpacing;
        _visibleItemCount = MENU_ITEM_COUNT;
        return true;
    }

    // Places the timer and menu rows. Scaled screens keep the reference gaps around the real font
    // heights, as long as every row icon stays inside the ring and above the clock. Otherwise the
    // gaps tighten, then the rows and the timer use smaller fonts. Only when nothing fits (very tall
    // CJK fonts on small rectangular screens) do the last rows scroll into view.
    function updateLayout(width, height, clockTop) as Void {
        _timerFont = Graphics.FONT_LARGE;
        _rowFont = Graphics.FONT_MEDIUM;
        if (!UrbanFootballLayout.isScaled(height)) {
            _timerTitleY = TIMER_TITLE_Y;
            _timerY = TIMER_Y;
            _itemStartY = ITEM_START_Y;
            _itemSpacing = ITEM_SPACING;
            _visibleItemCount = VISIBLE_ITEM_COUNT;
            _itemBottomLimit = null;
            return;
        }

        _timerTitleY = UrbanFootballLayout.scaleY(TIMER_TITLE_Y, height);
        // Like the reference, the timer may start on the last pixel row of the title line.
        _timerY = UrbanFootballLayout.scaleY(TIMER_Y, height);
        var minTimerY = _timerTitleY + Graphics.getFontHeight(Graphics.FONT_XTINY) - UrbanFootballLayout.scaleY(1, height);
        if (_timerY < minTimerY) {
            _timerY = minTimerY;
        }

        var iconLeft = UrbanFootballLayout.scaleX(ITEM_ICON_X, width, height) - (UrbanFootballLayout.scaleX(ITEM_ICON_SIZE, width, height) / 2);
        _itemBottomLimit = UrbanFootballLayout.getCircleBottomAt(height, getRingInnerRadius(width, height), (width / 2) - iconLeft);
        if (clockTop != null && (clockTop - CLOCK_CLEARANCE) < _itemBottomLimit) {
            _itemBottomLimit = clockTop - CLOCK_CLEARANCE;
        }

        var timerFonts = [Graphics.FONT_LARGE, Graphics.FONT_LARGE, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM];
        var rowFonts = [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_TINY];
        for (var i = 0; i < timerFonts.size(); i += 1) {
            if (tryLayout(height, timerFonts[i], rowFonts[i], false) || tryLayout(height, timerFonts[i], rowFonts[i], true)) {
                return;
            }
        }

        // Nothing fits: keep the smallest fonts and tight gaps, and scroll the remaining rows.
        var rowHeight = Graphics.getFontHeight(Graphics.FONT_TINY);
        _timerFont = Graphics.FONT_MEDIUM;
        _rowFont = Graphics.FONT_TINY;
        _itemStartY = _timerY + Graphics.getFontHeight(Graphics.FONT_MEDIUM) + UrbanFootballLayout.scaleY(TIGHT_TIMER_TO_FIRST_ITEM_GAP, height);
        _itemSpacing = rowHeight + UrbanFootballLayout.scaleY(ITEM_GAP, height);
        _visibleItemCount = MENU_ITEM_COUNT;
        while (_visibleItemCount > 1 && (_itemStartY + (_itemSpacing * (_visibleItemCount - 1)) + rowHeight) > _itemBottomLimit) {
            _visibleItemCount -= 1;
        }
    }

    function drawOuterRing(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var ringRadius = getRingRadius(width, height);

        dc.setColor(RING_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(getRingPenWidth(width, height));
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var app = Application.getApp() as UrbanFootballApp;
        var timeText = null;
        var clockTop = null;
        if (app.isTimeOfDayVisible()) {
            timeText = _clockRenderer.formatClockTime(System.getClockTime(), System.getDeviceSettings().is24Hour);
            var clockRadius = getRingRadius(width, height) - (getRingPenWidth(width, height) / 2) - UrbanFootballLayout.scaleX(CLOCK_RING_CLEARANCE, width, height);
            clockTop = _clockRenderer.getTopInsideCircle(dc, height, clockRadius, timeText);
        }

        updateLayout(width, height, clockTop);
        var rowFont = _rowFont;
        var rowHeight = dc.getFontHeight(rowFont);
        var scrollOffset = getScrollOffset();
        var maxOffset = MENU_ITEM_COUNT - _visibleItemCount;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var timerText = formatActivityTime();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        UrbanFootballLayout.drawFittedText(dc, centerX, _timerTitleY, Graphics.FONT_XTINY, _timerTitle, width, height);
        dc.drawText(centerX, _timerY, _timerFont, timerText, Graphics.TEXT_JUSTIFY_CENTER);

        for (var i = 0; i < _visibleItemCount; i += 1) {
            var itemIndex = scrollOffset + i;
            if (itemIndex >= MENU_ITEM_COUNT) {
                break;
            }
            var rowY = _itemStartY + (i * _itemSpacing);
            drawMenuRow(dc, width, height, rowY, rowFont, rowHeight, getLabelForIndex(itemIndex), _selectedIndex == itemIndex, itemIndex);
        }

        // Show a cropped preview of the next item so users can see the list continues.
        if (scrollOffset < maxOffset) {
            var peekIndex = scrollOffset + _visibleItemCount;
            var peekY = _itemStartY + (_visibleItemCount * _itemSpacing);
            // Fixed layouts have no row limit, but the preview must still stop above the clock.
            var peekLimit = _itemBottomLimit;
            if (peekLimit == null && clockTop != null) {
                peekLimit = clockTop - CLOCK_CLEARANCE;
            }
            if (peekLimit == null) {
                drawMenuRow(dc, width, height, peekY, rowFont, rowHeight, getLabelForIndex(peekIndex), false, peekIndex);
            } else if ((peekLimit - peekY) >= (rowHeight / 3)) {
                dc.setClip(0, peekY, width, peekLimit - peekY);
                drawMenuRow(dc, width, height, peekY, rowFont, rowHeight, getLabelForIndex(peekIndex), false, peekIndex);
                dc.clearClip();
            }
        }

        if (clockTop != null) {
            _clockRenderer.drawFooter(dc, width, clockTop, timeText, Graphics.COLOR_WHITE);
        }

        // Draw the ring last so it stays visually on top, like Garmin pause UI.
        drawOuterRing(dc, width, height);
    }
}
