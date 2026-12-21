import Toybox.Lang;
using Toybox.Graphics;
using Toybox.WatchUi;

// Draws the screens behind the pause menu's Settings row: the Settings menu itself (team colors,
// goalie timer, match screen layout, goal limit and foul counter, with their current values), the two
// sides with their color ("Colors"), and the list of colors to pick from for one side. Holds no state:
// the views own the selection and keep the rows drawn last for taps.
//
// Like the other pause screens these are always dark. Swatches use the team fills of
// UrbanFootballMatchPalette (dark theme edges, so Black and Blue get a light gray ring). In the AMOLED
// low-power (always-on) mode everything is drawn dim, swatches become thin rings and the layout
// shifts with the minute, as on the match screen, so the screen stays far below Garmin's 10 % limit.
(:colorDisplay)
class UrbanFootballSettingsRenderer {

    // 260 px reference values, scaled like the pause menu: same marker, icon and text columns.
    const TITLE_Y = 18;
    const TITLE_PADDING = 6;
    const TITLE_GAP = 8;
    const MARKER_X = 34;
    const MARKER_WIDTH = 4;
    const MARKER_OVERHANG = 2;
    const SWATCH_X = 52;
    const TEXT_X = 78;
    const SWATCH_SIZE = 28;
    const SMALL_SWATCH_SIZE = 18;
    const SWATCH_EDGE = 3;
    const SIDE_ROW_GAP = 14;
    // Settings menu rows: the Colors screen's rows, closer together, then with smaller names, until
    // every row fits inside the screen; then fewer rows at a time, the list scrolling under them.
    const MENU_TIGHT_ROW_GAP = 6;
    const MENU_MIN_VISIBLE_ROWS = 2;
    // Space between the last row shown and the pause menu's "the list continues" arrow under it.
    const MORE_ARROW_GAP = 4;
    const ICON_SIZE = 18;
    const VALUE_SWATCH_SIZE = 12;
    const VALUE_SWATCH_GAP = 4;
    const LIST_ROW_GAP = 6;
    const EDGE_MARGIN = 6;
    // A list never shows a color twice: the selected row and up to five on each side.
    const MAX_ROWS_PER_SIDE = 5;

    const TITLE_FONT = Graphics.FONT_XTINY;
    const LABEL_FONT = Graphics.FONT_XTINY;
    const NAME_FONT = Graphics.FONT_MEDIUM;
    const NEIGHBOR_FONT = Graphics.FONT_SMALL;

    function initialize() {
    }

    // Color names in TEAM_COLOR_* order (the strings of the Garmin Connect settings list).
    static function loadColorNames() as Array<String> {
        return [
            WatchUi.loadResource(Rez.Strings.settingTeamColorNone),
            WatchUi.loadResource(Rez.Strings.settingTeamColorWhite),
            WatchUi.loadResource(Rez.Strings.settingTeamColorBlack),
            WatchUi.loadResource(Rez.Strings.settingTeamColorRed),
            WatchUi.loadResource(Rez.Strings.settingTeamColorOrange),
            WatchUi.loadResource(Rez.Strings.settingTeamColorYellow),
            WatchUi.loadResource(Rez.Strings.settingTeamColorGreen),
            WatchUi.loadResource(Rez.Strings.settingTeamColorSkyBlue),
            WatchUi.loadResource(Rez.Strings.settingTeamColorBlue),
            WatchUi.loadResource(Rez.Strings.settingTeamColorPurple),
            WatchUi.loadResource(Rez.Strings.settingTeamColorPink)
        ] as Array<String>;
    }

    function getPrimaryColor(lowPower) {
        return lowPower ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_WHITE;
    }

    function getSecondaryColor(lowPower) {
        return lowPower ? Graphics.COLOR_DK_GRAY : Graphics.COLOR_LT_GRAY;
    }

