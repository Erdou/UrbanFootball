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
    const SCORE_SEPARATOR_WIDTH = 16;
    const SCORE_SEPARATOR_HEIGHT = 2;
    const SCORE_SEPARATOR_GAP = 12;

    const SHIFT_STEPS = 8;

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

    // titleText replaces the score before kickoff; gameTimeText and clockText may be null.
    function drawScreen(
        dc,
        width,
        height,
        minute,
        showScore,
        scoreA,
        scoreB,
        titleText,
        gameTimeText,
        goalieTimerEnabled,
        goalieTimeText,
        goalieTimerOvertime,
        clockText
    ) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();

        var gap = height * 2 / 100;
        if (gap < 4) {
            gap = 4;
        }

        var topFont = showScore ? SCORE_FONT : TITLE_FONT;
        var topHeight = dc.getFontHeight(topFont);
        var totalHeight = topHeight;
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

        dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
        if (showScore) {
            // Centre each score so even two-digit scores keep SCORE_SEPARATOR_GAP around the dash.
            var scoreOffset = (dc.getTextWidthInPixels("00", SCORE_FONT) / 2) + (SCORE_SEPARATOR_WIDTH / 2) + SCORE_SEPARATOR_GAP;
            dc.drawText(centerX - scoreOffset, y, SCORE_FONT, scoreA.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX + scoreOffset, y, SCORE_FONT, scoreB.toString(), Graphics.TEXT_JUSTIFY_CENTER);
            dc.fillRectangle(
                centerX - (SCORE_SEPARATOR_WIDTH / 2),
                y + (topHeight / 2) - (SCORE_SEPARATOR_HEIGHT / 2),
                SCORE_SEPARATOR_WIDTH,
                SCORE_SEPARATOR_HEIGHT
            );
        } else if (titleText != null) {
            dc.drawText(centerX, y, TITLE_FONT, titleText, Graphics.TEXT_JUSTIFY_CENTER);
        }
        y += topHeight;

        if (gameTimeText != null) {
            y += gap;
            dc.drawText(centerX, y, GAME_TIME_FONT, gameTimeText, Graphics.TEXT_JUSTIFY_CENTER);
            y += dc.getFontHeight(GAME_TIME_FONT);
        }

        if (goalieTimerEnabled) {
            y += gap;
            dc.setColor(goalieTimerOvertime ? ALERT_COLOR : TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, y, GOALIE_FONT, goalieTimeText, Graphics.TEXT_JUSTIFY_CENTER);
            y += dc.getFontHeight(GOALIE_FONT);
        }

        if (clockText != null) {
            y += gap;
            dc.setColor(TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, y, CLOCK_FONT, clockText, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}
