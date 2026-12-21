using Toybox.WatchUi;

// Scrollable list of the activity's matches, opened from the pause menu. START (or the "+" icon)
// leads to the "New match?" confirmation. The data comes from the match history model; drawing is
// delegated to the match list renderer.
class UrbanFootballMatchListView extends WatchUi.View {

    var _history;
    var _currentLeft;
    var _currentRight;
    var _canStartNewMatch;
    // Winner stays: the model (teams, queue, wins), or null without the mode.
    var _winnerStays;
    var _winsTitle = null;
    var _renderer;
    var _title = null;
    var _firstRow = 0;
    var _visibleRows = 1;

    // currentLeft / currentRight: score of the match being played (the activity is paused while
    // the list is open, so it cannot change). canStartNewMatch: false before kick-off.
    // winnerStays: the winner-stays model while the mode is on, otherwise null.
    function initialize(history, currentLeft, currentRight, canStartNewMatch, winnerStays) {
        View.initialize();
        _history = history;
        _currentLeft = currentLeft;
        _currentRight = currentRight;
        _canStartNewMatch = canStartNewMatch;
        _winnerStays = winnerStays;
        if (winnerStays != null) {
            _winsTitle = WatchUi.loadResource(Rez.Strings.winnerStaysWinsTitle).toUpper();
        }
        _renderer = new UrbanFootballMatchListRenderer();
        _title = WatchUi.loadResource(Rez.Strings.matchListTitle).toUpper();
    }

    function canStartNewMatch() {
        return _canStartNewMatch;
    }

    function isTapOnNewMatchAction(x, y, width, height) {
        return _canStartNewMatch && _renderer.isTapOnNewMatchAction(x, y, width, height);
    }

    // Scrolls by one page (direction 1 = older matches, -1 = back towards the match being played),
    // keeping the last row of the previous page on screen for context.
    function scrollPages(direction) as Void {
        var step = _visibleRows - 1;
        if (step < 1) {
            step = 1;
        }

        var target = _renderer.clampFirstRow(_firstRow + (direction * step), _renderer.getTotalRows(_history, _winnerStays), _visibleRows);
        if (target != _firstRow) {
            _firstRow = target;
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc) {
        var visibleRows = _renderer.drawScreen(
            dc,
            dc.getWidth(),
            dc.getHeight(),
            _title,
            _history,
            _currentLeft,
            _currentRight,
            _firstRow,
            _canStartNewMatch,
            _winnerStays,
            _winsTitle
        );
        if (visibleRows > 0) {
            _visibleRows = visibleRows;
        }
        _firstRow = _renderer.clampFirstRow(_firstRow, _renderer.getTotalRows(_history, _winnerStays), _visibleRows);
    }
}
