using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

// Draws the end-of-match summary inside a confirmation screen (Save?, New match?): the screen's
// question, the score, the time played and, with a match timer split into periods, one row per
// period. The confirmation keeps its arcs and action icons; the caller passes their rectangles
// (obstacles) so no line runs into them.
//
// Holds no match state. Fonts are chosen from the real font metrics: the largest combination
// whose lines all fit inside the screen edge, clear of the obstacles, wins; period rows are
// dropped last, so the score and the time played are always shown.
// With winner stays, New match? adds a line under the time played with the next match ("Next: A - B",
// see setNextText); it is kept when the period rows have to go.
class UrbanFootballMatchSummaryRenderer {

    // 260 px reference values, scaled on tall screens.
    const TITLE_GAP = 6;
    const INFO_GAP = 6;
    const ROWS_GAP = 8;
    const ROW_GAP = 4;
    const DASH_WIDTH = 12;
    const DASH_HEIGHT = 4;
    const DASH_GAP = 8;
    const TEAM_BAR_HEIGHT = 4;
    const TEAM_BAR_GAP = 4;
    const ROW_COLUMN_GAP = 16;
    const OBSTACLE_CLEARANCE = 4;

    // Letters and digits cover about 80% of a system font's ascent (the SDK does not expose the
    // internal leading); used to stack lines by what is really drawn, not by their font cells.
    const GLYPH_HEIGHT_PERCENT = 80;
    // Score digits, to centre the dash on them: about 2/3 of the ascent with the MIP number fonts
    // of the fixed layouts, 4/5 on scaled screens (see the team-colors standard).
    const FIXED_DIGIT_HEIGHT_PERCENT = 66;
    const SCALED_DIGIT_HEIGHT_PERCENT = 80;

    const TITLE_COLOR = Graphics.COLOR_WHITE;
    const SCORE_COLOR = Graphics.COLOR_WHITE;
    const INFO_COLOR = Graphics.COLOR_LT_GRAY;
    const ROW_LABEL_COLOR = Graphics.COLOR_LT_GRAY;
    const ROW_SCORE_COLOR = Graphics.COLOR_WHITE;
    const NEXT_COLOR = Graphics.COLOR_WHITE;

    const RESERVED_PERIOD_ROWS = 2;
    // Radius hidden by the Instinct subscreen and its bezel, in percent of the window's radius.
    const SUBSCREEN_BEZEL_PERCENT = 140;

    const INFO_MATCH_SEPARATOR = " · ";
    const PLACEHOLDER = "%1$s";

    var _gameTimeLabel = null;
    var _gameTimeSeparator = null;
    var _periodLabel = null;
    var _matchFormat = null;
    var _frame as UrbanFootballGoalTimelineRenderer;
    var _lowPowerRenderer = null;
    var _teamPalette = null;
    // Layout of the last summary drawn: the screen is redrawn every second while it shows, and
    // the summary is a snapshot, so the fonts and positions are only searched once.
    var _layoutSummary = null;
    var _layout = null;
    // Instinct subscreen seen as the round window it is, [centre x, centre y, radius], or null:
    // its bounding box would also block the free corner below its left side.
    var _subscreenCircle = null;
    // Winner stays: the next match line, or null (Save?, and New match? without the mode).
    var _nextText = null;
    var _layoutNextText = null;
    // [top, bottom] of the next match line as last drawn, for taps; null when not drawn.
    var _nextLineBounds = null;

    function initialize() {
        _gameTimeLabel = WatchUi.loadResource(Rez.Strings.gameTimeLabel);
        _gameTimeSeparator = WatchUi.loadResource(Rez.Strings.gameTimeSeparator);
        _periodLabel = WatchUi.loadResource(Rez.Strings.matchPeriodLabel);
        _matchFormat = WatchUi.loadResource(Rez.Strings.matchSummaryMatchFormat);
        // Edge margins, side padding, title placement and the Instinct subscreen, shared with the
        // goal timeline so both screens sit the same way inside the round edge.
        _frame = new UrbanFootballGoalTimelineRenderer();
    }

    // ---- Texts ----

    function setNextText(text) as Void {
        _nextText = text;
    }

    function getNextLineBounds() {
        return _nextLineBounds;
    }

