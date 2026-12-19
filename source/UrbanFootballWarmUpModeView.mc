using Toybox.Graphics;
using Toybox.WatchUi;

// "Warm-up?" Yes/No question, last of the setup questions: the goalie timer question's screen with its own title.
class UrbanFootballWarmUpModeView extends UrbanFootballGoalieModeView {

    // Keeps the title off the round edge with a little room to spare.
    const TITLE_EDGE_MARGIN = 4;

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.warmUpModeTitle);
    }

    // Unlike the goalie titles, this one also steps down a font size on fixed-layout screens
    // (fenix 7 Pro), where several translations of "Warm-up?" would otherwise touch the round edge.
    // Same fitting rule as UrbanFootballLayout.drawFittedTextWithin.
    function drawTitle(dc, centerX, titleY, width, height) as Void {
        var font = Graphics.FONT_MEDIUM;
        var slotHeight = dc.getFontHeight(font);
        var maxWidth = 2 * UrbanFootballLayout.getVisibleHalfWidth(width, height, titleY + (slotHeight / 4));
        var bottomWidth = 2 * UrbanFootballLayout.getVisibleHalfWidth(width, height, titleY + slotHeight - (slotHeight / 8));
        if (bottomWidth < maxWidth) {
            maxWidth = bottomWidth;
        }
        maxWidth -= 2 * TITLE_EDGE_MARGIN;

        while (font != Graphics.FONT_XTINY && dc.getTextWidthInPixels(_title, font) > maxWidth) {
            font = UrbanFootballLayout.getSmallerFont(font);
        }
        var drawY = titleY + ((slotHeight - dc.getFontHeight(font)) / 2);
        dc.drawText(centerX, drawY, font, _title, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
