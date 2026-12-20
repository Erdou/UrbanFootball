using Toybox.Graphics;
using Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

class UrbanFootballEnvironmentView extends WatchUi.View {

    const OPTION_ROW_SPACING = 66;
    const OPTION_COUNT = 2;
    const REFERENCE_FIRST_OPTION_Y = 82;
    const DIVIDER_MARGIN = 42;
    const DIVIDER_THICKNESS = 2;
    const MARKER_X = 36;
    const MARKER_WIDTH = 4;
    const MARKER_ABOVE_ROW = 8;
    const MARKER_EXTRA_HEIGHT = 10;
    const MARKER_LABEL_GAP = 4;

    var _selectedIndex = 0;
    var _title = null;
    var _outdoorLabel = null;
    var _indoorLabel = null;

    // Outdoor is preselected at launch; coming back from a later question shows the answer given.
    function initialize(initialIsOutdoor) {
        View.initialize();
        _title = WatchUi.loadResource(Rez.Strings.environmentTypeTitle);
        _outdoorLabel = WatchUi.loadResource(Rez.Strings.environmentOutdoor);
        _indoorLabel = WatchUi.loadResource(Rez.Strings.environmentIndoor);
        _selectedIndex = initialIsOutdoor ? 0 : 1;
    }

    function getSelectedIsOutdoor() {
        return _selectedIndex == 0;
    }

    function moveSelection(step) as Void {
        _selectedIndex += step;
        if (_selectedIndex < 0) {
            _selectedIndex = 1;
        } else if (_selectedIndex > 1) {
            _selectedIndex = 0;
        }

        WatchUi.requestUpdate();
    }

    function selectFromTap(y) as Void {
        var layout = getLayout(System.getDeviceSettings().screenHeight) as Lang.Array;
        // Halfway between the two row centres, so a tap lands on the row drawn under the finger.
        var midpoint = layout[2] + (layout[3] / 2) + (Graphics.getFontHeight(layout[4]) / 2);
        if (y < midpoint) {
            _selectedIndex = 0;
        } else {
            _selectedIndex = 1;
        }
        WatchUi.requestUpdate();
    }

    // [titleY, dividerY, firstOptionY, rowSpacing, rowFont]
    function getLayout(height) {
        if (UrbanFootballLayout.isScaled(height)) {
            return UrbanFootballLayout.getOptionListLayout(height, OPTION_COUNT, REFERENCE_FIRST_OPTION_Y, OPTION_ROW_SPACING);
        }
        if (height < 280) {
            return [20, 60, 82, OPTION_ROW_SPACING, Graphics.FONT_LARGE];
        }
        return [24, 68, 94, OPTION_ROW_SPACING, Graphics.FONT_LARGE];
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
        UrbanFootballLayout.drawFittedTitle(dc, centerX, titleY, Graphics.FONT_MEDIUM, _title, width, height);

        var dividerMargin = UrbanFootballLayout.scaleX(DIVIDER_MARGIN, width, height);
        dc.fillRectangle(dividerMargin, dividerY, width - (dividerMargin * 2), UrbanFootballLayout.scaleY(DIVIDER_THICKNESS, height));

        var rowHeight = dc.getFontHeight(rowFont);
        drawOptionRow(dc, width, height, firstOptionY, rowFont, rowHeight, _outdoorLabel, _selectedIndex == 0);
        drawOptionRow(dc, width, height, firstOptionY + rowSpacing, rowFont, rowHeight, _indoorLabel, _selectedIndex == 1);
    }
}
