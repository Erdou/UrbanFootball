using Toybox.Graphics;
using Toybox.Math;

class UrbanFootballHeartRateRenderer {

    const HR_ZONE_1_MAX_BPM = 109;
    const HR_ZONE_2_MAX_BPM = 129;
    const HR_ZONE_3_MAX_BPM = 149;
    const HR_ZONE_4_MAX_BPM = 169;
    const HR_ZONE_5_MAX_BPM = 200;

    const HR_ZONE_1_START_DEG = 155;
    const HR_ZONE_1_END_DEG = 131;
    const HR_ZONE_2_START_DEG = 129;
    const HR_ZONE_2_END_DEG = 105;
    const HR_ZONE_3_START_DEG = 103;
    const HR_ZONE_3_END_DEG = 79;
    const HR_ZONE_4_START_DEG = 77;
    const HR_ZONE_4_END_DEG = 53;
    const HR_ZONE_5_START_DEG = 51;
    const HR_ZONE_5_END_DEG = 27;

    const HR_HEADER_DIVIDER_Y = 86;
    const HR_TEXT_Y = 30;
    const HR_TEXT_OFFSET_X = 18;
    const HEART_GLYPH_Y = 48;
    const HEART_GLYPH_OFFSET_X = 32;
    const HEART_GLYPH_SIZE = 20;
    const GAUGE_INSET = 12;
    const GAUGE_PEN_WIDTH = 8;
    const CURSOR_PEN_WIDTH = 10;
    const CURSOR_HALF_SPAN_DEG = 1;
    const CURSOR_BORDER_DEG = 1;

    function initialize() {
    }

    // Lowest visible point of the header: the heart glyph or the HR digits, which sit on the baseline.
    function getHeaderBottom(width, height) {
        var textBottom = UrbanFootballLayout.scaleY(HR_TEXT_Y, height) + Graphics.getFontAscent(Graphics.FONT_LARGE);
        var heartBottom = UrbanFootballLayout.scaleY(HEART_GLYPH_Y, height) + (UrbanFootballLayout.scaleX(HEART_GLYPH_SIZE, width, height) / 2);
        if (heartBottom > textBottom) {
            return heartBottom;
        }
        return textBottom;
    }

    // Inner edge of the gauge ring; the cursor is its widest stroke. Used by the team color panels.
    (:colorDisplay)
    function getGaugeInnerRadius(width, height) {
        return (height / 2)
            - UrbanFootballLayout.scaleX(GAUGE_INSET, width, height)
            - (UrbanFootballLayout.scaleX(CURSOR_PEN_WIDTH, width, height) / 2);
    }

    // Angle above the horizontal of the radius that bounds one end of the gauge from below:
    // the outer edge of the cursor at that end of its travel, border included.
    (:colorDisplay)
    function getGaugeEndDegrees(isLeft) {
        var cursorReachDeg = CURSOR_HALF_SPAN_DEG + CURSOR_BORDER_DEG;
        if (isLeft) {
            return 180 - (HR_ZONE_1_START_DEG + cursorReachDeg);
        }
        return HR_ZONE_5_END_DEG - cursorReachDeg;
    }

    // Lowest row the gauge reaches: the inner corner of the cursor at either end of its travel.
    (:colorDisplay)
    function getGaugeBottom(width, height) {
        var lowestDeg = getGaugeEndDegrees(true);
        var rightDeg = getGaugeEndDegrees(false);
        if (rightDeg < lowestDeg) {
            lowestDeg = rightDeg;
        }
        var rise = getGaugeInnerRadius(width, height) * Math.sin(lowestDeg * Math.PI / 180);
        return (height / 2) - rise.toNumber();
    }

