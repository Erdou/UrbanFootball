using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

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

    // Semi-octagonal screens (Instinct E, Instinct 3 Solar) show a circle of about 9/16 of the width
    // in radius, cut by the square display (99 to 101 px on a 176 px screen in the simulator).
    const SEMI_OCTAGON_RADIUS_SIXTEENTHS = 9;
    // Gap kept between a title and a subscreen, in hundredths of the width (as the goal timeline).
    const SUBSCREEN_CLEARANCE_PERCENT = 4;
    const SUBSCREEN_MIN_CLEARANCE = 3;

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

    function isSemiOctagonScreen() {
        return System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_SEMI_OCTAGON;
    }

    // Half of the visible width at row y: round screens narrow towards the top and bottom.
    function getVisibleHalfWidth(width, height, y) {
        if (!isRoundScreen()) {
            return width / 2;
        }
        return getChordHalfWidth(width, height, y, width / 2);
    }

    // Half of the chord at row y of a circle of the given radius centred on the screen, at most half
    // the screen width.
    function getChordHalfWidth(width, height, y, radius) {
        var dy = y - (height / 2);
        if (dy < 0) {
            dy = -dy;
        }
        if (dy >= radius) {
            return 0;
        }
        var half = Math.sqrt((radius * radius) - (dy * dy)).toNumber();
        if (half > width / 2) {
            return width / 2;
        }
        return half;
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
    // at the highest of those rows; XTINY is the last resort, centred in the slot.
    // A subscreen (Instinct) over the title's rows ends the usable width at its left edge: the title
    // then moves left just enough to clear it, and a title that cannot clear it even in XTINY starts
    // at the left edge of the screen.
    function drawFittedTitle(dc, centerX, y, font, text, width, height) as Void {
        var slotHeight = dc.getFontHeight(font);
        var drawFont = font;
        var placement = getTitlePlacement(dc, text, drawFont, centerX, y, slotHeight, width, height);
        while (placement == null && drawFont != Graphics.FONT_XTINY) {
            drawFont = getSmallerFont(drawFont);
            placement = getTitlePlacement(dc, text, drawFont, centerX, y, slotHeight, width, height);
        }
        if (placement == null) {
            var fontHeight = dc.getFontHeight(drawFont);
            var drawY = y + ((slotHeight - fontHeight) / 2);
            placement = [centerX, drawY, Graphics.TEXT_JUSTIFY_CENTER] as Lang.Array<Lang.Number>;
            if (getSubscreenLimit(width, drawY, fontHeight) != null) {
                placement = [centerX - (getTitleLineWidth(width, height, drawY, fontHeight) / 2), drawY, Graphics.TEXT_JUSTIFY_LEFT] as Lang.Array<Lang.Number>;
            }
        }
        var position = placement as Lang.Array<Lang.Number>;
        dc.drawText(position[0], position[1], drawFont, text, position[2]);
    }

    // [x, y, justification] for text in font as a title, at the highest row, from centred in the slot
    // [y, y + slotHeight) down to its bottom, where it fits the visible width; null when it fits on
    // none of them. The preferred font fills the slot, so it is only checked at y. The title stays
    // centred on centerX unless a subscreen is in the way; it then ends at the subscreen's limit.
    function getTitlePlacement(dc, text, font, centerX, y, slotHeight, width, height) {
        var fontHeight = dc.getFontHeight(font);
        var textWidth = dc.getTextWidthInPixels(text, font);
        var lowestY = y + slotHeight - fontHeight;
        for (var drawY = y + ((slotHeight - fontHeight) / 2); drawY <= lowestY; drawY += 1) {
            var halfWidth = getTitleLineWidth(width, height, drawY, fontHeight) / 2;
            var left = centerX - halfWidth;
            var right = centerX + halfWidth;
            var limit = getSubscreenLimit(width, drawY, fontHeight);
            if (limit != null && limit < right) {
                right = limit;
            }
            if (textWidth <= right - left) {
                if (centerX - (textWidth / 2) + textWidth <= right) {
                    return [centerX, drawY, Graphics.TEXT_JUSTIFY_CENTER] as Lang.Array<Lang.Number>;
                }
                return [right - textWidth, drawY, Graphics.TEXT_JUSTIFY_LEFT] as Lang.Array<Lang.Number>;
            }
        }
        return null;
    }

    // Visible width for a title line whose slot starts at y: getVisibleLineWidth, and on
    // semi-octagonal screens the chord of their visible circle at the same rows.
    function getTitleLineWidth(width, height, y, lineHeight) {
        if (!isSemiOctagonScreen()) {
            return getVisibleLineWidth(width, height, y, lineHeight);
        }
        var radius = (width * SEMI_OCTAGON_RADIUS_SIXTEENTHS) / 16;
        var halfWidth = getChordHalfWidth(width, height, y + (lineHeight / 4), radius);
        var bottomHalfWidth = getChordHalfWidth(width, height, y + lineHeight - (lineHeight / 8), radius);
        if (bottomHalfWidth < halfWidth) {
            halfWidth = bottomHalfWidth;
        }
        return 2 * halfWidth;
    }

    // Rightmost x a line in rows [y, y + lineHeight) may reach to stay clear of a subscreen
    // (Instinct) over those rows, or null when no subscreen is in the way.
    function getSubscreenLimit(width, y, lineHeight) {
        var subscreen = getSubscreen();
        if (subscreen == null || y >= subscreen.y + subscreen.height || y + lineHeight <= subscreen.y) {
            return null;
        }
        var clearance = (width * SUBSCREEN_CLEARANCE_PERCENT) / 100;
        if (clearance < SUBSCREEN_MIN_CLEARANCE) {
            clearance = SUBSCREEN_MIN_CLEARANCE;
        }
        return subscreen.x - clearance;
    }
}
