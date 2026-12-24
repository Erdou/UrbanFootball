// Same buttons and taps as the goalie timer question; only the outcome differs.
class UrbanFootballAddedTimeDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    // The answer is remembered for the next sessions (setMatchAddedTimeEnabled).
    function confirmSelection() as Void {
        _app.setMatchAddedTimeEnabled(_view.isTimerEnabledSelection());
        _app.openMatchDurationView();
    }

    function handleBackAction() as Void {
        _app.openMatchModeView();
    }
}
