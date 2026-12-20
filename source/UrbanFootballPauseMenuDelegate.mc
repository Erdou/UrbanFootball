using Toybox.WatchUi;

class UrbanFootballPauseMenuDelegate extends WatchUi.BehaviorDelegate {

    var _app;
    var _view;
    var _consumeNextOnBack = false;

    function initialize(app, view) {
        BehaviorDelegate.initialize();
        _app = app;
        _view = view;
    }

    function confirmSelection() as Void {
        if (_view.isResumeSelection()) {
            _app.resumeFromPauseMenu();
            return;
        }

        if (_view.isSaveSelection()) {
            _app.openSaveConfirmView();
            return;
        }

        if (_view.isDiscardSelection()) {
            _app.openDiscardConfirmView();
            return;
        }

        if (_view.isGoalsSelection()) {
            _app.openGoalTimelineView();
            return;
        }

        if (_view.isMatchesSelection()) {
            _app.openMatchListView();
            return;
        }

        if (_view.isSettingsSelection()) {
            _app.openPauseMenuSettings();
            return;
        }

        // Other actions are intentionally left unimplemented for now.
    }

    function handleBackAction() as Void {
        _app.resumeFromPauseMenu();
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
            confirmSelection();
            return true;
        }

        return false;
    }

    // Touch-only watches have no UP/DOWN buttons: let a swipe scroll the list, but only when some rows
    // are hidden (very tall fonts). Otherwise the input keeps its default handling.
    function onNextPage() {
        if (!_view.hasHiddenItems()) {
            return false;
        }
        _view.moveSelection(1);
        return true;
    }

    function onPreviousPage() {
        if (!_view.hasHiddenItems()) {
            return false;
        }
        _view.moveSelection(-1);
        return true;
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
        var y = coords[1];
        if (_view.selectFromTap(y)) {
            confirmSelection();
        }
        return true;
    }
}
