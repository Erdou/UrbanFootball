import Toybox.Lang;
using Toybox.Graphics;
using Toybox.Math;
using Toybox.System;

// Draws each team's running exclusion countdowns under its score, between the score digits
// and the game line, kept inside that team's half of the screen.
class UrbanFootballExclusionRenderer {

    const ROW_FONT = Graphics.FONT_XTINY;
    // Clearance wanted between the countdown digits and the score above / game line below.
    const ROW_CLEARANCE = 5;
    // Smallest clearance accepted when countdowns have to be stacked on narrow screens.
    const STACK_MIN_CLEARANCE = 2;
    const STACK_LINE_SPACING = 3;
    // Digits cover about 80% of a font's ascent on Garmin system fonts (the SDK does not
    // expose internal leading), so this is used to estimate where digits really start.
    const DIGIT_HEIGHT_PERCENT = 80;
    const EDGE_MARGIN = 4;
    // Free space kept between the two teams' countdowns around the vertical centre line,
    // as a share of the screen width so both teams' lines stay visibly apart on large screens.
    const CENTER_GAP_PERCENT = 8;
    const CENTER_GAP_MIN = 8;

    function initialize() {
    }

    function getDigitHeight(font) {
        return Graphics.getFontAscent(font) * DIGIT_HEIGHT_PERCENT / 100;
    }

    // Estimated top of the digits of a text drawn at y.
    function getDigitTop(font, y) {
        return y + Graphics.getFontAscent(font) - getDigitHeight(font);
    }

    // Space wanted between the score digits and the digits of the line below for one countdown line.
    function getRowBandHeight() {
        return getDigitHeight(ROW_FONT) + (2 * ROW_CLEARANCE);
    }

    // How far the score must move up so one countdown line fits between the score digits
    // (which end on their baseline) and the game line digits, with ROW_CLEARANCE on each side.
    function getScoreLift(scoreBaseline, gameTimeY, gameTimeFont, maxLift) {
        var available = getDigitTop(gameTimeFont, gameTimeY) - scoreBaseline;
        var lift = getRowBandHeight() - available;
        if (lift > maxLift) {
            lift = maxLift;
        }
        if (lift < 0) {
            lift = 0;
        }
        return lift;
    }

    // Baseline of one countdown line centred between the score digits and the game line digits.
    function getRowBaseline(scoreBaseline, bandBottom) {
        return (scoreBaseline + bandBottom + getDigitHeight(ROW_FONT)) / 2;
    }

    // Top of the digits of that single countdown line: team color panels stop above it.
    (:colorDisplay)
    function getRowDigitTop(scoreBaseline, gameTimeY, gameTimeFont) {
        return getRowBaseline(scoreBaseline, getDigitTop(gameTimeFont, gameTimeY)) - getDigitHeight(ROW_FONT);
    }

    function drawRows(
        dc,
        width,
        height,
        leftAnchorX,
        rightAnchorX,
        scoreBaseline,
        gameTimeY,
        gameTimeFont,
        leftTexts as Array<String>,
        rightTexts as Array<String>,
        color,
        leftHalo,
        rightHalo
    ) as Void {
        var bandBottom = getDigitTop(gameTimeFont, gameTimeY);
        drawTeam(dc, width, height, true, leftAnchorX, scoreBaseline, bandBottom, leftTexts, color, leftHalo);
        drawTeam(dc, width, height, false, rightAnchorX, scoreBaseline, bandBottom, rightTexts, color, rightHalo);
    }

