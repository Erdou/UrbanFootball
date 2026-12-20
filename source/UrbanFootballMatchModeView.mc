using Toybox.WatchUi;

// "Match timer" Yes/No question: the goalie timer question's screen with its own title.
class UrbanFootballMatchModeView extends UrbanFootballGoalieModeView {

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.matchModeTitle);
    }
}
