// Same buttons and taps as the goalie duration screen: UP/DOWN or + / − change the value, START or a
// tap on the value or the check mark confirms, BACK leaves the limit unchanged.
(:colorDisplay)
class UrbanFootballGoalLimitDelegate extends UrbanFootballGoalieDurationDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieDurationDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setGoalLimit(_view.getGoals());
        _app.returnFromGoalLimitView();
    }

    function handleBackAction() as Void {
        _app.returnFromGoalLimitView();
    }
}
