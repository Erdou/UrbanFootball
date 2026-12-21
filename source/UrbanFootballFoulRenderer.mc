import Toybox.Lang;
using Toybox.Graphics;

// Accumulated fouls of one team as "foul lamps", like a futsal scoreboard: one pip per foul up to
// the limit, in a column in the free space beside the team's score (between the score and the ball
// on the match screen, outside the score on the always-on screen). Stateless.
//
// - Below the limit: a filled pip per foul, an outlined pip for each foul left before the limit.
//   Pips fill from the bottom, the column next to the score first.
// - At the limit: every pip in the alert color (filled squares on monochrome screens, which
//   cannot show red).
// - Past the limit: the number of fouls in the alert color instead of the pips.
// - Undo window: the latest foul (pip or number) in the undo color. Monochrome screens show no mark.
// When the space cannot hold pips of MIN_PIP_DIAMETER, the number is written instead. An indicator
// that would fall under a hidden area (the round subscreen of Instinct watches) moves down below it.
class UrbanFootballFoulRenderer {

    // Sizes in the 260 px reference layout, scaled through UrbanFootballLayout.
    const PIP_DIAMETER = 8;
    const PIP_SPACING = 2;
    const SIDE_MARGIN = 2;
    const MIN_PIP_DIAMETER = 4;
    // A limit above 5 takes two columns; a short band may use them for a lower limit too.
    const MAX_COLUMNS = 2;
    const COUNT_FONT = Graphics.FONT_XTINY;

    // Indexes of the colors array given to drawIndicator().
    const COLOR_FOUL = 0;
    const COLOR_FREE = 1;
    const COLOR_LIMIT = 2;
    const COLOR_UNDO = 3;
    // Background-colored outline drawn around alert and undo marks over a team color panel, or null.
    const COLOR_HALO = 4;

    function initialize() {
    }

    // Monochrome builds (see monkey.jungle) have no red and no gray: the limit changes the pips'
    // shape instead, and the undo window has no mark.
    (:colorDisplay)
    function isMonochrome() {
        return false;
    }

    (:monochromeDisplay)
    function isMonochrome() {
        return true;
    }

    // Space kept between an indicator and what is next to it, unless the caller has less room.
    function getSideMargin(width, height) {
        return UrbanFootballLayout.scaleX(SIDE_MARGIN, width, height);
    }

    // Narrowest room an indicator should get: a count digit, or one full-size pip.
    function getIndicatorMinWidth(dc, width, height) {
        var digitWidth = dc.getTextWidthInPixels("8", COUNT_FONT);
        var pipWidth = UrbanFootballLayout.scaleX(PIP_DIAMETER, width, height);
        return (digitWidth > pipWidth) ? digitWidth : pipWidth;
    }

    // Width wanted for a two-column indicator: used where the space is free to choose (always-on screen).
    function getPreferredWidth(width, height) {
        return (MAX_COLUMNS * UrbanFootballLayout.scaleX(PIP_DIAMETER, width, height))
            + UrbanFootballLayout.scaleX(PIP_SPACING, width, height)
            + (2 * UrbanFootballLayout.scaleX(SIDE_MARGIN, width, height));
    }

    // [columns, rows, pip diameter] fitting limit pips in the area, largest pips first; one column
    // when two do not give larger pips. Null when no arrangement holds pips of MIN_PIP_DIAMETER.
    function getPipLayout(limit, areaWidth, areaHeight, maxDiameter, spacing, minDiameter) as Array<Number> or Null {
        var best = null;
        var bestDiameter = minDiameter - 1;
        for (var columns = 1; columns <= MAX_COLUMNS; columns += 1) {
            var rows = (limit + columns - 1) / columns;
            var byWidth = (areaWidth - ((columns - 1) * spacing)) / columns;
            var byHeight = (areaHeight - ((rows - 1) * spacing)) / rows;
            var diameter = (byWidth < byHeight) ? byWidth : byHeight;
            if (diameter > maxDiameter) {
                diameter = maxDiameter;
            }
            if (diameter > bestDiameter) {
                bestDiameter = diameter;
                best = [columns, rows, diameter];
            }
        }
        return best;
    }

