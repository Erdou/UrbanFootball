using Toybox.Lang;

// Phases and events shared by the match timer and the code that reacts to it.
module UrbanFootballMatch {
    const PHASE_PRE_MATCH = 0;
    const PHASE_PLAYING = 1;
    const PHASE_BREAK = 2;
    const PHASE_FINISHED = 3;

    const EVENT_PERIOD_START = 0;
    const EVENT_PRE_ALERT = 1;
    const EVENT_PERIOD_END = 2;
    const EVENT_MATCH_END = 3;
    // A match ended early by the goal limit starts again where it stopped (score corrected below the limit).
    const EVENT_MATCH_REOPEN = 4;
    // Added time on: the period's time is up, but it goes on until the referee whistles its end.
    const EVENT_PERIOD_TIME_UP = 5;

    // Why the match is over (PHASE_FINISHED).
    const END_REASON_NONE = 0;
    const END_REASON_TIME = 1;
    const END_REASON_GOAL_LIMIT = 2;
}

// Match clock split into periods, independent of the goalie timer and of the activity timer.
// Pure state: no drawing, no haptics, no navigation. Every time argument is a System.getTimer() value.
//
// Phases: PRE_MATCH -> PLAYING (period 1) -> BREAK -> PLAYING (period 2) -> ... -> FINISHED.
// With periodCount == 0 (count-up mode) the match goes PRE_MATCH -> PLAYING and never ends on its own.
// finishEarly() ends it from PLAYING or BREAK before its time (goal limit); reopen() takes such an
// early end back, to the phase and time where it stopped.
//
// Added time (an option of the format): a period whose time is up stays in PLAYING, past its length
// (EVENT_PERIOD_TIME_UP), until endPeriod() whistles its end; without it, the period ends on its own
// at zero. The time played then counts the added time, while getPlayedMs() keeps the regulation time.
//
// kickOff() and update() return the events that happened, in order, as [eventType, periodIndex] pairs.
// The caller dispatches them; this class never calls back into views.
//
// Two independent reasons hold the clock: the activity is paused (pause() / resume()), or the
// referee stopped the clock while the activity keeps recording (stopClock() / restartClock(), a
// stoppage, during a period only). It runs when neither holds it.
class UrbanFootballMatchTimer {

    // Guards the transition loop; a long-delayed update may cross several phases at once.
    const MAX_TRANSITIONS_PER_UPDATE = 16;

    var _periodCount = 0;
    var _periodMs = 0;
    var _breakMs = 0;
    var _preAlertMs = 0;
    // Added time: a period goes on past its length until endPeriod().
    var _addedTime = false;

    var _phase = UrbanFootballMatch.PHASE_PRE_MATCH;
    var _periodIndex = 0;
    // Time spent in the current phase before _runningSince.
    var _phaseElapsedMs = 0;
    // Clock reference while running; null while held (activity paused or stoppage).
    var _runningSince = null;
    var _preAlertDone = false;
    // Added time: the time-up event of the period being played has been given.
    var _timeUpDone = false;
    // Added time of the periods already whistled, to the millisecond (for the time played).
    var _addedSumMs = 0;
    // Added time stamped on a goal entered after the end of a period (break, full time): the last
    // added minute played, or null when the period ended without added time.
    var _endedAddedStampMs = null;
    var _endReason = UrbanFootballMatch.END_REASON_NONE;
    // Where an early end stopped the match (phase, time into it, pre-alert state), so that reopen()
    // can start it again from there. _earlyEndPhase is null unless the match ended early.
    var _earlyEndPhase = null;
    var _earlyEndElapsedMs = 0;
    var _earlyEndPreAlertDone = false;
    var _earlyEndTimeUpDone = false;
    // The activity is paused (between pause() and resume()).
    var _activityPaused = false;
    // A stoppage holds the clock (between stopClock() and restartClock()).
    var _stopped = false;
    // Stoppage time of this match, counted while the activity records: an activity pause during a
    // stoppage holds the clock anyway, so it is not counted as stoppage time.
    var _stoppageMs = 0;
    // Clock reference of the stoppage time while it counts; null otherwise.
    var _stoppageSince = null;

