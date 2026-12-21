// Same buttons and taps as the goalie timer question; START stores the chosen layout and BACK leaves
// it unchanged, both returning to the Settings menu on its Layout row.
(:colorDisplay)
class UrbanFootballMatchLayoutDelegate extends UrbanFootballGoalieModeDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieModeDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setMatchLayout(_view.isTimerLayoutSelection() ? MATCH_LAYOUT_TIMER : MATCH_LAYOUT_SCORE);
        _app.returnToSettingsFromMatchLayout();
    }

    function handleBackAction() as Void {
        _app.returnToSettingsFromMatchLayout();
    }
}
