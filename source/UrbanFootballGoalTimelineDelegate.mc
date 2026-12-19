using Toybox.WatchUi;

class UrbanFootballGoalTimelineDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function handleBackAction() as Void {
        _app.returnToPauseMenuFromGoalTimeline();
    }

    function onKey(keyEvent) {
        if (keyEvent.getType() != WatchUi.PRESS_TYPE_ACTION) {
            return false;
        }

        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) {
            _view.scrollPages(-1);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            _view.scrollPages(1);
            return true;
        } else if (key == WatchUi.KEY_ESC) {
            _consumeNextOnBack = true;
            handleBackAction();
            return true;
        } else if (key == WatchUi.KEY_START || key == WatchUi.KEY_ENTER) {
            // Read-only screen: START closes it like BACK.
            handleBackAction();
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

    function onSwipe(swipeEvent) {
        var direction = swipeEvent.getDirection();
        if (direction == WatchUi.SWIPE_UP || direction == WatchUi.SWIPE_DOWN) {
            if (!_app.isTouchscreenDisabled()) {
                _view.scrollPages(direction == WatchUi.SWIPE_UP ? 1 : -1);
            }
            return true;
        }

        // Swipe right keeps the standard back behaviour.
        return false;
    }

    function onTap(clickEvent) {
        // Nothing to select: scrolling is by swipe or UP/DOWN.
        return true;
    }
}
