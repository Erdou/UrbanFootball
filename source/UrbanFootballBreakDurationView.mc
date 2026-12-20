using Toybox.WatchUi;

// Half-time break length in minutes: the goalie duration screen with its own title, up to 30 minutes.
class UrbanFootballBreakDurationView extends UrbanFootballGoalieDurationView {

    const MAX_BREAK_MINUTES = 30;

    function initialize(defaultMinutes) {
        UrbanFootballGoalieDurationView.initialize(defaultMinutes);
        _title = WatchUi.loadResource(Rez.Strings.matchBreakDurationTitle);
        if (_minutes > MAX_BREAK_MINUTES) {
            _minutes = MAX_BREAK_MINUTES;
        }
    }

    function incrementMinutes() as Void {
        if (_minutes < MAX_BREAK_MINUTES) {
            _minutes += 1;
            WatchUi.requestUpdate();
        }
    }
}
