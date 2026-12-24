using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;

// Shared sizing rules for every screen.
// Screens up to 280 px tall keep the hand-tuned pixel layout validated on fenix 7 devices.
// Taller screens scale that 260 px reference, then make room for their real font heights.
module UrbanFootballLayout {

    const REFERENCE_SIZE = 260;
    const FIXED_LAYOUT_MAX_HEIGHT = 280;

    // Settings lists (Type, Goalie timer) in the 260 px reference layout.
    const LIST_TITLE_Y = 20;
    const LIST_DIVIDER_Y = 60;
    const LIST_TITLE_GAP = 3;
    const LIST_ROW_HEIGHT = 40;
    const LIST_MARKER_BELOW_ROW = 2;
    const LIST_BOTTOM_MARGIN = 40;

    // Added time drawn large ("+01:12"): the number fonts lack "+" on some watches, so the sign is two
    // bars sized on the digits (whose height is about 80 % of the font ascent).
    const PLUS_DIGIT_HEIGHT_PERCENT = 80;
    const PLUS_ARM_PERCENT = 60;
    const PLUS_BAR_PERCENT = 14;
    const PLUS_GAP_PERCENT = 12;

    function isScaled(height) {
        return height > FIXED_LAYOUT_MAX_HEIGHT;
    }

    // Vertical position or gap taken from the 260 px reference layout.
    function scaleY(value, height) {
        if (!isScaled(height)) {
            return value;
        }
        return (value * height) / REFERENCE_SIZE;
    }

    // Horizontal position or drawing size taken from the 260 px reference layout.
    // Width is the short side on every supported screen, so sizes follow it.
    function scaleX(value, width, height) {
        if (!isScaled(height)) {
            return value;
        }
        return (value * width) / REFERENCE_SIZE;
    }

    function isRoundScreen() {
        return System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
    }

    // Half of the visible width at row y: round screens narrow towards the top and bottom.
    function getVisibleHalfWidth(width, height, y) {
        var half = width / 2;
        if (!isRoundScreen()) {
            return half;
        }

        var dy = y - (height / 2);
        if (dy < 0) {
            dy = -dy;
        }
        if (dy >= half) {
            return 0;
        }
        return Math.sqrt((half * half) - (dy * dy)).toNumber();
    }

    // Lowest row where a point at horizontal distance dx from the centre stays inside a centred circle.
    function getCircleBottomAt(height, radius, dx) {
        if (dx < 0) {
            dx = -dx;
        }
        if (dx >= radius) {
            return height / 2;
        }
        return (height / 2) + Math.sqrt((radius * radius) - (dx * dx)).toNumber();
    }

    // Settings list geometry on scaled screens: [titleY, dividerY, firstRowY, rowSpacing, rowFont].
    // The divider and rows move down when the real title and row fonts are taller than the reference.
    // Rows then tighten if the list would run into the bottom edge, and fall back to FONT_MEDIUM
    // when FONT_LARGE still does not fit (tall CJK fonts).
    function getOptionListLayout(height, optionCount, refFirstRowY, refRowSpacing) {
        var titleY = scaleY(LIST_TITLE_Y, height);
        var dividerY = scaleY(LIST_DIVIDER_Y, height);
        var minDividerY = titleY + Graphics.getFontHeight(Graphics.FONT_MEDIUM) + scaleY(LIST_TITLE_GAP, height);
        if (dividerY < minDividerY) {
            dividerY = minDividerY;
        }

        var firstRowY = scaleY(refFirstRowY, height);
        var minFirstRowY = dividerY + scaleY(refFirstRowY - LIST_DIVIDER_Y, height);
        if (firstRowY < minFirstRowY) {
            firstRowY = minFirstRowY;
        }

        var bottomLimit = height - scaleY(LIST_BOTTOM_MARGIN, height);
        var markerBelow = scaleY(LIST_MARKER_BELOW_ROW, height);
        var rowFont = Graphics.FONT_LARGE;
        var rowSpacing = 0;
        while (true) {
            var rowHeight = Graphics.getFontHeight(rowFont);
            rowSpacing = scaleY(refRowSpacing, height);
            var minSpacing = rowHeight + scaleY(refRowSpacing - LIST_ROW_HEIGHT, height);
            if (rowSpacing < minSpacing) {
                rowSpacing = minSpacing;
            }

            var overflow = firstRowY + (rowSpacing * (optionCount - 1)) + rowHeight + markerBelow - bottomLimit;
            if (overflow > 0 && optionCount > 1) {
                rowSpacing -= (overflow + optionCount - 2) / (optionCount - 1);
                if (rowSpacing < rowHeight + markerBelow) {
                    rowSpacing = rowHeight + markerBelow;
                }
                overflow = firstRowY + (rowSpacing * (optionCount - 1)) + rowHeight + markerBelow - bottomLimit;
            }

            if (overflow <= 0 || rowFont == Graphics.FONT_MEDIUM) {
                break;
            }
            rowFont = Graphics.FONT_MEDIUM;
        }

        return [titleY, dividerY, firstRowY, rowSpacing, rowFont];
    }

