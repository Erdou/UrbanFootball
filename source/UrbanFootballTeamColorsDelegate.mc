using Toybox.WatchUi;

(:colorDisplay)
class UrbanFootballTeamColorsDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function openSelectedSide() as Void {
        _app.openTeamColorPickerView(_view.isLeftSelected());
    }

    function handleBackAction() as Void {
        _app.returnToPauseMenuFromTeamColors();
    }

    function onKey(keyEvent) {
        if (keyEvent.getType() != WatchUi.PRESS_TYPE_ACTION) {
            return false;
        }

        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN) {
            _view.toggleSelection();
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            _consumeNextOnBack = true;
            handleBackAction();
            return true;
        } else if (key == WatchUi.KEY_START || key == WatchUi.KEY_ENTER) {
            openSelectedSide();
            return true;
        }

        return false;
    }

    // Vertical swipes move to the other side on watches without UP/DOWN buttons (ignored when the
    // touchscreen is disabled).
    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        if (direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_DOWN) {
            if (!_app.isTouchscreenDisabled()) {
                _view.toggleSelection();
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

    // A tap on a side opens its color list.
    function onTap(clickEvent) {
        if (_app.isTouchscreenDisabled()) {
            return true;
        }
        var coords = clickEvent.getCoordinates();
        _view.selectFromTap(coords[1]);
        openSelectedSide();
        return true;
    }
}
