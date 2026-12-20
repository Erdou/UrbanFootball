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
        rightHalo,
        undoMark as Array<Number> or Null,
        undoColor
    ) as Void {
        var bandBottom = getDigitTop(gameTimeFont, gameTimeY);
        // undoMark: [0 for the left team or 1 for the right team, index in its texts] of the countdown
        // that can still be undone, drawn in undoColor; null when there is none.
        var leftUndoIndex = null;
        var rightUndoIndex = null;
        if (undoMark != null) {
            if (undoMark[0] == 0) {
                leftUndoIndex = undoMark[1];
            } else {
                rightUndoIndex = undoMark[1];
            }
        }
        drawTeam(dc, width, height, true, leftAnchorX, scoreBaseline, bandBottom, leftTexts, color, leftHalo, leftUndoIndex, undoColor);
        drawTeam(dc, width, height, false, rightAnchorX, scoreBaseline, bandBottom, rightTexts, color, rightHalo, rightUndoIndex, undoColor);
    }

    // halo: null, or a color drawn 1 px around the text (where the countdowns cross a team color panel).
    // undoIndex: null, or the index in texts of the countdown drawn in undoColor instead of color.
    function drawTeam(dc, width, height, isLeft, anchorX, scoreBaseline, bandBottom, texts as Array<String>, color, halo, undoIndex, undoColor) as Void {
        var count = texts.size();
        if (count == 0) {
            return;
        }
        if (undoIndex != null && (undoIndex < 0 || undoIndex >= count)) {
            undoIndex = null;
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
            drawLine(dc, texts, text, textWidth, undoIndex, anchorX, span, baseline - ascent, color, undoColor, halo);
            return;
        }

        // Narrow screens: one countdown per line when the band is tall enough.
        var blockHeight = (count * digitHeight) + ((count - 1) * STACK_LINE_SPACING);
        if (blockHeight + (2 * STACK_MIN_CLEARANCE) <= (bandBottom - scoreBaseline)) {
            var lineBaseline = ((scoreBaseline + bandBottom - blockHeight) / 2) + digitHeight;
            for (var i = 0; i < count; i += 1) {
                var lineSpan = getSideSpan(width, height, isLeft, lineBaseline - digitHeight, lineBaseline);
                var lineWidth = dc.getTextWidthInPixels(texts[i], ROW_FONT);
                var lineColor = (undoIndex != null && i == undoIndex) ? undoColor : color;
                drawClamped(dc, texts[i], lineWidth, anchorX, lineSpan, lineBaseline - ascent, lineColor, halo);
                lineBaseline += digitHeight + STACK_LINE_SPACING;
            }
            return;
        }

        // Last resort: the soonest countdown and how many more are running, e.g. "0:32 +1".
        var shortText = texts[0] + " +" + (count - 1).toString();
        var shortWidth = dc.getTextWidthInPixels(shortText, ROW_FONT);
        if (shortWidth <= (span[1] - span[0])) {
            // The countdown that can be undone is either the one shown or one of the "+N".
            var shortUndoIndex = null;
            if (undoIndex != null) {
                shortUndoIndex = (undoIndex == 0) ? 0 : 1;
            }
            var pieces = [texts[0], "+" + (count - 1).toString()] as Array<String>;
            drawLine(dc, pieces, shortText, shortWidth, shortUndoIndex, anchorX, span, baseline - ascent, color, undoColor, halo);
            return;
        }

        drawLine(dc, texts, text, textWidth, undoIndex, anchorX, span, baseline - ascent, color, undoColor, halo);
    }

    // One line made of pieces joined by spaces (text, textWidth wide). Without undoIndex it is drawn
    // in one go; otherwise piece by piece from the same left edge, that piece in undoColor.
    function drawLine(dc, pieces as Array<String>, text, textWidth, undoIndex, anchorX, span as Array<Number>, y, color, undoColor, halo) as Void {
        if (undoIndex == null) {
            drawClamped(dc, text, textWidth, anchorX, span, y, color, halo);
            return;
        }
        if (pieces.size() == 1) {
            drawClamped(dc, text, textWidth, anchorX, span, y, undoColor, halo);
            return;
        }

        var x = getClampedCenter(textWidth, anchorX, span) - (textWidth / 2);
        for (var i = 0; i < pieces.size(); i += 1) {
            var pieceColor = (i == undoIndex) ? undoColor : color;
            if (halo != null) {
                dc.setColor(halo, Graphics.COLOR_TRANSPARENT);
                dc.drawText(x - 1, y, ROW_FONT, pieces[i], Graphics.TEXT_JUSTIFY_LEFT);
                dc.drawText(x + 1, y, ROW_FONT, pieces[i], Graphics.TEXT_JUSTIFY_LEFT);
                dc.drawText(x, y - 1, ROW_FONT, pieces[i], Graphics.TEXT_JUSTIFY_LEFT);
                dc.drawText(x, y + 1, ROW_FONT, pieces[i], Graphics.TEXT_JUSTIFY_LEFT);
            }
            dc.setColor(pieceColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, ROW_FONT, pieces[i], Graphics.TEXT_JUSTIFY_LEFT);
            x += dc.getTextWidthInPixels(pieces[i] + " ", ROW_FONT);
        }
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

    // anchorX, moved as little as needed for a text textWidth wide to stay within span (inner edge wins).
    function getClampedCenter(textWidth, anchorX, span as Array<Number>) {
        var centerX = anchorX;
        if (centerX - (textWidth / 2) < span[0]) {
            centerX = span[0] + (textWidth / 2);
        }
        if (centerX + (textWidth / 2) > span[1]) {
            centerX = span[1] - (textWidth / 2);
        }
        return centerX;
    }

    // Centres the text on anchorX, moved as little as needed to stay within span (inner edge wins).
    function drawClamped(dc, text, textWidth, anchorX, span as Array<Number>, y, color, halo) as Void {
        var centerX = getClampedCenter(textWidth, anchorX, span);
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
