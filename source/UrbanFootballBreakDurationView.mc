using Toybox.WatchUi;

// Half-time break length in minutes: the goalie duration screen with its own title.
class UrbanFootballBreakDurationView extends UrbanFootballGoalieDurationView {

    function initialize(defaultMinutes) {
        UrbanFootballGoalieDurationView.initialize(defaultMinutes);
        _title = WatchUi.loadResource(Rez.Strings.matchBreakDurationTitle);
    }
}
