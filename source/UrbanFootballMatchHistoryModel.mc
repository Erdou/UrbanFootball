using Toybox.Lang;

// Matches played in the current activity: the score of every finished match and the number of
// the match being played.
//
// Pure data, with no drawing, haptics or session calls, so the pause-menu match list and later
// modes (winner stays) can share it. The score of the match being played stays on the activity
// view (scoreA / scoreB) until finishMatch() records it.
class UrbanFootballMatchHistoryModel {

    // The list keeps the latest 99 finished matches. Older ones drop off the list but stay in the
    // totals and in the FIT laps. One packed Number per match, grown in small steps: under 1 KB.
    const MAX_LISTED_MATCHES = 99;
    const CAPACITY_STEP = 8;
    // Scores are clamped to 0-99, so one byte per side is enough.
    const SCORE_PACK = 256;
    const SCORES_MASK = 0xFFFF;
    // Winner stays: the teams on each side, as team id + 1 (0 = played without the mode), 3 bits each
    // above the scores.
    const LEFT_TEAM_SHIFT = 16;
    const RIGHT_TEAM_SHIFT = 19;
    const TEAM_MASK = 7;

    // Packed entries (left * SCORE_PACK + right, and the teams above), oldest listed match first.
    var _entries as Lang.Array<Lang.Number or Null> = [] as Lang.Array<Lang.Number or Null>;
    var _listedCount = 0;
    var _finishedCount = 0;
    var _leftTotal = 0;
    var _rightTotal = 0;

    function initialize() {
    }

    function clear() as Void {
        _entries = [] as Lang.Array<Lang.Number or Null>;
        _listedCount = 0;
        _finishedCount = 0;
        _leftTotal = 0;
        _rightTotal = 0;
    }

    // 1 until the first finishMatch(), then one more per finished match.
    function getCurrentMatchNumber() {
        return _finishedCount + 1;
    }

    function getFinishedCount() {
        return _finishedCount;
    }

    function hasFinishedMatches() {
        return _finishedCount > 0;
    }

    // Goals of every finished match, per side (the match being played is not included).
    function getFinishedLeftTotal() {
        return _leftTotal;
    }

    function getFinishedRightTotal() {
        return _rightTotal;
    }

    // Records the score of the match being played and moves on to the next match. leftTeam / rightTeam:
    // winner-stays team ids (0 = A) on each side, or null without the mode.
    // Returns the number of the match that was finished.
    function finishMatch(leftScore, rightScore, leftTeam, rightTeam) {
        var left = clampScore(leftScore);
        var right = clampScore(rightScore);

        if (_listedCount >= MAX_LISTED_MATCHES) {
            // Drop the oldest listed match.
            for (var i = 0; i < _listedCount - 1; i += 1) {
                _entries[i] = _entries[i + 1];
            }
            _listedCount -= 1;
        } else if (_listedCount >= _entries.size()) {
            grow();
        }

        _entries[_listedCount] = (left * SCORE_PACK) + right
            + (packTeam(leftTeam) << LEFT_TEAM_SHIFT) + (packTeam(rightTeam) << RIGHT_TEAM_SHIFT);
        _listedCount += 1;
        _finishedCount += 1;
        _leftTotal += left;
        _rightTotal += right;
        return _finishedCount;
    }

    // Finished matches still in the list (at most MAX_LISTED_MATCHES).
    function getListedCount() {
        return _listedCount;
    }

    // Index 0 is the oldest listed match, getListedCount() - 1 the latest finished one.
    function getListedMatchNumber(index) {
        return _finishedCount - _listedCount + index + 1;
    }

    function getListedLeftScore(index) {
        return ((_entries[index] as Lang.Number) & SCORES_MASK) / SCORE_PACK;
    }

    function getListedRightScore(index) {
        return (_entries[index] as Lang.Number) % SCORE_PACK;
    }

    // Winner-stays team id (0 = A) on the left / right of a listed match, or -1 when it was played
    // without the mode. Color watches only: monochrome builds leave winner stays out.
    (:colorDisplay)
    function getListedLeftTeam(index) {
        return (((_entries[index] as Lang.Number) >> LEFT_TEAM_SHIFT) & TEAM_MASK) - 1;
    }

    (:colorDisplay)
    function getListedRightTeam(index) {
        return (((_entries[index] as Lang.Number) >> RIGHT_TEAM_SHIFT) & TEAM_MASK) - 1;
    }

    function packTeam(team) {
        if (team == null || team < 0 || team >= TEAM_MASK) {
            return 0;
        }
        return team + 1;
    }

    function clampScore(score) {
        if (score == null || score < 0) {
            return 0;
        }
        if (score >= SCORE_PACK) {
            return SCORE_PACK - 1;
        }
        return score;
    }

    function grow() as Void {
        var newSize = _entries.size() + CAPACITY_STEP;
        if (newSize > MAX_LISTED_MATCHES) {
            newSize = MAX_LISTED_MATCHES;
        }

        var grown = new [newSize] as Lang.Array<Lang.Number or Null>;
        for (var i = 0; i < _listedCount; i += 1) {
            grown[i] = _entries[i];
        }
        _entries = grown;
    }
}
