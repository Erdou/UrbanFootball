using Toybox.WatchUi;

// Goal limit ("first to N goals"): the goalie duration screen with its own title, values No and 1 to
// 20 goals by steps of 1. Opened from the Settings menu of the pause menu; the value is shown alone
// (no unit), so no plural form is needed in any language. Color watches only: monochrome watches have
// no Settings menu (their Settings row opens the goalie timer) and set the limit in Garmin Connect.
(:colorDisplay)
class UrbanFootballGoalLimitView extends UrbanFootballGoalieDurationView {

    var _offText = null;

    function initialize(goals) {
        UrbanFootballGoalieDurationView.initialize(1);
        _title = WatchUi.loadResource(Rez.Strings.goalLimitTitle);
        _offText = WatchUi.loadResource(Rez.Strings.goalieModeNo);
        // The goalie screen starts at 1 minute at least; the goal limit starts at No (0).
        _minutes = 0;
        if (goals != null && goals > 0) {
            _minutes = (goals > UrbanFootballGoalLimit.MAX_GOALS) ? UrbanFootballGoalLimit.MAX_GOALS : goals;
        }
    }

    function getGoals() {
        return _minutes;
    }

    function incrementMinutes() as Void {
        if (_minutes < UrbanFootballGoalLimit.MAX_GOALS) {
            _minutes += 1;
            WatchUi.requestUpdate();
        }
    }

    // Below 1 goal: No (limit off).
    function decrementMinutes() as Void {
        if (_minutes > 0) {
            _minutes -= 1;
            WatchUi.requestUpdate();
        }
    }

    function getDurationText() {
        if (_minutes <= 0) {
            return _offText;
        }
        return _minutes.toString();
    }
}
