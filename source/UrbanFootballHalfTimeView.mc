using Toybox.WatchUi;

// "Half-time" Yes/No question: the goalie timer question's screen with its own title.
class UrbanFootballHalfTimeView extends UrbanFootballGoalieModeView {

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.matchHalfTimeTitle);
    }
}
