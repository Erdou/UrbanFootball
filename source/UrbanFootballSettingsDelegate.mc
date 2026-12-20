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
        } else if (_view.isLayoutSelected()) {
            _app.openMatchLayoutView();
        } else {
            _app.openGoalieSettingsFromPause();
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
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN) {
            _view.moveSelection((key == WatchUi.KEY_UP) ? -1 : 1);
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

    // Vertical swipes move between rows on watches without UP/DOWN buttons, like the color list
    // (swipe up: next row; ignored when the touchscreen is disabled).
    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        if (direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_DOWN) {
            if (!_app.isTouchscreenDisabled()) {
                _view.moveSelection((direction == WatchUi.SWIPE_UP) ? 1 : -1);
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
        _view.selectFromTap(clickEvent.getCoordinates()[1]);
        openSelectedRow();
        return true;
    }
}
