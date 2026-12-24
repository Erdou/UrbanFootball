import Toybox.Lang;
using Toybox.Graphics;
using Toybox.Math;
using Toybox.WatchUi;

// Values stored by the "matchLayout" app setting.
enum {
    MATCH_LAYOUT_SCORE = 0,
    MATCH_LAYOUT_TIMER = 1
}

class UrbanFootballMainScreenRenderer {

    const SCORE_SINGLE_DIGIT_X_OFFSET = 62;
    const SCORE_DOUBLE_DIGIT_X_OFFSET = 80;
    const SCORE_LINE_Y_OFFSET = -50;
    const OVERLAY_RING_PEN_WIDTH = 6;
    const OVERLAY_RING_EDGE_BLEED = 2;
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
    // Side of the touch zone of the icon between the scores (the whistle), as a share of the screen width.
    const ICON_TOUCH_PERCENT = 20;
    // Ring around the subscreen, as a share of its height (1/5).
    const SUBSCREEN_RING_DIVISOR = 5;

    // Timer layout (match clock large, score reduced). Gaps of the 260 px reference between the ink of
    // consecutive lines: digit or capital tops, baselines, and the descent of text lines.
    const TIMER_SCORE_TO_LABEL_GAP = 8;
    const TIMER_LABEL_TO_TIME_GAP = 2;
    const TIMER_TIME_TO_GOALIE_GAP = 8;
    const TIMER_EDGE_MARGIN = 4;
    // Space kept between a score and the screen edge (the bezel covers the outermost pixels).
    const TIMER_SCORE_EDGE_MARGIN = 8;
    // Smallest gap kept between two lines when the stack has to tighten.
    const TIMER_MIN_GAP = 3;
    // Added above and below the exclusion countdown line, so the team panels keep their padding.
    const TIMER_EXCLUSION_EXTRA_GAP = 3;
    // Free space between the scores and the ball icon (or dash), and between the scores and the gauge.
    const TIMER_ICON_GAP = 6;
    const TIMER_GAUGE_CLEARANCE = 2;
    // Dash drawn between the scores instead of the ball icon when the icon would dwarf them.
    const TIMER_SEPARATOR_WIDTH = 9;
    const TIMER_SEPARATOR_HEIGHT = 3;
    const TIMER_LABEL_FONT = Graphics.FONT_XTINY;
    // Text drawn in the time slot when the clock has no time to show.
    const TIMER_TEXT_FONT = Graphics.FONT_LARGE;
    // [time font, score font] pairs, largest first: the first stack that fits the screen is used,
    // and the time always stays at least as large as the score.
    const TIMER_LAYOUT_FONTS = [
        Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM,
        Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MILD,
        Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD,
        Graphics.FONT_NUMBER_MILD, Graphics.FONT_MEDIUM
    ];

    // Winner stays: team letter beside the outer edge of each score (260 px reference).
    const TEAM_LETTER_FONT = Graphics.FONT_SMALL;
    const TEAM_LETTER_GAP = 6;
    const TEAM_LETTER_EDGE_MARGIN = 4;

    var _exclusionRenderer;
    var _teamPanelRenderer;
    var _foulRenderer;
    // Subscreen of the watch as [x, y, width, height] (Instinct), [] when there is none; read once.
    var _hiddenBox = null;
    // Centre of the icon between the scores as last drawn, or null when the layout shows a dash instead.
    var _iconCenter as Array<Number> or Null = null;

    function initialize() {
        _exclusionRenderer = new UrbanFootballExclusionRenderer();
    }

    // True when a touch at (x, y) lands on the icon between the scores: the icon itself, or a square of
    // ICON_TOUCH_PERCENT of the screen width where that is larger (dense AMOLED screens).
    function isIconTouched(x, y, width, icon) {
        var center = _iconCenter;
        if (center == null || icon == null) {
            return false;
        }
        var half = width * ICON_TOUCH_PERCENT / 200;
        if (half < icon.getWidth() / 2) {
            half = icon.getWidth() / 2;
        }
        return (x - center[0]).abs() <= half && (y - center[1]).abs() <= half;
    }

