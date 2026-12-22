import Toybox.Lang;

// Shared with the settings code (class constants cannot be read through the class name).
// Monochrome builds leave winner stays out, this module included.
(:colorDisplay)
module UrbanFootballWinnerStays {
    // Teams offered on the watch and in Garmin Connect: 0 turns the mode off, then 3 to MAX_TEAMS.
    const MIN_TEAMS = 3;
    const MAX_TEAMS = 6;
    // Team letters, indexed by team id (0 = A).
    const LETTERS = "ABCDEF";

    // Letter of a team id, or "" for none (a match played without the mode).
    function getLetter(team) as Lang.String {
        if (team == null || team < 0 || team >= MAX_TEAMS) {
            return "";
        }
        return LETTERS.substring(team, team + 1) as Lang.String;
    }
}

// "Winner stays": three teams or more take turns on the pitch. At the end of a match the loser goes to
// the back of the queue and the first waiting team comes on in its place, on its side of the screen;
// the winner keeps its side. Off by default (no teams).
//
// Pure: no drawing, haptics, session or navigation calls. The app asks it for the next pairing when the
// "New match?" confirmation opens and applies the rotation when the new match starts.
//
// Team ids: 0 = A, 1 = B, ... Team A plays on the left of the first match, B on the right, the others
// wait in alphabetical order.
//
// - A match is won by the score. A draw gives no win; the team that has been on the pitch the longest
//   (the one that stayed from the previous match) goes off, and at the first match A goes off. The
//   "New match?" confirmation can swap the team that goes off (penalties, another house rule).
// - More teams: the new letters join the back of the queue with no win. Fewer teams: the highest
//   letters leave the queue; one on the pitch plays its match to the end, then goes off and does not
//   come back.
// Monochrome builds leave the mode out (no Settings menu there, and limited memory).
(:colorDisplay)
class UrbanFootballWinnerStaysModel {

    // Teams of the session; 0 while off.
    var _teamCount as Number = 0;
    var _leftTeam as Number = 0;
    var _rightTeam as Number = 1;
    // Number of the match in which each side's team came on: the older one goes off after a draw.
    var _leftSince as Number = 1;
    var _rightSince as Number = 1;
    // Waiting teams, the next one first.
    var _queue as Array<Number> = [] as Array<Number>;
    // Wins of the closed matches; getWins() adds the match being played.
    var _wins as Array<Number> = [0, 0, 0, 0, 0, 0] as Array<Number>;

    function initialize() {
    }

    function isEnabled() as Boolean {
        return _teamCount > 0;
    }

    function getTeamCount() as Number {
        return _teamCount;
    }

    // teams: 0 (off) or MIN_TEAMS to MAX_TEAMS; anything else is clamped. currentMatchNumber: number of
    // the match being played, which becomes the first match of the rotation when the mode is turned on.
    function setTeamCount(teams, currentMatchNumber as Number) as Void {
        var count = 0;
        if (teams instanceof Number && teams > 0) {
            count = teams;
            if (count < UrbanFootballWinnerStays.MIN_TEAMS) {
                count = UrbanFootballWinnerStays.MIN_TEAMS;
            } else if (count > UrbanFootballWinnerStays.MAX_TEAMS) {
                count = UrbanFootballWinnerStays.MAX_TEAMS;
            }
        }
        if (count == _teamCount) {
            return;
        }

        if (count == 0 || _teamCount == 0) {
            // Turned on (or off): the match being played is A against B, the others wait, no wins yet.
            _teamCount = count;
            _leftTeam = 0;
            _rightTeam = 1;
            _leftSince = currentMatchNumber;
            _rightSince = currentMatchNumber;
            _queue = [] as Array<Number>;
            for (var team = 2; team < count; team += 1) {
                _queue.add(team);
            }
            _wins = [0, 0, 0, 0, 0, 0] as Array<Number>;
            return;
        }

        if (count > _teamCount) {
            // New letters join the back of the queue with no win, unless still on the pitch after an
            // earlier reduction (that team simply stays in the rotation).
            for (var team = _teamCount; team < count; team += 1) {
                if (team != _leftTeam && team != _rightTeam && _queue.indexOf(team) < 0) {
                    _queue.add(team);
                    _wins[team] = 0;
                }
            }
        } else {
            // The highest letters leave the queue; one on the pitch leaves after its match (rotate()).
            var kept = [] as Array<Number>;
            for (var i = 0; i < _queue.size(); i += 1) {
                if (_queue[i] < count) {
                    kept.add(_queue[i]);
                }
            }
            _queue = kept;
        }
        _teamCount = count;
    }