    function getHeartRateValue(activityInfo) {
        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            return activityInfo.currentHeartRate;
        }
        return null;
    }

    function getZoneColor(hrValue, palette) {
        if (hrValue == null) {
            return palette.heartRateRestGlyph;
        } else if (hrValue <= HR_ZONE_1_MAX_BPM) {
            return palette.heartRateRestGlyph;
        } else if (hrValue <= HR_ZONE_2_MAX_BPM) {
            return palette.heartRateZone2;
        } else if (hrValue <= HR_ZONE_3_MAX_BPM) {
            return palette.heartRateZone3;
        } else if (hrValue <= HR_ZONE_4_MAX_BPM) {
            return palette.heartRateZone4;
        }
        return palette.heartRateZone5;
    }

    function drawHeader(dc, width, height, hrValue, palette) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var gaugeRadius = (height / 2) - UrbanFootballLayout.scaleX(GAUGE_INSET, width, height);
        var gaugePenWidth = UrbanFootballLayout.scaleX(GAUGE_PEN_WIDTH, width, height);
        var cursorAngle = getCursorAngle(hrValue);
        var heartColor = getZoneColor(hrValue, palette);
        var hrText = "--";
        if (hrValue != null) {
            hrText = hrValue.toString();
        }

        dc.setPenWidth(gaugePenWidth);

        dc.setColor(palette.heartRateZone1, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, HR_ZONE_1_START_DEG, HR_ZONE_1_END_DEG);

        dc.setColor(palette.heartRateZone2, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, HR_ZONE_2_START_DEG, HR_ZONE_2_END_DEG);

        dc.setColor(palette.heartRateZone3, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, HR_ZONE_3_START_DEG, HR_ZONE_3_END_DEG);

        dc.setColor(palette.heartRateZone4, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, HR_ZONE_4_START_DEG, HR_ZONE_4_END_DEG);

        dc.setColor(palette.heartRateZone5, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, HR_ZONE_5_START_DEG, HR_ZONE_5_END_DEG);

        dc.setPenWidth(UrbanFootballLayout.scaleX(CURSOR_PEN_WIDTH, width, height));
        if (palette.heartRateCursorBorder != null) {
            var borderHalfSpan = CURSOR_HALF_SPAN_DEG + CURSOR_BORDER_DEG;
            dc.setColor(palette.heartRateCursorBorder, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, cursorAngle + borderHalfSpan, cursorAngle - borderHalfSpan);
        }
        dc.setColor(palette.primaryText, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, gaugeRadius, Graphics.ARC_CLOCKWISE, cursorAngle + CURSOR_HALF_SPAN_DEG, cursorAngle - CURSOR_HALF_SPAN_DEG);

        dc.setPenWidth(1);
        drawHeartGlyph(
            dc,
            centerX - UrbanFootballLayout.scaleX(HEART_GLYPH_OFFSET_X, width, height),
            UrbanFootballLayout.scaleY(HEART_GLYPH_Y, height),
            UrbanFootballLayout.scaleX(HEART_GLYPH_SIZE, width, height),
            heartColor
        );
        dc.setColor(palette.primaryText, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            centerX + UrbanFootballLayout.scaleX(HR_TEXT_OFFSET_X, width, height),
            UrbanFootballLayout.scaleY(HR_TEXT_Y, height),
            Graphics.FONT_LARGE,
            hrText,
            Graphics.TEXT_JUSTIFY_CENTER
        );

        dc.setPenWidth(1);
    }

    function getCursorAngle(hrValue) {
        if (hrValue == null) {
            return HR_ZONE_1_START_DEG;
        } else if (hrValue <= HR_ZONE_1_MAX_BPM) {
            // Keep the cursor moving smoothly inside each HR zone.
            return interpolateRange(hrValue, 60, HR_ZONE_1_MAX_BPM, HR_ZONE_1_START_DEG, HR_ZONE_1_END_DEG);
        } else if (hrValue <= HR_ZONE_2_MAX_BPM) {
            return interpolateRange(hrValue, 110, HR_ZONE_2_MAX_BPM, HR_ZONE_2_START_DEG, HR_ZONE_2_END_DEG);
        } else if (hrValue <= HR_ZONE_3_MAX_BPM) {
            return interpolateRange(hrValue, 130, HR_ZONE_3_MAX_BPM, HR_ZONE_3_START_DEG, HR_ZONE_3_END_DEG);
        } else if (hrValue <= HR_ZONE_4_MAX_BPM) {
            return interpolateRange(hrValue, 150, HR_ZONE_4_MAX_BPM, HR_ZONE_4_START_DEG, HR_ZONE_4_END_DEG);
        }

        return interpolateRange(hrValue, 170, HR_ZONE_5_MAX_BPM, HR_ZONE_5_START_DEG, HR_ZONE_5_END_DEG);
    }

    function interpolateRange(value, inMin, inMax, outMin, outMax) {
        if (inMax <= inMin) {
            return outMin;
        }

        var clamped = value;
        if (clamped < inMin) {
            clamped = inMin;
        } else if (clamped > inMax) {
            clamped = inMax;
        }

        var ratio = (clamped - inMin) * 1.0 / (inMax - inMin);
        return outMin + ((outMax - outMin) * ratio);
    }

    function drawHeartGlyph(dc, centerX, centerY, size, color) as Void {
        var half = size / 2;
        var quarter = size / 4;
        var topY = centerY - (size / 6);

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX - quarter, topY, quarter);
        dc.fillCircle(centerX + quarter, topY, quarter);
        dc.fillPolygon([
            [centerX - half, topY],
            [centerX + half, topY],
            [centerX, centerY + half]
        ]);
    }
}