    function initialize() {
    }

    // Applies a match format. Ignored once the match has kicked off so a running match keeps its format.
    // addedTime: true when a period goes on past its length until the referee whistles its end.
    function configure(periodCount, periodSeconds, breakSeconds, preAlertSeconds, addedTime) as Void {
        if (_phase != UrbanFootballMatch.PHASE_PRE_MATCH) {
            return;
        }

        _periodCount = (periodCount != null && periodCount > 0) ? periodCount : 0;
        _periodMs = (periodSeconds != null && periodSeconds > 0) ? periodSeconds * 1000 : 0;
        _breakMs = (breakSeconds != null && breakSeconds > 0) ? breakSeconds * 1000 : 0;
        _preAlertMs = (preAlertSeconds != null && preAlertSeconds > 0) ? preAlertSeconds * 1000 : 0;
        _addedTime = (addedTime == true);
        if (_periodMs <= 0) {
            _periodCount = 0;
        }
    }

    // True when the match is split into timed periods; false keeps the count-up game time.
    function isPeriodMode() {
        return _periodCount > 0;
    }

    function getPeriodCount() {
        return _periodCount;
    }

    function getPhase() {
        return _phase;
    }

    // 1-based index of the current (or last played) period; 0 before kick-off.
    function getPeriodIndex() {
        return _periodIndex;
    }

    function isRunning() {
        return _runningSince != null;
    }

    function isFinished() {
        return _phase == UrbanFootballMatch.PHASE_FINISHED;
    }

    // END_REASON_TIME when the last period ran out, END_REASON_GOAL_LIMIT after finishEarly(),
    // END_REASON_NONE while the match is not over.
    function getEndReason() {
        return _endReason;
    }

    // True during a stoppage, whether the activity records or is paused.
    function isClockStopped() {
        return _stopped;
    }

    // True when a stoppage may start at nowMs: a period is being played and is not already over.
    // A period whose end is due but not yet processed by update() cannot be stopped.
    function canStopClock(nowMs) {
        return isPeriodMode()
            && _phase == UrbanFootballMatch.PHASE_PLAYING
            && !_stopped
            && getPhaseElapsedMs(nowMs) < _periodMs;
    }

    // Total stoppage time of the match, to the millisecond, the stoppage in progress included.
    function getStoppageMs(nowMs) {
        if (_stoppageSince == null) {
            return _stoppageMs;
        }
        return _stoppageMs + (nowMs - _stoppageSince);
    }

    function isFinalPeriod() {
        return _periodCount > 0 && _periodIndex >= _periodCount;
    }

    // True when the periods go on past their length until endPeriod() (the "Added time" answer).
    function isAddedTimeEnabled() {
        return isPeriodMode() && _addedTime;
    }

    // True while a period is played past its length (added time on): its time is up and it waits
    // for endPeriod(). A stoppage cannot happen then (canStopClock is false past the length).
    function isInAddedTime(nowMs) {
        return isAddedTimeEnabled()
            && _phase == UrbanFootballMatch.PHASE_PLAYING
            && getPhaseElapsedMs(nowMs) >= _periodMs;
    }

    // Added time of the period being played, to the millisecond; 0 outside added time.
    function getAddedTimeMs(nowMs) {
        if (!isInAddedTime(nowMs)) {
            return 0;
        }
        return getPhaseElapsedMs(nowMs) - _periodMs;
    }

    // True when the referee can whistle the end of the period now: it is in added time and the clock runs.
    function canEndPeriod(nowMs) {
        return isInAddedTime(nowMs) && !_stopped;
    }

