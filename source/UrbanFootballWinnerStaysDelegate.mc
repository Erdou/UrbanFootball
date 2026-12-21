// Same buttons and taps as the goalie duration screen: UP/DOWN or + / − change the value, START or a
// tap on the value or the check mark confirms, BACK leaves the number of teams unchanged.
(:colorDisplay)
class UrbanFootballWinnerStaysDelegate extends UrbanFootballGoalieDurationDelegate {

    function initialize(app, view) {
        UrbanFootballGoalieDurationDelegate.initialize(app, view);
    }

    function confirmSelection() as Void {
        _app.setWinnerStaysTeams(_view.getTeams());
        _app.returnFromWinnerStaysView();
    }

    function handleBackAction() as Void {
        _app.returnFromWinnerStaysView();
    }
}
