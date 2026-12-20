import Toybox.Lang;
using Toybox.Graphics;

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

    // titleText replaces the score before kickoff. Exclusion texts (one line of running
    // countdowns per team, drawn under its score), gameTimeText and clockText may be null.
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
        foulMarks
    ) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();

        var gap = UrbanFootballLayout.scaleY(LINE_GAP, height);
        var separatorWidth = UrbanFootballLayout.scaleX(SCORE_SEPARATOR_WIDTH, width, height);
        var separatorGap = UrbanFootballLayout.scaleX(SCORE_SEPARATOR_GAP, width, height);

        var topFont = showScore ? SCORE_FONT : TITLE_FONT;
        var topHeight = dc.getFontHeight(topFont);
        var totalHeight = topHeight;
        var showExclusions = showScore && (leftExclusionText != null || rightExclusionText != null);
        if (showExclusions) {
            totalHeight += gap + dc.getFontHeight(EXCLUSION_FONT);
        }
        if (gameTimeText != null) {
            totalHeight += gap + dc.getFontHeight(GAME_TIME_FONT);
        }
        if (goalieTimerEnabled) {
            totalHeight += gap + dc.getFontHeight(GOALIE_FONT);
        }
        if (clockText != null) {
            totalHeight += gap + dc.getFontHeight(CLOCK_FONT);
        }

        var centerX = (width / 2) + getShiftX(minute);
        var y = ((height - totalHeight) / 2) + getShiftY(minute);

        // Centre each score so even two-digit scores keep separatorGap around the dash.
        var scoreOffset = (dc.getTextWidthInPixels("00", SCORE_FONT) / 2) + (separatorWidth / 2) + separatorGap;

        dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
        if (showScore) {
            dc.drawText(centerX - scoreOffset, y, SCORE_FONT, scoreA.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX + scoreOffset, y, SCORE_FONT, scoreB.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.fillRectangle(
                centerX - (separatorWidth / 2),
                y + (topHeight / 2) - (SCORE_SEPARATOR_HEIGHT / 2),
                separatorWidth,
                SCORE_SEPARATOR_HEIGHT
            );
            if (foulMarks != null) {
                drawFoulIndicators(dc, width, height, centerX, y, scoreOffset, scoreA, scoreB, foulMarks);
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
            UrbanFootballLayout.drawFittedText(dc, centerX, y, GAME_TIME_FONT, gameTimeText, width, height);
            y += dc.getFontHeight(GAME_TIME_FONT);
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
    function drawFoulIndicators(dc, width, height, centerX, scoreY, scoreOffset, scoreA, scoreB, foulMarks as Array) as Void {
        if (_foulRenderer == null) {
            _foulRenderer = new UrbanFootballFoulRenderer();
        }
        var ascent = Graphics.getFontAscent(SCORE_FONT);
        var baseline = scoreY + ascent;
        var digitPercent = UrbanFootballLayout.isScaled(height) ? FOUL_DIGIT_PERCENT_SCALED : FOUL_DIGIT_PERCENT_FIXED;
        var bandTop = baseline - (ascent * digitPercent / 100);
        var areaWidth = _foulRenderer.getPreferredWidth(width, height);
        var leftScoreStart = centerX - scoreOffset - (dc.getTextWidthInPixels(scoreA.toString(), SCORE_FONT) / 2);
        var rightScoreEnd = centerX + scoreOffset + (dc.getTextWidthInPixels(scoreB.toString(), SCORE_FONT) / 2);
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
