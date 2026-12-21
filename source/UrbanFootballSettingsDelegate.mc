using Toybox.WatchUi;

(:colorDisplay)
class UrbanFootballSettingsDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function openSelectedRow() as Void {
        if (_view.isColorsSelected()) {
            _app.openTeamColorsView();
        } else if (_view.isGoalieSelected()) {
            _app.openGoalieSettingsFromPause();
        } else if (_view.isLayoutSelected()) {
            _app.openMatchLayoutView();
        } else if (_view.isGoalLimitSelected()) {
            _app.openGoalLimitView();
        } else if (_view.isWinnerStaysSelected()) {
            _app.openWinnerStaysView();
        } else {
            _app.openFoulModeView(false);
        }
    }

    function handleBackAction() as Void {
        _app.returnToPauseMenuFromSettings();
    }

    function onKey(keyEvent) {
        if (keyEvent.getType() != WatchUi.PRESS_TYPE_ACTION) {
            return false;
        }

        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) {
            _view.moveSelection(-1);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            _view.moveSelection(1);
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            _consumeNextOnBack = true;
            handleBackAction();
            return true;
        } else if (key == WatchUi.KEY_START || key == WatchUi.KEY_ENTER) {
            openSelectedRow();
            return true;
        }

        return false;
    }

    // Vertical swipes move between rows on watches without UP/DOWN buttons (ignored when the
    // touchscreen is disabled): swipe up for the next row, swipe down for the previous one.
    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        if (direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_DOWN) {
            if (!_app.isTouchscreenDisabled()) {
                _view.moveSelection(direction == WatchUi.SWIPE_UP ? 1 : -1);
            }
            return true;
        }

        // Swipe right keeps the standard back behaviour.
        return false;
    }

    function onBack() {
        if (_consumeNextOnBack) {
            _consumeNextOnBack = false;
            return true;
        }

        handleBackAction();
        return true;
    }

    function onTap(clickEvent) {
        if (_app.isTouchscreenDisabled()) {
            return true;
        }
        // A tap on the "the list continues" arrow only scrolls to the next row.
        if (_view.selectFromTap(clickEvent.getCoordinates()[1])) {
            openSelectedRow();
        }
        return true;
    }
}
