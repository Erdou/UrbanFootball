import Toybox.Lang;
using Toybox.Graphics;
using Toybox.WatchUi;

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

    // Free space kept between the team color panels and the line below the score.
    const TEAM_PANEL_BOTTOM_CLEARANCE = 2;
    // Share of the score font ascent covered by the digits, up from their baseline (measured on
    // fenix 7S, fenix 7 Pro and Forerunner 965, see the team-colors standard): foul pips are
    // centred on the digits.
    const FOUL_DIGIT_PERCENT_FIXED = 67;
    const FOUL_DIGIT_PERCENT_SCALED = 80;
    // Transparent columns on each side of foot-icon-score.png (56 px wide, ball drawn on 6-49).
    const FOOT_ICON_SIDE_PADDING = 6;
    // Space a team color panel leaves before the centre icon (ICON_CLEARANCE of the team panel
    // renderer, which monochrome builds leave out): foul pips of a colored team go in that space.
    const TEAM_PANEL_ICON_CLEARANCE = 4;
    // Margin kept from the panel and from the ball when the pips sit between them (little room there;
    // scaled screens keep the 260 px reference's 2 px).
    const FOUL_PANEL_SIDE_MARGIN = 1;
    const FOUL_PANEL_SIDE_MARGIN_SCALED = 2;
    // Least space between the score digits and a team panel moved out for the foul indicator
    // (the panel edge is 3 px wide).
    const FOUL_DIGIT_PANEL_GAP = 5;
    // Score digits leave about this share of their advance empty on each side (side bearing): text
    // widths overstate where the visible digits end.
    const FOUL_DIGIT_BEARING_DIVISOR = 8;
    // Ring around the subscreen, as a share of its height (1/5).
    const SUBSCREEN_RING_DIVISOR = 5;

    var _exclusionRenderer;
    var _teamPanelRenderer;
    var _foulRenderer;
    // Subscreen of the watch as [x, y, width, height] (Instinct), [] when there is none; read once.
    var _hiddenBox = null;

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
        foulMarks as Array or Null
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
        var iconPadding = (footIcon != null) ? FOOT_ICON_SIDE_PADDING : 0;
        // Distance from the centre to the inner edge of the team panels: past the icon, and further out
        // when the foul indicator needs the room between a panel and the ball.
        var panelInner = (iconWidth / 2) + UrbanFootballLayout.scaleX(TEAM_PANEL_ICON_CLEARANCE, width, height);
        if (foulMarks != null && teamColors != null) {
            panelInner += getFoulPanelShift(dc, width, height, scoreFont, panelInner, iconWidth, iconPadding, scoreXOffset, scoreA, scoreB);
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
                // The panel renderer keeps TEAM_PANEL_ICON_CLEARANCE from this width.
                (2 * panelInner) - (2 * UrbanFootballLayout.scaleX(TEAM_PANEL_ICON_CLEARANCE, width, height)),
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

        var iconX = centerX - (iconWidth / 2);
        var iconY = scoreY + ((scoreHeight - iconHeight) / 2);

        if (footIcon != null) {
            dc.drawBitmap(iconX, iconY, footIcon);
        } else {
            dc.drawText(centerX, scoreY, Graphics.FONT_LARGE, "-", Graphics.TEXT_JUSTIFY_CENTER);
        }

        if (foulMarks != null) {
            drawFoulIndicators(
                dc,
                width,
                height,
                palette,
                scoreFont,
                scoreY,
                scoreXOffset,
                scoreA,
                scoreB,
                iconWidth,
                iconPadding,
                panelInner,
                foulMarks,
                leftTeamColor != TEAM_COLOR_NONE,
                rightTeamColor != TEAM_COLOR_NONE
            );
        }

        dc.setColor(palette.secondaryText, Graphics.COLOR_TRANSPARENT);
        if ((exclusionRows != null || foulMarks != null) && !UrbanFootballLayout.isScaled(height)) {
            // The referee picker prompt and reminder can be wider than a game time, and fixed layouts never shrink text.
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

    // Foul pips of each team between its score and the ball icon, centred on the digits.
    // foulMarks: [left count, right count, limit, left latest foul undoable, right latest foul undoable].
    // leftPanel / rightPanel: that side has a team color panel. The pips then go between the panel and
    // the ball, on the screen background like everything but the score digits, so their colors (red at
    // the limit, gray under undo) never meet a team color and the panel edge of a score state never
    // crosses them.
    function drawFoulIndicators(
        dc,
        width,
        height,
        palette,
        scoreFont,
        scoreY,
        scoreXOffset,
        scoreA,
        scoreB,
        iconWidth,
        iconPadding,
        panelInner,
        foulMarks as Array,
        leftPanel,
        rightPanel
    ) as Void {
        if (_foulRenderer == null) {
            _foulRenderer = new UrbanFootballFoulRenderer();
        }
        var hiddenBox = getHiddenBox();
        var centerX = width / 2;
        var ascent = Graphics.getFontAscent(scoreFont);
        var baseline = scoreY + ascent;
        var digitPercent = UrbanFootballLayout.isScaled(height) ? FOUL_DIGIT_PERCENT_SCALED : FOUL_DIGIT_PERCENT_FIXED;
        var bandTop = baseline - (ascent * digitPercent / 100);
        var ballLeft = centerX - (iconWidth / 2) + iconPadding;
        var ballRight = centerX - (iconWidth / 2) + iconWidth - iconPadding;
        var colors = [palette.primaryText, palette.secondaryText, palette.foulLimit, palette.scoreUndo, null];
        var margin = _foulRenderer.getSideMargin(width, height);
        var panelMargin = UrbanFootballLayout.isScaled(height)
            ? UrbanFootballLayout.scaleX(FOUL_PANEL_SIDE_MARGIN_SCALED, width, height)
            : FOUL_PANEL_SIDE_MARGIN;

        var leftStart = centerX - scoreXOffset + (dc.getTextWidthInPixels(scoreA.toString(), scoreFont) / 2);
        var leftMargin = margin;
        if (leftPanel) {
            leftStart = centerX - panelInner;
            leftMargin = panelMargin;
        }
        _foulRenderer.drawIndicator(
            dc, width, height, leftStart, ballLeft, leftMargin, true, bandTop, baseline,
            foulMarks[0], foulMarks[2], foulMarks[3], colors, hiddenBox
        );

        var rightEnd = centerX + scoreXOffset - (dc.getTextWidthInPixels(scoreB.toString(), scoreFont) / 2);
        var rightMargin = margin;
        if (rightPanel) {
            rightEnd = centerX + panelInner;
            rightMargin = panelMargin;
        }
        _foulRenderer.drawIndicator(
            dc, width, height, ballRight, rightEnd, rightMargin, false, bandTop, baseline,
            foulMarks[1], foulMarks[2], foulMarks[4], colors, hiddenBox
        );
    }

    // How much further from the centre the team panels end so the foul indicator (a count digit or a
    // full-size pip, plus margins) fits between a panel and the ball. Never closer than
    // FOUL_DIGIT_PANEL_GAP to the visible score digits on screen (so the panels may move by a few
    // pixels when a score reaches 10, on watches where this limit applies, such as Venu Sq 2).
    // 0 where the room is already there (fenix 7 family).
    function getFoulPanelShift(dc, width, height, scoreFont, panelInner, iconWidth, iconPadding, scoreXOffset, scoreA, scoreB) {
        if (_foulRenderer == null) {
            _foulRenderer = new UrbanFootballFoulRenderer();
        }
        var margin = UrbanFootballLayout.isScaled(height)
            ? UrbanFootballLayout.scaleX(FOUL_PANEL_SIDE_MARGIN_SCALED, width, height)
            : FOUL_PANEL_SIDE_MARGIN;
        var needed = _foulRenderer.getIndicatorMinWidth(dc, width, height) + (2 * margin);
        var room = panelInner - ((iconWidth / 2) - iconPadding);
        var shift = needed - room;
        if (shift <= 0) {
            return 0;
        }

        var bearing = dc.getTextWidthInPixels("8", scoreFont) / FOUL_DIGIT_BEARING_DIVISOR;
        var leftInner = scoreXOffset - (dc.getTextWidthInPixels(scoreA.toString(), scoreFont) / 2) + bearing;
        var rightInner = scoreXOffset - (dc.getTextWidthInPixels(scoreB.toString(), scoreFont) / 2) + bearing;
        var digitsInner = (leftInner < rightInner) ? leftInner : rightInner;
        var maxShift = digitsInner - UrbanFootballLayout.scaleX(FOUL_DIGIT_PANEL_GAP, width, height) - panelInner;
        if (shift > maxShift) {
            shift = maxShift;
        }
        return (shift > 0) ? shift : 0;
    }

    // The watch's subscreen (round window of Instinct watches) and the ring around it, which hide what
    // is drawn under them. The ring is outside the box getSubscreen() returns: about a fifth of the
    // window's size on Instinct E and Instinct 3 Solar (13 px on 176 px screens, 8 px on 166 px).
    function getHiddenBox() as Array<Number> or Null {
        if (_hiddenBox == null) {
            _hiddenBox = [] as Array<Number>;
            if (WatchUi has :getSubscreen) {
                var box = WatchUi.getSubscreen();
                if (box != null) {
                    var ring = box.height / SUBSCREEN_RING_DIVISOR;
                    _hiddenBox = [box.x - ring, box.y - ring, box.width + (2 * ring), box.height + (2 * ring)] as Array<Number>;
                }
            }
        }
        var hiddenBox = _hiddenBox as Array<Number>;
        return (hiddenBox.size() == 4) ? hiddenBox : null;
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