    // Visible half width over a whole row (its narrowest line on round screens).
    function getRowHalfWidth(width, height, top, bottom) {
        var halfWidth = UrbanFootballLayout.getVisibleHalfWidth(width, height, top);
        var bottomHalfWidth = UrbanFootballLayout.getVisibleHalfWidth(width, height, bottom);
        if (bottomHalfWidth < halfWidth) {
            halfWidth = bottomHalfWidth;
        }
        return halfWidth;
    }

    // Largest font from `font` down that draws text within maxWidth, or null when even XTINY is too wide.
    function fitFont(dc, text, font, maxWidth) {
        var fitted = font;
        while (dc.getTextWidthInPixels(text, fitted) > maxWidth) {
            if (fitted == Graphics.FONT_XTINY) {
                return null;
            }
            fitted = UrbanFootballLayout.getSmallerFont(fitted);
        }
        return fitted;
    }

    // Widest text a row can take from the text column to the round edge, between top and bottom.
    function getTextMaxWidth(width, height, top, bottom) {
        var margin = UrbanFootballLayout.scaleX(EDGE_MARGIN, width, height);
        return (width / 2) + getRowHalfWidth(width, height, top, bottom) - margin - UrbanFootballLayout.scaleX(TEXT_X, width, height);
    }

    // True when a swatch of this size in the icon column lies inside the screen between top and bottom.
    function isSwatchInside(width, height, top, bottom, swatchSize) {
        var swatchLeft = UrbanFootballLayout.scaleX(SWATCH_X, width, height) - (swatchSize / 2);
        return swatchLeft >= (width / 2) - getRowHalfWidth(width, height, top, bottom);
    }

    // Top of the centred title: TITLE_Y, lowered until the text fits the visible width. Titles use the
    // smallest font already, so unlike drawFittedTitle they move down instead of shrinking.
    function getTitleTop(dc, width, height, title) {
        var top = UrbanFootballLayout.scaleY(TITLE_Y, height);
        var textHeight = dc.getFontHeight(TITLE_FONT);
        var textWidth = dc.getTextWidthInPixels(title, TITLE_FONT) + (2 * UrbanFootballLayout.scaleX(TITLE_PADDING, width, height));
        while (top < (height / 2) && UrbanFootballLayout.getVisibleLineWidth(width, height, top, textHeight) < textWidth) {
            top += 2;
        }
        return top;
    }

    // Draws the title and returns the highest row the content may start at (before the low-power shift).
    function drawTitle(dc, width, height, title, lowPower, shiftX, shiftY) {
        var top = getTitleTop(dc, width, height, title);
        dc.setColor(getPrimaryColor(lowPower), Graphics.COLOR_TRANSPARENT);
        dc.drawText((width / 2) + shiftX, top + shiftY, TITLE_FONT, title, Graphics.TEXT_JUSTIFY_CENTER);
        return top + dc.getFontHeight(TITLE_FONT) + UrbanFootballLayout.scaleY(TITLE_GAP, height);
    }

    function clearScreen(dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
    }

