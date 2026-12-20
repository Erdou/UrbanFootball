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
}

// Match clock split into periods, independent of the goalie timer and of the activity timer.
// Pure state: no drawing, no haptics, no navigation. Every time argument is a System.getTimer() value.
//
// Phases: PRE_MATCH -> PLAYING (period 1) -> BREAK -> PLAYING (period 2) -> ... -> FINISHED.
// With periodCount == 0 (count-up mode) the match goes PRE_MATCH -> PLAYING and never ends on its own.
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

    var _phase = UrbanFootballMatch.PHASE_PRE_MATCH;
    var _periodIndex = 0;
    // Time spent in the current phase before _runningSince.
    var _phaseElapsedMs = 0;
    // Clock reference while running; null while held (activity paused or stoppage).
    var _runningSince = null;
    var _preAlertDone = false;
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
    function configure(periodCount, periodSeconds, breakSeconds, preAlertSeconds) as Void {
        if (_phase != UrbanFootballMatch.PHASE_PRE_MATCH) {
            return;
        }

        _periodCount = (periodCount != null && periodCount > 0) ? periodCount : 0;
        _periodMs = (periodSeconds != null && periodSeconds > 0) ? periodSeconds * 1000 : 0;
        _breakMs = (breakSeconds != null && breakSeconds > 0) ? breakSeconds * 1000 : 0;
        _preAlertMs = (preAlertSeconds != null && preAlertSeconds > 0) ? preAlertSeconds * 1000 : 0;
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
    // just played, so it still reads as that period's last minute. 0 before kick-off.
    function getPlayedMs(nowMs) {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH || _periodIndex < 1) {
            return 0;
        }

        var playedInPeriod = _periodMs - 1;
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            var elapsedMs = getPhaseElapsedMs(nowMs);
            if (elapsedMs < playedInPeriod) {
                playedInPeriod = elapsedMs;
            }
        }
        return ((_periodIndex - 1) * _periodMs) + playedInPeriod;
    }

    // Length of the match played so far, half-time breaks excluded, for a summary: like
    // getPlayedMs() but not held 1 ms short, so a finished 2 x 45 reads 90:00, and a period
    // already over counts in full during the break. 0 before kick-off.
    function getPlayedDurationMs(nowMs) {
        if (_phase == UrbanFootballMatch.PHASE_PRE_MATCH || _periodIndex < 1) {
            return 0;
        }

        var playedInPeriod = _periodMs;
        if (_phase == UrbanFootballMatch.PHASE_PLAYING) {
            var elapsedMs = getPhaseElapsedMs(nowMs);
            if (elapsedMs < playedInPeriod) {
                playedInPeriod = elapsedMs;
            }
        }
        return ((_periodIndex - 1) * _periodMs) + playedInPeriod;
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
        _activityPaused = false;
        _stopped = false;
        _stoppageMs = 0;
        _stoppageSince = null;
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
                var periodOverflowMs = elapsedMs - _periodMs;
                events.add([UrbanFootballMatch.EVENT_PERIOD_END, _periodIndex]);
                if (isFinalPeriod()) {
                    enterPhase(UrbanFootballMatch.PHASE_FINISHED, periodOverflowMs, nowMs);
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
        }
    }
}
