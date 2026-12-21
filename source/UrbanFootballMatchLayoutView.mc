using Toybox.Graphics;
using Toybox.WatchUi;

// Settings → Layout: "Large score" / "Large timer", the goalie timer question's screen with its own
// title and options, opening on the current layout.
(:colorDisplay)
class UrbanFootballMatchLayoutView extends UrbanFootballGoalieModeView {

    function initialize(isTimerLayout) {
        UrbanFootballGoalieModeView.initialize(!isTimerLayout, false);
        _title = WatchUi.loadResource(Rez.Strings.matchLayoutTitle);
        _yesLabel = WatchUi.loadResource(Rez.Strings.settingMatchLayoutScore);
        _noLabel = WatchUi.loadResource(Rez.Strings.settingMatchLayoutTimer);
    }

    function isTimerLayoutSelection() {
        return !isTimerEnabledSelection();
    }

    // Same row as the goalie question, but the option names are longer: the font steps down until the
    // name fits between the selection markers, on every screen size, centred in the row's slot.
    function drawOptionRow(dc, width, height, rowY, rowFont, rowHeight, label, isSelected) as Void {
        if (isSelected) {
            var markerY = rowY - UrbanFootballLayout.scaleY(MARKER_ABOVE_ROW, height);
            var markerHeight = rowHeight + UrbanFootballLayout.scaleY(MARKER_EXTRA_HEIGHT, height);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(
                UrbanFootballLayout.scaleX(MARKER_X, width, height),
                markerY,
                UrbanFootballLayout.scaleX(MARKER_WIDTH, width, height),
                markerHeight
            );
        } else {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        }
        var centerX = width / 2;
        var markerRight = UrbanFootballLayout.scaleX(MARKER_X + MARKER_WIDTH + MARKER_LABEL_GAP, width, height);
        var maxWidth = 2 * (centerX - markerRight);
        var visibleWidth = UrbanFootballLayout.getVisibleLineWidth(width, height, rowY, rowHeight);
        if (visibleWidth < maxWidth) {
            maxWidth = visibleWidth;
        }
        var font = UrbanFootballLayout.fitFontToWidth(dc, label, rowFont, maxWidth);
        dc.drawText(centerX, rowY + ((rowHeight - dc.getFontHeight(font)) / 2), font, label, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
