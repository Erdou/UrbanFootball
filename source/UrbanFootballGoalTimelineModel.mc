using Toybox.Lang;

// Ordered record of the goals currently on the scoreboard: which side scored and the
// game time (activity timer, pauses excluded) at that moment. "Left" names a team: team A, the
// team that kicks off on the left (see UrbanFootballActivityView.isTeamAOnSide).
//
// It holds no drawing code so the pause-menu timeline and a future end-of-match screen
// can share it. It mirrors the score: a goal is added on every real score increase and the
// latest goal of a side is removed on every decrease (3-second undo or Score Adjust).
class UrbanFootballGoalTimelineModel {

    // Each side is clamped at 99 goals, so the timeline never needs more than 198 entries
    // while it mirrors the score. Storage grows in small steps up to that cap: one packed
    // Number per goal, about 1 KB in the worst case.
    const MAX_GOALS = 198;
    const CAPACITY_STEP = 16;

    var _entries as Lang.Array<Lang.Number or Null> = [] as Lang.Array<Lang.Number or Null>;
    var _count = 0;

    function initialize() {
    }

    function clear() as Void {
        _entries = [] as Lang.Array<Lang.Number or Null>;
        _count = 0;
    }

    function getCount() {
        return _count;
    }

    // Appends a goal. Returns false when the timeline is full.
    function addGoal(isLeft, gameTimeMs) {
        if (_count >= MAX_GOALS) {
            return false;
        }

        if (_count >= _entries.size()) {
            grow();
        }

        var seconds = 0;
        if (gameTimeMs != null && gameTimeMs > 0) {
            seconds = gameTimeMs / 1000;
        }

        // Packed entry: game seconds in the high bits, side in the lowest bit (0 = left).
        _entries[_count] = (seconds * 2) + (isLeft ? 0 : 1);
        _count += 1;
        return true;
    }

    // Removes the most recent goal of one side. Returns false if that side has no goal.
    function removeLatestGoal(isLeft) {
        for (var i = _count - 1; i >= 0; i -= 1) {
            if (isLeftGoal(i) == isLeft) {
                for (var j = i; j < _count - 1; j += 1) {
                    _entries[j] = _entries[j + 1];
                }
                _count -= 1;
                _entries[_count] = null;
                return true;
            }
        }

        return false;
    }

    function isLeftGoal(index) {
        return ((_entries[index] as Lang.Number) % 2) == 0;
    }

    function getGameSeconds(index) {
        return (_entries[index] as Lang.Number) / 2;
    }

    // Game time of the latest goal; entries are chronological, so this is the largest one.
    function getLatestGameSeconds() {
        if (_count == 0) {
            return 0;
        }
        return getGameSeconds(_count - 1);
    }

    // Left-side goals among entries 0..index (inclusive). The right side's running score
    // after the same entry is (index + 1) minus this value.
    function countLeftGoalsThrough(index) {
        var leftGoals = 0;
        var last = index;
        if (last >= _count) {
            last = _count - 1;
        }
        for (var i = 0; i <= last; i += 1) {
            if (isLeftGoal(i)) {
                leftGoals += 1;
            }
        }
        return leftGoals;
    }

    function grow() as Void {
        var newSize = _entries.size() + CAPACITY_STEP;
        if (newSize > MAX_GOALS) {
            newSize = MAX_GOALS;
        }

        var grown = new [newSize] as Lang.Array<Lang.Number or Null>;
        for (var i = 0; i < _count; i += 1) {
            grown[i] = _entries[i];
        }
        _entries = grown;
    }
}
