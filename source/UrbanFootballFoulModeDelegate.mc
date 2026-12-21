// Same buttons and taps as the goalie timer question; only the outcome differs.
(:colorDisplay)
class UrbanFootballFoulModeDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    // Yes goes on to the limit, which stores the choice; No turns the counter off at once.
    function confirmSelection() as Void {
        if (_view.isTimerEnabledSelection()) {
            _app.openFoulLimitView();
        } else {
            _app.setFoulCounterFromWatch(false, null);
        }
    }

    function handleBackAction() as Void {
        _app.returnToSettingsFromFouls();
    }
}
