import Toybox.Lang;

// Shared with the settings code (class constants cannot be read through the class name).
module UrbanFootballGoalLimit {
    // Highest goal limit offered; 0 turns the limit off.
    const MAX_GOALS = 20;
}

// "First to N goals": the rule that ends a match as soon as one team has N goals, before its time is
// up (or, without the match timer, at all). Off by default (N = 0).
//
// Pure: no timers, drawing, haptics or input. The activity view passes the score, the goal still in
// its undo window and the match timer state, and applies the decision to the match timer
// (finishEarly / reopen). Every rule about when the limit counts lives here.
//
// - A goal still in its undo window does not count yet: a goal entered by mistake and undone within
//   the window never ends the match. The goal counts once the window closes, whatever closes it
//   (expiry, a goal for the other team, the activity paused, the exclusion picker).
// - Nothing ends while the score is being corrected (Score Adjust Mode): the check comes back when
//   the mode closes, with the corrected score.
// - Only a match in play or in its half-time break can end early; before kick-off nothing counts,
//   and a match already over (time or limit) stays over.
// - A match ended by the limit starts again when no team has N goals any more: a score correction
//   (goal disallowed), or N raised above the score or turned off. A match that ran its time never
//   starts again.
class UrbanFootballGoalLimitModel {

    // Goals a team needs to end the match; 0 = off.
    var _goals as Number = 0;

    function initialize() {
    }

    // Takes effect at once, for the match being played: the next check uses the new limit.
    function setGoals(goals) as Void {
        if (goals == null || !(goals instanceof Number) || goals < 0) {
            _goals = 0;
        } else if (goals > UrbanFootballGoalLimit.MAX_GOALS) {
            _goals = UrbanFootballGoalLimit.MAX_GOALS;
        } else {
            _goals = goals;
        }
    }

    function getGoals() as Number {
        return _goals;
    }

    function isEnabled() as Boolean {
        return _goals > 0;
    }

    // Goals of one side that count for the limit: its score, minus the goal still in its undo window.
    function getCountedGoals(score as Number, hasUndoableGoal as Boolean) as Number {
        if (hasUndoableGoal && score > 0) {
            return score - 1;
        }
        return score;
    }

    // True when a side has reached the limit with goals that can no longer be undone.
    // undoableGoalSide: true = left, false = right, null = no goal in its undo window.
    function isReached(leftScore as Number, rightScore as Number, undoableGoalSide as Boolean or Null) as Boolean {
        if (!isEnabled()) {
            return false;
        }
        var left = getCountedGoals(leftScore, undoableGoalSide != null && undoableGoalSide);
        var right = getCountedGoals(rightScore, undoableGoalSide != null && !undoableGoalSide);
        return left >= _goals || right >= _goals;
    }

    // Should the match end now? matchPhase is UrbanFootballMatch.PHASE_*.
    function shouldEnd(
        matchPhase as Number,
        leftScore as Number,
        rightScore as Number,
        undoableGoalSide as Boolean or Null,
        isCorrectingScore as Boolean
    ) as Boolean {
        if (matchPhase != UrbanFootballMatch.PHASE_PLAYING && matchPhase != UrbanFootballMatch.PHASE_BREAK) {
            return false;
        }
        if (isCorrectingScore) {
            return false;
        }
        return isReached(leftScore, rightScore, undoableGoalSide);
    }

    // Should a match that is over start again? Only one ended by this rule, once no team has reached
    // the limit any more: both scores under it, or the limit turned off. The view asks after a score
    // goes down and after the limit changes.
    function shouldReopen(matchEndReason as Number, leftScore as Number, rightScore as Number) as Boolean {
        if (matchEndReason != UrbanFootballMatch.END_REASON_GOAL_LIMIT) {
            return false;
        }
        if (!isEnabled()) {
            return true;
        }
        return leftScore < _goals && rightScore < _goals;
    }
}
