using Toybox.Graphics;
using Toybox.WatchUi;

class UrbanFootballDiscardedView extends WatchUi.View {

    const RING_PEN_WIDTH = 6;
    const CHECK_PEN_WIDTH = 5;
    const TITLE_OFFSET_Y = 16;

    var _title = null;

    function initialize() {
        View.initialize();
        _title = WatchUi.loadResource(Rez.Strings.pauseDiscardedTitle);
    }

    function drawRing(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var minDimension = width;
        if (height < minDimension) {
            minDimension = height;
        }
        var penWidth = UrbanFootballLayout.scaleX(RING_PEN_WIDTH, width, height);
        var ringRadius = (minDimension / 2) - (penWidth / 2);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(penWidth);
        dc.drawCircle(centerX, centerY, ringRadius);
        dc.setPenWidth(1);
    }

    function drawCheck(dc, width, height) as Void {
        var centerX = width / 2;
        var centerY = height / 2;
        var checkX = centerX + UrbanFootballLayout.scaleX(56, width, height);
        var checkY = centerY - UrbanFootballLayout.scaleY(52, height);
        var s2 = UrbanFootballLayout.scaleX(2, width, height);
        var s6 = UrbanFootballLayout.scaleX(6, width, height);
        var s12 = UrbanFootballLayout.scaleX(12, width, height);
        var s14 = UrbanFootballLayout.scaleX(14, width, height);

        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(UrbanFootballLayout.scaleX(CHECK_PEN_WIDTH, width, height));
        dc.drawLine(checkX - s12, checkY + s2, checkX - s2, checkY + s12);
        dc.drawLine(checkX - s2, checkY + s12, checkX + s14, checkY - s6);
        dc.setPenWidth(1);
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawRing(dc, width, height);
        drawCheck(dc, width, height);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var titleY = (height / 2) - UrbanFootballLayout.scaleY(TITLE_OFFSET_Y, height);
        UrbanFootballLayout.drawFittedText(dc, centerX, titleY, Graphics.FONT_MEDIUM, _title, width, height);
    }
}