    // Filled disc in the team color; "None" is an empty ring with a slash. In low-power mode every
    // swatch is a thin ring (black: dark gray) to keep the lit area small.
    function drawSwatch(dc, width, height, palette, colorId, centerX, centerY, size, lowPower) as Void {
        var radius = size / 2;
        var edge = UrbanFootballLayout.scaleX(SWATCH_EDGE, width, height);
        if (lowPower && edge > 2) {
            edge = 2;
        }

        if (colorId == TEAM_COLOR_NONE) {
            var slash = (radius * 6) / 10;
            dc.setColor(getSecondaryColor(lowPower), Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(edge);
            dc.drawCircle(centerX, centerY, radius - (edge / 2));
            dc.drawLine(centerX - slash, centerY + slash, centerX + slash, centerY - slash);
            dc.setPenWidth(1);
            return;
        }

        var fill = palette.getTeamFill(colorId);
        if (lowPower) {
            dc.setColor((fill == Graphics.COLOR_BLACK) ? Graphics.COLOR_DK_GRAY : fill, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(edge);
            dc.drawCircle(centerX, centerY, radius - (edge / 2));
            dc.setPenWidth(1);
            return;
        }

        dc.setColor(fill, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX, centerY, radius);
        if (palette.isTeamPanelOutlined(colorId)) {
            // Same rule as the match screen panels: colors too close to the background get an edge.
            dc.setColor(palette.getTeamEdge(colorId), Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(edge);
            dc.drawCircle(centerX, centerY, radius - (edge / 2));
            dc.setPenWidth(1);
        }
    }

    // White bar left of the selected row, as in the pause menu.
    function drawMarker(dc, width, height, top, rowHeight, lowPower, shiftX) as Void {
        var overhang = UrbanFootballLayout.scaleY(MARKER_OVERHANG, height);
        dc.setColor(getPrimaryColor(lowPower), Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(
            UrbanFootballLayout.scaleX(MARKER_X, width, height) + shiftX,
            top - overhang,
            UrbanFootballLayout.scaleX(MARKER_WIDTH, width, height),
            rowHeight + (overhang * 2)
        );
    }

    // Draws one line of text centred vertically on centerY in the text column, with the largest font
    // from `font` down that fits. Returns false (nothing drawn) when no font fits.
    function drawRowText(dc, width, height, text, font, maxWidth, centerY, color, shiftX) {
        var fitted = fitFont(dc, text, font, maxWidth);
        if (fitted == null) {
            return false;
        }
        drawRowTextWithFont(dc, width, height, text, fitted, centerY, color, shiftX);
        return true;
    }

    function drawRowTextWithFont(dc, width, height, text, fitted, centerY, color, shiftX) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            UrbanFootballLayout.scaleX(TEXT_X, width, height) + shiftX,
            centerY - (dc.getFontHeight(fitted) / 2),
            fitted,
            text,
            Graphics.TEXT_JUSTIFY_LEFT
        );
    }

    // Jersey glyph (18 px reference): two sleeves and two body halves, each a convex polygon, with a
    // V neck between them.
    function drawJerseyIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        dc.fillPolygon([iconPoint(x, y, u, -3, -9), iconPoint(x, y, u, -9, -6), iconPoint(x, y, u, -9, -1), iconPoint(x, y, u, -5, -1)]);
        dc.fillPolygon([iconPoint(x, y, u, 3, -9), iconPoint(x, y, u, 9, -6), iconPoint(x, y, u, 9, -1), iconPoint(x, y, u, 5, -1)]);
        dc.fillPolygon([iconPoint(x, y, u, -3, -9), iconPoint(x, y, u, 0, -6), iconPoint(x, y, u, 0, 9), iconPoint(x, y, u, -5, 9), iconPoint(x, y, u, -5, -1)]);
        dc.fillPolygon([iconPoint(x, y, u, 3, -9), iconPoint(x, y, u, 0, -6), iconPoint(x, y, u, 0, 9), iconPoint(x, y, u, 5, 9), iconPoint(x, y, u, 5, -1)]);
    }

    // Stopwatch glyph (18 px reference): dial, crown and one hand.
    function drawStopwatchIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        var radius = (7 * u).toNumber();
        var centerY = y + (2 * u).toNumber();
        var stroke = (2 * u).toNumber();
        if (stroke < 2) {
            stroke = 2;
        }
        dc.setPenWidth(stroke);
        dc.drawCircle(x, centerY, radius - (stroke / 2));
        dc.drawLine(x, centerY, x + (3 * u).toNumber(), centerY - (3 * u).toNumber());
        dc.setPenWidth(1);
        dc.fillRectangle(x - (2 * u).toNumber(), y - (9 * u).toNumber(), (4 * u).toNumber(), stroke);
        dc.fillRectangle(x - (stroke / 2), y - (9 * u).toNumber(), stroke, (3 * u).toNumber());
    }

