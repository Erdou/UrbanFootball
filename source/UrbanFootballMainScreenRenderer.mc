import Toybox.Lang;
using Toybox.Graphics;

class UrbanFootballMainScreenRenderer {

    const MAIN_BG_COLOR = Graphics.COLOR_WHITE;
    const PRIMARY_TEXT_COLOR = Graphics.COLOR_BLACK;
    const SECONDARY_TEXT_COLOR = Graphics.COLOR_DK_GRAY;
    const SCORE_HIGHLIGHT_COLOR = Graphics.COLOR_DK_GRAY;
    const SCORE_TOGGLE_COLOR = 0xFF8C00;
    const SCORE_SINGLE_DIGIT_X_OFFSET = 62;
    const SCORE_DOUBLE_DIGIT_X_OFFSET = 80;
    const SCORE_LINE_Y_OFFSET = -50;
    const OVERLAY_RING_PEN_WIDTH = 6;
    const OVERLAY_RING_EDGE_BLEED = 2;
    const STATUS_DOT_RADIUS = 5;
    const CLOCK_CLEARANCE = 4;

    var _exclusionRenderer;

    function initialize() {
        _exclusionRenderer = new UrbanFootballExclusionRenderer();
    }

    // How far the score block must move up so its lowest line clears the time-of-day clock.
    // The goalie line first uses its own free space above it; the block never rises above minScoreY.
    function getClockLift(
        scoreY,
        gameTimeY,
        gameTimeFontHeight,
        goalieY,
        goalieFontHeight,
        goalieTimerEnabled,
        clockTop,
        minScoreY
    ) {
        var gameTimeBottom = gameTimeY + gameTimeFontHeight;
        var lift = gameTimeBottom + CLOCK_CLEARANCE - clockTop;
        if (goalieTimerEnabled) {
            var goalieSlack = goalieY - gameTimeBottom;
            if (goalieSlack < 0) {
                goalieSlack = 0;
            }
            lift = goalieY + goalieFontHeight + CLOCK_CLEARANCE - clockTop - goalieSlack;
        }

        var maxLift = scoreY - minScoreY;
        if (maxLift < 0) {
            maxLift = 0;
        }
        if (lift > maxLift) {
            lift = maxLift;
        }
        if (lift < 0) {
            lift = 0;
        }
        return lift;
    }

    function drawScreen(
        dc,
        width,
        height,
        heartRateRenderer,
        hrValue,
        footIcon,
        scoreA,
        scoreB,
        highlightLeftScore,
        highlightRightScore,
        toggleLeftScore,
        toggleRightScore,
        gameTimeText,
        goalieTimerEnabled,
        goalieTimeText,
        goalieTimerOvertime,
        isRecording,
        activityStarted,
        clockTop,
        exclusionRows as Array<Array<String>> or Null
    ) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var scoreFont = Graphics.FONT_NUMBER_HOT;
        var scoreY = centerY + SCORE_LINE_Y_OFFSET;
        var scoreHeight = dc.getFontHeight(scoreFont);
        var hasTwoDigitScore = (scoreA >= 10 || scoreB >= 10);
        var scoreXOffset = hasTwoDigitScore ? SCORE_DOUBLE_DIGIT_X_OFFSET : SCORE_SINGLE_DIGIT_X_OFFSET;
        var gameTimeFontHeight = dc.getFontHeight(Graphics.FONT_TINY);
        var goalieFont = Graphics.FONT_SMALL;
        var goalieFontHeight = dc.getFontHeight(goalieFont);
        var minGap = height * 2 / 100;
        if (minGap < 4) { minGap = 4; }

        var gameTimeY = centerY + 38;
        var goalieY = centerY + 74;
        if (height > 280) {
            gameTimeY = scoreY + scoreHeight + minGap;
            goalieY = gameTimeY + gameTimeFontHeight + minGap;
        }
        var goalieMaxY = height - goalieFontHeight - 24;
        if (goalieY > goalieMaxY) {
            goalieY = goalieMaxY;
        }

