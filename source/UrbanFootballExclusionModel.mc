import Toybox.Lang;

// Running temporary exclusions (sin-bin countdowns) for both teams.
//
// Interface for the coordinator (the activity view) and for future features:
// - add(isLeft, durationMs, nowMs): start one exclusion; false when the team already has MAX_PER_SIDE.
// - canAdd(isLeft), count(isLeft), size().
// - getLastAddedId(): identifier of the exclusion the latest successful add() started (null after clear()).
// - remove(id): drop that exclusion if it is still running; returns its side or null.
// - removeLast(): drop the most recently started exclusion still running; returns its side or null.
// - pauseAll(nowMs) / resumeAll(nowMs) / isPaused(): freeze or restart every countdown at once.
// - list(isLeft, nowMs): remaining milliseconds of one team's exclusions, soonest first.
// - getListIndex(id, nowMs): position of that exclusion in its team's list(), or -1.
// - collectEnded(nowMs): remove the exclusions whose time is up and return how many ended.
// - clear(): forget everything (save, discard, feature disabled).
//
// Timing follows the goalie timer approach: absolute System.getTimer() references survive
// app suspension. While running, each entry stores the timestamp at which it ends; while paused,
// remaining time is measured against the pause timestamp, and resuming shifts every end time.
class UrbanFootballExclusionModel {

    // Two per team: a five-a-side team then still has three players, and two countdowns
    // still fit on one line under each score on the smallest screens.
    const MAX_PER_SIDE = 2;

    var _sides as Array<Boolean>;
    var _endsAt as Array<Number>;
    // Identifier of each running exclusion, so an undo removes that exclusion and no other, even
    // after others ended. Identifiers are never reused, not even after clear().
    var _ids as Array<Number>;
    var _nextId as Number = 1;
    var _lastAddedId as Number or Null = null;
    var _pausedAt as Number or Null = null;

    function initialize() {
        _sides = [] as Array<Boolean>;
        _endsAt = [] as Array<Number>;
        _ids = [] as Array<Number>;
    }

    function getReference(nowMs as Number) as Number {
        if (_pausedAt != null) {
            return _pausedAt;
        }
        return nowMs;
    }

    function size() as Number {
        return _sides.size();
    }

    function count(isLeft as Boolean) as Number {
        var total = 0;
        for (var i = 0; i < _sides.size(); i += 1) {
            if (_sides[i] == isLeft) {
                total += 1;
            }
        }
        return total;
    }

    function canAdd(isLeft as Boolean) as Boolean {
        return count(isLeft) < MAX_PER_SIDE;
    }

    function add(isLeft as Boolean, durationMs as Number or Null, nowMs as Number) as Boolean {
        if (durationMs == null || durationMs <= 0 || !canAdd(isLeft)) {
            return false;
        }

        _sides.add(isLeft);
        _endsAt.add(getReference(nowMs) + durationMs);
        _ids.add(_nextId);
        _lastAddedId = _nextId;
        _nextId += 1;
        return true;
    }

    function getLastAddedId() as Number or Null {
        return _lastAddedId;
    }

    function remove(id as Number or Null) as Boolean or Null {
        if (id == null) {
            return null;
        }

        for (var i = 0; i < _ids.size(); i += 1) {
            if (_ids[i] == id) {
                var side = _sides[i];
                removeAt(i);
                return side;
            }
        }
        return null;
    }

    function removeLast() as Boolean or Null {
        var total = _sides.size();
        if (total == 0) {
            return null;
        }

        var side = _sides[total - 1];
        removeAt(total - 1);
        return side;
    }

    function removeAt(index as Number) as Void {
        var total = _sides.size();
        _sides = _sides.slice(0, index).addAll(_sides.slice(index + 1, total));
        _endsAt = _endsAt.slice(0, index).addAll(_endsAt.slice(index + 1, total));
        _ids = _ids.slice(0, index).addAll(_ids.slice(index + 1, total));
    }

    function isPaused() as Boolean {
        return _pausedAt != null;
    }

    function pauseAll(nowMs as Number) as Void {
        if (_pausedAt == null) {
            _pausedAt = nowMs;
        }
    }

    function resumeAll(nowMs as Number) as Void {
        if (_pausedAt == null) {
            return;
        }

        var pausedFor = nowMs - _pausedAt;
        for (var i = 0; i < _endsAt.size(); i += 1) {
            _endsAt[i] += pausedFor;
        }
        _pausedAt = null;
    }

    function list(isLeft as Boolean, nowMs as Number) as Array<Number> {
        var reference = getReference(nowMs);
        var remaining = [] as Array<Number>;
        for (var i = 0; i < _sides.size(); i += 1) {
            if (_sides[i] != isLeft) {
                continue;
            }

            var value = _endsAt[i] - reference;
            if (value <= 0) {
                continue;
            }

            // Insertion step keeps the soonest-ending exclusion first.
            remaining.add(value);
            var index = remaining.size() - 1;
            while (index > 0 && remaining[index - 1] > remaining[index]) {
                var swapped = remaining[index - 1];
                remaining[index - 1] = remaining[index];
                remaining[index] = swapped;
                index -= 1;
            }
        }
        return remaining;
    }

    function getListIndex(id as Number or Null, nowMs as Number) as Number {
        var reference = getReference(nowMs);
        var found = -1;
        for (var i = 0; i < _ids.size(); i += 1) {
            if (_ids[i] == id) {
                found = i;
                break;
            }
        }
        if (found < 0 || _endsAt[found] - reference <= 0) {
            return -1;
        }

        // Same order as list(): soonest first, equal times in the order they were started.
        var index = 0;
        for (var i = 0; i < _ids.size(); i += 1) {
            if (i == found || _sides[i] != _sides[found] || _endsAt[i] - reference <= 0) {
                continue;
            }
            if (_endsAt[i] < _endsAt[found] || (_endsAt[i] == _endsAt[found] && i < found)) {
                index += 1;
            }
        }
        return index;
    }

    function collectEnded(nowMs as Number) as Number {
        var reference = getReference(nowMs);
        var keptSides = [] as Array<Boolean>;
        var keptEndsAt = [] as Array<Number>;
        var keptIds = [] as Array<Number>;
        var ended = 0;
        for (var i = 0; i < _sides.size(); i += 1) {
            if (_endsAt[i] - reference <= 0) {
                ended += 1;
            } else {
                keptSides.add(_sides[i]);
                keptEndsAt.add(_endsAt[i]);
                keptIds.add(_ids[i]);
            }
        }

        if (ended > 0) {
            _sides = keptSides;
            _endsAt = keptEndsAt;
            _ids = keptIds;
        }
        return ended;
    }

    function clear() as Void {
        _sides = [] as Array<Boolean>;
        _endsAt = [] as Array<Number>;
        _ids = [] as Array<Number>;
        _lastAddedId = null;
        _pausedAt = null;
    }
}