    function formatDuration(totalSeconds) {
        if (totalSeconds < 0) {
            totalSeconds = 0;
        }
        var hours = totalSeconds / 3600;
        var minutes = (totalSeconds % 3600) / 60;
        var seconds = totalSeconds % 60;
        if (hours > 0) {
            return hours.toString() + ":" + minutes.format("%02d") + ":" + seconds.format("%02d");
        }
        return minutes.format("%02d") + ":" + seconds.format("%02d");
    }

    // "Game: 90:00" for the only match of the activity, "Match 3 · 52:13" once there are several.
    function formatInfoLine(summary) {
        var duration = formatDuration(summary.getPlayedSeconds());
        if (summary.hasSeveralMatches()) {
            return formatMatchName(summary.getMatchNumber()) + INFO_MATCH_SEPARATOR + duration;
        }
        return _gameTimeLabel + _gameTimeSeparator + duration;
    }

    function formatMatchName(matchNumber) {
        var format = _matchFormat as Lang.String;
        var index = format.find(PLACEHOLDER);
        if (index == null) {
            return format + " " + matchNumber.toString();
        }
        return format.substring(0, index) + matchNumber.toString() + format.substring(index + PLACEHOLDER.length(), format.length());
    }

    function formatPeriodLabel(periodIndex) {
        return _periodLabel + " " + (periodIndex + 1).toString();
    }

    function formatPeriodScore(summary, periodIndex) {
        return summary.getPeriodLeftGoals(periodIndex).toString() + " - " + summary.getPeriodRightGoals(periodIndex).toString();
    }

    // ---- Vertical metrics, relative to the top of a font cell ----

    function getGlyphTop(font) {
        var ascent = Graphics.getFontAscent(font);
        return ascent - ((ascent * GLYPH_HEIGHT_PERCENT) / 100);
    }

    // Baseline plus half the descent: room for descenders without the full empty cell bottom.
    function getTextBottom(font) {
        return Graphics.getFontAscent(font) + (Graphics.getFontDescent(font) / 2);
    }

    function getScoreBottom(font, height, withBars) {
        var bottom = Graphics.getFontAscent(font);
        if (withBars) {
            bottom += UrbanFootballLayout.scaleY(TEAM_BAR_GAP + TEAM_BAR_HEIGHT, height);
        }
        return bottom;
    }

    function getDigitHeight(font, height) {
        var percent = UrbanFootballLayout.isScaled(height) ? SCALED_DIGIT_HEIGHT_PERCENT : FIXED_DIGIT_HEIGHT_PERCENT;
        return (Graphics.getFontAscent(font) * percent) / 100;
    }

    // ---- Horizontal fit ----

    // Half-width of the score: each number sits on its side of a centred dash.
    function getScoreHalfWidth(dc, font, leftText, rightText, width, height) {
        var side = dc.getTextWidthInPixels(leftText, font);
        var rightWidth = dc.getTextWidthInPixels(rightText, font);
        if (rightWidth > side) {
            side = rightWidth;
        }
        return (UrbanFootballLayout.scaleX(DASH_WIDTH, width, height) / 2) + UrbanFootballLayout.scaleX(DASH_GAP, width, height) + side;
    }

    // [label column width, score column width] of the period rows.
    function getRowColumns(dc, font, labels as Lang.Array<Lang.String>, scores as Lang.Array<Lang.String>) as Lang.Array<Lang.Number> {
        var labelWidth = 0;
        var scoreWidth = 0;
        for (var i = 0; i < labels.size(); i += 1) {
            var w = dc.getTextWidthInPixels(labels[i], font);
            if (w > labelWidth) {
                labelWidth = w;
            }
            w = dc.getTextWidthInPixels(scores[i], font);
            if (w > scoreWidth) {
                scoreWidth = w;
            }
        }
        return [labelWidth, scoreWidth] as Lang.Array<Lang.Number>;
    }

    // ---- Placement: the stack's top row is searched among intervals of allowed values ----
    //
    // Each line (title, score, time, period rows) sits at a fixed offset below the stack top. The
    // screen edge, the action icons and the subscreen each forbid a range of stack tops for that
    // line; what is left is a list of [first, last] intervals, from which the highest top wins.
    // A handful of operations per line, whatever the screen size.

