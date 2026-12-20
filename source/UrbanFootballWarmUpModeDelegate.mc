using Toybox.System;
using Toybox.WatchUi;

// Same buttons and taps as the goalie timer question; only the outcome differs.
class UrbanFootballWarmUpModeDelegate extends UrbanFootballGoalieModeDelegate {

    // The onBack of a BACK press that follows its key release comes right after it, or not at all
    // (same window as the match screen's BACK_PRESS_ON_BACK_AFTER_RELEASE_MS).
    const LEFTOVER_BACK_WINDOW_MS = 500;

    // Set when BACK on the pre-start screen opened this question: until then, a BACK that did not go
    // down on this screen is what is left of that press, not a new one.
    var _ignoreLeftoverBackUntil = null;

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    // The pre-start screen acts on the release of its BACK press; on some watches that press's
    // onBack (or BACK key action) only follows, and would reach this screen and go back one more
    // question. It is ignored, unless a new BACK press goes down here first.
    function ignoreBackPressInProgress() as Void {
        _ignoreLeftoverBackUntil = System.getTimer() + LEFTOVER_BACK_WINDOW_MS;
    }

    function isLeftoverBack() {
        if (_ignoreLeftoverBackUntil == null) {
            return false;
        }
        if (System.getTimer() < _ignoreLeftoverBackUntil) {
            return true;
        }
        _ignoreLeftoverBackUntil = null;
        return false;
    }

    function onKeyPressed(keyEvent) {
        if (keyEvent.getKey() == WatchUi.KEY_ESC) {
            // A BACK press that goes down on this screen is this screen's.
            _ignoreLeftoverBackUntil = null;
        }
        return false;
    }

    function confirmSelection() as Void {
        _app.setWarmUpEnabled(_view.isTimerEnabledSelection());
        _app.openMainView();
    }

    function handleBackAction() as Void {
        if (isLeftoverBack()) {
            return;
        }
        _app.handleBackFromWarmUpMode();
    }
}
