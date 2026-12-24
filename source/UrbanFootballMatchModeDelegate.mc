// Same buttons and taps as the goalie timer question; only the outcome differs.
class UrbanFootballMatchModeDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        if (_view.isTimerEnabledSelection()) {
            _app.setMatchTimerEnabled(true);
            if (_app.canUseMatchAddedTime()) {
                _app.openMatchAddedTimeView();
            } else {
                _app.openMatchDurationView();
            }
        } else {
            _app.setMatchTimerEnabled(false);
            _app.openGoalieModeView(false);
        }
    }

    function handleBackAction() as Void {
        _app.openEnvironmentView();
    }
}