    // Layout glyph (18 px reference): a watch face with a large block above a small one, for what
    // the match screen shows large.
    function drawLayoutIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        var stroke = (2 * u).toNumber();
        if (stroke < 2) {
            stroke = 2;
        }
        dc.setPenWidth(stroke);
        dc.drawCircle(x, y, (9 * u).toNumber() - (stroke / 2));
        dc.setPenWidth(1);
        dc.fillRectangle(x - (4 * u).toNumber(), y - (4 * u).toNumber(), (8 * u).toNumber(), (5 * u).toNumber());
        dc.fillRectangle(x - (3 * u).toNumber(), y + (3 * u).toNumber(), (6 * u).toNumber(), stroke);
    }

    // Height of the "the list continues" arrow under names in this font (the pause menu's arrow, sized
    // from its row font).
    function getMoreArrowHeight(nameFont) {
        var arrowHeight = Graphics.getFontHeight(nameFont) / 4;
        if (arrowHeight < 4) {
            arrowHeight = 4;
        }
        return arrowHeight;
    }

    // The pause menu's "the list continues" arrow, pointing down, its top at `top`.
    function drawMoreArrow(dc, centerX, top, nameFont, color) as Void {
        var arrowHeight = getMoreArrowHeight(nameFont);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [centerX - arrowHeight, top],
            [centerX + arrowHeight, top],
            [centerX, top + arrowHeight]
        ]);
    }

    // Ball glyph (18 px reference) for the goal limit: a ring with a filled pentagon in the middle.
    function drawBallIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        var stroke = (2 * u).toNumber();
        if (stroke < 2) {
            stroke = 2;
        }
        dc.setPenWidth(stroke);
        dc.drawCircle(x, y, (8 * u).toNumber() - (stroke / 2));
        dc.setPenWidth(1);
        dc.fillPolygon([
            iconPoint(x, y, u, 0, -4),
            iconPoint(x, y, u, 4, -1),
            iconPoint(x, y, u, 2, 4),
            iconPoint(x, y, u, -2, 4),
            iconPoint(x, y, u, -4, -1)
        ]);
    }

    // Podium glyph (18 px reference), for winner stays: the winner's block in the middle, highest.
    function drawPodiumIcon(dc, x, y, size) as Void {
        var u = size / 18.0;
        var bottom = y + (9 * u).toNumber();
        var left = x - (9 * u).toNumber();
        var middle = x - (3 * u).toNumber();
        var right = x + (4 * u).toNumber();
        var blockWidth = (5 * u).toNumber();
        var middleWidth = (6 * u).toNumber();
        var leftTop = y + (1 * u).toNumber();
        var middleTop = y - (7 * u).toNumber();
        var rightTop = y + (4 * u).toNumber();
        dc.fillRectangle(left, leftTop, blockWidth, bottom - leftTop);
        dc.fillRectangle(middle, middleTop, middleWidth, bottom - middleTop);
        dc.fillRectangle(right, rightTop, blockWidth, bottom - rightTop);
    }

    // Whistle glyph (18 px reference) for the foul counter, seen from the side: round body with a hole in
    // holeColor (the background), mouthpiece to the right.
    function drawWhistleIcon(dc, x, y, size, holeColor) as Void {
        var u = size / 18.0;
        var bodyX = x - (3 * u).toNumber();
        dc.fillCircle(bodyX, y, (6 * u).toNumber());
        dc.fillRectangle(bodyX, y - (6 * u).toNumber(), (12 * u).toNumber(), (5 * u).toNumber());
        var holeRadius = (2 * u).toNumber();
        if (holeRadius < 1) {
            holeRadius = 1;
        }
        dc.setColor(holeColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(bodyX, y, holeRadius);
    }

    // Point (px, py) of an 18-unit icon grid centred on (x, y).
    function iconPoint(x, y, unit, px, py) {
        return [x + (px * unit).toNumber(), y + (py * unit).toNumber()];
    }

    // Settings menu: "Colors" (the two team colors as small swatches under it), "Goalie timer" (its
    // duration, or No), "Layout" (Large score or Large timer), "Goal limit" (its number, or No) and
    // "Fouls" (the foul limit, or No).
    // Rows are drawn like the Colors screen rows, label first; values[i] is the text under row i
    // (unused for Colors). When not every row fits, the rows around the selection are shown, as in the
    // pause menu, with its arrow under the last one while more rows follow.
    // Returns [firstRowTop, rowSpacing, rowHeight, firstShownRow, shownRowCount, arrow (1 or 0)] for taps.
    function drawSettingsScreen(
        dc,
        width,
        height,
        palette,
        title,
        labels as Array<String>,
        sideColors as Array<Number>,
        values as Array<String or Null>,
        selectedIndex,
        lowPower,
        shiftX,
        shiftY
    ) as Array<Number> {
        clearScreen(dc);
        var contentTop = drawTitle(dc, width, height, title, lowPower, shiftX, shiftY);
        var rowCount = labels.size();
        var menuLayout = getMenuLayout(dc, width, height, contentTop, rowCount);
        var nameFont = menuLayout[3];
        var shownCount = menuLayout[4];
        var firstRow = getMenuScrollOffset(selectedIndex, shownCount, rowCount);
        var rowHeight = menuLayout[2];
        var valueHeight = dc.getFontHeight(LABEL_FONT);
        var iconX = UrbanFootballLayout.scaleX(SWATCH_X, width, height) + shiftX;
        var iconSize = UrbanFootballLayout.scaleX(ICON_SIZE, width, height);
        var textX = UrbanFootballLayout.scaleX(TEXT_X, width, height) + shiftX;

        for (var i = 0; i < shownCount; i += 1) {
            var row = firstRow + i;
            var top = menuLayout[0] + (i * menuLayout[1]);
            var isSelected = (row == selectedIndex);
            var maxWidth = getTextMaxWidth(width, height, top, top + rowHeight);
            var drawTop = top + shiftY;
            var color = isSelected ? getPrimaryColor(lowPower) : getSecondaryColor(lowPower);

            if (isSelected) {
                drawMarker(dc, width, height, drawTop, rowHeight, lowPower, shiftX);
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            var iconY = drawTop + (rowHeight / 2);
            if (row == 0) {
                drawJerseyIcon(dc, iconX, iconY, iconSize);
            } else if (row == 1) {
                drawStopwatchIcon(dc, iconX, iconY, iconSize);
            } else if (row == 2) {
                drawLayoutIcon(dc, iconX, iconY, iconSize);
            } else if (row == 3) {
                drawBallIcon(dc, iconX, iconY, iconSize);
            } else if (row == 4) {
                drawWhistleIcon(dc, iconX, iconY, iconSize, Graphics.COLOR_BLACK);
            } else {
                drawPodiumIcon(dc, iconX, iconY, iconSize);
            }

            var labelSlotHeight = rowHeight - valueHeight;
            drawRowText(dc, width, height, labels[row], nameFont, maxWidth, drawTop + (labelSlotHeight / 2), color, shiftX);
            var valueCenterY = drawTop + labelSlotHeight + (valueHeight / 2);
            if (row == 0) {
                var swatchSize = UrbanFootballLayout.scaleX(VALUE_SWATCH_SIZE, width, height);
                var swatchStep = swatchSize + UrbanFootballLayout.scaleX(VALUE_SWATCH_GAP, width, height);
                for (var side = 0; side < 2; side += 1) {
                    drawSwatch(dc, width, height, palette, sideColors[side], textX + (swatchSize / 2) + (side * swatchStep), valueCenterY, swatchSize, lowPower);
                }
            } else if (values[row] != null) {
                // Values are in the smallest font already: a long one ("Großer Spielstand") is drawn
                // even if it runs into the round edge, rather than left out.
                drawRowTextWithFont(dc, width, height, values[row], LABEL_FONT, valueCenterY, getSecondaryColor(lowPower), shiftX);
            }
        }

        var arrow = 0;
        if (firstRow + shownCount < rowCount) {
            arrow = 1;
            var lastBottom = menuLayout[0] + ((shownCount - 1) * menuLayout[1]) + rowHeight;
            var arrowTop = lastBottom + UrbanFootballLayout.scaleY(MARKER_OVERHANG, height) + UrbanFootballLayout.scaleY(MORE_ARROW_GAP, height) + shiftY;
            drawMoreArrow(dc, (width / 2) + shiftX, arrowTop, nameFont, getSecondaryColor(lowPower));
        }
        return [menuLayout[0], menuLayout[1], rowHeight, firstRow, shownCount, arrow] as Array<Number>;
    }

    // First row shown when shownCount of rowCount rows fit: as in the pause menu, the selected row is
    // the last one shown, unless it is near the top.
    function getMenuScrollOffset(selectedIndex, shownCount, rowCount) {
        var offset = selectedIndex - (shownCount - 1);
        if (offset < 0) {
            return 0;
        }
        if (offset > rowCount - shownCount) {
            return rowCount - shownCount;
        }
        return offset;
    }

    // [firstRowTop, rowSpacing, rowHeight, nameFont, shownRowCount] of the Settings menu, centred on the
    // screen below the title: every row with the Colors screen's row and gap, then a tighter gap, then
    // smaller names, until the selection marker of every row lies inside the screen. When no font fits
    // them all, one row fewer with room for the arrow under them, touching rows last (tall rectangular
    // screens need them for three rows), and so on. Falls back to the smallest try.
    function getMenuLayout(dc, width, height, contentTop, rowCount) as Array {
        var nameFonts = [NAME_FONT, Graphics.FONT_SMALL, Graphics.FONT_TINY];
        var layout = [] as Array;
        var minShown = (rowCount < MENU_MIN_VISIBLE_ROWS) ? rowCount : MENU_MIN_VISIBLE_ROWS;
        for (var shown = rowCount; shown >= minShown; shown -= 1) {
            // Touching rows come last, after every font with a gap.
            var passes = (shown < rowCount) ? 2 : 1;
            for (var pass = 0; pass < passes; pass += 1) {
                var gaps = (pass == 0) ? [SIDE_ROW_GAP, MENU_TIGHT_ROW_GAP] : [0];
                for (var f = 0; f < nameFonts.size(); f += 1) {
                    for (var g = 0; g < gaps.size(); g += 1) {
                        layout = getMenuRows(dc, width, height, contentTop, shown, nameFonts[f], UrbanFootballLayout.scaleY(gaps[g], height));
                        if (areMenuRowsInside(width, height, layout, shown, shown < rowCount)) {
                            return layout;
                        }
                    }
                }
            }
        }
        return layout;
    }

    function getMenuRows(dc, width, height, contentTop, rowCount, nameFont, gap) as Array {
        var rowHeight = dc.getFontHeight(LABEL_FONT) + dc.getFontHeight(nameFont);
        var swatchSize = UrbanFootballLayout.scaleX(SWATCH_SIZE, width, height);
        if (rowHeight < swatchSize) {
            rowHeight = swatchSize;
        }
        var total = (rowCount * rowHeight) + ((rowCount - 1) * gap);
        var firstTop = (height / 2) - (total / 2);
        if (firstTop < contentTop) {
            firstTop = contentTop;
        }
        return [firstTop, rowHeight + gap, rowHeight, nameFont, rowCount];
    }

    // True when the marker of the last row (and the arrow under it, when more rows follow) ends above
    // the bottom margin and, on round screens, the markers of the first and last rows stay inside the edge.
    function areMenuRowsInside(width, height, layout as Array, rowCount, withArrow) {
        var overhang = UrbanFootballLayout.scaleY(MARKER_OVERHANG, height);
        var firstTop = layout[0] - overhang;
        var lastBottom = layout[0] + ((rowCount - 1) * layout[1]) + layout[2] + overhang;
        var bottom = lastBottom;
        if (withArrow) {
            bottom += UrbanFootballLayout.scaleY(MORE_ARROW_GAP, height) + getMoreArrowHeight(layout[3]);
        }
        if (bottom > height - UrbanFootballLayout.scaleY(EDGE_MARGIN, height)) {
            return false;
        }
        var markerLeft = UrbanFootballLayout.scaleX(MARKER_X, width, height);
        var halfWidth = getRowHalfWidth(width, height, firstTop, lastBottom);
        return markerLeft >= (width / 2) - halfWidth;
    }

    // [firstRowTop, rowSpacing, rowHeight] of the two side rows (left team first), centred on the screen.
    function getSidesLayout(dc, width, height, contentTop) as Array<Number> {
        var rowHeight = dc.getFontHeight(LABEL_FONT) + dc.getFontHeight(NAME_FONT);
        var swatchSize = UrbanFootballLayout.scaleX(SWATCH_SIZE, width, height);
        if (rowHeight < swatchSize) {
            rowHeight = swatchSize;
        }
        var gap = UrbanFootballLayout.scaleY(SIDE_ROW_GAP, height);
        var firstTop = (height / 2) - (gap / 2) - rowHeight;
        if (firstTop < contentTop) {
            firstTop = contentTop;
        }
        return [firstTop, rowHeight + gap, rowHeight] as Array<Number>;
    }

    // "Colors" screen: one row per side, its label ("Left" / "Right") above the name of the team's
    // color, with the swatch in the icon column. Returns [firstRowTop, rowSpacing, rowHeight] for taps.
    function drawSidesScreen(
        dc,
        width,
        height,
        palette,
        title,
        sideLabels as Array<String>,
        colorNames as Array<String>,
        sideColors as Array<Number>,
        leftSelected,
        lowPower,
        shiftX,
        shiftY
    ) as Array<Number> {
        clearScreen(dc);
        var contentTop = drawTitle(dc, width, height, title, lowPower, shiftX, shiftY);
        var layout = getSidesLayout(dc, width, height, contentTop);
        var labelHeight = dc.getFontHeight(LABEL_FONT);
        var swatchSize = UrbanFootballLayout.scaleX(SWATCH_SIZE, width, height);
        var swatchX = UrbanFootballLayout.scaleX(SWATCH_X, width, height) + shiftX;

        for (var i = 0; i < 2; i += 1) {
            var top = layout[0] + (i * layout[1]);
            var rowHeight = layout[2];
            var isSelected = (i == 0) == leftSelected;
            var maxWidth = getTextMaxWidth(width, height, top, top + rowHeight);
            var colorId = sideColors[i];
            var drawTop = top + shiftY;

            if (isSelected) {
                drawMarker(dc, width, height, drawTop, rowHeight, lowPower, shiftX);
            }
            drawSwatch(dc, width, height, palette, colorId, swatchX, drawTop + (rowHeight / 2), swatchSize, lowPower);

            var nameSlotHeight = rowHeight - labelHeight;
            drawRowText(dc, width, height, sideLabels[i], LABEL_FONT, maxWidth, drawTop + (labelHeight / 2), getSecondaryColor(lowPower), shiftX);
            var nameColor = isSelected ? getPrimaryColor(lowPower) : getSecondaryColor(lowPower);
            drawRowText(dc, width, height, colorNames[colorId], NAME_FONT, maxWidth, drawTop + labelHeight + (nameSlotHeight / 2), nameColor, shiftX);
        }
        return layout;
    }

    // Draws one row of the color list if all of it (swatch and name) fits between top and bottom
    // inside the screen; returns whether it was drawn. The selected row is always drawn.
    function drawListRow(dc, width, height, palette, colorNames as Array<String>, colorId, top, rowHeight, isFocus, lowPower, shiftX, shiftY) {
        var swatchSize = UrbanFootballLayout.scaleX(isFocus ? SWATCH_SIZE : SMALL_SWATCH_SIZE, width, height);
        if (!isFocus && !isSwatchInside(width, height, top, top + rowHeight, swatchSize)) {
            return false;
        }
        var maxWidth = getTextMaxWidth(width, height, top, top + rowHeight);
        var fitted = fitFont(dc, colorNames[colorId], isFocus ? NAME_FONT : NEIGHBOR_FONT, maxWidth);
        if (fitted == null) {
            if (!isFocus) {
                return false;
            }
            fitted = Graphics.FONT_XTINY;
        }

        var drawTop = top + shiftY;
        var centerY = drawTop + (rowHeight / 2);
        if (isFocus) {
            drawMarker(dc, width, height, drawTop, rowHeight, lowPower, shiftX);
        }
        drawSwatch(dc, width, height, palette, colorId, UrbanFootballLayout.scaleX(SWATCH_X, width, height) + shiftX, centerY, swatchSize, lowPower);
        var textColor = isFocus ? getPrimaryColor(lowPower) : getSecondaryColor(lowPower);
        drawRowTextWithFont(dc, width, height, colorNames[colorId], fitted, centerY, textColor, shiftX);
        return true;
    }

    // Color list of one side: the selected color in the middle of the screen, bigger, with the
    // colors before and after it above and below, as many whole rows as fit (the list loops, so the
    // row above "None" is the last color). Returns the drawn rows as [colorId, top, bottom, ...] for taps.
    function drawPickerScreen(dc, width, height, palette, title, colorNames as Array<String>, focusId, lowPower, shiftX, shiftY) as Array<Number> {
        clearScreen(dc);
        var contentTop = drawTitle(dc, width, height, title, lowPower, shiftX, shiftY);
        var contentBottom = height - UrbanFootballLayout.scaleY(EDGE_MARGIN, height);

        var focusHeight = dc.getFontHeight(NAME_FONT);
        var swatchSize = UrbanFootballLayout.scaleX(SWATCH_SIZE, width, height);
        if (focusHeight < swatchSize) {
            focusHeight = swatchSize;
        }
        var rowHeight = dc.getFontHeight(NEIGHBOR_FONT);
        var smallSwatchSize = UrbanFootballLayout.scaleX(SMALL_SWATCH_SIZE, width, height);
        if (rowHeight < smallSwatchSize) {
            rowHeight = smallSwatchSize;
        }
        var gap = UrbanFootballLayout.scaleY(LIST_ROW_GAP, height);

        var focusTop = (height / 2) - (focusHeight / 2);
        if (focusTop < contentTop) {
            focusTop = contentTop;
        }

        var rows = [] as Array<Number>;
        drawListRow(dc, width, height, palette, colorNames, focusId, focusTop, focusHeight, true, lowPower, shiftX, shiftY);
        rows.addAll([focusId, focusTop, focusTop + focusHeight]);

        // Rows above, nearest first; stop at the first one that does not fit whole.
        var aboveBottom = focusTop - gap;
        for (var above = 1; above <= MAX_ROWS_PER_SIDE; above += 1) {
            var aboveTop = aboveBottom - rowHeight;
            var aboveId = (focusId - above + TEAM_COLOR_COUNT) % TEAM_COLOR_COUNT;
            if (aboveTop < contentTop || !drawListRow(dc, width, height, palette, colorNames, aboveId, aboveTop, rowHeight, false, lowPower, shiftX, shiftY)) {
                break;
            }
            rows.addAll([aboveId, aboveTop, aboveTop + rowHeight]);
            aboveBottom = aboveTop - gap;
        }

        // Rows below.
        var belowTop = focusTop + focusHeight + gap;
        for (var below = 1; below <= MAX_ROWS_PER_SIDE; below += 1) {
            var belowId = (focusId + below) % TEAM_COLOR_COUNT;
            if (belowTop + rowHeight > contentBottom || !drawListRow(dc, width, height, palette, colorNames, belowId, belowTop, rowHeight, false, lowPower, shiftX, shiftY)) {
                break;
            }
            rows.addAll([belowId, belowTop, belowTop + rowHeight]);
            belowTop += rowHeight + gap;
        }
        return rows;
    }
}
