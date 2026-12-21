using Toybox.WatchUi;

// Settings → Fouls → Yes: fouls per team and period before the limit alert. The goalie duration
// screen with its own title and range, and the bare number as value.
(:colorDisplay)
class UrbanFootballFoulLimitView extends UrbanFootballGoalieDurationView {

    var _maxLimit = 10;

    function initialize(limit, maxLimit) {
        UrbanFootballGoalieDurationView.initialize(limit);
        _title = WatchUi.loadResource(Rez.Strings.settingFoulLimitTitle);
        _maxLimit = maxLimit;
        if (_minutes > _maxLimit) {
            _minutes = _maxLimit;
        }
    }

    function incrementMinutes() as Void {
        if (_minutes < _maxLimit) {
            _minutes += 1;
            WatchUi.requestUpdate();
        }
    }

    function getDurationText() {
        return _minutes.toString();
    }
}
