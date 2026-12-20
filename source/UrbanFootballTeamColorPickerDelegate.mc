using Toybox.WatchUi;

(:colorDisplay)
class UrbanFootballTeamColorPickerDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function confirmColor(colorId) as Void {
        _app.chooseTeamColor(_view.isLeftSide(), colorId);
    }

    // BACK keeps the team's color as it was.
    function handleBackAction() as Void {
        _app.returnToTeamColorsFromPicker(_view.isLeftSide());
    }

    function onKey(keyEvent) {
        if (keyEvent.getType() != WatchUi.PRESS_TYPE_ACTION) {
            return false;
        }

        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) {
            _view.moveFocus(-1);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            _view.moveFocus(1);
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            _consumeNextOnBack = true;
            handleBackAction();
            return true;
        } else if (key == WatchUi.KEY_START || key == WatchUi.KEY_ENTER) {
            confirmColor(_view.getFocusColor());
            return true;
        }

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

    // Vertical swipes move through the list (ignored when the touchscreen is disabled).
    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        if (direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_DOWN) {
            if (!_app.isTouchscreenDisabled()) {
                _view.moveFocus(direction == WatchUi.SWIPE_UP ? 1 : -1);
            }
            return true;
        }

        // Swipe right keeps the standard back behaviour.
        return false;
    }

    // A tap on any color shown picks it.
    function onTap(clickEvent) {
        if (_app.isTouchscreenDisabled()) {
            return true;
        }
        var colorId = _view.getColorAt(clickEvent.getCoordinates()[1]);
        if (colorId != null) {
            confirmColor(colorId);
        }
        return true;
    }
}
