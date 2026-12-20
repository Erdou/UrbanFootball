// Same buttons and taps as the goalie duration screen; only the outcome differs.
class UrbanFootballBreakDurationDelegate extends UrbanFootballGoalieDurationDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieDurationDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setMatchBreakMinutes(_view.getMinutes());
        _app.openGoalieModeView(false);
    }

    function handleBackAction() as Void {
        _app.openHalfTimeView();
    }
}
