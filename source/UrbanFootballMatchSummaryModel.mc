using Toybox.Lang;

// End-of-match summary of the match being played: final score, time played and, with a match
// timer split into periods, the goals of each period.
//
// Pure data, computed once from a snapshot (the activity is paused when the summary is shown, so
// nothing changes under it). No drawing, haptics, session or navigation calls.
//
// Goals per period come from the goal timeline, which mirrors the score: an undone goal is gone,
// Score Adjust removed that side's latest goal. A goal's period is its stamped game time divided
// by the period length (last period at most): a goal entered during the half-time break is stamped
// at the last minute of the first half and counts there, one entered after full time counts in the
// last period, as on the Goals screen.
class UrbanFootballMatchSummaryModel {

    var _kickedOff = false;
    var _leftScore = 0;
    var _rightScore = 0;
    var _playedSeconds = 0;
    var _matchNumber = 1;
    var _periodCount = 0;
    var _periodsReached = 0;
    var _periodLeftGoals as Lang.Array<Lang.Number> = [] as Lang.Array<Lang.Number>;
    var _periodRightGoals as Lang.Array<Lang.Number> = [] as Lang.Array<Lang.Number>;
    var _consistent = true;

    // timeline: UrbanFootballGoalTimelineModel of the match being played.
    // leftScore / rightScore: score on the match screen.
    // periodCount: periods of the match timer, 0 without one (count-up game time).
    // periodSeconds: length of one period (ignored without periods).
    // periodsReached: 1-based index of the period being played or last played, 0 before kick-off.
    // playedMs: time played in the match (half-time breaks excluded), pauses excluded.
    // matchNumber: 1, then one more per finished match of the activity.
    // kickedOff: false while only a warm-up was recorded.
    function initialize(timeline, leftScore, rightScore, periodCount, periodSeconds, periodsReached, playedMs, matchNumber, kickedOff) {
        _kickedOff = kickedOff;
        _leftScore = leftScore;
        _rightScore = rightScore;
        _matchNumber = matchNumber;
        _playedSeconds = (playedMs != null && playedMs > 0) ? playedMs / 1000 : 0;

        if (periodCount != null && periodCount > 1 && periodSeconds != null && periodSeconds > 0) {
            _periodCount = periodCount;
        }
        _periodsReached = periodsReached;
        if (_periodsReached > _periodCount) {
            _periodsReached = _periodCount;
        }
        if (_periodsReached < 0) {
            _periodsReached = 0;
        }

        countGoals(timeline, periodSeconds);
    }

    // Period (0-based) of a goal stamped gameSeconds into the match.
    static function getGoalPeriodIndex(gameSeconds, periodSeconds, periodCount) {
        if (periodCount < 1 || periodSeconds <= 0 || gameSeconds <= 0) {
            return 0;
        }
        var index = gameSeconds / periodSeconds;
        if (index >= periodCount) {
            index = periodCount - 1;
        }
        return index;
    }

    function countGoals(timeline, periodSeconds) as Void {
        _periodLeftGoals = new [_periodCount] as Lang.Array<Lang.Number>;
        _periodRightGoals = new [_periodCount] as Lang.Array<Lang.Number>;
        for (var p = 0; p < _periodCount; p += 1) {
            _periodLeftGoals[p] = 0;
            _periodRightGoals[p] = 0;
        }

        var leftGoals = 0;
        var rightGoals = 0;
        var count = (timeline != null) ? timeline.getCount() : 0;
        for (var i = 0; i < count; i += 1) {
            var isLeft = timeline.isLeftGoal(i);
            if (isLeft) {
                leftGoals += 1;
            } else {
                rightGoals += 1;
            }

            if (_periodCount > 0) {
                var period = UrbanFootballMatchSummaryModel.getGoalPeriodIndex(timeline.getGameSeconds(i), periodSeconds, _periodCount);
                // A goal can only be stamped in a period already reached; anything else means the
                // timeline and the match clock disagree.
                if (period >= _periodsReached) {
                    _consistent = false;
                } else if (isLeft) {
                    _periodLeftGoals[period] += 1;
                } else {
                    _periodRightGoals[period] += 1;
                }
            }
        }

        // The timeline mirrors the score; if it ever does not, the per-period rows are not shown
        // and the score stays the one on the match screen.
        if (leftGoals != _leftScore || rightGoals != _rightScore) {
            _consistent = false;
        }
    }

    // False while only a warm-up was recorded: there is no match to summarize.
    function hasKickedOff() {
        return _kickedOff;
    }

    function getLeftScore() {
        return _leftScore;
    }

    function getRightScore() {
        return _rightScore;
    }

    function getPlayedSeconds() {
        return _playedSeconds;
    }

    function getMatchNumber() {
        return _matchNumber;
    }

    // True once a new match was started in this activity: the summary then names its match.
    function hasSeveralMatches() {
        return _matchNumber > 1;
    }

    // Whether the goals per period match the score; false hides the period rows.
    function isConsistent() {
        return _consistent;
    }

    // Number of period rows to show: the periods reached so far (only the first one during the
    // half-time break), none without a match timer split into periods, before kick-off, or when
    // the timeline does not match the score.
    function getPeriodRowCount() {
        if (!_kickedOff || !_consistent) {
            return 0;
        }
        return _periodsReached;
    }

    // Goals scored in period index (0-based) by the left / right side.
    function getPeriodLeftGoals(index) {
        return _periodLeftGoals[index];
    }

    function getPeriodRightGoals(index) {
        return _periodRightGoals[index];
    }
}
