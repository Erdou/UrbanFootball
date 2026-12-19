using Toybox.System;
using Toybox.WatchUi;

class UrbanFootballMatchListDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function handleBackAction() as Void {
        _app.returnToPauseMenuFromMatchList();
    }

    // START asks for confirmation first: it never starts a match on its own.
    function openNewMatchConfirmation() as Void {
        if (_view.canStartNewMatch()) {
            _app.openNewMatchConfirmView();
        }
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
            openNewMatchConfirmation();
            return true;
        }

        return false;
    }

    // Vertical swipes on touch watches scroll the list (ignored when the touchscreen is disabled).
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
        var coords = clickEvent.getCoordinates();
        var width = System.getDeviceSettings().screenWidth;
        var height = System.getDeviceSettings().screenHeight;
        if (_view.isTapOnNewMatchAction(coords[0], coords[1], width, height)) {
            openNewMatchConfirmation();
        }
        return true;
    }
}
