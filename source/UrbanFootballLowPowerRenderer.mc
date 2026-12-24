import Toybox.Lang;
using Toybox.Graphics;
using Toybox.Math;

// Reduced match screen for the AMOLED low-power (always-on) display mode.
// In that mode the system blanks the screen when the app lights up more than
// 10% of the display's luminance, so this layout keeps a black background,
// dim text and no static artwork, and shifts everything a few pixels every
// minute so no pixel stays lit in the same place.
class UrbanFootballLowPowerRenderer {

    const BG_COLOR = Graphics.COLOR_BLACK;
    const TEXT_COLOR = Graphics.COLOR_LT_GRAY;
    const ALERT_COLOR = Graphics.COLOR_RED;
    const SCORE_FONT = Graphics.FONT_NUMBER_MEDIUM;
    // Timer layout: the match time takes the score font and the score steps down to a text font, which
    // keeps the lit area (and the luminance) close to the score layout's.
    const TIMER_SCORE_FONT = Graphics.FONT_LARGE;
    // A time with more digits than "00:00" (game time over one hour, a 100-minute period) steps down a
    // number font, so the lit area stays about the same.
    const TIMER_LONG_TIME_FONT = Graphics.FONT_NUMBER_MILD;
    const TIMER_TIME_SAMPLE = "00:00";
    const TIMER_LABEL_FONT = Graphics.FONT_XTINY;
    const TITLE_FONT = Graphics.FONT_SMALL;
    const GAME_TIME_FONT = Graphics.FONT_TINY;
    const GOALIE_FONT = Graphics.FONT_SMALL;
    const CLOCK_FONT = Graphics.FONT_XTINY;
    const EXCLUSION_FONT = Graphics.FONT_XTINY;
    // Sizes in the 260 px reference layout, scaled through UrbanFootballLayout.
    const LINE_GAP = 5;
    const SCORE_SEPARATOR_WIDTH = 9;
    const SCORE_SEPARATOR_GAP = 7;
    // Kept thin on every screen: fewer lit pixels.
    const SCORE_SEPARATOR_HEIGHT = 2;

    // Burn-in shift stays in real pixels whatever the screen size (Garmin suggests up to four).
    const SHIFT_STEPS = 8;
    const SHIFT_MAX = 4;
    // Timer layout: room kept between the score row and the screen edge, on top of the shift.
    const TIMER_EDGE_MARGIN = 2;

    // Share of the score font ascent covered by the digits (see UrbanFootballMainScreenRenderer).
    const FOUL_DIGIT_PERCENT_FIXED = 67;
    const FOUL_DIGIT_PERCENT_SCALED = 80;

    var _foulRenderer = null;

    function initialize() {
    }

    // Walks a 4-pixel ring one step per minute: 0, 3, 4, 3, 0, -3, -4, -3.
    function getShiftX(minute) {
        var step = minute % SHIFT_STEPS;
        if (step == 0 || step == 4) {
            return 0;
        }
        if (step == 2) {
            return 4;
        }
        if (step == 6) {
            return -4;
        }
        return (step < 4) ? 3 : -3;
    }

    // Same ring a quarter turn behind, so the offset traces a circle: -4, -3, 0, 3, 4, 3, 0, -3.
    function getShiftY(minute) {
        return getShiftX(minute + SHIFT_STEPS - 2);
    }

    // True when a row of text whose ink edge farthest from the centre is at rowY, and which spans halfWidth
    // on each side of the centre, stays on screen whatever the burn-in shift, with TIMER_EDGE_MARGIN to spare.
    function isRowInside(width, height, rowY, halfWidth) {
        var margin = SHIFT_MAX + TIMER_EDGE_MARGIN;
        if (rowY < margin || rowY > (height - margin)) {
            return false;
        }
        if (!UrbanFootballLayout.isRoundScreen()) {
            return true;
        }
        var radius = (((width < height) ? width : height) / 2) - margin;
        var dy = (height / 2) - rowY;
        if (dy < 0) {
            dy = -dy;
        }
        if (dy >= radius) {
            return false;
        }
        return Math.sqrt((radius * radius) - (dy * dy)) >= halfWidth;
    }

