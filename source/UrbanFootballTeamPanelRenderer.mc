import Toybox.Lang;
using Toybox.Graphics;
using Toybox.Math;

// Team colors on the live match screen: each team's half of the score band takes its color,
// from the screen edge to the centre icon, with the score digits in black or white on it.
// Everything else (heart rate header, centre icon, game and goalie lines, exclusion countdowns,
// clock) stays on the theme background. A score in a special state (undo window, Score Adjust
// Mode, exclusion picker) gets an empty panel, only its edge, so the state keeps its usual color
// on the usual background whatever the team color.
// Monochrome builds leave this class out (see UrbanFootballMatchPalette.supportsTeamColors).
(:colorDisplay)
class UrbanFootballTeamPanelRenderer {

    // 260 px reference values.
    // Space kept above and below the score digits.
    const PANEL_PAD = 6;
    // Edge of empty panels, and of panels too close to the background color.
    const EDGE_WIDTH = 3;
    // Free space between a panel and the centre icon.
    const ICON_CLEARANCE = 4;
    // Free space kept below the heart rate value, glyph and gauge.
    const HEADER_CLEARANCE = 2;
    // Share of the score font ascent covered by the digits, up from their baseline: about two thirds
    // with the MIP fonts of the fixed layouts (66-67 % measured on fenix 7S and 7 Pro), about four
    // fifths on scaled screens (77 % on Forerunner 965). Kept a little high: an overestimate only adds
    // space above the digits, an underestimate would cut them.
    const DIGIT_PERCENT_FIXED = 70;
    const DIGIT_PERCENT_SCALED = 80;

    function initialize() {
    }

    // scoreBaseline and scoreAscent place the score digits; bottomLimit is the first row the panels must
    // leave free (exclusion countdowns or game line). A side whose color is TEAM_COLOR_NONE is not drawn.
    // Returns true when the panels had to go past bottomLimit to hold the digits (no room for the
    // countdown line, Venu Sq 2 with the clock): the countdowns then cross the panels.
    function drawPanels(
        dc,
        width,
        height,
        palette,
        heartRateRenderer,
        scoreAscent,
        scoreBaseline,
        bottomLimit,
        iconWidth,
        leftColor,
        rightColor,
        leftFilled,
        rightFilled
    ) as Boolean {
        var pad = UrbanFootballLayout.scaleY(PANEL_PAD, height);
        var headerClearance = UrbanFootballLayout.scaleY(HEADER_CLEARANCE, height);
        var digitPercent = UrbanFootballLayout.isScaled(height) ? DIGIT_PERCENT_SCALED : DIGIT_PERCENT_FIXED;
        var digitTop = scoreBaseline - (scoreAscent * digitPercent / 100);
        var splitY = heartRateRenderer.getGaugeBottom(width, height) + headerClearance;

        // Never over the heart rate value or glyph; give up the pad before cutting the digits.
        var top = digitTop - pad;
        var headerLimit = heartRateRenderer.getHeaderBottom(width, height) + headerClearance;
        if (top < headerLimit) {
            top = (headerLimit < digitTop) ? headerLimit : digitTop;
        }
        // Start under the gauge when that only takes some of the pad: no notch at the gauge ends.
        if (top < splitY && splitY <= digitTop) {
            top = splitY;
        }
        var bottom = scoreBaseline + pad;
        if (bottom > bottomLimit) {
            bottom = bottomLimit;
        }
        if (bottom <= scoreBaseline) {
            bottom = scoreBaseline + 1;
        }

        // Round screens: above splitY the panels stay inside the gauge ring, below it they reach the screen
        // edge. Rectangular screens (Venu Sq 2) have the gauge ends inside the screen, next to the panels'
        // outer top corners: when a panel reaches that high, it is the part inside the gauge ring plus the
        // corner below the line that extends each gauge end outwards (endDegrees), down to the screen edge.
        var innerRadius = heartRateRenderer.getGaugeInnerRadius(width, height) - headerClearance;
        var outerRadius = null;
        var leftEndDegrees = null;
        var rightEndDegrees = null;
        if (UrbanFootballLayout.isRoundScreen()) {
            outerRadius = width / 2;
        } else if (top < splitY) {
            splitY = bottom;
            leftEndDegrees = heartRateRenderer.getGaugeEndDegrees(true);
            rightEndDegrees = heartRateRenderer.getGaugeEndDegrees(false);
        }
        var edge = UrbanFootballLayout.scaleX(EDGE_WIDTH, width, height);

        var innerX = (iconWidth / 2) + UrbanFootballLayout.scaleX(ICON_CLEARANCE, width, height);
        var centerX = width / 2;
        if (leftColor != TEAM_COLOR_NONE) {
            drawPanel(dc, palette, leftColor, leftFilled, true, 0, centerX - innerX, top, bottom, splitY, innerRadius, outerRadius, leftEndDegrees, headerClearance, edge);
        }
        if (rightColor != TEAM_COLOR_NONE) {
            drawPanel(dc, palette, rightColor, rightFilled, false, centerX + innerX, width, top, bottom, splitY, innerRadius, outerRadius, rightEndDegrees, headerClearance, edge);
        }
        return bottom > bottomLimit;
    }

