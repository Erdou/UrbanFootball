using Toybox.WatchUi;

// Total match length in minutes: the goalie duration screen with its own title.
class UrbanFootballMatchDurationView extends UrbanFootballGoalieDurationView {

    function initialize(defaultMinutes) {
        UrbanFootballGoalieDurationView.initialize(defaultMinutes);
        _title = WatchUi.loadResource(Rez.Strings.matchDurationTitle);
    }
}