    // titleText replaces the score before kickoff. Exclusion texts (one line of running
    // countdowns per team, drawn under its score), gameTimeText and clockText may be null.
    // gameTimeStopped draws the game time line in red (match clock stoppage).
    // bigTimeText selects the timer layout: gameTimeText is then the clock label, drawn small
    // above the time, and the time takes the score font; null keeps the score layout. During a
    // stoppage only the label turns red there; the time stays gray.
    // foulMarks: null, or the foul counter's [left count, right count, limit, ...] (see the match screen).
    function drawScreen(
        dc,
        width,
        height,
        minute,
        showScore,
        scoreA,
        scoreB,
        leftExclusionText,
        rightExclusionText,
        titleText,
        gameTimeText,
        goalieTimerEnabled,
        goalieTimeText,
        goalieTimerOvertime,
        clockText,
        gameTimeStopped,
        bigTimeText,
        foulMarks
    ) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();

        var gap = UrbanFootballLayout.scaleY(LINE_GAP, height);
        var separatorWidth = UrbanFootballLayout.scaleX(SCORE_SEPARATOR_WIDTH, width, height);
        var separatorGap = UrbanFootballLayout.scaleX(SCORE_SEPARATOR_GAP, width, height);

        var timerLayout = showScore && gameTimeText != null && bigTimeText != null;
        var scoreFont = timerLayout ? TIMER_SCORE_FONT : SCORE_FONT;
        var gameTimeFont = timerLayout ? TIMER_LABEL_FONT : GAME_TIME_FONT;
        var topFont = showScore ? scoreFont : TITLE_FONT;
        var topHeight = dc.getFontHeight(topFont);
        // Timer layout: the empty band above the time's digits (about a fifth of the font ascent) tucks
        // under its label, so the stack is shorter.
        var timeFont = SCORE_FONT;
        // An added time ("+01:12") keeps the size of the time it follows: only its digits are compared.
        var bigTimeDigits = bigTimeText;
        if (UrbanFootballLayout.hasPlusSign(bigTimeText)) {
            bigTimeDigits = bigTimeText.substring(1, bigTimeText.length());
        }
        if (timerLayout && dc.getTextWidthInPixels(bigTimeDigits, SCORE_FONT) > dc.getTextWidthInPixels(TIMER_TIME_SAMPLE, SCORE_FONT)) {
            timeFont = TIMER_LONG_TIME_FONT;
        }
        var timeTuck = timerLayout ? (Graphics.getFontAscent(timeFont) / 5) : 0;
        var linesHeight = topHeight;
        var gapCount = 0;
        var showExclusions = showScore && (leftExclusionText != null || rightExclusionText != null);
        if (showExclusions) {
            linesHeight += dc.getFontHeight(EXCLUSION_FONT);
            gapCount += 1;
        }
        if (gameTimeText != null) {
            linesHeight += dc.getFontHeight(gameTimeFont);
            gapCount += 1;
        }
        if (timerLayout) {
            linesHeight += dc.getFontHeight(timeFont) - timeTuck;
        }
        if (goalieTimerEnabled) {
            linesHeight += dc.getFontHeight(GOALIE_FONT);
            gapCount += 1;
        }
        if (clockText != null) {
            linesHeight += dc.getFontHeight(CLOCK_FONT);
            gapCount += 1;
        }

        // Centre each score so even two-digit scores keep separatorGap around the dash.
        var scoreOffset = (dc.getTextWidthInPixels("00", scoreFont) / 2) + (separatorWidth / 2) + separatorGap;

        if (timerLayout) {
            // The timer layout's stack is taller: drop the line gaps when the score row at the top, or the
            // clock line at the bottom, would come too close to the screen edge for the burn-in shift.
            var stackTop = (height - linesHeight - (gapCount * gap)) / 2;
            var scoreInkTop = stackTop + (Graphics.getFontAscent(scoreFont) / 5);
            var scoreRowHalfWidth = scoreOffset + (dc.getTextWidthInPixels("00", scoreFont) / 2);
            var fits = isRowInside(width, height, scoreInkTop, scoreRowHalfWidth);
            if (fits && clockText != null) {
                fits = isRowInside(width, height, height - stackTop, dc.getTextWidthInPixels(clockText, CLOCK_FONT) / 2);
            }
            if (!fits) {
                gap = 0;
            }
        }
        var totalHeight = linesHeight + (gapCount * gap);

        var centerX = (width / 2) + getShiftX(minute);
        var y = ((height - totalHeight) / 2) + getShiftY(minute);

        dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
        if (showScore) {
            dc.drawText(centerX - scoreOffset, y, scoreFont, scoreA.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX + scoreOffset, y, scoreFont, scoreB.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.fillRectangle(
                centerX - (separatorWidth / 2),
                y + (topHeight / 2) - (SCORE_SEPARATOR_HEIGHT / 2),
                separatorWidth,
                SCORE_SEPARATOR_HEIGHT
            );
            if (foulMarks != null) {
                drawFoulIndicators(dc, width, height, centerX, y, scoreOffset, scoreFont, scoreA, scoreB, foulMarks);
                // The pips leave their own (possibly red) color on the dc; the lines below are gray.
                dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            }
        } else if (titleText != null) {
            UrbanFootballLayout.drawFittedText(dc, centerX, y, TITLE_FONT, titleText, width, height);
        }
        y += topHeight;

        if (showExclusions) {
            y += gap;
            dc.setColor(ALERT_COLOR, Graphics.COLOR_TRANSPARENT);
            // Under each score, but never past the dash gap, so the two teams stay apart.
            var halfGap = (separatorWidth / 2) + separatorGap;
            if (leftExclusionText != null) {
                var leftX = centerX - scoreOffset;
                var maxLeftX = centerX - halfGap - (dc.getTextWidthInPixels(leftExclusionText, EXCLUSION_FONT) / 2);
                if (leftX > maxLeftX) {
                    leftX = maxLeftX;
                }
                dc.drawText(leftX, y, EXCLUSION_FONT, leftExclusionText, Graphics.TEXT_JUSTIFY_CENTER);
            }
            if (rightExclusionText != null) {
                var rightX = centerX + scoreOffset;
                var minRightX = centerX + halfGap + (dc.getTextWidthInPixels(rightExclusionText, EXCLUSION_FONT) / 2);
                if (rightX < minRightX) {
                    rightX = minRightX;
                }
                dc.drawText(rightX, y, EXCLUSION_FONT, rightExclusionText, Graphics.TEXT_JUSTIFY_CENTER);
            }
            dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            y += dc.getFontHeight(EXCLUSION_FONT);
        }

        if (gameTimeText != null) {
            y += gap;
            dc.setColor(gameTimeStopped ? ALERT_COLOR : TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, y, gameTimeFont, gameTimeText, width, height);
            y += dc.getFontHeight(gameTimeFont);
        }

        if (timerLayout) {
            dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawNumberText(dc, centerX, y - timeTuck, timeFont, bigTimeText);
            y += dc.getFontHeight(timeFont) - timeTuck;
        }

        if (goalieTimerEnabled) {
            y += gap;
            dc.setColor(goalieTimerOvertime ? ALERT_COLOR : TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, y, GOALIE_FONT, goalieTimeText, width, height);
            y += dc.getFontHeight(GOALIE_FONT);
        }

        if (clockText != null) {
            y += gap;
            dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedText(dc, centerX, y, CLOCK_FONT, clockText, width, height);
        }
    }

    // Foul pips outside each score: the space between the scores belongs to the dash. Gray like the
    // rest of this screen, red at the limit; no undo mark (the screen is bright while buttons are pressed).
    // scoreFont: the score row's font (smaller in the timer layout).
    function drawFoulIndicators(dc, width, height, centerX, scoreY, scoreOffset, scoreFont, scoreA, scoreB, foulMarks as Array) as Void {
        if (_foulRenderer == null) {
            _foulRenderer = new UrbanFootballFoulRenderer();
        }
        var ascent = Graphics.getFontAscent(scoreFont);
        var baseline = scoreY + ascent;
        var digitPercent = UrbanFootballLayout.isScaled(height) ? FOUL_DIGIT_PERCENT_SCALED : FOUL_DIGIT_PERCENT_FIXED;
        var bandTop = baseline - (ascent * digitPercent / 100);
        var areaWidth = _foulRenderer.getPreferredWidth(width, height);
        var leftScoreStart = centerX - scoreOffset - (dc.getTextWidthInPixels(scoreA.toString(), scoreFont) / 2);
        var rightScoreEnd = centerX + scoreOffset + (dc.getTextWidthInPixels(scoreB.toString(), scoreFont) / 2);
        var colors = [TEXT_COLOR, TEXT_COLOR, ALERT_COLOR, TEXT_COLOR, null];
        var margin = _foulRenderer.getSideMargin(width, height);
        _foulRenderer.drawIndicator(
            dc, width, height, leftScoreStart - areaWidth, leftScoreStart, margin, false, bandTop, baseline,
            foulMarks[0], foulMarks[2], false, colors, null
        );
        _foulRenderer.drawIndicator(
            dc, width, height, rightScoreEnd, rightScoreEnd + areaWidth, margin, true, bandTop, baseline,
            foulMarks[1], foulMarks[2], false, colors, null
        );
    }
}
