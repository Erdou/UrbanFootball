using Toybox.WatchUi;

// "Warm-up?" Yes/No question, last of the setup questions: the goalie timer question's screen with its own title.
class UrbanFootballWarmUpModeView extends UrbanFootballGoalieModeView {

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.warmUpModeTitle);
    }
}