    function getLeftTeam() as Number {
        return _leftTeam;
    }

    function getRightTeam() as Number {
        return _rightTeam;
    }

    // Team playing on a side of the match screen.
    function getTeamOnSide(isLeft as Boolean) as Number {
        return isLeft ? _leftTeam : _rightTeam;
    }

    function getQueueSize() as Number {
        return _queue.size();
    }

    // index 0 is the next team to come on.
    function getQueuedTeam(index as Number) as Number {
        return _queue[index];
    }

    // Wins of a team, the match being played included as its score stands. That win is worked out from
    // the score and only stored by rotate(), so a correction moves it and it never counts twice.
    function getWins(team as Number, leftScore as Number, rightScore as Number) as Number {
        return _wins[team] + ((team == getLeadingTeam(leftScore, rightScore)) ? 1 : 0);
    }

    // Team on the pitch with more goals, or -1 on a draw.
    function getLeadingTeam(leftScore as Number, rightScore as Number) as Number {
        if (leftScore == rightScore) {
            return -1;
        }
        return (leftScore > rightScore) ? _leftTeam : _rightTeam;
    }

    // Default team to go off after a match ending leftScore - rightScore: the loser; after a draw, the
    // team on the pitch the longest (A at the first match). True = the left team goes off.
    function isLeftDefaultLeaver(leftScore as Number, rightScore as Number) as Boolean {
        if (leftScore != rightScore) {
            return leftScore < rightScore;
        }
        if (_leftSince != _rightSince) {
            return _leftSince < _rightSince;
        }
        return _leftTeam < _rightTeam;
    }

    // [left team, right team] of the next match when the left (leftLeaves) or the right team goes off:
    // the first waiting team takes the side of the team that goes off. A winner whose letter was removed
    // goes off too, and the next waiting team takes its side.
    function getNextTeams(leftLeaves as Boolean) as Array<Number> {
        var next = [_leftTeam, _rightTeam] as Array<Number>;
        var waiting = 0;
        var leaverSide = leftLeaves ? 0 : 1;
        if (waiting < _queue.size()) {
            next[leaverSide] = _queue[waiting];
            waiting += 1;
        }
        var stayerSide = 1 - leaverSide;
        if (next[stayerSide] >= _teamCount && waiting < _queue.size()) {
            next[stayerSide] = _queue[waiting];
        }
        return next;
    }

    // Closes the match: the winner (by the score) gets a win, the team that goes off (leftLeaves) joins
    // the back of the queue, and the next match pairs the teams of getNextTeams(leftLeaves).
    // nextMatchNumber: number of the match that starts.
    function rotate(leftScore as Number, rightScore as Number, leftLeaves as Boolean, nextMatchNumber as Number) as Void {
        if (!isEnabled()) {
            return;
        }
        var winner = getLeadingTeam(leftScore, rightScore);
        if (winner >= 0) {
            _wins[winner] += 1;
        }

        var next = getNextTeams(leftLeaves);
        var leaver = leftLeaves ? _leftTeam : _rightTeam;
        var stayer = leftLeaves ? _rightTeam : _leftTeam;
        // Teams that came on leave the queue; the team that goes off joins its back (a removed letter
        // never comes back).
        var queue = [] as Array<Number>;
        for (var i = 0; i < _queue.size(); i += 1) {
            if (_queue[i] != next[0] && _queue[i] != next[1]) {
                queue.add(_queue[i]);
            }
        }
        if (leaver < _teamCount && leaver != next[0] && leaver != next[1]) {
            queue.add(leaver);
        }
        if (stayer < _teamCount && stayer != next[0] && stayer != next[1]) {
            queue.add(stayer);
        }
        _queue = queue;

        if (next[0] != _leftTeam) {
            _leftSince = nextMatchNumber;
        }
        if (next[1] != _rightTeam) {
            _rightSince = nextMatchNumber;
        }
        _leftTeam = next[0];
        _rightTeam = next[1];
    }
}
