using Toybox.Graphics;
using Toybox.Math;

class UrbanFootballClockRenderer {

    const CLOCK_FONT = Graphics.FONT_XTINY;

    function initialize() {
    }

    function formatTime(hour, minute, is24Hour) {
        if (is24Hour) {
            return hour.format("%02d") + ":" + minute.format("%02d");
        }

        var displayHour = hour % 12;
        if (displayHour == 0) {
            displayHour = 12;
        }
        var suffix = hour < 12 ? " AM" : " PM";
        return displayHour.toString() + ":" + minute.format("%02d") + suffix;
    }

    function formatClockTime(clockTime, is24Hour) {
        return formatTime(clockTime.hour, clockTime.min, is24Hour);
    }

    function getTop(dc, height) {
        // Leave room for the curved edge of round displays.
        var bottomMargin = height * 4 / 100;
        if (bottomMargin < 10) {
            bottomMargin = 10;
        }
        return height - dc.getFontHeight(CLOCK_FONT) - bottomMargin;
    }

    // Raises the default position when needed so the text's bottom corners stay inside
    // a circle centred on the screen (the pause ring cuts the bottom edge of rectangular screens).
    function getTopInsideCircle(dc, height, radius, text) {
        var top = getTop(dc, height);
        var halfWidth = dc.getTextWidthInPixels(text, CLOCK_FONT) / 2;
        if (halfWidth >= radius) {
            return top;
        }

        var maxBaselineOffset = Math.sqrt((radius * radius) - (halfWidth * halfWidth)).toNumber();
        var maxTop = (height / 2) + maxBaselineOffset - Graphics.getFontAscent(CLOCK_FONT);
        if (maxTop < top) {
            top = maxTop;
        }
        return top;
    }

    function drawFooter(dc, width, top, text, color) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(width / 2, top, CLOCK_FONT, text, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
