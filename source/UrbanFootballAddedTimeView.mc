using Toybox.WatchUi;

// "Added time?" Yes/No question, after "Match timer" Yes: the goalie timer question's screen with its own title.
class UrbanFootballAddedTimeView extends UrbanFootballGoalieModeView {

    function initialize(initialEnabled) {
        UrbanFootballGoalieModeView.initialize(initialEnabled, false);
        _title = WatchUi.loadResource(Rez.Strings.addedTimeTitle);
    }
}
