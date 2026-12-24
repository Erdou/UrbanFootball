// Same buttons and taps as the goalie duration screen; only the outcome differs.
class UrbanFootballMatchDurationDelegate extends UrbanFootballGoalieDurationDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieDurationDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setMatchDurationMinutes(_view.getMinutes());
        _app.openHalfTimeView();
    }

    function handleBackAction() as Void {
        if (_app.canUseMatchAddedTime()) {
            _app.openMatchAddedTimeView();
        } else {
            _app.openMatchModeView();
        }
    }
}
