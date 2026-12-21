import Toybox.Lang;
using Toybox.Graphics;

class UrbanFootballMainScreenRenderer {

    const SCORE_SINGLE_DIGIT_X_OFFSET = 62;
    const SCORE_DOUBLE_DIGIT_X_OFFSET = 80;
    const SCORE_LINE_Y_OFFSET = -50;
    const OVERLAY_RING_PEN_WIDTH = 6;
    const OVERLAY_RING_EDGE_BLEED = 2;
    const STATUS_DOT_RADIUS = 5;
    const CLOCK_CLEARANCE = 4;
    const PAUSE_SQUARE_HALF_SIZE = 34;
    // Background-colored border of the pause ring and square over team color panels.
    const PAUSE_OVERLAY_BORDER = 4;
    // Scaled screens: gaps of the 260 px reference, measured from the score baseline.
    const SCORE_TO_GAME_TIME_GAP = 15;
    const GAME_TIME_TO_GOALIE_GAP = 7;
    const BOTTOM_MARGIN = 24;
    // Stopped match clock: room on each side of the text inside its band (260 px reference).
    const STOPPED_BAND_PAD_X = 6;

    // Free space kept between the team color panels and the line below the score.
    const TEAM_PANEL_BOTTOM_CLEARANCE = 2;

    // Winner stays: team letter beside the outer edge of each score (260 px reference).
    const TEAM_LETTER_FONT = Graphics.FONT_SMALL;
    const TEAM_LETTER_GAP = 6;
    const TEAM_LETTER_EDGE_MARGIN = 4;

    var _exclusionRenderer;
    var _teamPanelRenderer;

    function initialize() {
        _exclusionRenderer = new UrbanFootballExclusionRenderer();
    }

    // Team color panels under the score band. Monochrome builds have no team colors: they leave out
    // the panel renderer and get the empty variant below (see monkey.jungle).
    (:colorDisplay)
    function drawTeamPanels(
        dc,
        width,
        height,
        palette,
        heartRateRenderer,
        scoreFont,
        scoreY,
        gameTimeY,
        hasExclusionRows,
        iconWidth,
        leftTeamColor,
        rightTeamColor,
        leftFilled,
        rightFilled
    ) as Boolean {
        if (_teamPanelRenderer == null) {
            _teamPanelRenderer = new UrbanFootballTeamPanelRenderer();
        }
        var scoreAscent = Graphics.getFontAscent(scoreFont);
        var scoreBaseline = scoreY + scoreAscent;
        var bottomLimit = _exclusionRenderer.getDigitTop(Graphics.FONT_TINY, gameTimeY);
        if (hasExclusionRows) {
            bottomLimit = _exclusionRenderer.getRowDigitTop(scoreBaseline, gameTimeY, Graphics.FONT_TINY);
        }
        return _teamPanelRenderer.drawPanels(
            dc,
            width,
            height,
            palette,
            heartRateRenderer,
            scoreAscent,
            scoreBaseline,
            bottomLimit - UrbanFootballLayout.scaleY(TEAM_PANEL_BOTTOM_CLEARANCE, height),
            iconWidth,
            leftTeamColor,
            rightTeamColor,
            leftFilled,
            rightFilled
        );
    }

