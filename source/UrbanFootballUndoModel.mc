import Toybox.Lang;

// Kinds of team action that can be undone (see UrbanFootballUndoModel).
enum {
    UNDO_TEAM_NONE = 0,
    UNDO_TEAM_GOAL = 1,
    UNDO_TEAM_EXCLUSION = 2,
    // Reserved for the foul counter, which does not exist yet: it records each foul with
    // recordTeamAction(UNDO_TEAM_FOUL, side, expiresAt), and undoing it takes one foul back from
    // that side. Nothing else is needed here.
    UNDO_TEAM_FOUL = 3
}

// The undoable actions of the match being played, and what undoing them must put back.
//
// Pure data: no timers, drawing, haptics or input. The activity view records the actions and
// applies the restorations (it owns the score, the goalie timer and the exclusions); the delegate
// decides which control undoes what. Every time is a System.getTimer() value passed in.
//
// Two independent records, one per control, so that undoing one action never takes away the undo
// of the other (a goal followed by a goalie reset keeps both undoable):
// - the team record: the latest goal or exclusion (later: foul), undone from that team's control.
//   A new team action replaces it.
// - the goalie reset record: the latest manual goalie timer reset, undone from the reset control.
//   A new reset replaces it.
// Each record lasts until its expiry time, or until it is replaced or cleared; a null expiry
// keeps it until then.
//
// Goalie cycles are stored as offsets, not clock references: the elapsed time of the replaced
// goalie cycle when the new one started. Undoing adds that offset to what the new cycle has run
// since, on the running clock or on a frozen snapshot (activity pause, half-time break, full
// time), so it stays right whatever the match timer did inside the window. Any other restart of
// the goalie cycle (new match, settings, a conceded-goal reset after a manual one) must drop the
// records that point at the cycle it replaced.
class UrbanFootballUndoModel {

    // Team record.
    var _teamKind as Number = UNDO_TEAM_NONE;
    var _teamIsLeft as Boolean = true;
    var _teamExpiresAt as Number or Null = null;
    // Exclusion record: identifier in UrbanFootballExclusionModel.
    var _teamExclusionId as Number or Null = null;
    // Goal record: goalie cycle the goal replaced (reset on a conceded goal), or null if it did not.
    var _goalGoalieOffsetMs as Number or Null = null;
    var _goalGoaliePreAlertArmed as Boolean = false;
    var _goalGoaliePreAlertFired as Boolean = false;

    // Goalie reset record.
    var _resetOpen as Boolean = false;
    var _resetExpiresAt as Number or Null = null;
    var _resetGoalieOffsetMs as Number = 0;
    var _resetPreAlertArmed as Boolean = false;
    var _resetPreAlertFired as Boolean = false;
    // The goal record's goalie cycle, taken from it by this reset: a reset after a conceded goal
    // makes the goal undo keep the new countdown. Undoing the reset gives it back.
    var _heldGoalGoalieOffsetMs as Number or Null = null;
    var _heldGoalPreAlertArmed as Boolean = false;
    var _heldGoalPreAlertFired as Boolean = false;

    function initialize() {
    }

    function isOpen(expiresAt as Number or Null, nowMs as Number) as Boolean {
        if (expiresAt == null) {
            return true;
        }
        return nowMs < expiresAt;
    }

    // ---- Team record ----

    function recordTeamAction(kind as Number, isLeft as Boolean, expiresAt as Number or Null) as Void {
        clearTeam();
        _teamKind = kind;
        _teamIsLeft = isLeft;
        _teamExpiresAt = expiresAt;
    }

    function recordGoal(isLeft as Boolean, expiresAt as Number or Null) as Void {
        recordTeamAction(UNDO_TEAM_GOAL, isLeft, expiresAt);
    }

    // Call right after recordGoal() when that goal restarted the goalie timer.
    function setGoalGoalieCycle(offsetMs as Number, preAlertArmed as Boolean, preAlertFired as Boolean) as Void {
        if (_teamKind != UNDO_TEAM_GOAL) {
            return;
        }
        _goalGoalieOffsetMs = offsetMs;
        _goalGoaliePreAlertArmed = preAlertArmed;
        _goalGoaliePreAlertFired = preAlertFired;
    }

    function recordExclusion(isLeft as Boolean, exclusionId as Number or Null, expiresAt as Number or Null) as Void {
        recordTeamAction(UNDO_TEAM_EXCLUSION, isLeft, expiresAt);
        _teamExclusionId = exclusionId;
    }

    // Kind of the team action that can still be undone, or UNDO_TEAM_NONE.
    function getTeamKind(nowMs as Number) as Number {
        if (_teamKind == UNDO_TEAM_NONE || !isOpen(_teamExpiresAt, nowMs)) {
            return UNDO_TEAM_NONE;
        }
        return _teamKind;
    }

    function isTeamAction(kind as Number, isLeft as Boolean, nowMs as Number) as Boolean {
        return getTeamKind(nowMs) == kind && _teamIsLeft == isLeft;
    }

    function isTeamLeft() as Boolean {
        return _teamIsLeft;
    }