    function getSmallerFont(font) {
        if (font == Graphics.FONT_LARGE) {
            return Graphics.FONT_MEDIUM;
        } else if (font == Graphics.FONT_MEDIUM) {
            return Graphics.FONT_SMALL;
        } else if (font == Graphics.FONT_SMALL) {
            return Graphics.FONT_TINY;
        }
        return Graphics.FONT_XTINY;
    }

    // Largest font, from the preferred one down, that draws text within maxWidth.
    // Fixed-layout screens always keep the preferred font.
    function fitFont(dc, text, font, maxWidth, height) {
        if (!isScaled(height)) {
            return font;
        }

        var fitted = font;
        while (fitted != Graphics.FONT_XTINY && dc.getTextWidthInPixels(text, fitted) > maxWidth) {
            fitted = getSmallerFont(fitted);
        }
        return fitted;
    }

    // Largest font, from the preferred one down, that draws text within maxWidth, on every layout:
    // a text that already fits keeps the preferred font (XTINY at the smallest).
    function fitFontToWidth(dc, text, font, maxWidth) {
        var fitted = font;
        while (fitted != Graphics.FONT_XTINY && dc.getTextWidthInPixels(text, fitted) > maxWidth) {
            fitted = getSmallerFont(fitted);
        }
        return fitted;
    }

    // Draws one centred line in a slot sized for the preferred font. On scaled screens the font steps
    // down when the text would be cut by the screen edge, and the smaller text stays centred in the slot.
    function drawFittedText(dc, centerX, y, font, text, width, height) as Void {
        drawFittedTextWithin(dc, centerX, y, font, text, width, height, null);
    }

