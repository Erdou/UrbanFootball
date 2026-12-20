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
    // Resume, Save, Discard, Goals, Matches, Settings.
    const MENU_ITEM_COUNT = 6;
    const SETTINGS_ROW_INDEX = 5;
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
    const SETTINGS_ICON_SIZE = 18;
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
    var _goalsLabel = null;
    var _matchesLabel = null;
    var _settingsLabel = null;
    var _timerTitle = null;
    var _nextItemShownAsArrow = false;
    var _clockRenderer;

    function initialize() {
        View.initialize();

        _resumeLabel = WatchUi.loadResource(Rez.Strings.pauseMenuResume);
        _saveLabel = WatchUi.loadResource(Rez.Strings.pauseMenuSave);
        _discardLabel = WatchUi.loadResource(Rez.Strings.pauseMenuDiscard);
        _goalsLabel = WatchUi.loadResource(Rez.Strings.goalTimelineTitle);
        _matchesLabel = WatchUi.loadResource(Rez.Strings.matchListTitle);
        _settingsLabel = WatchUi.loadResource(Rez.Strings.settingsMenuTitle);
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
        var tappedArrow = _nextItemShownAsArrow && closestIndex == scrollOffset + _visibleItemCount;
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

    function isMatchesSelection() {
        return _selectedIndex == 4;
    }

    function isSettingsSelection() {
        return _selectedIndex == SETTINGS_ROW_INDEX;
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
        } else if (index == 3) {
            return _goalsLabel;
        } else if (index == 4) {
            return _matchesLabel;
        }
        return _settingsLabel;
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

    // Timeline glyph: a spine with goals ticked on alternating sides (3 px strokes at 18 px).
    function drawGoalsIcon(dc, x, y, size) as Void {
        var half = size / 2;
        var stroke = (size * 3) / 18;
        if (stroke < 2) {
            stroke = 2;
        }
        var tickLength = half - 1;
        var step = size / 3;
        dc.fillRectangle(x - (stroke / 2), y - half, stroke, size);
        dc.fillRectangle(x - tickLength - 1, y - half + 1, tickLength, stroke);
        dc.fillRectangle(x + 2, y - half + 1 + step, tickLength, stroke);
        dc.fillRectangle(x - tickLength - 1, y - half + 1 + (step * 2), tickLength, stroke);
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

    // True when a whole row (icon to end of label) lies inside the ring between y and y + rowHeight.
    function isRowInsideRing(dc, width, height, rowY, rowFont, rowHeight, label) {
        var rowLeft = UrbanFootballLayout.scaleX(ITEM_ICON_X, width, height) - (UrbanFootballLayout.scaleX(ITEM_ICON_SIZE, width, height) / 2);
        var rowRight = UrbanFootballLayout.scaleX(ITEM_TEXT_X, width, height) + dc.getTextWidthInPixels(label, rowFont);
        return isSpanInsideRing(width, height, rowY, rowLeft, rowRight)
            && isSpanInsideRing(width, height, rowY + rowHeight, rowLeft, rowRight);
    }

    function isSpanInsideRing(width, height, y, left, right) {
        var halfWidth = getRingInnerHalfWidth(width, height, y);
        return left >= (width / 2) - halfWidth && right <= (width / 2) + halfWidth;
    }

    // Lowest row a menu preview may reach: inside the ring and above the time of day.
    function getPreviewBottomLimit(width, height, clockTop) {
        if (_itemBottomLimit != null) {
            return _itemBottomLimit;
        }
        var limit = (height / 2) + getRingInnerRadius(width, height) - CLOCK_RING_CLEARANCE;
        if (clockTop != null && (clockTop - CLOCK_CLEARANCE) < limit) {
            limit = clockTop - CLOCK_CLEARANCE;
        }
        return limit;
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

    // Gear glyph (18 px reference): a ring with eight square teeth.
    function drawSettingsIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        var stroke = (3 * u).toNumber();
        if (stroke < 2) {
            stroke = 2;
        }
        dc.setPenWidth(stroke);
        dc.drawCircle(x, y, (5 * u).toNumber());
        dc.setPenWidth(1);
        for (var k = 0; k < 8; k += 1) {
            var angle = k * Math.PI / 4;
            var cosA = Math.cos(angle);
            var sinA = Math.sin(angle);
            // Tooth from 6 to 9 units out, 3.4 units wide.
            dc.fillPolygon([
                toothPoint(x, y, u, cosA, sinA, 6.0, -1.7),
                toothPoint(x, y, u, cosA, sinA, 9.0, -1.7),
                toothPoint(x, y, u, cosA, sinA, 9.0, 1.7),
                toothPoint(x, y, u, cosA, sinA, 6.0, 1.7)
            ]);
        }
    }

    // Point `radial` units out along (cosA, sinA) and `side` units across it, from (x, y).
    function toothPoint(x, y, unit, cosA, sinA, radial, side) {
        return [
            x + Math.round(((radial * cosA) - (side * sinA)) * unit).toNumber(),
            y + Math.round(((radial * sinA) + (side * cosA)) * unit).toNumber()
        ];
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
        } else if (iconType == 3) {
            drawGoalsIcon(dc, iconX, iconCenterY, iconSize);
        } else if (iconType == 4) {
            drawMatchesIcon(dc, iconX, iconCenterY, UrbanFootballLayout.scaleX(MATCHES_ICON_SIZE, width, height));
        } else {
            drawSettingsIcon(dc, iconX, iconCenterY, UrbanFootballLayout.scaleX(SETTINGS_ICON_SIZE, width, height));
        }

        // Long labels step down a font size rather than run under the ring.
        var maxTextWidth = (width / 2) + getRingInnerHalfWidth(width, height, rowY + rowHeight) - textX;
        var labelFont = UrbanFootballLayout.fitFont(dc, label, rowFont, maxTextWidth, height);
        if (iconType == SETTINGS_ROW_INDEX && !UrbanFootballLayout.isScaled(height) && UrbanFootballLayout.isRoundScreen()) {
            // Fixed-layout round screens (fenix 7 family) keep the row font, but some translations of
            // Settings are long ("Einstellungen"): that row alone steps down when it would run under
            // the ring, so the other rows keep their pixels.
            labelFont = UrbanFootballLayout.fitFontToWidth(dc, label, rowFont, maxTextWidth);
        }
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

        // Preview the next item so users can see the list continues: the whole row when it fits
        // inside the ring and above the time of day, otherwise a small arrow (no cut-off text).
        _nextItemShownAsArrow = false;
        if (scrollOffset < maxOffset) {
            var peekIndex = scrollOffset + _visibleItemCount;
            var peekY = _itemStartY + (_visibleItemCount * _itemSpacing);
            var peekLabel = getLabelForIndex(peekIndex);
            var previewLimit = getPreviewBottomLimit(width, height, clockTop);
            if (peekY + rowHeight <= previewLimit && isRowInsideRing(dc, width, height, peekY, rowFont, rowHeight, peekLabel)) {
                drawMenuRow(dc, width, height, peekY, rowFont, rowHeight, peekLabel, false, peekIndex);
            } else {
                _nextItemShownAsArrow = true;
                var lastRowBottom = _itemStartY + ((_visibleItemCount - 1) * _itemSpacing) + rowHeight;
                drawMoreArrow(dc, centerX, lastRowBottom, previewLimit, rowHeight);
            }
        }

        if (clockTop != null) {
            _clockRenderer.drawFooter(dc, width, clockTop, timeText, Graphics.COLOR_WHITE);
        }

        // Draw the ring last so it stays visually on top, like Garmin pause UI.
        drawOuterRing(dc, width, height);
    }
}