    // areaStart / areaEnd: horizontal space for the indicator, kept margin away from both ends;
    // scoreBeforeArea: the score is left of that space. bandTop / bandBottom: the rows of the score
    // digits, which the indicator is centred on. hiddenBox: null, or [x, y, width, height] of a screen
    // area the indicator must not cover (subscreen).
    function drawIndicator(
        dc,
        width,
        height,
        areaStart,
        areaEnd,
        margin,
        scoreBeforeArea,
        bandTop,
        bandBottom,
        count,
        limit,
        undoLatest,
        colors as Array,
        hiddenBox as Array<Number> or Null
    ) as Void {
        if (limit <= 0) {
            return;
        }

        var spacing = UrbanFootballLayout.scaleX(PIP_SPACING, width, height);
        var left = areaStart + margin;
        var right = areaEnd - margin;
        var centerX = (left + right) / 2;
        var centerY = (bandTop + bandBottom) / 2;
        var monochrome = isMonochrome();
        var showUndo = undoLatest && !monochrome && count > 0;

        var layout = null;
        if (count <= limit) {
            layout = getPipLayout(
                limit,
                right - left,
                bandBottom - bandTop,
                UrbanFootballLayout.scaleX(PIP_DIAMETER, width, height),
                spacing,
                MIN_PIP_DIAMETER
            );
        }

        if (layout == null) {
            // Past the limit, or no room for pips: the number of fouls.
            var textColor = colors[COLOR_FOUL];
            if (count >= limit) {
                textColor = colors[COLOR_LIMIT];
            }
            if (showUndo) {
                textColor = colors[COLOR_UNDO];
            }
            var halo = (count >= limit || showUndo) ? colors[COLOR_HALO] : null;
            var text = count.toString();
            var textHeight = dc.getFontHeight(COUNT_FONT);
            var textWidth = dc.getTextWidthInPixels(text, COUNT_FONT);
            var textTop = getVisibleTop(centerX - (textWidth / 2), centerY - (textHeight / 2), textWidth, textHeight, spacing, hiddenBox);
            drawCount(dc, centerX, textTop, text, textColor, halo);
            return;
        }

        var pips = layout as Array<Number>;
        var columns = pips[0];
        var rows = pips[1];
        var diameter = pips[2];
        if (diameter % 2 == 0 && diameter > MIN_PIP_DIAMETER) {
            // An odd diameter puts each pip on a pixel centre: discs and rings come out the same size.
            diameter -= 1;
        }
        var blockWidth = (columns * diameter) + ((columns - 1) * spacing);
        var blockHeight = (rows * diameter) + ((rows - 1) * spacing);
        var blockLeft = centerX - (blockWidth / 2);
        var blockTop = getVisibleTop(blockLeft, centerY - (blockHeight / 2), blockWidth, blockHeight, spacing, hiddenBox);
        var atLimit = (count >= limit);

        for (var i = 0; i < limit; i += 1) {
            var column = i / rows;
            var row = i % rows;
            // The first column is the one next to the score.
            var columnSlot = scoreBeforeArea ? column : (columns - 1 - column);
            var x = blockLeft + (columnSlot * (diameter + spacing));
            var y = blockTop + ((rows - 1 - row) * (diameter + spacing));
            var isFoul = i < count;
            var isUndo = showUndo && (i == count - 1);

            if (isUndo) {
                drawPip(dc, x, y, diameter, colors[COLOR_UNDO], colors[COLOR_HALO], true, false);
            } else if (atLimit) {
                if (monochrome) {
                    drawPip(dc, x, y, diameter, colors[COLOR_FOUL], null, true, true);
                } else {
                    drawPip(dc, x, y, diameter, colors[COLOR_LIMIT], colors[COLOR_HALO], true, false);
                }
            } else if (isFoul) {
                drawPip(dc, x, y, diameter, colors[COLOR_FOUL], null, true, false);
            } else {
                drawPip(dc, x, y, diameter, colors[COLOR_FREE], null, false, false);
            }
        }
    }

    // Top of a left x top, width x height block moved just below hiddenBox when it would overlap it.
    function getVisibleTop(left, top, width, height, spacing, hiddenBox as Array<Number> or Null) {
        if (hiddenBox == null) {
            return top;
        }
        var boxBottom = hiddenBox[1] + hiddenBox[3];
        var overlaps = (left < hiddenBox[0] + hiddenBox[2]) && (left + width > hiddenBox[0])
            && (top < boxBottom) && (top + height > hiddenBox[1]);
        return overlaps ? (boxBottom + spacing) : top;
    }

    // One pip in the diameter x diameter square at (x, y): a round lamp (filled or outlined), or a
    // square. Rounded rectangles rather than circles: at 5-9 px, fillCircle comes out as a square
    // with a 1 px spur on MIP screens, and a rounded rectangle matches its outlined twin exactly.
    function drawPip(dc, x, y, diameter, color, halo, filled, square) as Void {
        var corner = diameter / 3;
        if (halo != null) {
            dc.setColor(halo, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x - 1, y - 1, diameter + 2, diameter + 2, corner + 1);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (square) {
            dc.fillRectangle(x, y, diameter, diameter);
        } else if (filled) {
            dc.fillRoundedRectangle(x, y, diameter, diameter, corner);
        } else {
            dc.setPenWidth(1);
            dc.drawRoundedRectangle(x, y, diameter, diameter, corner);
        }
    }

    function drawCount(dc, centerX, y, text, color, halo) as Void {
        if (halo != null) {
            dc.setColor(halo, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX - 1, y, COUNT_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX + 1, y, COUNT_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, y - 1, COUNT_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, y + 1, COUNT_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, y, COUNT_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
