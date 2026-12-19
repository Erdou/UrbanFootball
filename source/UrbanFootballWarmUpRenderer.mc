using Toybox.Graphics;

class UrbanFootballWarmUpRenderer {

    const WARM_UP_BG_COLOR = Graphics.COLOR_BLACK;
    const TITLE_COLOR = Graphics.COLOR_ORANGE;
    const ELAPSED_COLOR = Graphics.COLOR_WHITE;
    const KICK_OFF_COLOR = Graphics.COLOR_GREEN;
    // Mirrors the pre-start START arc: BACK sits around -30 degrees on every supported watch.
    const KICK_OFF_INDICATOR_START_DEG = 338;
    const KICK_OFF_INDICATOR_END_DEG = 320;
    const KICK_OFF_INDICATOR_PEN_WIDTH = 6;
    const KICK_OFF_INDICATOR_INSET = 8;
    const CLOCK_CLEARANCE = 4;

    function initialize() {
    }

    // headerPalette colors the heart-rate header; the warm-up screen itself is always dark, like the pre-start.
    function drawScreen(dc, width, height, heartRateRenderer, headerPalette, hrValue, title, elapsedText, kickOffHint, clockTop) as Void {
        var centerX = width / 2;
        var titleFont = Graphics.FONT_SMALL;
        var elapsedFont = Graphics.FONT_NUMBER_MEDIUM;
        var titleHeight = dc.getFontHeight(titleFont);
        var hintHeight = dc.getFontHeight(Graphics.FONT_TINY);
        var gap = height * 2 / 100;
        if (gap < 3) {
            gap = 3;
        }

        var areaTop = heartRateRenderer.getHeaderBottom(width, height) + gap;
        var areaBottom = height - (height * 12 / 100);
        if (clockTop != null && (clockTop - CLOCK_CLEARANCE) < areaBottom) {
            areaBottom = clockTop - CLOCK_CLEARANCE;
        }

        var blockHeight = titleHeight + dc.getFontHeight(elapsedFont) + hintHeight + (gap * 2);
        if (blockHeight > (areaBottom - areaTop)) {
            // Small screens (Instinct) or a visible clock: fall back to the smaller number font.
            elapsedFont = Graphics.FONT_NUMBER_MILD;
            blockHeight = titleHeight + dc.getFontHeight(elapsedFont) + hintHeight + (gap * 2);
        }

        var titleY = areaTop + ((areaBottom - areaTop - blockHeight) / 2);
        if (titleY < areaTop) {
            titleY = areaTop;
        }
        var elapsedY = titleY + titleHeight + gap;
        var hintY = elapsedY + dc.getFontHeight(elapsedFont) + gap;

        dc.setColor(WARM_UP_BG_COLOR, WARM_UP_BG_COLOR);
        dc.clear();

        heartRateRenderer.drawHeader(dc, width, height, hrValue, headerPalette);

        dc.setColor(TITLE_COLOR, Graphics.COLOR_TRANSPARENT);
        UrbanFootballLayout.drawFittedText(dc, centerX, titleY, titleFont, title, width, height);

        dc.setColor(ELAPSED_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, elapsedY, elapsedFont, elapsedText, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(KICK_OFF_COLOR, Graphics.COLOR_TRANSPARENT);
        var hintFont = getHintFont(dc, width, height, hintY, hintHeight, kickOffHint);
        dc.drawText(centerX, hintY, hintFont, kickOffHint, Graphics.TEXT_JUSTIFY_CENTER);

        drawKickOffIndicator(dc, width, height);
    }

    // Long translations drop to the smallest font when FONT_TINY would spill past the round edge.
    // Unlike drawFittedText this also applies to fixed-layout screens, where the hint sits low.
    function getHintFont(dc, width, height, hintY, hintHeight, text) {
        var availableWidth = (2 * UrbanFootballLayout.getVisibleHalfWidth(width, height, hintY + hintHeight)) - 8;
        if (dc.getTextWidthInPixels(text, Graphics.FONT_TINY) <= availableWidth) {
            return Graphics.FONT_TINY;
        }
        return Graphics.FONT_XTINY;
    }

    function drawKickOffIndicator(dc, width, height) as Void {
        var outerRadius = (height / 2) - UrbanFootballLayout.scaleX(KICK_OFF_INDICATOR_INSET, width, height);

        dc.setColor(KICK_OFF_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(KICK_OFF_INDICATOR_PEN_WIDTH, width, height));
        dc.drawArc(width / 2, height / 2, outerRadius, Graphics.ARC_CLOCKWISE, KICK_OFF_INDICATOR_START_DEG, KICK_OFF_INDICATOR_END_DEG);
        dc.setPenWidth(1);
    }
}