    // Keeps only the stack tops in [low, high].
    function keepTops(tops as Lang.Array<Lang.Array<Lang.Number> >, low, high) as Lang.Array<Lang.Array<Lang.Number> > {
        var kept = [] as Lang.Array<Lang.Array<Lang.Number> >;
        for (var i = 0; i < tops.size(); i += 1) {
            var first = (tops[i][0] > low) ? tops[i][0] : low;
            var last = (tops[i][1] < high) ? tops[i][1] : high;
            if (first <= last) {
                kept.add([first, last] as Lang.Array<Lang.Number>);
            }
        }
        return kept;
    }

    // Removes the stack tops strictly between low and high.
    function excludeTops(tops as Lang.Array<Lang.Array<Lang.Number> >, low, high) as Lang.Array<Lang.Array<Lang.Number> > {
        if (low >= high) {
            return tops;
        }
        var kept = [] as Lang.Array<Lang.Array<Lang.Number> >;
        for (var i = 0; i < tops.size(); i += 1) {
            var first = tops[i][0];
            var last = tops[i][1];
            var beforeLast = (last < low) ? last : low;
            if (first <= beforeLast) {
                kept.add([first, beforeLast] as Lang.Array<Lang.Number>);
            }
            var afterFirst = (first > high) ? first : high;
            if (afterFirst <= last) {
                kept.add([afterFirst, last] as Lang.Array<Lang.Number>);
            }
        }
        return kept;
    }

    // Restricts the stack tops so that a line offset rows below the top, lineHeight tall and
    // centred with halfWidth, stays inside the screen edge and clear of every obstacle.
    function constrainLine(
        tops as Lang.Array<Lang.Array<Lang.Number> >, width, height, offset, lineHeight, halfWidth,
        obstacles as Lang.Array<Lang.Array<Lang.Number> >
    ) as Lang.Array<Lang.Array<Lang.Number> > {
        var centerX = width / 2;
        var reach = halfWidth + _frame.getSidePadding(width);
        if (!_frame.isRectangleScreen()) {
            // Round edge: both the top and the bottom row of the line must be wide enough.
            var radius = _frame.getRadius(width, height);
            if (reach >= radius) {
                return [] as Lang.Array<Lang.Array<Lang.Number> >;
            }
            var band = Math.sqrt((radius * radius) - (reach * reach)).toNumber();
            tops = keepTops(tops, (height / 2) - band - offset, (height / 2) + band - lineHeight - offset);
        } else if (reach > centerX) {
            return [] as Lang.Array<Lang.Array<Lang.Number> >;
        }

        var clearance = UrbanFootballLayout.scaleX(OBSTACLE_CLEARANCE, width, height);
        for (var i = 0; i < obstacles.size() && tops.size() > 0; i += 1) {
            var o = obstacles[i];
            var clearOnLeft = centerX + halfWidth + clearance <= o[0];
            var clearOnRight = centerX - halfWidth - clearance >= o[2];
            if (!clearOnLeft && !clearOnRight) {
                tops = excludeTops(tops, o[1] - clearance - lineHeight - offset, o[3] + clearance - offset);
            }
        }

        if (_subscreenCircle != null && tops.size() > 0) {
            // The round window reaches sideways as far as its width on the line's nearest row.
            var circle = _subscreenCircle as Lang.Array<Lang.Number>;
            var radius = circle[2] + clearance;
            var gap = 0;
            if (centerX + halfWidth < circle[0]) {
                gap = circle[0] - (centerX + halfWidth);
            } else if (centerX - halfWidth > circle[0]) {
                gap = (centerX - halfWidth) - circle[0];
            }
            if (gap < radius) {
                var reachY = Math.sqrt((radius * radius) - (gap * gap)).toNumber() + 1;
                tops = excludeTops(tops, circle[1] - reachY - lineHeight - offset, circle[1] + reachY - offset);
            }
        }
        return tops;
    }

    // Allowed top closest to target, or null when there is none.
    function getClosestTop(tops as Lang.Array<Lang.Array<Lang.Number> >, target) {
        var best = null;
        var bestDistance = 0;
        for (var i = 0; i < tops.size(); i += 1) {
            var candidate = target;
            if (candidate < tops[i][0]) {
                candidate = tops[i][0];
            } else if (candidate > tops[i][1]) {
                candidate = tops[i][1];
            }
            var distance = candidate - target;
            if (distance < 0) {
                distance = -distance;
            }
            if (best == null || distance < bestDistance) {
                best = candidate;
                bestDistance = distance;
            }
        }
        return best;
    }

