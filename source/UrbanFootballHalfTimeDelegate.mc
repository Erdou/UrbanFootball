// Same buttons and taps as the goalie timer question; only the outcome differs.
class UrbanFootballHalfTimeDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        if (_view.isTimerEnabledSelection()) {
            _app.setMatchHalfTimeEnabled(true);
            _app.openBreakDurationView();
        } else {
            _app.setMatchHalfTimeEnabled(false);
            _app.openGoalieModeView(false);
        }
    }

    function handleBackAction() as Void {
        _app.openMatchDurationView();
    }
}
