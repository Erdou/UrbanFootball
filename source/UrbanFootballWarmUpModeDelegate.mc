// Same buttons and taps as the goalie timer question; only the outcome differs.
class UrbanFootballWarmUpModeDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setWarmUpEnabled(_view.isTimerEnabledSelection());
        _app.openMainView();
    }

    function handleBackAction() as Void {
        _app.handleBackFromWarmUpMode();
    }
}