    // Prepares the subscreen (Instinct) for constrainLine: a circle when it is square (the round
    // window of the Instinct watches), otherwise its rectangle joins the obstacles. The circle
    // includes the bezel ring around the window, which hides the screen too: measured on the
    // simulator's Instinct E / Instinct 3 images, it reaches about 1.4 times the window's radius
    // (43 px for the 31 px window of the 45 mm, 35 px for the 26 px window of the 40 mm).
    function getAllObstacles(obstacles as Lang.Array<Lang.Array<Lang.Number> >) as Lang.Array<Lang.Array<Lang.Number> > {
        _subscreenCircle = null;
        var subscreen = _frame.getSubscreen();
        if (subscreen == null) {
            return obstacles;
        }
        if (subscreen.width == subscreen.height) {
            var radius = subscreen.width / 2;
            var hiddenRadius = (radius * SUBSCREEN_BEZEL_PERCENT) / 100;
            _subscreenCircle = [subscreen.x + radius, subscreen.y + radius, hiddenRadius] as Lang.Array<Lang.Number>;
            return obstacles;
        }
        var all = [] as Lang.Array<Lang.Array<Lang.Number> >;
        for (var i = 0; i < obstacles.size(); i += 1) {
            all.add(obstacles[i]);
        }
        all.add([subscreen.x, subscreen.y, subscreen.x + subscreen.width, subscreen.y + subscreen.height] as Lang.Array<Lang.Number>);
        return all;
    }

    // ---- Layout ----

    // Gap between lines from the 260 px reference: scaled on tall screens like every other size,
    // and also on smaller ones (Instinct), where every pixel counts.
    function getGap(value, height) {
        if (height < UrbanFootballLayout.REFERENCE_SIZE) {
            return (value * height) / UrbanFootballLayout.REFERENCE_SIZE;
        }
        return UrbanFootballLayout.scaleY(value, height);
    }

    // Tries one combination of fonts. Returns null when it does not fit, otherwise
    // [titleX, titleY, scoreY, infoY, firstRowY, rowSpacing, nextY] (cell tops; nextY is 0 without
    // a next match line).
    function tryLayout(
        dc, width, height, title, titleFont, scoreFont, smallFont, showRows, rowCount,
        scoreHalfWidth, infoText, rowHalfWidth, withBars, obstacles as Lang.Array<Lang.Array<Lang.Number> >,
        nextText
    ) {
        var titleHeight = getTextBottom(titleFont) - getGlyphTop(titleFont);
        var scoreHeight = getScoreBottom(scoreFont, height, withBars) - getGlyphTop(scoreFont);
        var smallHeight = getTextBottom(smallFont) - getGlyphTop(smallFont);
        var titleGap = getGap(TITLE_GAP, height);
        var infoGap = getGap(INFO_GAP, height);
        var rowsGap = getGap(ROWS_GAP, height);
        var rowGap = getGap(ROW_GAP, height);

        var total = titleHeight + titleGap + scoreHeight + infoGap + smallHeight;
        if (nextText != null) {
            total += infoGap + smallHeight;
        }
        if (showRows) {
            total += rowsGap + (rowCount * smallHeight) + ((rowCount - 1) * rowGap);
        }

        var margin = _frame.getEdgeMargin(height);
        var tops = [[margin, height - margin - total]] as Lang.Array<Lang.Array<Lang.Number> >;
        if (tops[0][0] > tops[0][1]) {
            return null;
        }

        var titleOffset = 0;
        var scoreOffset = titleHeight + titleGap;
        var infoOffset = scoreOffset + scoreHeight + infoGap;
        var nextOffset = infoOffset + smallHeight + infoGap;
        var rowsOffset = infoOffset + smallHeight + rowsGap;
        if (nextText != null) {
            rowsOffset = nextOffset + smallHeight + rowsGap;
        }
        var rowSpacing = smallHeight + rowGap;

        tops = constrainLine(tops, width, height, titleOffset, titleHeight, dc.getTextWidthInPixels(title, titleFont) / 2, obstacles);
        tops = constrainLine(tops, width, height, scoreOffset, scoreHeight, scoreHalfWidth, obstacles);
        tops = constrainLine(tops, width, height, infoOffset, smallHeight, dc.getTextWidthInPixels(infoText, smallFont) / 2, obstacles);
        if (nextText != null) {
            tops = constrainLine(tops, width, height, nextOffset, smallHeight, dc.getTextWidthInPixels(nextText, smallFont) / 2, obstacles);
        }
        if (showRows) {
            for (var i = 0; i < rowCount; i += 1) {
                tops = constrainLine(tops, width, height, rowsOffset + (i * rowSpacing), smallHeight, rowHalfWidth, obstacles);
            }
        }

        // As high as the edge, the icons and the subscreen allow: the lines keep their place
        // whatever comes below them.
        var top = getClosestTop(tops, 0);
        if (top == null) {
            return null;
        }

        var firstRowY = showRows ? top + rowsOffset - getGlyphTop(smallFont) : 0;
        return [
            width / 2,
            top + titleOffset - getGlyphTop(titleFont),
            top + scoreOffset - getGlyphTop(scoreFont),
            top + infoOffset - getGlyphTop(smallFont),
            firstRowY,
            rowSpacing,
            (nextText != null) ? top + nextOffset - getGlyphTop(smallFont) : 0
        ] as Lang.Array<Lang.Number>;
    }