    // halo: null, or a color drawn 1 px around the text (where the countdowns cross a team color panel).
    function drawTeam(dc, width, height, isLeft, anchorX, scoreBaseline, bandBottom, texts as Array<String>, color, halo) as Void {
        var count = texts.size();
        if (count == 0) {
            return;
        }

        var ascent = Graphics.getFontAscent(ROW_FONT);
        var digitHeight = getDigitHeight(ROW_FONT);
        var text = texts[0];
        for (var i = 1; i < count; i += 1) {
            text = text + " " + texts[i];
        }

        // Preferred: one line centred between the score and the game line.
        var baseline = getRowBaseline(scoreBaseline, bandBottom);
        var span = getSideSpan(width, height, isLeft, baseline - digitHeight, baseline);
        var textWidth = dc.getTextWidthInPixels(text, ROW_FONT);
        if (count == 1 || textWidth <= (span[1] - span[0])) {
            drawClamped(dc, text, textWidth, anchorX, span, baseline - ascent, color, halo);
            return;
        }

        // Narrow screens: one countdown per line when the band is tall enough.
        var blockHeight = (count * digitHeight) + ((count - 1) * STACK_LINE_SPACING);
        if (blockHeight + (2 * STACK_MIN_CLEARANCE) <= (bandBottom - scoreBaseline)) {
            var lineBaseline = ((scoreBaseline + bandBottom - blockHeight) / 2) + digitHeight;
            for (var i = 0; i < count; i += 1) {
                var lineSpan = getSideSpan(width, height, isLeft, lineBaseline - digitHeight, lineBaseline);
                var lineWidth = dc.getTextWidthInPixels(texts[i], ROW_FONT);
                drawClamped(dc, texts[i], lineWidth, anchorX, lineSpan, lineBaseline - ascent, color, halo);
                lineBaseline += digitHeight + STACK_LINE_SPACING;
            }
            return;
        }

        // Last resort: the soonest countdown and how many more are running, e.g. "0:32 +1".
        var shortText = texts[0] + " +" + (count - 1).toString();
        var shortWidth = dc.getTextWidthInPixels(shortText, ROW_FONT);
        if (shortWidth <= (span[1] - span[0])) {
            drawClamped(dc, shortText, shortWidth, anchorX, span, baseline - ascent, color, halo);
            return;
        }

        drawClamped(dc, text, textWidth, anchorX, span, baseline - ascent, color, halo);
    }

    // One centred line in a slot sized for font; drops to the row font when the text would be cut by the
    // screen edge (long translations of the exclusion prompt or reminder on 240-280 px screens).
    function drawFittedLine(dc, centerX, y, font, text, width, height) as Void {
        var slotHeight = dc.getFontHeight(font);
        var maxWidth = (2 * getVisibleHalfWidth(width, height, y + (slotHeight / 4), y + slotHeight - (slotHeight / 8))) - (2 * EDGE_MARGIN);
        var drawFont = font;
        var drawY = y;
        if (dc.getTextWidthInPixels(text, font) > maxWidth) {
            drawFont = ROW_FONT;
            drawY = y + ((slotHeight - dc.getFontHeight(drawFont)) / 2);
        }
        dc.drawText(centerX, drawY, drawFont, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Centres the text on anchorX, moved as little as needed to stay within span (inner edge wins).
    function drawClamped(dc, text, textWidth, anchorX, span as Array<Number>, y, color, halo) as Void {
        var centerX = anchorX;
        if (centerX - (textWidth / 2) < span[0]) {
            centerX = span[0] + (textWidth / 2);
        }
        if (centerX + (textWidth / 2) > span[1]) {
            centerX = span[1] - (textWidth / 2);
        }
        if (halo != null) {
            dc.setColor(halo, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX - 1, y, ROW_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX + 1, y, ROW_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, y - 1, ROW_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, y + 1, ROW_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, y, ROW_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Horizontal range [minX, maxX] of one team's half that stays visible between top and bottom.
    function getSideSpan(width, height, isLeft, top, bottom) as Array<Number> {
        var centerX = width / 2;
        var halfVisible = getVisibleHalfWidth(width, height, top, bottom);
        var halfGap = (width * CENTER_GAP_PERCENT / 100) / 2;
        if (halfGap < CENTER_GAP_MIN / 2) {
            halfGap = CENTER_GAP_MIN / 2;
        }
        if (isLeft) {
            return [centerX - halfVisible + EDGE_MARGIN, centerX - halfGap];
        }
        return [centerX + halfGap, centerX + halfVisible - EDGE_MARGIN];
    }

    function getVisibleHalfWidth(width, height, top, bottom) {
        if (System.getDeviceSettings().screenShape != System.SCREEN_SHAPE_ROUND) {
            return width / 2;
        }

        var radius = width / 2;
        if (height < width) {
            radius = height / 2;
        }
        var centerY = height / 2;
        var farthest = (top - centerY).abs();
        var bottomDistance = (bottom - centerY).abs();
        if (bottomDistance > farthest) {
            farthest = bottomDistance;
        }
        if (farthest >= radius) {
            return 0;
        }
        return Math.sqrt((radius * radius) - (farthest * farthest)).toNumber();
    }
}