    // Team color panels under the score band. gameTimeY and lineFont place the line drawn under the score
    // (the game line, or the clock label of the timer layout). Monochrome builds have no team colors: they
    // leave out the panel renderer and get the empty variant below (see monkey.jungle).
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
        lineFont,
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
        var bottomLimit = _exclusionRenderer.getDigitTop(lineFont, gameTimeY);
        if (hasExclusionRows) {
            bottomLimit = _exclusionRenderer.getRowDigitTop(scoreBaseline, gameTimeY, lineFont);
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
        lineFont,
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

    // Top of the game line in the score layout: color screens keep the given position.
    (:colorDisplay)
    function getGameLineY(gameTimeY, gameTimeFontHeight, goalieY) {
        return gameTimeY;
    }

    // Monochrome Instinct screens (166-176 px) are too short for the fixed positions: the goalie line,
    // held above the bottom edge or the clock, would land on the game line, which moves up just above it.
    (:monochromeDisplay)
    function getGameLineY(gameTimeY, gameTimeFontHeight, goalieY) {
        var maxY = goalieY - gameTimeFontHeight;
        return (gameTimeY > maxY) ? maxY : gameTimeY;
    }

    // Outline of the right team's exclusion countdowns when the foul counter is on: none on color screens.
    (:colorDisplay)
    function getFoulPipHalo(palette) {
        return null;
    }

    // On monochrome Instinct screens, the right team's pips move down below the subscreen, where two
    // countdowns side by side reach them: the outline keeps the digits readable.
    (:monochromeDisplay)
    function getFoulPipHalo(palette) {
        return palette.background;
    }

    // Whether the timer layout is too tall for the exclusion countdowns, the goalie line and the time of
    // day together: the goalie line would cover the time of day (monochrome Instinct watches, 166-176 px).
    (:colorDisplay)
    function lacksRoomForExclusionsAndClock() {
        return false;
    }

    (:monochromeDisplay)
    function lacksRoomForExclusionsAndClock() {
        return true;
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

    // Height of a text line from the top of its capitals to the bottom of its descent.
    function getTextInkHeight(font) {
        return Graphics.getFontHeight(font) - Graphics.getFontAscent(font) + _exclusionRenderer.getDigitHeight(font);
    }

    // Highest top for the score digits of the timer layout. While level with the heart rate gauge, a score
    // whose outer edge is reach away from the centre must stay inside the gauge's inner circle.
    function getTimerScoreTop(top, centerY, gaugeRadius, gaugeBottom, reach) {
        var limit = gaugeBottom;
        if (reach < gaugeRadius) {
            var circleTop = centerY - Math.sqrt((gaugeRadius * gaugeRadius) - (reach * reach)).toNumber();
            if (circleTop < limit) {
                limit = circleTop;
            }
        }
        return (limit > top) ? limit : top;
    }

    // Timer layout, as [scoreFont, scoreY, labelY, timeFont, timeY, goalieY, scoreXOffset, showIcon (1 or 0),
    // separatorWidth]. From the top: the score, reduced, under the heart rate header; the exclusion
    // countdowns; the clock label; the match time, large; the goalie line. Positions come from the font
    // metrics on every screen, so fixed and scaled layouts share this code. The score digits stay inside the
    // gauge's inner circle and, with the ball icon centred on them, the icon stays under the header. For each
    // [time, score] font pair (TIMER_LAYOUT_FONTS, largest first), with the ball icon and then with a dash
    // in its place, the gaps shrink to their minimums when the stack is too tall; the first that fits, with
    // a time that fits across the screen, is used and the stack is centred. The scores then move towards
    // the centre when they would reach the gauge or the screen edge.
    function getTimerLayout(
        dc,
        width,
        height,
        heartRateRenderer,
        goalieTimerEnabled,
        clockTop,
        hasExclusionRows,
        timeText,
        minGap,
        hasTwoDigitScore,
        iconWidth,
        iconHeight
    ) as Array<Number> {
        var centerY = height / 2;
        var top = heartRateRenderer.getHeaderBottom(width, height) + minGap;
        var bottom = height - UrbanFootballLayout.scaleY(BOTTOM_MARGIN, height);
        if (clockTop != null && (clockTop - CLOCK_CLEARANCE) < bottom) {
            bottom = clockTop - CLOCK_CLEARANCE;
        }

        var minLineGap = UrbanFootballLayout.scaleY(TIMER_MIN_GAP, height);
        var scoreGapPref = UrbanFootballLayout.scaleY(TIMER_SCORE_TO_LABEL_GAP, height);
        var scoreGapMin = minLineGap;
        if (hasExclusionRows) {
            // One countdown line between the score and the label, with some extra room so the team
            // panels keep their padding under the digits.
            scoreGapMin = _exclusionRenderer.getRowBandHeight();
            scoreGapPref = scoreGapMin + (2 * UrbanFootballLayout.scaleY(TIMER_EXCLUSION_EXTRA_GAP, height));
        }
        var labelGapPref = UrbanFootballLayout.scaleY(TIMER_LABEL_TO_TIME_GAP, height);
        var goalieGapPref = 0;
        var goalieGapMin = 0;
        var goalieInk = 0;
        if (goalieTimerEnabled) {
            goalieGapPref = UrbanFootballLayout.scaleY(TIMER_TIME_TO_GOALIE_GAP, height);
            goalieGapMin = minLineGap;
            goalieInk = getTextInkHeight(Graphics.FONT_SMALL);
        }
        var labelInk = getTextInkHeight(TIMER_LABEL_FONT);
        var edgeMargin = UrbanFootballLayout.scaleX(TIMER_EDGE_MARGIN, width, height);
        var iconGap = UrbanFootballLayout.scaleX(TIMER_ICON_GAP, width, height);
        var gaugeClearance = UrbanFootballLayout.scaleY(TIMER_GAUGE_CLEARANCE, height);
        var gaugeRadius = heartRateRenderer.getGaugeInnerRadius(width, height) - gaugeClearance;
        var gaugeBottom = heartRateRenderer.getGaugeBottom(width, height) + gaugeClearance;
        var scoreSample = hasTwoDigitScore ? "00" : "0";

        var timeFont = Graphics.FONT_NUMBER_MILD;
        var scoreFont = Graphics.FONT_MEDIUM;
        var scoreDigits = 0;
        var timeDigits = 0;
        var scoreHalfWidth = 0;
        var showIcon = true;
        var separatorHalfWidth = 0;
        var start = top;
        var scoreGap = scoreGapPref;
        var labelGap = labelGapPref;
        var goalieGap = goalieGapPref;
        // Each font pair is tried with the ball icon, then with a dash in its place, before a smaller pair.
        for (var i = 0; i < TIMER_LAYOUT_FONTS.size(); i += 1) {
            timeFont = TIMER_LAYOUT_FONTS[i - (i % 2)];
            scoreFont = TIMER_LAYOUT_FONTS[i - (i % 2) + 1];
            scoreDigits = _exclusionRenderer.getDigitHeight(scoreFont);
            showIcon = (i % 2) == 0;
            if (showIcon && (2 * iconHeight) > (5 * scoreDigits)) {
                // An icon much taller than the digits would dwarf them (small screens): dash only.
                continue;
            }
            timeDigits = _exclusionRenderer.getDigitHeight(timeFont);
            scoreHalfWidth = dc.getTextWidthInPixels(scoreSample, scoreFont) / 2;
            separatorHalfWidth = showIcon ? (iconWidth / 2) : (UrbanFootballLayout.scaleX(TIMER_SEPARATOR_WIDTH, width, height) / 2);
            var scoreTop = getTimerScoreTop(top, centerY, gaugeRadius, gaugeBottom, separatorHalfWidth + iconGap + (2 * scoreHalfWidth) + edgeMargin);
            if (showIcon) {
                // The icon is centred on the digits: when taller than them, it must clear the header too.
                var iconTop = top + ((iconHeight - scoreDigits) / 2);
                if (iconTop > scoreTop) {
                    scoreTop = iconTop;
                }
            }

            scoreGap = scoreGapPref;
            labelGap = labelGapPref;
            goalieGap = goalieGapPref;
            var overflow = scoreDigits + scoreGap + labelInk + labelGap + timeDigits + goalieGap + goalieInk - (bottom - scoreTop);
            if (overflow > 0) {
                // Tighten the gaps before trying smaller fonts: goalie gap, label gap, then score gap.
                var cut = goalieGap - goalieGapMin;
                cut = (cut < overflow) ? cut : overflow;
                goalieGap -= cut;
                overflow -= cut;
                cut = (labelGap < overflow) ? labelGap : overflow;
                labelGap -= cut;
                overflow -= cut;
                cut = scoreGap - scoreGapMin;
                cut = (cut < overflow) ? cut : overflow;
                scoreGap -= cut;
                overflow -= cut;
            }
            if (overflow > 0) {
                // Does not fit; the last pair keeps its minimum gaps and runs into the bottom margin.
                start = scoreTop;
                continue;
            }
            start = scoreTop - (overflow / 2);
            if (timeText == null) {
                break;
            }
            // The time must also fit across the screen at its own rows (round screens narrow off centre).
            var timeTop = start + scoreDigits + scoreGap + labelInk + labelGap;
            var halfWidth = _exclusionRenderer.getVisibleHalfWidth(width, height, timeTop, timeTop + timeDigits);
            if (UrbanFootballLayout.getNumberTextWidth(dc, timeText, timeFont) <= (2 * (halfWidth - edgeMargin))) {
                break;
            }
        }

        var scoreBaseline = start + scoreDigits;
        var labelTop = scoreBaseline + scoreGap;
        var labelY = labelTop - Graphics.getFontAscent(TIMER_LABEL_FONT) + _exclusionRenderer.getDigitHeight(TIMER_LABEL_FONT);
        var timeBaseline = labelTop + labelInk + labelGap + timeDigits;
        var goalieY = timeBaseline + goalieGap - Graphics.getFontAscent(Graphics.FONT_SMALL) + _exclusionRenderer.getDigitHeight(Graphics.FONT_SMALL);

        // Score offset of the score layout, moved towards the centre when a score would reach the gauge
        // or the screen edge, but never onto the ball icon or dash.
        var offset = UrbanFootballLayout.scaleX(hasTwoDigitScore ? SCORE_DOUBLE_DIGIT_X_OFFSET : SCORE_SINGLE_DIGIT_X_OFFSET, width, height);
        var maxReach = _exclusionRenderer.getVisibleHalfWidth(width, height, start, scoreBaseline)
            - UrbanFootballLayout.scaleX(TIMER_SCORE_EDGE_MARGIN, width, height);
        if (start < gaugeBottom) {
            var dy = centerY - start;
            var insideGauge = 0;
            if (dy < gaugeRadius) {
                insideGauge = Math.sqrt((gaugeRadius * gaugeRadius) - (dy * dy)).toNumber();
            }
            if ((insideGauge - edgeMargin) < maxReach) {
                maxReach = insideGauge - edgeMargin;
            }
        }
        if ((offset + scoreHalfWidth) > maxReach) {
            offset = maxReach - scoreHalfWidth;
        }
        var minOffset = separatorHalfWidth + iconGap + scoreHalfWidth;
        if (offset < minOffset) {
            offset = minOffset;
        }

        return [
            scoreFont,
            scoreBaseline - Graphics.getFontAscent(scoreFont),
            labelY,
            timeFont,
            timeBaseline - Graphics.getFontAscent(timeFont),
            goalieY,
            offset,
            showIcon ? 1 : 0,
            2 * separatorHalfWidth
        ];
    }

    // Clock of the timer layout: the label (or the exclusion prompt) small, the time large under it.
    // Without a time to show, the label alone takes the time slot. The current color is the label's.
    function drawTimerClock(dc, width, height, palette, labelY, timeFont, timeY, labelText, timeText, stopped) as Void {
        var centerX = width / 2;
        if (timeText == null) {
            dc.setColor(palette.primaryText, Graphics.COLOR_TRANSPARENT);
            UrbanFootballLayout.drawFittedTitle(dc, centerX, timeY + ((dc.getFontHeight(timeFont) - dc.getFontHeight(TIMER_TEXT_FONT)) / 2), TIMER_TEXT_FONT, labelText, width, height);
            return;
        }
        if (labelText != null) {
            if (stopped) {
                // Match clock stoppage: the small label ("Stopped") goes on the stoppage band; the large
                // time keeps its color.
                drawStoppedClockLine(dc, centerX, labelY, TIMER_LABEL_FONT, labelText, width, height, palette);
            } else {
                UrbanFootballLayout.drawFittedTitle(dc, centerX, labelY, TIMER_LABEL_FONT, labelText, width, height);
            }
        }
        dc.setColor(palette.primaryText, Graphics.COLOR_TRANSPARENT);
        // An added time ("+01:12") gets a drawn "+": the number fonts may not have one.
        UrbanFootballLayout.drawNumberText(dc, centerX, timeY, timeFont, timeText);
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
        clockTop,
        exclusionRows as Array<Array<String>> or Null,
        teamColors as Array<Number> or Null,
        goalieUndoable,
        exclusionUndoMark as Array<Number> or Null,
        clockStopped as Boolean,
        timerClock as Array<String or Null> or Null,
        foulMarks as Array or Null,
        teamLetters as Array<String> or Null,
        gameLinePrompt as Boolean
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
        // Font of the line right under the score: the game line, or the clock label of the timer layout.
        var lineFont = Graphics.FONT_TINY;
        var timeFont = null;
        var timeY = 0;
        var iconWidth = 40;
        var iconHeight = 40;
        if (footIcon != null) {
            iconWidth = footIcon.getWidth();
            iconHeight = footIcon.getHeight();
        }
        // Width kept free between the team panels: the ball icon, or the timer layout's dash.
        var centerGapWidth = iconWidth;
        var showIcon = true;
        if (timerClock != null) {
            // Timer layout: [label or prompt, time] and, with added time, the widest time of the period
            // ("+" and the time), so the sizes do not change when the time is up. The time is drawn
            // large and the score shrinks.
            var timerLayout = getTimerLayout(
                dc,
                width,
                height,
                heartRateRenderer,
                goalieTimerEnabled,
                clockTop,
                exclusionRows != null,
                // The widest time the clock can show in this period sizes the layout, when given.
                (timerClock.size() > 2) ? timerClock[2] : timerClock[1],
                minGap,
                hasTwoDigitScore,
                iconWidth,
                iconHeight
            );
            scoreFont = timerLayout[0];
            scoreY = timerLayout[1];
            gameTimeY = timerLayout[2];
            timeFont = timerLayout[3];
            timeY = timerLayout[4];
            goalieY = timerLayout[5];
            scoreXOffset = timerLayout[6];
            showIcon = timerLayout[7] == 1;
            if (!showIcon) {
                centerGapWidth = timerLayout[8];
            }
            lineFont = TIMER_LABEL_FONT;
            scoreHeight = dc.getFontHeight(scoreFont);
        } else {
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

            if (goalieTimerEnabled) {
                gameTimeY = getGameLineY(gameTimeY, gameTimeFontHeight, goalieY);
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
        }

        // Edges of the ball icon (or the timer layout's dash) for the foul pips: the bitmap has transparent
        // sides.
        var iconPadding = (showIcon && footIcon != null) ? FOOT_ICON_SIDE_PADDING : 0;
        // Distance from the centre to the inner edge of the team panels: past the icon or dash, and further
        // out when the foul indicator needs the room between a panel and the ball.
        var panelInner = (centerGapWidth / 2) + UrbanFootballLayout.scaleX(TEAM_PANEL_ICON_CLEARANCE, width, height);
        var foulPanelShift = 0;
        if (foulMarks != null && teamColors != null) {
            foulPanelShift = getFoulPanelShift(dc, width, height, scoreFont, panelInner, centerGapWidth, iconPadding, scoreXOffset, scoreA, scoreB);
            panelInner += foulPanelShift;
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
                lineFont,
                exclusionRows != null,
                // Wider by the foul room on each side (0 without the foul counter or without the need).
                centerGapWidth + (2 * foulPanelShift),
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
        if (timerClock != null) {
            // Centred on the digits of the smaller score font rather than on its whole line.
            var digitHeight = _exclusionRenderer.getDigitHeight(scoreFont);
            iconY = scoreY + Graphics.getFontAscent(scoreFont) - digitHeight + ((digitHeight - iconHeight) / 2);
        }

        _iconCenter = showIcon ? [centerX, iconY + (iconHeight / 2)] : null;
        if (!showIcon) {
            // Timer layout on small screens: a dash between the scores instead of a ball icon taller than them.
            var dashHeight = UrbanFootballLayout.scaleY(TIMER_SEPARATOR_HEIGHT, height);
            dc.setColor(palette.primaryText, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(
                centerX - (centerGapWidth / 2),
                scoreY + Graphics.getFontAscent(scoreFont) - (_exclusionRenderer.getDigitHeight(scoreFont) / 2) - (dashHeight / 2),
                centerGapWidth,
                dashHeight
            );
        } else if (footIcon != null) {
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
                centerGapWidth,
                iconPadding,
                panelInner,
                foulMarks,
                leftTeamColor != TEAM_COLOR_NONE,
                rightTeamColor != TEAM_COLOR_NONE,
                timerClock != null
            );
        }

        dc.setColor(palette.secondaryText, Graphics.COLOR_TRANSPARENT);
        if (timerClock != null) {
            drawTimerClock(dc, width, height, palette, gameTimeY, timeFont, timeY, timerClock[0], timerClock[1], clockStopped);
        } else if (clockStopped) {
            drawStoppedClockLine(dc, centerX, gameTimeY, Graphics.FONT_TINY, gameTimeText, width, height, palette);
        } else if ((exclusionRows != null || foulMarks != null || gameLinePrompt) && !UrbanFootballLayout.isScaled(height)) {
            // The referee picker prompt and reminder, and the added time reminder (gameLinePrompt), can be
            // wider than a game time, and fixed layouts never shrink text.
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
            if (rightHalo == null && foulMarks != null) {
                rightHalo = getFoulPipHalo(palette);
            }
            _exclusionRenderer.drawRows(
                dc,
                width,
                height,
                centerX - scoreXOffset,
                centerX + scoreXOffset,
                scoreY + Graphics.getFontAscent(scoreFont),
                gameTimeY,
                lineFont,
                exclusionRows[0],
                exclusionRows[1],
                palette.exclusionCountdown,
                leftHalo,
                rightHalo,
                exclusionUndoMark,
                palette.scoreUndo
            );
        }
    }

    // Winner stays: the letter of each team beside the outer edge of its score, centred on the digits,
    // or else level with their baseline (lower, so further from the heart rate gauge: the smaller score
    // of the timer layout sits close to it). A letter that would still cross the round edge or reach
    // the gauge (two-digit score on a 260 px screen) is left out. scoreCenters, scoreTexts and colors:
    // [left, right].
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
        var baseline = scoreY + Graphics.getFontAscent(scoreFont);
        var digitHeight = _exclusionRenderer.getDigitHeight(scoreFont);
        var letterAscent = Graphics.getFontAscent(font);
        var capHeight = _exclusionRenderer.getDigitHeight(font);
        // Cap tops to try: centred on the digits, then sitting on their baseline.
        var capTops = [baseline - (digitHeight / 2) - (capHeight / 2), baseline - capHeight] as Array<Number>;
        var gap = UrbanFootballLayout.scaleX(TEAM_LETTER_GAP, width, height);
        var margin = UrbanFootballLayout.scaleX(TEAM_LETTER_EDGE_MARGIN, width, height);
        var centerX = width / 2;
        var centerY = height / 2;
        var gaugeRadius = heartRateRenderer.getGaugeInnerRadius(width, height) - margin;
        var gaugeBottom = heartRateRenderer.getGaugeBottom(width, height);

        for (var side = 0; side < 2; side += 1) {
            var isLeft = (side == 0);
            var scoreHalfWidth = dc.getTextWidthInPixels(scoreTexts[side], scoreFont) / 2;
            var letterWidth = dc.getTextWidthInPixels(letters[side], font);
            // Edge of the letter next to the score, then how far its outer edge is from the centre.
            var innerX = isLeft ? scoreCenters[side] - scoreHalfWidth - gap : scoreCenters[side] + scoreHalfWidth + gap;
            var reach = isLeft ? centerX - (innerX - letterWidth) : (innerX + letterWidth) - centerX;
            for (var i = 0; i < capTops.size(); i += 1) {
                var capTop = capTops[i];
                if (reach > _exclusionRenderer.getVisibleHalfWidth(width, height, capTop, capTop + capHeight) - margin) {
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
                dc.drawText(innerX, capTop + capHeight - letterAscent, font, letters[side], isLeft ? Graphics.TEXT_JUSTIFY_RIGHT : Graphics.TEXT_JUSTIFY_LEFT);
                break;
            }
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

    // Foul pips of each team between its score and the ball icon (or the timer layout's dash), centred on
    // the digits. iconWidth: the gap between the panels (ball icon or dash); iconPadding: its transparent
    // sides. timerLayout: the timer layout's smaller score fonts.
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
        rightPanel,
        timerLayout
    ) as Void {
        if (_foulRenderer == null) {
            _foulRenderer = new UrbanFootballFoulRenderer();
        }
        var hiddenBox = getHiddenBox();
        var centerX = width / 2;
        var ascent = Graphics.getFontAscent(scoreFont);
        var baseline = scoreY + ascent;
        var digitPercent = UrbanFootballLayout.isScaled(height) ? FOUL_DIGIT_PERCENT_SCALED : FOUL_DIGIT_PERCENT_FIXED;
        var digitHeight = ascent * digitPercent / 100;
        if (timerLayout) {
            // The timer layout's smaller score fonts: the same digit estimate as its ball icon centring.
            digitHeight = _exclusionRenderer.getDigitHeight(scoreFont);
        }
        var bandTop = baseline - digitHeight;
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