    // Same as drawFittedText, with an optional extra width limit (null for none).
    function drawFittedTextWithin(dc, centerX, y, font, text, width, height, widthLimit) as Void {
        var drawFont = font;
        var drawY = y;
        if (isScaled(height)) {
            var slotHeight = dc.getFontHeight(font);
            var maxWidth = getVisibleLineWidth(width, height, y, slotHeight);
            if (widthLimit != null && widthLimit < maxWidth) {
                maxWidth = widthLimit;
            }
            drawFont = fitFont(dc, text, font, maxWidth, height);
            drawY = y + ((slotHeight - dc.getFontHeight(drawFont)) / 2);
        }
        dc.drawText(centerX, drawY, drawFont, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Visible width for a line of text whose slot starts at y: the narrower of the rows where its
    // letters start (about a quarter of the line height below the top) and where they end.
    function getVisibleLineWidth(width, height, y, slotHeight) {
        var maxWidth = 2 * getVisibleHalfWidth(width, height, y + (slotHeight / 4));
        var bottomHalfWidth = getVisibleHalfWidth(width, height, y + slotHeight - (slotHeight / 8));
        if ((2 * bottomHalfWidth) < maxWidth) {
            maxWidth = 2 * bottomHalfWidth;
        }
        return maxWidth;
    }

    // Screen titles (setup questions), on every layout. A title that fits in the preferred font is
    // drawn in it, in its slot, exactly as before. Otherwise each smaller font is checked where it
    // would be drawn, not against the preferred font's rows: centred in the slot first, then lower
    // in the slot (never below it), where a round screen is wider. The first font that fits wins,
    // at the highest of those rows; a title that fits nowhere, even in XTINY, is drawn in XTINY,
    // centred in the slot.
    function drawFittedTitle(dc, centerX, y, font, text, width, height) as Void {
        var slotHeight = dc.getFontHeight(font);
        var drawFont = font;
        var drawY = getFittedTitleY(dc, text, drawFont, y, slotHeight, width, height);
        while (drawY < 0 && drawFont != Graphics.FONT_XTINY) {
            drawFont = getSmallerFont(drawFont);
            drawY = getFittedTitleY(dc, text, drawFont, y, slotHeight, width, height);
        }
        if (drawY < 0) {
            drawY = y + ((slotHeight - dc.getFontHeight(drawFont)) / 2);
        }
        dc.drawText(centerX, drawY, drawFont, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Highest row, from centred in the slot [y, y + slotHeight) down to its bottom, where text in
    // font fits the visible width; -1 when it fits on none of them. The preferred font fills the
    // slot, so it is only checked at y.
    function getFittedTitleY(dc, text, font, y, slotHeight, width, height) {
        var fontHeight = dc.getFontHeight(font);
        var textWidth = dc.getTextWidthInPixels(text, font);
        var lowestY = y + slotHeight - fontHeight;
        for (var drawY = y + ((slotHeight - fontHeight) / 2); drawY <= lowestY; drawY += 1) {
            if (textWidth <= getVisibleLineWidth(width, height, drawY, fontHeight)) {
                return drawY;
            }
        }
        return -1;
    }

    // True for an added time ("+01:12"), whose sign the large number fonts may not have.
    function hasPlusSign(text) {
        return (text != null) && (text.length() > 1) && text.substring(0, 1).equals("+");
    }

    // [arm length, bar thickness, gap before the digits] of the drawn "+" for a number font.
    function getPlusMetrics(font) as Lang.Array<Lang.Number> {
        var digitHeight = Graphics.getFontAscent(font) * PLUS_DIGIT_HEIGHT_PERCENT / 100;
        var arm = digitHeight * PLUS_ARM_PERCENT / 100;
        var bar = digitHeight * PLUS_BAR_PERCENT / 100;
        if (bar < 2) {
            bar = 2;
        }
        // Odd lengths keep the two bars centred on each other.
        if ((arm - bar) % 2 != 0) {
            arm += 1;
        }
        var gap = digitHeight * PLUS_GAP_PERCENT / 100;
        if (gap < 1) {
            gap = 1;
        }
        return [arm, bar, gap];
    }

    // Width of a time drawn with drawNumberText: as drawText, with the drawn "+" of an added time.
    function getNumberTextWidth(dc, text, font) {
        if (!hasPlusSign(text)) {
            return dc.getTextWidthInPixels(text, font);
        }
        var metrics = getPlusMetrics(font);
        return metrics[0] + metrics[2] + dc.getTextWidthInPixels(text.substring(1, text.length()), font);
    }

    // A time in a large number font, centred on centerX like drawText. An added time's "+" is drawn as
    // two bars in the current color, centred on the digits; any other text is drawText itself.
    function drawNumberText(dc, centerX, y, font, text) as Void {
        if (!hasPlusSign(text)) {
            dc.drawText(centerX, y, font, text, Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }
        var digits = text.substring(1, text.length());
        var metrics = getPlusMetrics(font);
        var arm = metrics[0];
        var bar = metrics[1];
        var left = centerX - (getNumberTextWidth(dc, text, font) / 2);
        var ascent = Graphics.getFontAscent(font);
        var digitHeight = ascent * PLUS_DIGIT_HEIGHT_PERCENT / 100;
        var middleY = y + ascent - (digitHeight / 2);
        dc.fillRectangle(left, middleY - (bar / 2), arm, bar);
        dc.fillRectangle(left + ((arm - bar) / 2), middleY - (arm / 2), bar, arm);
        dc.drawText(left + arm + metrics[2], y, font, digits, Graphics.TEXT_JUSTIFY_LEFT);
    }
}
