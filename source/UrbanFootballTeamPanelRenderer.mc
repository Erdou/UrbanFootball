import Toybox.Lang;
using Toybox.Graphics;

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

        // Above splitY the panels stay inside the gauge ring, below it they reach the round screen edge.
        // Rectangular screens (Venu Sq 2) have the gauge ends inside the screen, next to the panels' outer
        // top corners: when a panel reaches that high, its whole outer edge follows the gauge ring (no step).
        var innerRadius = heartRateRenderer.getGaugeInnerRadius(width, height) - headerClearance;
        var outerRadius = null;
        if (UrbanFootballLayout.isRoundScreen()) {
            outerRadius = width / 2;
        } else if (top < splitY) {
            splitY = bottom;
        }
        var edge = UrbanFootballLayout.scaleX(EDGE_WIDTH, width, height);

        var innerX = (iconWidth / 2) + UrbanFootballLayout.scaleX(ICON_CLEARANCE, width, height);
        var centerX = width / 2;
        if (leftColor != TEAM_COLOR_NONE) {
            drawPanel(dc, palette, leftColor, leftFilled, 0, centerX - innerX, top, bottom, splitY, innerRadius, outerRadius, edge);
        }
        if (rightColor != TEAM_COLOR_NONE) {
            drawPanel(dc, palette, rightColor, rightFilled, centerX + innerX, width, top, bottom, splitY, innerRadius, outerRadius, edge);
        }
        return bottom > bottomLimit;
    }

    function drawPanel(dc, palette, colorId, filled, left, right, top, bottom, splitY, innerRadius, outerRadius, edge) as Void {
        var fill = filled ? palette.getTeamFill(colorId) : palette.background;
        if (filled && !palette.isTeamPanelOutlined(colorId)) {
            fillShape(dc, fill, left, right, top, bottom, splitY, innerRadius, outerRadius);
            return;
        }

        fillShape(dc, palette.getTeamEdge(colorId), left, right, top, bottom, splitY, innerRadius, outerRadius);
        var inset = edge;
        if (!filled && palette.isTeamPanelOutlined(colorId)) {
            // The edge is gray for colors close to the background: keep a band of the team color inside it.
            fillInset(dc, palette.getTeamFill(colorId), left, right, top, bottom, splitY, innerRadius, outerRadius, inset);
            inset += edge;
        }
        fillInset(dc, fill, left, right, top, bottom, splitY, innerRadius, outerRadius, inset);
    }

    // fillShape with the shape shrunk by inset on every side, the step at splitY included.
    function fillInset(dc, color, left, right, top, bottom, splitY, innerRadius, outerRadius, inset) as Void {
        var insetOuterRadius = (outerRadius != null) ? outerRadius - inset : null;
        fillShape(dc, color, left + inset, right - inset, top + inset, bottom - inset, splitY + inset, innerRadius - inset, insetOuterRadius);
    }

    // Fills the rectangle cut by the innerRadius circle above splitY (clear of the heart rate gauge)
    // and by the outerRadius circle below it (the round screen edge; null keeps the rectangle).
    function fillShape(dc, color, left, right, top, bottom, splitY, innerRadius, outerRadius) as Void {
        if (right <= left || bottom <= top) {
            return;
        }

        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);

        if (top < splitY) {
            var partBottom = (splitY < bottom) ? splitY : bottom;
            dc.setClip(left, top, right - left, partBottom - top);
            dc.fillCircle(centerX, centerY, innerRadius);
            dc.clearClip();
        }
        if (bottom > splitY) {
            var partTop = (splitY > top) ? splitY : top;
            if (outerRadius == null) {
                dc.fillRectangle(left, partTop, right - left, bottom - partTop);
            } else {
                dc.setClip(left, partTop, right - left, bottom - partTop);
                dc.fillCircle(centerX, centerY, outerRadius);
                dc.clearClip();
            }
        }
    }
}
