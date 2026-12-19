using Toybox.Graphics;
using Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

class UrbanFootballGoalieModeView extends WatchUi.View {

    const OPTION_ROW_SPACING_TWO = 66;
    const OPTION_ROW_SPACING_THREE = 50;
    // 260 px reference values (small-screen tier) used to scale taller screens.
    const REFERENCE_FIRST_OPTION_Y_TWO = 82;
    const REFERENCE_ROW_SPACING_TWO = 62;
    const REFERENCE_FIRST_OPTION_Y_THREE = 76;
    const REFERENCE_ROW_SPACING_THREE = 46;
    const DIVIDER_MARGIN = 32;
    const DIVIDER_THICKNESS = 2;
    const MARKER_X = 36;
    const MARKER_WIDTH = 4;
    const MARKER_ABOVE_ROW = 8;
    const MARKER_EXTRA_HEIGHT = 10;
    const MARKER_LABEL_GAP = 4;

    var _selectedIndex = 0;
    var _title = null;
    var _yesLabel = null;
    var _noLabel = null;
    var _cancelLabel = null;
    var _showCancelOption = false;

    function initialize(initialEnabled, showCancelOption) {
        View.initialize();
        _title = WatchUi.loadResource(Rez.Strings.goalieModeTitle);
        _yesLabel = WatchUi.loadResource(Rez.Strings.goalieModeYes);
        _noLabel = WatchUi.loadResource(Rez.Strings.goalieModeNo);
        _cancelLabel = WatchUi.loadResource(Rez.Strings.goalieModeCancel);
        _showCancelOption = showCancelOption;

        if (initialEnabled) {
            _selectedIndex = 0;
        } else {
            _selectedIndex = 1;
        }
    }

    function isTimerEnabledSelection() {
        return _selectedIndex == 0;
    }

    function isCancelSelection() {
        return _showCancelOption && _selectedIndex == 2;
    }

    function getOptionCount() {
        if (_showCancelOption) {
            return 3;
        }
        return 2;
    }

    function moveSelection(step) as Void {
        var optionCount = getOptionCount();
        _selectedIndex += step;
        if (_selectedIndex < 0) {
            _selectedIndex = optionCount - 1;
        } else if (_selectedIndex >= optionCount) {
            _selectedIndex = 0;
        }

        WatchUi.requestUpdate();
    }

    function selectFromTap(y) as Void {
        var layout = getLayout(System.getDeviceSettings().screenHeight) as Lang.Array;
        var firstOptionY = layout[2];
        var rowSpacing = layout[3];
        var halfRowHeight = Graphics.getFontHeight(layout[4]) / 2;
        var optionCount = getOptionCount();

        // Closest row centre, so a tap lands on the row drawn under the finger.
        var closestIndex = 0;
        var closestDistance = 9999;
        for (var i = 0; i < optionCount; i += 1) {
            var rowY = firstOptionY + (rowSpacing * i) + halfRowHeight;
            var distance = y - rowY;
            if (distance < 0) {
                distance = -distance;
            }

            if (distance < closestDistance) {
                closestDistance = distance;
                closestIndex = i;
            }
        }

        _selectedIndex = closestIndex;
        WatchUi.requestUpdate();
    }

    // [titleY, dividerY, firstOptionY, rowSpacing, rowFont]
    function getLayout(height) {
        if (UrbanFootballLayout.isScaled(height)) {
            if (_showCancelOption) {
                return UrbanFootballLayout.getOptionListLayout(height, 3, REFERENCE_FIRST_OPTION_Y_THREE, REFERENCE_ROW_SPACING_THREE);
            }
            return UrbanFootballLayout.getOptionListLayout(height, 2, REFERENCE_FIRST_OPTION_Y_TWO, REFERENCE_ROW_SPACING_TWO);
        }

        var titleY = 24;
        var dividerY = 68;
        if (height < 280) {
            titleY = 20;
            dividerY = 60;
        }
        return [titleY, dividerY, getFixedFirstOptionY(height), getFixedOptionRowSpacing(height), Graphics.FONT_LARGE];
    }

    function getFixedFirstOptionY(height) {
        if (_showCancelOption) {
            if (height < 280) {
                return 76;
            }
            return 86;
        }

        if (height < 280) {
            return 82;
        }
        return 94;
    }

    function getFixedOptionRowSpacing(height) {
        if (_showCancelOption) {
            if (height < 280) {
                return 46;
            }
            return OPTION_ROW_SPACING_THREE;
        }

        if (height < 280) {
            return 62;
        }
        return OPTION_ROW_SPACING_TWO;
    }

    function drawOptionRow(dc, width, height, rowY, rowFont, rowHeight, label, isSelected) as Void {
        var centerX = width / 2;
        if (isSelected) {
            var markerY = rowY - UrbanFootballLayout.scaleY(MARKER_ABOVE_ROW, height);
            var markerHeight = rowHeight + UrbanFootballLayout.scaleY(MARKER_EXTRA_HEIGHT, height);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(
                UrbanFootballLayout.scaleX(MARKER_X, width, height),
                markerY,
                UrbanFootballLayout.scaleX(MARKER_WIDTH, width, height),
                markerHeight
            );
        } else {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        }
        // Long labels stay clear of the selection marker on both sides.
        var markerRight = UrbanFootballLayout.scaleX(MARKER_X + MARKER_WIDTH + MARKER_LABEL_GAP, width, height);
        UrbanFootballLayout.drawFittedTextWithin(dc, centerX, rowY, rowFont, label, width, height, 2 * (centerX - markerRight));
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var layout = getLayout(height) as Lang.Array;
        var titleY = layout[0];
        var dividerY = layout[1];
        var firstOptionY = layout[2];
        var rowSpacing = layout[3];
        var rowFont = layout[4];

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var centerX = width / 2;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawTitle(dc, centerX, titleY, width, height);

        var dividerMargin = UrbanFootballLayout.scaleX(DIVIDER_MARGIN, width, height);
        dc.fillRectangle(dividerMargin, dividerY, width - (dividerMargin * 2), UrbanFootballLayout.scaleY(DIVIDER_THICKNESS, height));

        var rowHeight = dc.getFontHeight(rowFont);
        drawOptionRow(dc, width, height, firstOptionY, rowFont, rowHeight, _yesLabel, _selectedIndex == 0);
        drawOptionRow(dc, width, height, firstOptionY + rowSpacing, rowFont, rowHeight, _noLabel, _selectedIndex == 1);
        if (_showCancelOption) {
            drawOptionRow(dc, width, height, firstOptionY + (rowSpacing * 2), rowFont, rowHeight, _cancelLabel, _selectedIndex == 2);
        }
    }

    // Questions built on this screen can fit their own title differently.
    function drawTitle(dc, centerX, titleY, width, height) as Void {
        UrbanFootballLayout.drawFittedText(dc, centerX, titleY, Graphics.FONT_MEDIUM, _title, width, height);
    }
}