    // True near the end of a period, and through its added time: the last share of the period equal to
    // the match length / 18 (5 minutes of a 90-minute match, 33 s of a 10-minute one), halves or not.
    function isPeriodEndNear(nowMs) {
        if (!isPeriodMode() || _phase != UrbanFootballMatch.PHASE_PLAYING) {
            return false;
        }
        var leadMs = (_periodMs * _periodCount) / 18;
        return getPhaseElapsedMs(nowMs) >= _periodMs - leadMs;
    }

    // Added time to stamp on a goal entered now, to the millisecond, or null for a goal in the regulation
    // time (getPlayedMs). Past the length of the period being played, the time into its added time;
    // after a whistled end (break, full time), 1 ms short of the added time it had, so the goal reads
    // as its last added minute; after a goal-limit end in added time, the added time it had then.
    function getGoalAddedMs(nowMs) {
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            return isInAddedTime(nowMs) ? getAddedTimeMs(nowMs) : null;
        }
        if (_phase == UrbanFootballMatch.PHASE_BREAK || _phase == UrbanFootballMatch.PHASE_FINISHED) {
            return _endedAddedStampMs;
        }
        return null;
    }

    function getPhaseElapsedMs(nowMs) {
        if (_runningSince == null) {
            return _phaseElapsedMs;
        }
        return _phaseElapsedMs + (nowMs - _runningSince);
    }

    function getPhaseDurationMs() {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH || _phase == UrbanFootballMatch.PHASE_PLAYING) {
            return _periodMs;
        }
        if (_phase == UrbanFootballMatch.PHASE_BREAK) {
            return _breakMs;
        }
        return 0;
    }

    // Whole seconds left in the current period or break, rounded up so 00:00 only shows at the transition.
    // Null in count-up mode.
    function getRemainingSeconds(nowMs) {
        if (!isPeriodMode()) {
            return null;
        }
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH) {
            return _periodMs / 1000;
        }
        if (_phase == UrbanFootballMatch.PHASE_FINISHED) {
            return 0;
        }

        var remainingMs = getPhaseDurationMs() - getPhaseElapsedMs(nowMs);
        if (remainingMs <= 0) {
            return 0;
        }
        return (remainingMs + 999) / 1000;
    }

    // Time played in the match, half-time breaks excluded: the periods already played plus the
    // current one. During a break or after full time it stays 1 ms short of the end of the period
    // just played, so it still reads as that period's last minute; after an early end it stays at the
    // time the match stopped. 0 before kick-off. In count-up mode it is the time since kick-off.
    function getPlayedMs(nowMs) {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH || _periodIndex < 1) {
            return 0;
        }

        var playedInPeriod = _periodMs;
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            playedInPeriod = getPhaseElapsedMs(nowMs);
        } else if (_phase == UrbanFootballMatch.PHASE_FINISHED && _earlyEndPhase == UrbanFootballMatch.PHASE_PLAYING) {
            playedInPeriod = _earlyEndElapsedMs;
        }
        if (isPeriodMode() && playedInPeriod > _periodMs - 1) {
            playedInPeriod = _periodMs - 1;
        }
        return ((_periodIndex - 1) * _periodMs) + playedInPeriod;
    }

    // Length of the match played so far, half-time breaks excluded, for a summary: like
    // getPlayedMs() but not held 1 ms short, so a finished 2 x 45 reads 90:00, and a period
    // already over counts in full during the break. With added time, the added time of every period
    // counts too (2 x 45 with 2:10 and 4:05 of added time reads 96:15). After a goal-limit end it
    // stops at the time the match stopped. 0 before kick-off.
    function getPlayedDurationMs(nowMs) {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH || _periodIndex < 1) {
            return 0;
        }

        var playedInPeriod = _periodMs;
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            playedInPeriod = getPhaseElapsedMs(nowMs);
        } else if (_phase == UrbanFootballMatch.PHASE_FINISHED && _earlyEndPhase == UrbanFootballMatch.PHASE_PLAYING) {
            // Goal-limit end during a period: the time played stops where the match stopped.
            playedInPeriod = _earlyEndElapsedMs;
        }
        if (playedInPeriod > _periodMs && !_addedTime) {
            playedInPeriod = _periodMs;
        }
        return ((_periodIndex - 1) * _periodMs) + _addedSumMs + playedInPeriod;
    }

    // Length of one period in whole seconds (0 in count-up mode).
    function getPeriodSeconds() {
        return _periodMs / 1000;
    }

    // Starts period 1 with the clock running.
    function kickOff(nowMs) as Lang.Array<Lang.Array<Lang.Number> > {
        var events = [] as Lang.Array<Lang.Array<Lang.Number> >;
        if (_phase != UrbanFootballMatch.PHASE_PRE_MATCH) {
            return events;
        }

        _periodIndex = 1;
        _runningSince = nowMs;
        _activityPaused = false;
        enterPhase(UrbanFootballMatch.PHASE_PLAYING, 0, nowMs);
        events.add([UrbanFootballMatch.EVENT_PERIOD_START, _periodIndex]);
        return events;
    }

    // Activity paused: holds the clock. Call update() first so a transition that is already due is
    // not lost. A stoppage in progress stays on, and its time stops counting.
    function pause(nowMs) as Void {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH) {
            return;
        }
        _activityPaused = true;
        holdClock(nowMs);
        foldStoppageTime(nowMs);
    }

    // Activity resumed: the clock runs again, unless a stoppage still holds it.
    function resume(nowMs) as Void {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH) {
            return;
        }
        _activityPaused = false;
        if (_stopped) {
            if (_stoppageSince == null) {
                _stoppageSince = nowMs;
            }
            return;
        }
        if (_runningSince == null) {
            _runningSince = nowMs;
        }
    }

    // Starts a stoppage at nowMs: the period clock holds its exact value until restartClock().
    // Returns false (nothing changed) when canStopClock(nowMs) is false.
    function stopClock(nowMs) {
        if (!canStopClock(nowMs)) {
            return false;
        }
        holdClock(nowMs);
        _stopped = true;
        if (!_activityPaused) {
            _stoppageSince = nowMs;
        }
        return true;
    }

    // Ends the stoppage at nowMs: the period clock goes on from the value it held. While the activity
    // is paused it stays held until resume(). Returns false when no stoppage is on.
    function restartClock(nowMs) {
        if (!_stopped) {
            return false;
        }
        foldStoppageTime(nowMs);
        _stopped = false;
        if (!_activityPaused && _runningSince == null) {
            _runningSince = nowMs;
        }
        return true;
    }

    function reset() as Void {
        _phase = UrbanFootballMatch.PHASE_PRE_MATCH;
        _periodIndex = 0;
        _phaseElapsedMs = 0;
        _runningSince = null;
        _preAlertDone = false;
        _timeUpDone = false;
        _addedSumMs = 0;
        _endedAddedStampMs = null;
        _endReason = UrbanFootballMatch.END_REASON_NONE;
        _earlyEndPhase = null;
        _earlyEndElapsedMs = 0;
        _earlyEndPreAlertDone = false;
        _earlyEndTimeUpDone = false;
        _activityPaused = false;
        _stopped = false;
        _stoppageMs = 0;
        _stoppageSince = null;
    }

    // Ends the match now, before its time (goal limit), from a period or a half-time break.
    // A transition already due at nowMs is applied first: a match whose time ran out at that moment
    // ends on time. Returns the events, like update(): the period end (when a period was being
    // played) then the match end. Nothing happens before kick-off or after the match is over.
    // A stoppage in progress ends with the match (its time is counted up to nowMs): after full time
    // the clock follows the activity only, as with a normal full time.
    function finishEarly(nowMs) as Lang.Array<Lang.Array<Lang.Number> > {
        var events = update(nowMs);
        if (_phase != UrbanFootballMatch.PHASE_PLAYING && _phase != UrbanFootballMatch.PHASE_BREAK) {
            return events;
        }

        _earlyEndPhase = _phase;
        _earlyEndElapsedMs = getPhaseElapsedMs(nowMs);
        _earlyEndPreAlertDone = _preAlertDone;
        _earlyEndTimeUpDone = _timeUpDone;
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            // A goal entered afterwards takes the minute in which the match ended, added time included.
            _endedAddedStampMs = isInAddedTime(nowMs) ? getAddedTimeMs(nowMs) : null;
        }
        if (_stopped) {
            foldStoppageTime(nowMs);
            _stopped = false;
        }
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            events.add([UrbanFootballMatch.EVENT_PERIOD_END, _periodIndex]);
        }
        _runningSince = _activityPaused ? null : nowMs;
        enterPhase(UrbanFootballMatch.PHASE_FINISHED, 0, nowMs);
        _endReason = UrbanFootballMatch.END_REASON_GOAL_LIMIT;
        events.add([UrbanFootballMatch.EVENT_MATCH_END, _periodIndex]);
        return events;
    }

    // True for a match ended by finishEarly(); a match that ran its time never starts again.
    function canReopen() {
        return _phase == UrbanFootballMatch.PHASE_FINISHED
            && _endReason == UrbanFootballMatch.END_REASON_GOAL_LIMIT
            && _earlyEndPhase != null;
    }

    // Takes an early end back: the match goes on in the period or break where it stopped, with the
    // time it had then (the time spent over is not counted, as if the clock had been stopped) and
    // the same pre-alert and time-up state (a period in added time goes on in it, without a second
    // time-up). The clock runs unless the activity is paused; a stoppage that was on
    // at the end is not restored (the match goes on in play).
    // Returns [EVENT_MATCH_REOPEN, periodIndex], or nothing when there is no early end to take back.
    function reopen(nowMs) as Lang.Array<Lang.Array<Lang.Number> > {
        var events = [] as Lang.Array<Lang.Array<Lang.Number> >;
        if (!canReopen()) {
            return events;
        }

        _phase = _earlyEndPhase;
        _phaseElapsedMs = _earlyEndElapsedMs;
        _preAlertDone = _earlyEndPreAlertDone;
        _timeUpDone = _earlyEndTimeUpDone;
        _runningSince = _activityPaused ? null : nowMs;
        _endReason = UrbanFootballMatch.END_REASON_NONE;
        _earlyEndPhase = null;
        _earlyEndElapsedMs = 0;
        _earlyEndPreAlertDone = false;
        _earlyEndTimeUpDone = false;
        events.add([UrbanFootballMatch.EVENT_MATCH_REOPEN, _periodIndex]);
        return events;
    }

    // The referee whistles the end of a period played in added time (canEndPeriod): the break starts
    // now with its full length, or full time when it was the last period. Returns the events, like
    // update(): the period end, then the next period's start (no break) or the match end. Nothing
    // happens outside added time. Call update() first so a transition already due is not lost.
    function endPeriod(nowMs) as Lang.Array<Lang.Array<Lang.Number> > {
        var events = [] as Lang.Array<Lang.Array<Lang.Number> >;
        if (!canEndPeriod(nowMs)) {
            return events;
        }

        var addedMs = getAddedTimeMs(nowMs);
        _addedSumMs += addedMs;
        // A goal entered after the whistle reads as the last added minute played.
        _endedAddedStampMs = (addedMs > 0) ? addedMs - 1 : null;
        events.add([UrbanFootballMatch.EVENT_PERIOD_END, _periodIndex]);
        if (isFinalPeriod()) {
            enterPhase(UrbanFootballMatch.PHASE_FINISHED, 0, nowMs);
            _endReason = UrbanFootballMatch.END_REASON_TIME;
            events.add([UrbanFootballMatch.EVENT_MATCH_END, _periodIndex]);
        } else if (_breakMs > 0) {
            enterPhase(UrbanFootballMatch.PHASE_BREAK, 0, nowMs);
        } else {
            startNextPeriod(0, nowMs, events);
        }
        return events;
    }

    // Folds the running time into the phase: the clock then holds its exact value.
    function holdClock(nowMs) as Void {
        if (_runningSince == null) {
            return;
        }
        _phaseElapsedMs = getPhaseElapsedMs(nowMs);
        _runningSince = null;
    }

    // Adds the stoppage time counted since _stoppageSince to the total and stops counting it.
    function foldStoppageTime(nowMs) as Void {
        if (_stoppageSince == null) {
            return;
        }
        _stoppageMs += nowMs - _stoppageSince;
        _stoppageSince = null;
    }

    // Advances through every transition that is due at nowMs. Time past a boundary carries over
    // into the next phase, so a late tick never shifts the rest of the match.
    function update(nowMs) as Lang.Array<Lang.Array<Lang.Number> > {
        var events = [] as Lang.Array<Lang.Array<Lang.Number> >;
        if (!isPeriodMode()) {
            return events;
        }

        for (var i = 0; i < MAX_TRANSITIONS_PER_UPDATE; i += 1) {
            if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
                var elapsedMs = getPhaseElapsedMs(nowMs);
                if (!_preAlertDone && _preAlertMs > 0 && _preAlertMs < _periodMs) {
                    if (elapsedMs >= (_periodMs - _preAlertMs) && elapsedMs < _periodMs) {
                        _preAlertDone = true;
                        events.add([UrbanFootballMatch.EVENT_PRE_ALERT, _periodIndex]);
                    }
                }
                if (elapsedMs < _periodMs) {
                    break;
                }

                // A warning that was never shown is stale once the period is over.
                _preAlertDone = true;
                if (_addedTime) {
                    // The period goes on in added time until endPeriod().
                    if (!_timeUpDone) {
                        _timeUpDone = true;
                        events.add([UrbanFootballMatch.EVENT_PERIOD_TIME_UP, _periodIndex]);
                    }
                    break;
                }
                _endedAddedStampMs = null;
                var periodOverflowMs = elapsedMs - _periodMs;
                events.add([UrbanFootballMatch.EVENT_PERIOD_END, _periodIndex]);
                if (isFinalPeriod()) {
                    enterPhase(UrbanFootballMatch.PHASE_FINISHED, periodOverflowMs, nowMs);
                    _endReason = UrbanFootballMatch.END_REASON_TIME;
                    events.add([UrbanFootballMatch.EVENT_MATCH_END, _periodIndex]);
                    break;
                }

                if (_breakMs > 0) {
                    enterPhase(UrbanFootballMatch.PHASE_BREAK, periodOverflowMs, nowMs);
                } else {
                    startNextPeriod(periodOverflowMs, nowMs, events);
                }
            } else if (_phase == UrbanFootballMatch.PHASE_BREAK) {
                var breakElapsedMs = getPhaseElapsedMs(nowMs);
                if (breakElapsedMs < _breakMs) {
                    break;
                }
                startNextPeriod(breakElapsedMs - _breakMs, nowMs, events);
            } else {
                break;
            }
        }

        return events;
    }

    function startNextPeriod(overflowMs, nowMs, events) as Void {
        _periodIndex += 1;
        enterPhase(UrbanFootballMatch.PHASE_PLAYING, overflowMs, nowMs);
        events.add([UrbanFootballMatch.EVENT_PERIOD_START, _periodIndex]);
    }

    function enterPhase(phase, overflowMs, nowMs) as Void {
        _phase = phase;
        _phaseElapsedMs = overflowMs;
        if (_runningSince != null) {
            _runningSince = nowMs;
        }
        if (phase == UrbanFootballMatch.PHASE_PLAYING) {
            _preAlertDone = false;
            _timeUpDone = false;
            _endedAddedStampMs = null;
        }
    }
}
