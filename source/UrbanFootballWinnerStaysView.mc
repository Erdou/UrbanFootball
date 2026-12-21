using Toybox.WatchUi;

// Winner stays: the goalie duration screen with its own title, values No, then 3 to 6 teams. Opened from
// the Settings menu of the pause menu; the number is shown alone (no unit), so no plural form is needed
// in any language. Color watches only: monochrome builds leave the mode out.
(:colorDisplay)
class UrbanFootballWinnerStaysView extends UrbanFootballGoalieDurationView {

    var _offText = null;

    function initialize(teams) {
        UrbanFootballGoalieDurationView.initialize(1);
        _title = WatchUi.loadResource(Rez.Strings.winnerStaysTitle);
        _offText = WatchUi.loadResource(Rez.Strings.goalieModeNo);
        // The goalie screen starts at 1 minute at least; winner stays starts at No (0).
        _minutes = 0;
        if (teams != null && teams >= UrbanFootballWinnerStays.MIN_TEAMS) {
            _minutes = (teams > UrbanFootballWinnerStays.MAX_TEAMS) ? UrbanFootballWinnerStays.MAX_TEAMS : teams;
        }
    }

    function getTeams() {
        return _minutes;
    }

    // Above No: 3 teams, then one more up to 6.
    function incrementMinutes() as Void {
        if (_minutes < UrbanFootballWinnerStays.MAX_TEAMS) {
            _minutes = (_minutes < UrbanFootballWinnerStays.MIN_TEAMS) ? UrbanFootballWinnerStays.MIN_TEAMS : _minutes + 1;
            WatchUi.requestUpdate();
        }
    }

    // Below 3 teams: No (mode off).
    function decrementMinutes() as Void {
        if (_minutes > 0) {
            _minutes = (_minutes <= UrbanFootballWinnerStays.MIN_TEAMS) ? 0 : _minutes - 1;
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
