using Toybox.WatchUi;

// Total match length in minutes: the goalie duration screen with its own title, longer range and
// coarser steps. 1-minute steps up to 10 minutes, then 5-minute steps up to 120.
class UrbanFootballMatchDurationView extends UrbanFootballGoalieDurationView {

    const MAX_MATCH_MINUTES = 120;
    const FINE_STEP_LIMIT = 10;
    const COARSE_STEP = 5;

    function initialize(defaultMinutes) {
        UrbanFootballGoalieDurationView.initialize(defaultMinutes);
        _title = WatchUi.loadResource(Rez.Strings.matchDurationTitle);
        // The goalie screen caps at 99; a match goes up to 120.
        if (defaultMinutes > MAX_MATCH_MINUTES) {
            _minutes = MAX_MATCH_MINUTES;
        } else if (defaultMinutes >= 1) {
            _minutes = defaultMinutes;
        }
    }

    // A value off the 5-minute grid (from the default length setting) snaps to the next step.
    function incrementMinutes() as Void {
        if (_minutes >= MAX_MATCH_MINUTES) {
            return;
        }

        if (_minutes < FINE_STEP_LIMIT) {
            _minutes += 1;
        } else {
            _minutes = ((_minutes / COARSE_STEP) + 1) * COARSE_STEP;
        }
        if (_minutes > MAX_MATCH_MINUTES) {
            _minutes = MAX_MATCH_MINUTES;
        }
        WatchUi.requestUpdate();
    }

    function decrementMinutes() as Void {
        if (_minutes <= 1) {
            return;
        }

        if (_minutes <= FINE_STEP_LIMIT) {
            _minutes -= 1;
        } else {
            var previous = ((_minutes - 1) / COARSE_STEP) * COARSE_STEP;
            if (previous < FINE_STEP_LIMIT) {
                previous = FINE_STEP_LIMIT;
            }
            _minutes = previous;
        }
        WatchUi.requestUpdate();
    }
}