    function getTeamExpiresAt() as Number or Null {
        return _teamExpiresAt;
    }

    function getTeamExclusionId() as Number or Null {
        return (_teamKind == UNDO_TEAM_EXCLUSION) ? _teamExclusionId : null;
    }

    function hasGoalGoalieCycle() as Boolean {
        return _teamKind == UNDO_TEAM_GOAL && _goalGoalieOffsetMs != null;
    }

    function getGoalGoalieOffsetMs() as Number {
        var offsetMs = _goalGoalieOffsetMs;
        return (offsetMs != null) ? offsetMs : 0;
    }

    function getGoalGoaliePreAlertArmed() as Boolean {
        return _goalGoaliePreAlertArmed;
    }

    function getGoalGoaliePreAlertFired() as Boolean {
        return _goalGoaliePreAlertFired;
    }

    // The goal's goalie cycle can no longer be restored (the goalie timer restarted since).
    function dropGoalGoalieCycle() as Void {
        _goalGoalieOffsetMs = null;
    }

    // The goal was undone (after the caller restored its goalie cycle, if any).
    function finishGoalUndo() as Void {
        var held = _heldGoalGoalieOffsetMs;
        if (_resetOpen && held != null) {
            // A reset after that goal took its goalie cycle. With the goal gone, undoing the reset
            // must go back to the cycle from before the goal: chain the two offsets.
            _resetGoalieOffsetMs += held;
            _resetPreAlertArmed = _heldGoalPreAlertArmed;
            _resetPreAlertFired = _heldGoalPreAlertFired;
        }
        clearTeam();
    }

    function clearTeam() as Void {
        _teamKind = UNDO_TEAM_NONE;
        _teamExpiresAt = null;
        _teamExclusionId = null;
        _goalGoalieOffsetMs = null;
        // Whatever a reset held for that team action can no longer be given back.
        _heldGoalGoalieOffsetMs = null;
    }

    function clearTeamIfKind(kind as Number) as Void {
        if (_teamKind == kind) {
            clearTeam();
        }
    }

    // ---- Goalie reset record ----

    // A manual reset replaced a goalie cycle that had run for offsetMs.
    function recordGoalieReset(offsetMs as Number, preAlertArmed as Boolean, preAlertFired as Boolean, expiresAt as Number or Null) as Void {
        _resetOpen = true;
        _resetExpiresAt = expiresAt;
        _resetGoalieOffsetMs = offsetMs;
        _resetPreAlertArmed = preAlertArmed;
        _resetPreAlertFired = preAlertFired;
        // Like any manual reset, it takes the goal's goalie cycle away from the goal undo.
        _heldGoalGoalieOffsetMs = null;
        if (hasGoalGoalieCycle()) {
            _heldGoalGoalieOffsetMs = _goalGoalieOffsetMs;
            _heldGoalPreAlertArmed = _goalGoaliePreAlertArmed;
            _heldGoalPreAlertFired = _goalGoaliePreAlertFired;
            _goalGoalieOffsetMs = null;
        }
    }

    function isGoalieResetOpen(nowMs as Number) as Boolean {
        return _resetOpen && isOpen(_resetExpiresAt, nowMs);
    }

    function getGoalieResetExpiresAt() as Number or Null {
        return _resetExpiresAt;
    }

    function getGoalieResetOffsetMs() as Number {
        return _resetGoalieOffsetMs;
    }

    function getGoalieResetPreAlertArmed() as Boolean {
        return _resetPreAlertArmed;
    }

    function getGoalieResetPreAlertFired() as Boolean {
        return _resetPreAlertFired;
    }

    // The reset was undone (after the caller restored its goalie cycle). The goal record gets its
    // goalie cycle back if that goal can still be undone.
    function finishGoalieResetUndo(nowMs as Number) as Void {
        if (_heldGoalGoalieOffsetMs != null && getTeamKind(nowMs) == UNDO_TEAM_GOAL) {
            _goalGoalieOffsetMs = _heldGoalGoalieOffsetMs;
            _goalGoaliePreAlertArmed = _heldGoalPreAlertArmed;
            _goalGoaliePreAlertFired = _heldGoalPreAlertFired;
        }
        clearGoalieReset();
    }

    function clearGoalieReset() as Void {
        _resetOpen = false;
        _resetExpiresAt = null;
        _heldGoalGoalieOffsetMs = null;
    }

    // ---- Both records ----

    // Expired records are forgotten: an expired goal no longer restores anything, so neither
    // does a reset that held its goalie cycle.
    function expire(nowMs as Number) as Void {
        if (_teamKind != UNDO_TEAM_NONE && !isOpen(_teamExpiresAt, nowMs)) {
            clearTeam();
        }
        if (_resetOpen && !isOpen(_resetExpiresAt, nowMs)) {
            clearGoalieReset();
        }
    }

    // The goalie cycle was restarted by something that is not undoable (settings, kick-off, new
    // match): no record may move it back any more.
    function dropGoalieCycles() as Void {
        dropGoalGoalieCycle();
        clearGoalieReset();
    }

    function clear() as Void {
        clearTeam();
        clearGoalieReset();
    }
}
