using Toybox.Graphics;
using Toybox.WatchUi;

// Scrollable goal timeline opened from the pause menu. The data comes from the match's
// goal timeline model; drawing is delegated to the goal timeline renderer.
class UrbanFootballGoalTimelineView extends WatchUi.View {

    const TITLE_FONT = Graphics.FONT_XTINY;

    var _timeline;
    var _renderer as UrbanFootballGoalTimelineRenderer;
    var _title = null;
    var _emptyText = null;
    var _firstIndex = 0;
    var _visibleRows = 1;

    function initialize(timeline) {
        View.initialize();
        _timeline = timeline;
        _renderer = new UrbanFootballGoalTimelineRenderer();
        _title = WatchUi.loadResource(Rez.Strings.goalTimelineTitle).toUpper();
        _emptyText = WatchUi.loadResource(Rez.Strings.goalTimelineEmpty);
    }

    // Scrolls by one page (direction 1 = later goals, -1 = earlier goals), keeping the last
    // row of the previous page on screen for context.
    function scrollPages(direction) as Void {
        var step = _visibleRows - 1;
        if (step < 1) {
            step = 1;
        }

        var target = _renderer.clampFirstIndex(_firstIndex + (direction * step), _timeline.getCount(), _visibleRows);
        if (target != _firstIndex) {
            _firstIndex = target;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var titlePosition = _renderer.getTitlePosition(dc, width, height, _title, TITLE_FONT);
        var titleHeight = dc.getFontHeight(TITLE_FONT);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(titlePosition[0], titlePosition[1], TITLE_FONT, _title, Graphics.TEXT_JUSTIFY_CENTER);

        var top = titlePosition[1] + titleHeight + (titleHeight / 4);
        var bottom = height - _renderer.getEdgeMargin(height);

        if (_timeline.getCount() == 0) {
            _renderer.drawEmptyMessage(dc, width, height, top, bottom, _emptyText);
            return;
        }

        var visibleRows = _renderer.drawTimeline(dc, width, height, top, bottom, _timeline, _firstIndex);
        if (visibleRows > 0) {
            _visibleRows = visibleRows;
        }
        _firstIndex = _renderer.clampFirstIndex(_firstIndex, _timeline.getCount(), _visibleRows);
    }
}
