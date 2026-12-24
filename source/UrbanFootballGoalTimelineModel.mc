using Toybox.Lang;

// Ordered record of the goals currently on the scoreboard: which side scored and the
// game time (activity timer, pauses excluded) at that moment. With the match timer's added time,
// the game time is the regulation time of the period (its last second for a goal past its length)
// and the goal also keeps the time into the added time, so it reads 45+2'.
//
// It holds no drawing code so the pause-menu timeline and the end-of-match summary
// (UrbanFootballMatchSummaryModel) can share it. It mirrors the score: a goal is added on
// every real score increase and the latest goal of a side is removed on every decrease
// (3-second undo or Score Adjust).
class UrbanFootballGoalTimelineModel {

    // Each side is clamped at 99 goals, so the timeline never needs more than 198 entries
    // while it mirrors the score. Storage grows in small steps up to that cap: one packed
    // Number per goal, about 1 KB in the worst case.
    const MAX_GOALS = 198;
    const CAPACITY_STEP = 16;
    // Packed entry: ((game seconds * ADDED_SLOTS) + added slot) * 2 + side. The added slot is 0 for a
    // goal in the regulation time, otherwise 1 + its seconds into the added time (up to 2 h 16 min);
    // game seconds go up to 36 h, far beyond any recording.
    const ADDED_SLOTS = 8192;
    const MAX_GAME_SECONDS = 131071;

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

    // Appends a goal. addedTimeMs: its time into the added time of the period, or null for a goal in
    // the regulation time. Returns false when the timeline is full.
    function addGoal(isLeft, gameTimeMs, addedTimeMs) {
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
        if (seconds > MAX_GAME_SECONDS) {
            seconds = MAX_GAME_SECONDS;
        }
        var addedSlot = 0;
        if (addedTimeMs != null) {
            addedSlot = (addedTimeMs > 0) ? (addedTimeMs / 1000) + 1 : 1;
            if (addedSlot >= ADDED_SLOTS) {
                addedSlot = ADDED_SLOTS - 1;
            }
        }

        // Packed entry: game seconds in the high bits, then the added slot, side in the lowest bit (0 = left).
        _entries[_count] = (((seconds * ADDED_SLOTS) + addedSlot) * 2) + (isLeft ? 0 : 1);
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

    // Regulation game time of a goal; one in added time has the last second of its period's length.
    function getGameSeconds(index) {
        return ((_entries[index] as Lang.Number) / 2) / ADDED_SLOTS;
    }

    // Seconds into the added time of its period for a goal scored past the period's length, or null.
    function getAddedSeconds(index) {
        var slot = ((_entries[index] as Lang.Number) / 2) % ADDED_SLOTS;
        return (slot > 0) ? slot - 1 : null;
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