    function drawPanel(dc, palette, colorId, filled, isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, edge) as Void {
        var fill = filled ? palette.getTeamFill(colorId) : palette.background;
        if (filled && !palette.isTeamPanelOutlined(colorId)) {
            fillShape(dc, fill, isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, 0);
            return;
        }

        fillShape(dc, palette.getTeamEdge(colorId), isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, 0);
        var inset = edge;
        if (!filled && palette.isTeamPanelOutlined(colorId)) {
            // The edge is gray for colors close to the background: keep a band of the team color inside it.
            fillShape(dc, palette.getTeamFill(colorId), isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, inset);
            inset += edge;
        }
        fillShape(dc, fill, isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, inset);
    }

    // Fills the panel shape shrunk by inset on every side (0 for the full shape): the rectangle cut by
    // the inner circle of the gauge above splitY; below it the full shape runs to the bounding box, and an
    // inset shape follows the round screen edge (outerRadius; null on rectangular screens). When endDegrees
    // is set (rectangular screens), plus the corner below the line that extends the gauge end outwards.
    function fillShape(dc, color, isLeft, left, right, top, bottom, splitY, innerRadius, outerRadius, endDegrees, clearance, inset) as Void {
        left += inset;
        right -= inset;
        top += inset;
        bottom -= inset;
        if (right <= left || bottom <= top) {
            return;
        }

        splitY += inset;
        innerRadius -= inset;
        if (outerRadius != null) {
            outerRadius -= inset;
        }
        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);

        if (endDegrees != null) {
            // The line runs parallel to the gauge end's radius, (clearance + inset) below it.
            var endRadians = endDegrees * Math.PI / 180;
            var startRadians = endRadians - ((clearance + inset).toFloat() / innerRadius);
            var side = isLeft ? -1 : 1;
            var pointX = centerX + (side * innerRadius * Math.cos(startRadians));
            var pointY = centerY - (innerRadius * Math.sin(startRadians));
            var far = dc.getWidth();
            dc.setClip(left, top, right - left, bottom - top);
            dc.fillPolygon([
                [pointX.toNumber(), pointY.toNumber()],
                [(pointX + (side * far * Math.cos(endRadians))).toNumber(), (pointY - (far * Math.sin(endRadians))).toNumber()],
                [(pointX + (side * far)).toNumber(), (pointY + far).toNumber()],
                [pointX.toNumber(), (pointY + far).toNumber()]
            ]);
            dc.clearClip();
        }

        if (top < splitY) {
            var partBottom = (splitY < bottom) ? splitY : bottom;
            dc.setClip(left, top, right - left, partBottom - top);
            dc.fillCircle(centerX, centerY, innerRadius);
            dc.clearClip();
        }
        if (bottom > splitY) {
            var partTop = (splitY > top) ? splitY : top;
            // The full shape runs to the bounding box and lets the round glass cut it: the visible edge of a
            // real screen lies slightly outside the computed circle, which left a thin background line there.
            // Inset shapes (the inside of an edge) keep following the circle, so edges stay closed along the rim.
            if (outerRadius == null || inset == 0) {
                dc.fillRectangle(left, partTop, right - left, bottom - partTop);
            } else {
                dc.setClip(left, partTop, right - left, bottom - partTop);
                dc.fillCircle(centerX, centerY, outerRadius);
                dc.clearClip();
            }
        }
    }
}
