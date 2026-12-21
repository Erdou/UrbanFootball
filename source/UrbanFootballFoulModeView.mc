using Toybox.WatchUi;

// Settings → Fouls: the foul counter's Yes / No question, the goalie timer question's screen with its
// own title (the title of the Garmin Connect setting).
(:colorDisplay)
class UrbanFootballFoulModeView extends UrbanFootballGoalieModeView {

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.settingEnableFoulsTitle);
    }
}