    (:monochromeDisplay)
    function drawTeamPanels(
        dc,
        width,
        height,
        palette,
        heartRateRenderer,
        scoreFont,
        scoreY,
        gameTimeY,
        hasExclusionRows,
        iconWidth,
        leftTeamColor,
        rightTeamColor,
        leftFilled,
        rightFilled
    ) as Boolean {
        return false;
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

    // Score block on scaled screens, as [scoreY, gameTimeY, goalieY]. The time lines follow the
    // score baseline with the reference gaps. When they would reach the bottom edge or the clock,
    // the block first moves up (score digits leave about a fifth of the font ascent empty above
    // them, so that band may overlap the heart-rate header), then the gaps below the score tighten.
    function getScaledBlockPositions(width, height, heartRateRenderer, goalieTimerEnabled, clockTop, minGap) {
        var scoreY = (height / 2) + UrbanFootballLayout.scaleY(SCORE_LINE_Y_OFFSET, height);
        var scoreAscent = Graphics.getFontAscent(Graphics.FONT_NUMBER_HOT);
        var gameTimeHeight = Graphics.getFontHeight(Graphics.FONT_TINY);
        var goalieHeight = Graphics.getFontHeight(Graphics.FONT_SMALL);
        var scoreGap = UrbanFootballLayout.scaleY(SCORE_TO_GAME_TIME_GAP, height);
        var lineGap = UrbanFootballLayout.scaleY(GAME_TIME_TO_GOALIE_GAP, height);

        var bottomLimit = height - UrbanFootballLayout.scaleY(BOTTOM_MARGIN, height);
        if (clockTop != null && (clockTop - CLOCK_CLEARANCE) < bottomLimit) {
            bottomLimit = clockTop - CLOCK_CLEARANCE;
        }

        var blockHeight = scoreAscent + scoreGap + gameTimeHeight;
        if (goalieTimerEnabled) {
            blockHeight += lineGap + goalieHeight;
        }
        var overflow = scoreY + blockHeight - bottomLimit;

        if (overflow > 0) {
            var minScoreY = heartRateRenderer.getHeaderBottom(width, height) + minGap - (scoreAscent / 5);
            var lift = scoreY - minScoreY;
            if (lift > overflow) {
                lift = overflow;
            }
            if (lift > 0) {
                scoreY -= lift;
                overflow -= lift;
            }
        }
        if (overflow > 0) {
            var scoreGapSlack = scoreGap - minGap;
            if (scoreGapSlack > overflow) {
                scoreGapSlack = overflow;
            }
            if (scoreGapSlack > 0) {
                scoreGap -= scoreGapSlack;
                overflow -= scoreGapSlack;
            }
        }
        if (overflow > 0 && goalieTimerEnabled) {
            var lineGapSlack = lineGap;
            if (lineGapSlack > overflow) {
                lineGapSlack = overflow;
            }
            lineGap -= lineGapSlack;
        }

        var gameTimeY = scoreY + scoreAscent + scoreGap;
        return [scoreY, gameTimeY, gameTimeY + gameTimeHeight + lineGap];
    }

    function drawScreen(
        dc,
        width,
        height,
        palette,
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
        exclusionRows as Array<Array<String>> or Null,
        teamColors as Array<Number> or Null,
        goalieUndoable,
        exclusionUndoMark as Array<Number> or Null,
        clockStopped as Boolean,
        teamLetters as Array<String> or Null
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
        if (UrbanFootballLayout.isScaled(height)) {
            var positions = getScaledBlockPositions(width, height, heartRateRenderer, goalieTimerEnabled, clockTop, minGap) as Lang.Array;
            scoreY = positions[0];
            gameTimeY = positions[1];
            goalieY = positions[2];
            scoreXOffset = UrbanFootballLayout.scaleX(scoreXOffset, width, height);
        } else {
            var goalieMaxY = height - goalieFontHeight - 24;
            if (goalieY > goalieMaxY) {
                goalieY = goalieMaxY;
            }
        }

        if (clockTop != null && !UrbanFootballLayout.isScaled(height)) {
            // Move the whole score block up rather than pushing the goalie line onto the game time.
            var lift = getClockLift(
                scoreY,
                gameTimeY,
                gameTimeFontHeight,
                goalieY,
                goalieFontHeight,
                goalieTimerEnabled,
                clockTop,
                heartRateRenderer.getHeaderBottom(width, height) + minGap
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
            var scoreAscent = Graphics.getFontAscent(scoreFont);
            var minScoreY = heartRateRenderer.getHeaderBottom(width, height) + minGap;
            if (UrbanFootballLayout.isScaled(height)) {
                // Same limit as the scaled block: the empty band above the digits may reach the header.
                minScoreY -= scoreAscent / 5;
            }
            scoreY -= _exclusionRenderer.getScoreLift(scoreY + scoreAscent, gameTimeY, Graphics.FONT_TINY, scoreY - minScoreY);
        }

        var iconWidth = 40;
        var iconHeight = 40;
        if (footIcon != null) {
            iconWidth = footIcon.getWidth();
            iconHeight = footIcon.getHeight();
        }

        // Team colors: [left, right] TEAM_COLOR_* values, or null when neither team has one.
        var leftTeamColor = TEAM_COLOR_NONE;
        var rightTeamColor = TEAM_COLOR_NONE;
        if (teamColors != null) {
            leftTeamColor = teamColors[0];
            rightTeamColor = teamColors[1];
        }

        dc.setColor(palette.background, palette.background);
        dc.clear();

        var countdownsOverPanels = false;
        if (teamColors != null) {
            // Under the header, so the heart rate gauge always stays on top.
            countdownsOverPanels = drawTeamPanels(
                dc,
                width,
                height,
                palette,
                heartRateRenderer,
                scoreFont,
                scoreY,
                gameTimeY,
                exclusionRows != null,
                iconWidth,
                leftTeamColor,
                rightTeamColor,
                !(highlightLeftScore || toggleLeftScore),
                !(highlightRightScore || toggleRightScore)
            );
        }

        heartRateRenderer.drawHeader(dc, width, height, hrValue, palette);

        // Undo and Score Adjust colors win over the team text color: their panel is drawn empty.
        var leftScoreColor = palette.primaryText;
        if (leftTeamColor != TEAM_COLOR_NONE) {
            leftScoreColor = palette.getTeamText(leftTeamColor);
        }
        if (highlightLeftScore) {
            leftScoreColor = palette.scoreUndo;
        }
        if (toggleLeftScore) {
            leftScoreColor = palette.scoreAdjust;
        }
        dc.setColor(leftScoreColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX - scoreXOffset, scoreY, scoreFont, scoreA.toString(), Graphics.TEXT_JUSTIFY_CENTER);
        var rightScoreColor = palette.primaryText;
        if (rightTeamColor != TEAM_COLOR_NONE) {
            rightScoreColor = palette.getTeamText(rightTeamColor);
        }
        if (highlightRightScore) {
            rightScoreColor = palette.scoreUndo;
        }
        if (toggleRightScore) {
            rightScoreColor = palette.scoreAdjust;
        }
        dc.setColor(rightScoreColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX + scoreXOffset, scoreY, scoreFont, scoreB.toString(), Graphics.TEXT_JUSTIFY_CENTER);

        if (teamLetters != null) {
            // On its team's panel when it is filled, otherwise on the background.
            var leftLetterColor = palette.secondaryText;
            if (leftTeamColor != TEAM_COLOR_NONE && !(highlightLeftScore || toggleLeftScore)) {
                leftLetterColor = palette.getTeamText(leftTeamColor);
            }
            var rightLetterColor = palette.secondaryText;
            if (rightTeamColor != TEAM_COLOR_NONE && !(highlightRightScore || toggleRightScore)) {
                rightLetterColor = palette.getTeamText(rightTeamColor);
            }
            drawTeamLetters(
                dc,
                width,
                height,
                heartRateRenderer,
                teamLetters,
                scoreFont,
                scoreY,
                [centerX - scoreXOffset, centerX + scoreXOffset],
                [scoreA.toString(), scoreB.toString()],
                [leftLetterColor, rightLetterColor]
            );
        }

        var iconX = centerX - (iconWidth / 2);
        var iconY = scoreY + ((scoreHeight - iconHeight) / 2);

        if (footIcon != null) {
            dc.drawBitmap(iconX, iconY, footIcon);
        } else {
            dc.drawText(centerX, scoreY, Graphics.FONT_LARGE, "-", Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(palette.secondaryText, Graphics.COLOR_TRANSPARENT);
        if (clockStopped) {
            drawStoppedClockLine(dc, centerX, gameTimeY, Graphics.FONT_TINY, gameTimeText, width, height, palette);
        } else if (exclusionRows != null && !UrbanFootballLayout.isScaled(height)) {
            // The exclusion prompt and reminder can be wider than a game time, and fixed layouts never shrink text.
            _exclusionRenderer.drawFittedLine(dc, centerX, gameTimeY, Graphics.FONT_TINY, gameTimeText, width, height);
        } else {
            UrbanFootballLayout.drawFittedText(dc, centerX, gameTimeY, Graphics.FONT_TINY, gameTimeText, width, height);
        }

        if (goalieTimerEnabled) {
            if (goalieTimerOvertime) {
                dc.setColor(palette.goalieOvertime, Graphics.COLOR_TRANSPARENT);
            } else if (goalieUndoable) {
                // A reset that can still be undone, like a goal's score.
                dc.setColor(palette.scoreUndo, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(palette.goalie, Graphics.COLOR_TRANSPARENT);
            }

            UrbanFootballLayout.drawFittedText(dc, centerX, goalieY, goalieFont, goalieTimeText, width, height);
        }

        if (exclusionRows != null) {
            // Countdowns that cross a team panel get a background-colored outline, so a red countdown
            // stays readable on a Red panel.
            var leftHalo = null;
            var rightHalo = null;
            if (countdownsOverPanels) {
                if (leftTeamColor != TEAM_COLOR_NONE) {
                    leftHalo = palette.background;
                }
                if (rightTeamColor != TEAM_COLOR_NONE) {
                    rightHalo = palette.background;
                }
            }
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
                exclusionRows[1],
                palette.exclusionCountdown,
                leftHalo,
                rightHalo,
                exclusionUndoMark,
                palette.scoreUndo
            );
        }

        var statusDotRadius = UrbanFootballLayout.scaleX(STATUS_DOT_RADIUS, width, height);
        if (isRecording) {
            // Green: actively recording. Red: session exists but paused/stopped.
            var statusDotX = width - statusDotRadius;
            var statusDotY = statusDotRadius;
            dc.setColor(palette.recordingDot, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(statusDotX, statusDotY, statusDotRadius);
        } else if (activityStarted) {
            var pausedDotX = width - statusDotRadius;
            var pausedDotY = statusDotRadius;
            dc.setColor(palette.pausedDot, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(pausedDotX, pausedDotY, statusDotRadius);
        }
    }

    // Winner stays: the letter of each team beside the outer edge of its score, centred on the digits.
    // A letter that would leave the screen or reach the heart rate gauge (two-digit score on a small
    // screen) is left out. scoreCenters, scoreTexts and colors: [left, right].
    (:colorDisplay)
    function drawTeamLetters(
        dc,
        width,
        height,
        heartRateRenderer,
        letters as Array<String>,
        scoreFont,
        scoreY,
        scoreCenters as Array<Number>,
        scoreTexts as Array<String>,
        colors as Array<Number>
    ) as Void {
        var font = TEAM_LETTER_FONT;
        var digitCenterY = scoreY + Graphics.getFontAscent(scoreFont) - (_exclusionRenderer.getDigitHeight(scoreFont) / 2);
        var letterAscent = Graphics.getFontAscent(font);
        var capHeight = _exclusionRenderer.getDigitHeight(font);
        var letterY = digitCenterY - letterAscent + (capHeight / 2);
        var capTop = letterY + letterAscent - capHeight;
        var capBottom = letterY + letterAscent;
        var gap = UrbanFootballLayout.scaleX(TEAM_LETTER_GAP, width, height);
        var margin = UrbanFootballLayout.scaleX(TEAM_LETTER_EDGE_MARGIN, width, height);
        var centerX = width / 2;
        var centerY = height / 2;
        var halfVisible = _exclusionRenderer.getVisibleHalfWidth(width, height, capTop, capBottom) - margin;
        var gaugeRadius = heartRateRenderer.getGaugeInnerRadius(width, height) - margin;
        var gaugeBottom = heartRateRenderer.getGaugeBottom(width, height);

        for (var side = 0; side < 2; side += 1) {
            var isLeft = (side == 0);
            var scoreHalfWidth = dc.getTextWidthInPixels(scoreTexts[side], scoreFont) / 2;
            var letterWidth = dc.getTextWidthInPixels(letters[side], font);
            // Edge of the letter next to the score, then its outer edge.
            var innerX = isLeft ? scoreCenters[side] - scoreHalfWidth - gap : scoreCenters[side] + scoreHalfWidth + gap;
            var reach = isLeft ? centerX - (innerX - letterWidth) : (innerX + letterWidth) - centerX;
            if (reach > halfVisible) {
                continue;
            }
            if (capTop < gaugeBottom) {
                // Level with the gauge: stay inside its inner circle.
                var rise = centerY - capTop;
                if ((reach * reach) + (rise * rise) > (gaugeRadius * gaugeRadius)) {
                    continue;
                }
            }
            dc.setColor(colors[side], Graphics.COLOR_TRANSPARENT);
            dc.drawText(innerX, letterY, font, letters[side], isLeft ? Graphics.TEXT_JUSTIFY_RIGHT : Graphics.TEXT_JUSTIFY_LEFT);
        }
    }

    // Monochrome builds leave winner stays out: never called there.
    (:monochromeDisplay)
    function drawTeamLetters(
        dc,
        width,
        height,
        heartRateRenderer,
        letters as Array<String>,
        scoreFont,
        scoreY,
        scoreCenters as Array<Number>,
        scoreTexts as Array<String>,
        colors as Array<Number>
    ) as Void {
    }

    // The match clock line during a stoppage, on a filled band that reads at a glance. Same slot as the
    // game line; the font steps down only when the text and its band would be cut by the round edge.
    function drawStoppedClockLine(dc, centerX, y, font, text, width, height, palette) as Void {
        var slotHeight = dc.getFontHeight(font);
        var pad = UrbanFootballLayout.scaleX(STOPPED_BAND_PAD_X, width, height);
        var maxWidth = UrbanFootballLayout.getVisibleLineWidth(width, height, y, slotHeight) - (2 * pad);
        var drawFont = font;
        while (drawFont != Graphics.FONT_XTINY && dc.getTextWidthInPixels(text, drawFont) > maxWidth) {
            drawFont = UrbanFootballLayout.getSmallerFont(drawFont);
        }
        var fontHeight = dc.getFontHeight(drawFont);
        var drawY = y + ((slotHeight - fontHeight) / 2);
        var textWidth = dc.getTextWidthInPixels(text, drawFont);
        dc.setColor(palette.clockStoppedFill, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(centerX - (textWidth / 2) - pad, drawY, textWidth + (2 * pad), fontHeight, fontHeight / 4);
        dc.setColor(palette.clockStoppedText, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, drawY, drawFont, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // outlined: team color panels are on screen; a background-colored border keeps the red stop signal
    // apart from a Red (or Orange, Pink) panel. Without team colors the overlay is drawn as before.
    function drawPauseAnimationOverlay(dc, width, height, palette, outlined) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var penWidth = UrbanFootballLayout.scaleX(OVERLAY_RING_PEN_WIDTH, width, height);
        var ringRadius = (minDimension / 2) - (penWidth / 2) + UrbanFootballLayout.scaleX(OVERLAY_RING_EDGE_BLEED, width, height);
        var halfSize = UrbanFootballLayout.scaleX(PAUSE_SQUARE_HALF_SIZE, width, height);

        if (outlined) {
            var border = UrbanFootballLayout.scaleX(PAUSE_OVERLAY_BORDER, width, height);
            dc.setColor(palette.background, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(penWidth + (2 * border));
            dc.drawCircle(centerX, centerY, ringRadius);
            dc.fillRectangle(centerX - halfSize - border, centerY - halfSize - border, (halfSize + border) * 2, (halfSize + border) * 2);
        }

        dc.setColor(palette.pauseOverlay, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(penWidth);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);

        dc.fillRectangle(centerX - halfSize, centerY - halfSize, halfSize * 2, halfSize * 2);
    }
}