        if (clockTop != null) {
            // Move the whole score block up rather than pushing the goalie line onto the game time.
            var lift = getClockLift(
                scoreY,
                gameTimeY,
                gameTimeFontHeight,
                goalieY,
                goalieFontHeight,
                goalieTimerEnabled,
                clockTop,
                heartRateRenderer.getHeaderBottom() + minGap
            );
            scoreY -= lift;
            gameTimeY -= lift;
            goalieY -= lift;

            var clockSafeMaxY = clockTop - goalieFontHeight - CLOCK_CLEARANCE;
            if (goalieY > clockSafeMaxY) {
                goalieY = clockSafeMaxY;
            }
        }

        // Exclusions enabled: [left countdown texts, right countdown texts]; null keeps the classic layout.
        if (exclusionRows != null) {
            var maxScoreLift = scoreY - (heartRateRenderer.getHeaderBottom() + minGap);
            scoreY -= _exclusionRenderer.getScoreLift(scoreY + Graphics.getFontAscent(scoreFont), gameTimeY, Graphics.FONT_TINY, maxScoreLift);
        }

        dc.setColor(MAIN_BG_COLOR, MAIN_BG_COLOR);
        dc.clear();

        heartRateRenderer.drawHeader(dc, width, height, hrValue, PRIMARY_TEXT_COLOR);

        var leftScoreColor = PRIMARY_TEXT_COLOR;
        if (highlightLeftScore) {
            leftScoreColor = SCORE_HIGHLIGHT_COLOR;
        }
        if (toggleLeftScore) {
            leftScoreColor = SCORE_TOGGLE_COLOR;
        }
        dc.setColor(leftScoreColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX - scoreXOffset, scoreY, scoreFont, scoreA.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        var rightScoreColor = PRIMARY_TEXT_COLOR;
        if (highlightRightScore) {
            rightScoreColor = SCORE_HIGHLIGHT_COLOR;
        }
        if (toggleRightScore) {
            rightScoreColor = SCORE_TOGGLE_COLOR;
        }
        dc.setColor(rightScoreColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX + scoreXOffset, scoreY, scoreFont, scoreB.toString(), Graphics.TEXT_JUSTIFY_CENTER);

        var iconWidth = 40;
        var iconHeight = 40;
        if (footIcon != null) {
            iconWidth = footIcon.getWidth();
            iconHeight = footIcon.getHeight();
        }
        var iconX = centerX - (iconWidth / 2);
        var iconY = scoreY + ((scoreHeight - iconHeight) / 2);

        if (footIcon != null) {
            dc.drawBitmap(iconX, iconY, footIcon);
        } else {
            dc.drawText(centerX, scoreY, Graphics.FONT_LARGE, "-", Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(SECONDARY_TEXT_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, gameTimeY, Graphics.FONT_TINY, gameTimeText, Graphics.TEXT_JUSTIFY_CENTER);

        if (goalieTimerEnabled) {
            if (goalieTimerOvertime) {
                dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Graphics.COLOR_YELLOW, Graphics.COLOR_TRANSPARENT);
            }

            dc.drawText(centerX, goalieY, goalieFont, goalieTimeText, Graphics.TEXT_JUSTIFY_CENTER);
        }

        if (exclusionRows != null) {
            _exclusionRenderer.drawRows(
                dc,
                width,
                height,
                centerX - scoreXOffset,
                centerX + scoreXOffset,
                scoreY + Graphics.getFontAscent(scoreFont),
                gameTimeY,
                Graphics.FONT_TINY,
                exclusionRows[0],
                exclusionRows[1]
            );
        }

        if (isRecording) {
            // Green: actively recording. Red: session exists but paused/stopped.
            var statusDotX = width - STATUS_DOT_RADIUS;
            var statusDotY = STATUS_DOT_RADIUS;
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(statusDotX, statusDotY, STATUS_DOT_RADIUS);
        } else if (activityStarted) {
            var pausedDotX = width - STATUS_DOT_RADIUS;
            var pausedDotY = STATUS_DOT_RADIUS;
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(pausedDotX, pausedDotY, STATUS_DOT_RADIUS);
        }
    }

    function drawPauseAnimationOverlay(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var ringRadius = (minDimension / 2) - (OVERLAY_RING_PEN_WIDTH / 2) + OVERLAY_RING_EDGE_BLEED;
        var halfSize = 34;

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(OVERLAY_RING_PEN_WIDTH);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);

        dc.fillRectangle(centerX - halfSize, centerY - halfSize, halfSize * 2, halfSize * 2);
    }
}