    // Font sets, best first: [title, score, small (time line and rows)]. The question keeps its
    // font longest, then the small lines (they carry the period rows), the score shrinking first
    // within each.
    function getFontSet(index) as Lang.Array<Lang.Number> {
        var titleFonts = [
            Graphics.FONT_TINY, Graphics.FONT_TINY, Graphics.FONT_TINY,
            Graphics.FONT_TINY, Graphics.FONT_TINY, Graphics.FONT_TINY,
            Graphics.FONT_XTINY, Graphics.FONT_XTINY, Graphics.FONT_XTINY
        ];
        var scoreFonts = [
            Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM,
            Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM,
            Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL
        ];
        var smallFonts = [
            Graphics.FONT_TINY, Graphics.FONT_TINY, Graphics.FONT_TINY,
            Graphics.FONT_XTINY, Graphics.FONT_XTINY, Graphics.FONT_XTINY,
            Graphics.FONT_XTINY, Graphics.FONT_XTINY, Graphics.FONT_XTINY
        ];
        return [titleFonts[index], scoreFonts[index], smallFonts[index]] as Lang.Array<Lang.Number>;
    }

    const FONT_SET_COUNT = 9;

    // ---- Drawing ----

    // teamColors: [left, right] TEAM_COLOR_* or null. obstacles: the confirmation's action icons.
    // The title, colors and obstacles of one view never change, so the layout is cached per summary.
    // Returns false, having drawn nothing, when the summary does not fit beside the icons: the
    // caller then draws its plain question.
    function drawSummary(dc, width, height, title, summary, teamColors, obstacles as Lang.Array<Lang.Array<Lang.Number> >) as Lang.Boolean {
        _nextLineBounds = null;
        if (_layoutSummary != summary || !isSameText(_layoutNextText, _nextText)) {
            _layout = computeLayout(dc, width, height, title, summary, teamColors, obstacles);
            _layoutSummary = summary;
            _layoutNextText = _nextText;
        }
        if (_layout == null) {
            return false;
        }
        var layout = _layout as Lang.Array;
        var lines = layout[0] as Lang.Array<Lang.Number>;
        var fonts = layout[1] as Lang.Array<Lang.Number>;
        var showRows = layout[2] as Lang.Boolean;
        var columns = layout[3] as Lang.Array<Lang.Number>;
        var infoText = layout[4] as Lang.String;

        var leftText = summary.getLeftScore().toString();
        var rightText = summary.getRightScore().toString();
        var centerX = width / 2;
        dc.setColor(TITLE_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(lines[0], lines[1], fonts[0], title, Graphics.TEXT_JUSTIFY_CENTER);

        drawScore(dc, width, height, centerX, lines[2], fonts[1], leftText, rightText, teamColors);

        dc.setColor(INFO_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, lines[3], fonts[2], infoText, Graphics.TEXT_JUSTIFY_CENTER);

        if (_nextText != null) {
            dc.setColor(NEXT_COLOR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, lines[6], fonts[2], _nextText, Graphics.TEXT_JUSTIFY_CENTER);
            _nextLineBounds = [lines[6], lines[6] + dc.getFontHeight(fonts[2] as Graphics.FontDefinition)];
        }

        if (showRows) {
            var columnGap = UrbanFootballLayout.scaleX(ROW_COLUMN_GAP, width, height);
            var rowLeft = centerX - ((columns[0] + columnGap + columns[1]) / 2);
            var scoreCenterX = rowLeft + columns[0] + columnGap + (columns[1] / 2);
            for (var i = 0; i < summary.getPeriodRowCount(); i += 1) {
                var rowY = lines[4] + (i * lines[5]);
                dc.setColor(ROW_LABEL_COLOR, Graphics.COLOR_TRANSPARENT);
                dc.drawText(rowLeft, rowY, fonts[2], formatPeriodLabel(i), Graphics.TEXT_JUSTIFY_LEFT);
                dc.setColor(ROW_SCORE_COLOR, Graphics.COLOR_TRANSPARENT);
                dc.drawText(scoreCenterX, rowY, fonts[2], formatPeriodScore(summary, i), Graphics.TEXT_JUSTIFY_CENTER);
            }
        }
        return true;
    }

    // Searches the fonts and positions: [line positions, [title, score, small] fonts, rows shown,
    // [label column width, score column width], time line text], or null when even the smallest
    // fonts do not fit.
    function computeLayout(dc, width, height, title, summary, teamColors, obstacles as Lang.Array<Lang.Array<Lang.Number> >) as Lang.Array or Null {
        var allObstacles = getAllObstacles(obstacles);
        var leftText = summary.getLeftScore().toString();
        var rightText = summary.getRightScore().toString();
        var infoText = formatInfoLine(summary);
        var withBars = hasTeamBars(teamColors);

        // Room is always kept for two period rows, whatever the match format and the rows shown, so
        // the question, the score and the time line sit in the same place and the same fonts on
        // every summary of a watch (count-up match, half-time break, full time, new match).
        var rowCount = summary.getPeriodRowCount();
        if (rowCount < RESERVED_PERIOD_ROWS) {
            rowCount = RESERVED_PERIOD_ROWS;
        }
        var labels = [] as Lang.Array<Lang.String>;
        var scores = [] as Lang.Array<Lang.String>;
        for (var i = 0; i < rowCount; i += 1) {
            labels.add(formatPeriodLabel(i));
            scores.add(i < summary.getPeriodRowCount() ? formatPeriodScore(summary, i) : "0 - 0");
        }

        var layout = null;
        var fonts = getFontSet(0);
        var showRows = true;
        var columns = [0, 0] as Lang.Array<Lang.Number>;
        // With rows first; without them only if no font set fits them; last, on the smallest
        // screens, with the time played alone on the time line (no "Game:" label, no match number).
        for (var pass = 0; pass < 3 && layout == null; pass += 1) {
            if (pass == 1) {
                showRows = false;
            } else if (pass == 2) {
                infoText = formatDuration(summary.getPlayedSeconds());
            }
            for (var f = 0; f < FONT_SET_COUNT && layout == null; f += 1) {
                fonts = getFontSet(f);
                var rowHalfWidth = 0;
                if (showRows) {
                    columns = getRowColumns(dc, fonts[2], labels, scores);
                    rowHalfWidth = (columns[0] + UrbanFootballLayout.scaleX(ROW_COLUMN_GAP, width, height) + columns[1]) / 2;
                }
                layout = tryLayout(
                    dc, width, height, title, fonts[0], fonts[1], fonts[2], showRows, rowCount,
                    getScoreHalfWidth(dc, fonts[1], leftText, rightText, width, height),
                    infoText, rowHalfWidth, withBars, allObstacles, _nextText
                );
            }
        }

        if (layout == null) {
            // Nothing fits beside the icons (very tall fonts): the caller shows the plain question.
            return null;
        }

        // The reserved room stays empty when the summary has fewer rows (none without periods).
        return [layout, fonts, showRows && summary.getPeriodRowCount() > 0, columns, infoText];
    }

    function isSameText(a, b) {
        if (a == null || b == null) {
            return a == null && b == null;
        }
        return a.equals(b);
    }

    function drawScore(dc, width, height, centerX, y, font, leftText, rightText, teamColors) as Void {
        var dashWidth = UrbanFootballLayout.scaleX(DASH_WIDTH, width, height);
        var dashHeight = UrbanFootballLayout.scaleY(DASH_HEIGHT, height);
        var dashGap = UrbanFootballLayout.scaleX(DASH_GAP, width, height);
        var baseline = y + Graphics.getFontAscent(font);
        var leftEnd = centerX - (dashWidth / 2) - dashGap;
        var rightStart = centerX + (dashWidth / 2) + dashGap;

        dc.setColor(SCORE_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftEnd, y, font, leftText, Graphics.TEXT_JUSTIFY_RIGHT);
        dc.drawText(rightStart, y, font, rightText, Graphics.TEXT_JUSTIFY_LEFT);
        dc.fillRectangle(centerX - (dashWidth / 2), baseline - (getDigitHeight(font, height) / 2) - (dashHeight / 2), dashWidth, dashHeight);

        if (hasTeamBars(teamColors)) {
            var colors = teamColors as Lang.Array<Lang.Number>;
            var barY = baseline + UrbanFootballLayout.scaleY(TEAM_BAR_GAP, height);
            var barHeight = UrbanFootballLayout.scaleY(TEAM_BAR_HEIGHT, height);
            var leftWidth = dc.getTextWidthInPixels(leftText, font);
            var rightWidth = dc.getTextWidthInPixels(rightText, font);
            drawTeamBar(dc, leftEnd - leftWidth, barY, leftWidth, barHeight, colors[0]);
            drawTeamBar(dc, rightStart, barY, rightWidth, barHeight, colors[1]);
        }
    }

    // Team colors show as a bar under each team's score; monochrome builds never draw them.
    (:colorDisplay)
    function hasTeamBars(teamColors) {
        return teamColors != null;
    }

    (:monochromeDisplay)
    function hasTeamBars(teamColors) {
        return false;
    }

    // A color too close to the black background (black, blue) gets the light gray edge the dark
    // match theme gives its panels.
    (:colorDisplay)
    function drawTeamBar(dc, x, y, barWidth, barHeight, colorId) as Void {
        if (colorId == TEAM_COLOR_NONE) {
            return;
        }
        if (_teamPalette == null) {
            _teamPalette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        }
        var palette = _teamPalette as UrbanFootballMatchPalette;
        dc.setColor(palette.getTeamFill(colorId), Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, barWidth, barHeight);
        if (palette.isTeamPanelOutlined(colorId)) {
            dc.setColor(palette.getTeamEdge(colorId), Graphics.COLOR_TRANSPARENT);
            dc.drawRectangle(x, y, barWidth, barHeight);
        }
    }

    (:monochromeDisplay)
    function drawTeamBar(dc, x, y, barWidth, barHeight, colorId) as Void {
    }

    // ---- Always-on (AMOLED) ----

    // True only while an AMOLED watch shows the app in its low-power (always-on) mode.
    function isLowPowerDisplay() {
        if (!(System has :getDisplayMode)) {
            return false;
        }
        var settings = System.getDeviceSettings();
        if (!(settings has :requiresBurnInProtection) || !settings.requiresBurnInProtection) {
            return false;
        }
        return System.getDisplayMode() == System.DISPLAY_MODE_LOW_POWER;
    }

    // Reduced screen: score and time played in dim text, shifted every minute, as the match screen's.
    function drawLowPower(dc, width, height, summary) as Void {
        if (_lowPowerRenderer == null) {
            _lowPowerRenderer = new UrbanFootballLowPowerRenderer();
        }
        (_lowPowerRenderer as UrbanFootballLowPowerRenderer).drawScreen(
            dc,
            width,
            height,
            System.getClockTime().min,
            true,
            summary.getLeftScore(),
            summary.getRightScore(),
            null,
            null,
            null,
            formatInfoLine(summary),
            false,
            null,
            false,
            null,
            false,
            // No large time: the summary keeps the score layout whatever the match screen layout.
            null,
            // No foul marks: the summary shows the score and the time played.
            null
        );
    }
}
