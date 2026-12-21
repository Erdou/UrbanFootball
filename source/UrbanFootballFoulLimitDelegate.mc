// Same buttons and taps as the goalie duration screen; only the outcome differs.
(:colorDisplay)
class UrbanFootballFoulLimitDelegate extends UrbanFootballGoalieDurationDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieDurationDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setFoulCounterFromWatch(true, _view.getMinutes());
    }

    // Back to the Yes / No question, Yes selected; nothing is stored.
    function handleBackAction() as Void {
        _app.openFoulModeView(true);
    }
}
