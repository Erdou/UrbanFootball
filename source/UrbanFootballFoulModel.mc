import Toybox.Lang;

// Where a team stands against the foul limit (see UrbanFootballFoulModel.getLimitState).
enum {
    // Under the limit, or no limit set.
    FOUL_LIMIT_BELOW = 0,
    // Exactly at the limit: the foul just counted reached it.
    FOUL_LIMIT_REACHED = 1,
    // Past the limit (in futsal, every foul from here on gives a free kick from 10 m).
    FOUL_LIMIT_OVER = 2
}

// Accumulated team fouls of the match being played, counted per period.
//
// Pure data: no timers, drawing, haptics or input. The activity view owns one instance, tells it
// when a period kicks off, when a FIT lap opens and when the match ends, and maps the sides of the
// screen to teams (getMatchTeamOnSide()). Every count here belongs to a team of the match: 0 is the
// team that kicked off on the left, 1 the other one, so a half-time side switch never moves fouls
// between teams. With winner stays these are still the two teams of the match being played, not the
// rotating team letters.
//
// Interface for the coordinator (the activity view) and for the undo feature:
// - add(team): one more foul for that team in the current period; returns its new period count.
// - getCount(team): fouls of the current period, the number the match screen shows.
// - getLimitState(team, limit): FOUL_LIMIT_BELOW / _REACHED / _OVER for the current period.
// - isLimitAlert(team, limit): true when the team's latest foul must give the limit alert (it
//   reached the limit or went past it).
// - undoLast(team): takes back the latest foul of that team, from the period and lap it was
//   counted in (3-second undo, UNDO_TEAM_FOUL). Works once per foul; false when nothing to undo.
// - remove(team): late correction, one foul less in the current period; false when it is at 0.
// - hasFouls(): true when either team has a foul in the current period.
// - startPeriod(periodIndex): a later period kicks off; its counts start from zero. Fouls added
//   between two periods (half-time break, after full time) still count for the period that ended.
// - startLap(): a FIT lap was opened; getLapCount() counts from here.
// - getMatchCount(team), getLapCount(team), getActivityCount(team): totals for the FIT fields.
// - finishMatch(): "New match" closes this match; its fouls join the activity totals.
// - clear(): forget everything (save, discard, feature switched off).
class UrbanFootballFoulModel {

    // FIT fields are unsigned bytes and the screen has room for two digits.
    const MAX_COUNT = 99;

    var _periodCounts as Array<Number>;
    var _matchCounts as Array<Number>;
    var _lapCounts as Array<Number>;
    // Fouls of the matches already finished in this activity.
    var _finishedCounts as Array<Number>;
    var _periodIndex as Number = 1;
    // Increases with every lap, so an undo knows whether its foul is still in the open lap.
    var _lapSerial as Number = 0;

    // Latest foul that can still be taken back by undoLast(), or null.
    var _lastTeam as Number or Null = null;
    var _lastPeriodIndex as Number = 1;
    var _lastLapSerial as Number = 0;

    function initialize() {
        _periodCounts = [0, 0] as Array<Number>;
        _matchCounts = [0, 0] as Array<Number>;
        _lapCounts = [0, 0] as Array<Number>;
        _finishedCounts = [0, 0] as Array<Number>;
    }

    function isTeam(team as Number or Null) as Boolean {
        return team != null && (team == 0 || team == 1);
    }

    function add(team as Number) as Number {
        if (!isTeam(team)) {
            return 0;
        }
        if (_periodCounts[team] >= MAX_COUNT) {
            // Nothing changes, so there is nothing new to undo either.
            return _periodCounts[team];
        }

        _periodCounts[team] += 1;
        _matchCounts[team] = increment(_matchCounts[team]);
        _lapCounts[team] = increment(_lapCounts[team]);
        _lastTeam = team;
        _lastPeriodIndex = _periodIndex;
        _lastLapSerial = _lapSerial;
        return _periodCounts[team];
    }

    function increment(value as Number) as Number {
        return (value < MAX_COUNT) ? value + 1 : value;
    }

    function decrement(value as Number) as Number {
        return (value > 0) ? value - 1 : 0;
    }

    function getCount(team as Number) as Number {
        return isTeam(team) ? _periodCounts[team] : 0;
    }

    function hasFouls() as Boolean {
        return _periodCounts[0] > 0 || _periodCounts[1] > 0;
    }

    // limit <= 0 means no limit.
    function getLimitState(team as Number, limit as Number) as Number {
        var count = getCount(team);
        if (limit <= 0 || count < limit) {
            return FOUL_LIMIT_BELOW;
        }
        return (count == limit) ? FOUL_LIMIT_REACHED : FOUL_LIMIT_OVER;
    }

    function isLimitAlert(team as Number, limit as Number) as Boolean {
        return getLimitState(team, limit) != FOUL_LIMIT_BELOW;
    }

    function canUndo(team as Number) as Boolean {
        return isTeam(team) && _lastTeam != null && _lastTeam == team;
    }

    function undoLast(team as Number) as Boolean {
        if (!canUndo(team)) {
            return false;
        }

        if (_lastPeriodIndex == _periodIndex) {
            _periodCounts[team] = decrement(_periodCounts[team]);
        }
        if (_lastLapSerial == _lapSerial) {
            // A lap already closed keeps the value it was written with.
            _lapCounts[team] = decrement(_lapCounts[team]);
        }
        _matchCounts[team] = decrement(_matchCounts[team]);
        _lastTeam = null;
        return true;
    }

    function remove(team as Number) as Boolean {
        if (!isTeam(team) || _periodCounts[team] <= 0) {
            return false;
        }

        _periodCounts[team] -= 1;
        _matchCounts[team] = decrement(_matchCounts[team]);
        _lapCounts[team] = decrement(_lapCounts[team]);
        if (_lastTeam != null && _lastTeam == team) {
            // The correction may have taken that very foul: it can no longer be undone on top.
            _lastTeam = null;
        }
        return true;
    }

    function getPeriodIndex() as Number {
        return _periodIndex;
    }

    function startPeriod(periodIndex as Number) as Void {
        if (periodIndex <= _periodIndex) {
            // Kick-off of the first period, or a repeated call: the counts stay.
            return;
        }

        _periodIndex = periodIndex;
        _periodCounts = [0, 0] as Array<Number>;
    }

    function startLap() as Void {
        _lapSerial += 1;
        _lapCounts = [0, 0] as Array<Number>;
    }

    function getMatchCount(team as Number) as Number {
        return isTeam(team) ? _matchCounts[team] : 0;
    }

    function getLapCount(team as Number) as Number {
        return isTeam(team) ? _lapCounts[team] : 0;
    }

    function getActivityCount(team as Number) as Number {
        if (!isTeam(team)) {
            return 0;
        }
        var total = _finishedCounts[team] + _matchCounts[team];
        return (total < MAX_COUNT) ? total : MAX_COUNT;
    }

    function finishMatch() as Void {
        _finishedCounts[0] += _matchCounts[0];
        _finishedCounts[1] += _matchCounts[1];
        clearMatch();
    }

    // The match starts again from the first period; activity totals and the lap serial stay.
    function clearMatch() as Void {
        _periodCounts = [0, 0] as Array<Number>;
        _matchCounts = [0, 0] as Array<Number>;
        _periodIndex = 1;
        _lastTeam = null;
    }

    function clear() as Void {
        clearMatch();
        _lapCounts = [0, 0] as Array<Number>;
        _finishedCounts = [0, 0] as Array<Number>;
    }
}
