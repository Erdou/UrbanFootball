import Toybox.Lang;
using Toybox.Activity;
using Toybox.Application;
using Toybox.Attention;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

// What UP / DOWN (or a tap on a half) does in the referee picker. START walks through the enabled
// actions in this order (see getRefereeActions); a new action only needs a value and a place there.
enum {
    REFEREE_ACTION_FOUL_ADD = 0,
    REFEREE_ACTION_EXCLUSION = 1,
    REFEREE_ACTION_FOUL_REMOVE = 2
}

class UrbanFootballActivityView extends WatchUi.View {

    const GOALIE_ALERT_PULSE_INTERVAL_MS = 900;
    const GOALIE_ALERT_PULSE_DURATION_MS = 80;
    const GOALIE_ALERT_PULSE_STRENGTH = 30;
    // VibeProfile takes (duty cycle %, length ms): two firm buzzes played once,
    // unlike the short repeating overtime tick.
    const GOALIE_PRE_ALERT_DUTY_CYCLE = 100;
    const GOALIE_PRE_ALERT_BUZZ_MS = 150;
    const GOALIE_PRE_ALERT_GAP_MS = 100;
    const START_ANIMATION_DURATION_MS = 1400;
    const PAUSE_ANIMATION_DURATION_MS = 900;
    const SCORE_UNDO_WINDOW_MS = 3000;
    // How long an exclusion start, a foul or a manual goalie reset can be undone, like a goal.
    const EXCLUSION_UNDO_WINDOW_MS = 3000;
    const FOUL_UNDO_WINDOW_MS = 3000;
    const GOALIE_RESET_UNDO_WINDOW_MS = 3000;
    const SCORE_ADJUST_MODE_TIMEOUT_MS = 5000;
    const EXCLUSION_PICKER_TIMEOUT_MS = 5000;
    // End-of-exclusion alert: three long buzzes (about 1.3 s), unlike any other cue in the app.
    const EXCLUSION_END_BUZZ_MS = 350;
    const EXCLUSION_END_BUZZ_GAP_MS = 150;
    const EXCLUSION_END_ALERT_MS = 1350;
    // Silence kept between two queued end alerts so each ended exclusion is felt separately.
    const EXCLUSION_END_ALERT_SPACING_MS = 400;
    // Foul limit alert: one long buzz then two short ones (about 1.1 s), unlike any other cue.
    const FOUL_LIMIT_LONG_BUZZ_MS = 600;
    const FOUL_LIMIT_SHORT_BUZZ_MS = 120;
    const FOUL_LIMIT_BUZZ_GAP_MS = 120;
    const FOUL_LIMIT_ALERT_MS = 1080;
    // How long the lap fields keep a closed lap's score after the lap is closed (see closeScoredLap).
    const LAP_FIELDS_HOLD_MS = 2000;
    // Match alerts are a run of pulses, one per refresh tick, so they read the same on every device
    // (some Forerunners ignore vibration patterns) and pre-empt goalie overtime pulses while they run.
    // Levels rank the alerts when several transitions land on the same tick.
    const MATCH_ALERT_NONE = 0;
    const MATCH_ALERT_PRE = 1;
    const MATCH_ALERT_PERIOD_START = 2;
    const MATCH_ALERT_PERIOD_END = 3;
    const MATCH_ALERT_FULL_TIME = 4;
    const MATCH_ALERT_STRENGTH = 100;
    const MATCH_PRE_ALERT_PULSES = 2;
    const MATCH_PRE_ALERT_PULSE_MS = 300;
    const MATCH_PERIOD_START_PULSES = 1;
    const MATCH_PERIOD_START_PULSE_MS = 800;
    const MATCH_PERIOD_END_PULSES = 3;
    const MATCH_PERIOD_END_PULSE_MS = 600;
    const MATCH_END_PULSES = 5;
    const MATCH_END_PULSE_MS = 600;
    // Added time shown at most as +99:59, so the line never grows; the time played keeps counting.
    const ADDED_TIME_DISPLAY_MAX_SECONDS = 5999;
    // During the added time of a period that is not the last, the game line (or the timer layout's
    // label) shows how to whistle its end for ADDED_TIME_HINT_SECONDS of every ADDED_TIME_HINT_CYCLE_SECONDS,
    // starting when the time is up.
    const ADDED_TIME_HINT_CYCLE_SECONDS = 6;
    const ADDED_TIME_HINT_SECONDS = 2;
    // Share of the screen width the reminder may take in the smallest font. A longer one (Instinct, long
    // languages) shows in two parts, one after the other: how to whistle, then what it starts.
    const ADDED_TIME_HINT_WIDTH_PERCENT = 84;

    var scoreA = 0;
    var scoreB = 0;
    var goalieTimerStart = 0;
    var goalieTimerEnabled = true;
    var goalieTimerDurationSeconds = 420;

    var session = null;
    var isRecording = false;
    var activityStarted = false;
    var goalTimeline = null;
    var _fitContributor = null;

    // Finished matches of this activity; scoreA / scoreB stay the score of the match being played.
    var matchHistory = null;
    // Session timer value at the current match's kick-off; the game clock counts from here
    // (0 for the first match when there is no warm-up).
    var _kickOffTimerMs = 0;
    // While set, the lap fields keep the score of the lap just closed (see closeScoredLap).
    var _lapFieldsHeldUntil = null;
    // Warm-up: the session records but the match (game clock, goalie timer, scoring) waits for kick-off.
    var _warmUpActive = false;
    // When the view last left the screen (another screen, or a system overlay on top): a key press
    // that went down before then is no longer the match screen's.
    var lastHiddenAt = null;

    var _footIcon = null;
    // Takes the ball's place near the end of a period and through its added time (match timer on).
    var _whistleIcon = null;
    // "Hold START: half-time", or its touch version on watches without UP and DOWN buttons.
    var _addedTimeHint = null;
    var _addedTimeHintParts as Array<String> or Null = null;
    var _gameTimeLabel = null;
    var _gameTimeSeparator = null;
    var _goalieTimePrefix = null;
    var _preStartTitle = null;
    var _matchPeriodLabel = null;
    var _matchBreakLabel = null;
    var _matchFullTimeLabel = null;
    var _goalLimitLabel = null;
    var _matchStoppedLabel = null;
    var _startAnimationUntil = null;
    // True from triggerStartAnimation() until its timer has fired (30 ms after the overlay ends).
    var _startAnimationTimerPending = false;
    var _pauseAnimationUntil = null;
    var _lastGoalieAlertAt = null;
    var _goaliePreAlertArmed = false;
    var _goaliePreAlertFired = false;
    var _goaliePreAlertThresholdSeconds = 0;
    var _goaliePausedRemainingSeconds = null;
    // Goalie time already run when a period ended, to the millisecond, so the countdown restarts
    // with the same sub-second phase after the break. Null unless frozen by the match timer.
    var _goalieFrozenElapsedMs = null;
    // Goal, exclusion and goalie reset that can still be undone, with what undoing them puts back.
    var _undo as UrbanFootballUndoModel;
    var _scoreAdjustModeSide = null;
    var _scoreAdjustModeExpiresAt = null;
    var _exclusionPickerExpiresAt = null;
    var _pendingExclusionEndAlerts = 0;
    var _exclusionEndAlertPlayingUntil = null;
    var _nextExclusionEndAlertAt = null;
    var _exclusionPickerLabel = null;
    var _exclusionScoreAdjustHint = null;
    var _exclusions as UrbanFootballExclusionModel;
    // Referee picker action shown while the picker is open (REFEREE_ACTION_*).
    var _pickerAction = REFEREE_ACTION_EXCLUSION;
    var _fouls as UrbanFootballFoulModel;
    var _foulLimitAlertPlayingUntil = null;
    var _foulAddPickerLabel = null;
    var _foulRemovePickerLabel = null;
    var _foulScoreAdjustHint = null;
    var _matchTimer;
    var _matchAlertPulsesLeft = 0;
    var _matchAlertPulseMs = 0;
    var _requestedMatchAlert = MATCH_ALERT_NONE;
    // Set by the match hooks when the current batch of transitions closes a period lap.
    var _periodLapRequested = false;
    // True while the events of a whistled period end are dispatched: the hold that whistled already
    // gave its own vibration, and the end alert was felt when the time was up.
    var _whistleEnd = false;
    // A period lap that could not close because the activity was paused (a goal-limit end during a
    // pause): it closes at the resume, which gives the lap the same timer time.
    var _periodLapPending = false;
    // Latest format requested by the App, kept for the next match of the activity.
    var _matchFormat = null;
    // "First to N goals" (off by default): ends the match before its time when a team reaches N.
    var _goalLimit as UrbanFootballGoalLimitModel;
    // Count-up mode only: game time at which the goal limit ended the match. Goals entered after
    // that are stamped with it, as goals after full time get the last minute of a timed match.
    var _countUpEndGameTimeMs = null;
    // "Winner stays" (off by default): teams, queue and wins of the activity. Created the first time
    // the mode is turned on; always null on monochrome builds, which leave the mode out.
    var _winnerStays = null;

    var _refreshTimer;
    var _startAnimationTimer;
    var _pauseAnimationTimer;
    // Repaints when the next undo record expires (goal, exclusion or goalie reset).
    var _undoTimer;
    var _scoreAdjustModeTimer;

    var _heartRateRenderer;
    var _preStartRenderer;
    var _mainScreenRenderer;
    var _clockRenderer;
    var _matchPalette = null;
    var _lowPowerRenderer;
    var _burnInProtected = false;
    var _warmUpHeaderPalette = null;
    var _warmUpRenderer;
    var _warmUpTitle = null;
    var _warmUpKickOffHint = null;

    function initialize() {
        View.initialize();

        goalieTimerStart = System.getTimer();
        goalTimeline = new UrbanFootballGoalTimelineModel();
        matchHistory = new UrbanFootballMatchHistoryModel();
        _footIcon = WatchUi.loadResource(Rez.Drawables.FootIconScore) as Graphics.BitmapType;
        _whistleIcon = WatchUi.loadResource(Rez.Drawables.WhistleIconScore) as Graphics.BitmapType;
        var buttons = System.getDeviceSettings().inputButtons;
        if (((buttons & System.BUTTON_INPUT_UP) != 0) && ((buttons & System.BUTTON_INPUT_DOWN) != 0)) {
            _addedTimeHint = WatchUi.loadResource(Rez.Strings.addedTimeHintStart);
        } else {
            _addedTimeHint = WatchUi.loadResource(Rez.Strings.addedTimeHintTouch);
        }
        _gameTimeLabel = WatchUi.loadResource(Rez.Strings.gameTimeLabel);
        _gameTimeSeparator = WatchUi.loadResource(Rez.Strings.gameTimeSeparator);
        _goalieTimePrefix = WatchUi.loadResource(Rez.Strings.goalieTimePrefix);
        _preStartTitle = WatchUi.loadResource(Rez.Strings.preStartTitle);
        _exclusionPickerLabel = WatchUi.loadResource(Rez.Strings.exclusionPickerLabel);
        _exclusionScoreAdjustHint = WatchUi.loadResource(Rez.Strings.exclusionScoreAdjustHint);
        _exclusions = new UrbanFootballExclusionModel();
        _fouls = new UrbanFootballFoulModel();
        _foulAddPickerLabel = WatchUi.loadResource(Rez.Strings.foulAddPickerLabel);
        _foulRemovePickerLabel = WatchUi.loadResource(Rez.Strings.foulRemovePickerLabel);
        _foulScoreAdjustHint = WatchUi.loadResource(Rez.Strings.foulScoreAdjustHint);
        _undo = new UrbanFootballUndoModel();
        _warmUpTitle = WatchUi.loadResource(Rez.Strings.warmUpTitle);
        _warmUpKickOffHint = WatchUi.loadResource(Rez.Strings.warmUpKickOffHint);
        _matchPeriodLabel = WatchUi.loadResource(Rez.Strings.matchPeriodLabel);
        _matchBreakLabel = WatchUi.loadResource(Rez.Strings.matchBreakLabel);
        _matchFullTimeLabel = WatchUi.loadResource(Rez.Strings.matchFullTimeLabel);
        _goalLimitLabel = WatchUi.loadResource(Rez.Strings.goalLimitTitle);
        _matchStoppedLabel = WatchUi.loadResource(Rez.Strings.matchStoppedLabel);
        _matchTimer = new UrbanFootballMatchTimer();
        _goalLimit = new UrbanFootballGoalLimitModel();

        _heartRateRenderer = new UrbanFootballHeartRateRenderer();
        _preStartRenderer = new UrbanFootballPreStartRenderer();
        _mainScreenRenderer = new UrbanFootballMainScreenRenderer();
        _clockRenderer = new UrbanFootballClockRenderer();
        _lowPowerRenderer = new UrbanFootballLowPowerRenderer();

        var deviceSettings = System.getDeviceSettings();
        if (deviceSettings has :requiresBurnInProtection) {
            _burnInProtected = deviceSettings.requiresBurnInProtection;
        }
        _warmUpRenderer = new UrbanFootballWarmUpRenderer();

        _refreshTimer = new Timer.Timer();
        _refreshTimer.start(method(:onTimerTick), 1000, true);

        _startAnimationTimer = new Timer.Timer();
        _pauseAnimationTimer = new Timer.Timer();
        _undoTimer = new Timer.Timer();
        _scoreAdjustModeTimer = new Timer.Timer();
    }

    function onTimerTick() as Void {
        // Central heartbeat for time-based UI updates, match transitions and alert vibrations.
        maybeExpireUndoRecords();
        maybeExpireScoreAdjustMode();
        maybeExpireExclusionPicker();
        dispatchMatchEvents(_matchTimer.update(System.getTimer()));
        maybeEndMatchAtGoalLimit();
        syncExclusionClock();
        // Exclusion alerts go first; match pulses wait for them, and goalie pre-alerts and
        // overtime pulses wait for both.
        maybeAlertExclusionEnd();
        maybeReleaseLapFields();
        if (!maybePulseMatchAlert()) {
            maybeGoaliePreAlert();
            maybePulseGoalieAlert();
        }
        WatchUi.requestUpdate();
    }

    // matchMinutes is the total length, split equally between the periods (45 min in halves = 2 x 22:30).
    // addedTime: a period goes on past its length until its end is whistled (hold START).
    // Takes effect before kick-off only; a running match keeps the format it started with.
    function configureMatchTimer(periodCount, matchMinutes, breakMinutes, preAlertMinutes, addedTime) as Void {
        var periodSeconds = 0;
        if (periodCount > 0) {
            periodSeconds = (matchMinutes * 60) / periodCount;
        }
        _matchFormat = [periodCount, periodSeconds, breakMinutes * 60, preAlertMinutes * 60, addedTime ? 1 : 0];
        _matchTimer.configure(periodCount, periodSeconds, breakMinutes * 60, preAlertMinutes * 60, addedTime);
    }

    function isMatchPeriodMode() {
        return _matchTimer.isPeriodMode();
    }

    function isMatchFinished() {
        return _matchTimer.isFinished();
    }

    // UrbanFootballMatch.END_REASON_*: time, goal limit, or none while the match is not over.
    function getMatchEndReason() {
        return _matchTimer.getEndReason();
    }

    // The match line (period, break, full time) replaces the game time with the match timer on, and
    // also once the goal limit has ended a count-up match ("Full time").
    function showsMatchLine() {
        return _matchTimer.isPeriodMode() || _matchTimer.isFinished();
    }

    // Goals a team needs to end the match (0 = off). Applies to the match being played at once: a
    // limit already reached ends it at the next check (same rule as a goal), and a limit raised above
    // the score or turned off after a goal-limit end puts the match back on, like a score correction.
    function configureGoalLimit(goals) as Void {
        _goalLimit.setGoals(goals);
        maybeReopenMatchAfterCorrection();
    }

    function getGoalLimit() {
        return _goalLimit.getGoals();
    }

    // Pre-start reminder ("Goal limit: 2"): a limit kept from an earlier session must not end a
    // match by surprise. Null while the limit is off.
    function formatGoalLimitLine() {
        if (!_goalLimit.isEnabled()) {
            return null;
        }
        return formatTimeLine(_goalLimitLabel, _goalLimit.getGoals().toString());
    }

    // Side of the goal that can still be undone (true = left), or null. The goal limit does not
    // count that goal yet.
    function getUndoableGoalSide() {
        if (!isScoreUndoWindowActive()) {
            return null;
        }
        return _undo.isTeamLeft();
    }

    // Ends the match once a team has reached the goal limit with goals that can no longer be undone,
    // and not while Score Adjust Mode is correcting the score. Checked on every refresh and when the
    // undo window or Score Adjust Mode closes. Same end as a full time on the clock: hooks, alert,
    // goalie timer and exclusions frozen; the activity keeps recording.
    function maybeEndMatchAtGoalLimit() as Void {
        if (!_goalLimit.shouldEnd(_matchTimer.getPhase(), scoreA, scoreB, getUndoableGoalSide(), isScoreAdjustModeActive())) {
            return;
        }

        var countUpEndGameTimeMs = null;
        if (!_matchTimer.isPeriodMode()) {
            countUpEndGameTimeMs = getCurrentGameTimeMs(Activity.getActivityInfo());
        }
        dispatchMatchEvents(_matchTimer.finishEarly(System.getTimer()));
        if (_matchTimer.getEndReason() == UrbanFootballMatch.END_REASON_GOAL_LIMIT) {
            _countUpEndGameTimeMs = countUpEndGameTimeMs;
        }
        syncExclusionClock();
    }

    // After a score goes down or the limit changes: a match the goal limit had ended goes on if no
    // team has reached the limit any more (goal disallowed, limit raised or off), from where it stopped.
    function maybeReopenMatchAfterCorrection() as Void {
        if (!_goalLimit.shouldReopen(_matchTimer.getEndReason(), scoreA, scoreB)) {
            return;
        }

        dispatchMatchEvents(_matchTimer.reopen(System.getTimer()));
        syncExclusionClock();
    }

    function kickOffMatch() as Void {
        dispatchMatchEvents(_matchTimer.kickOff(System.getTimer()));
    }

    function pauseMatchTimer() as Void {
        var now = System.getTimer();
        // Settle a transition that is already due so it is not held until resume.
        // Its alert pulses start on the next tick, after the pause cue.
        dispatchMatchEvents(_matchTimer.update(now));
        _matchTimer.pause(now);
    }

    // Call once the session records again: a period lap left pending by a pause closes now.
    function resumeMatchTimer() as Void {
        _matchTimer.resume(System.getTimer());
        if (_periodLapPending) {
            _periodLapPending = false;
            closeScoredLap();
        }
    }

    // True during a stoppage: the match clock is stopped while the activity keeps recording.
    function isMatchClockStopped() {
        return _matchTimer.isClockStopped();
    }

    // True when the match clock can be stopped now: recording, and a period being played.
    function canStopMatchClock() {
        return activityStarted && isRecording && _matchTimer.canStopClock(System.getTimer());
    }

    // Starts a stoppage. A transition already due is settled first, so a period that has just ended
    // is not stopped; then the match clock, the goalie timer and the exclusions stop at the same instant.
    // Returns false (nothing stopped) when no period is being played.
    function stopMatchClock() {
        var now = System.getTimer();
        dispatchMatchEvents(_matchTimer.update(now));
        if (!activityStarted || !isRecording || !_matchTimer.stopClock(now)) {
            return false;
        }
        onMatchClockStopped(now);
        return true;
    }

    // True while a period is played past its length (added time) and the activity records: a hold of
    // START (or of the match clock on watches without UP and DOWN buttons) whistles its end.
    function canWhistlePeriodEnd() {
        return activityStarted && isRecording && _matchTimer.canEndPeriod(System.getTimer());
    }

    // True when a touch lands on the whistle shown near the end of a period and through its added time.
    // Without added time the whistle is only a sign: touches there score as anywhere else.
    function isWhistleTouched(x, y, width) {
        return _matchTimer.isAddedTimeEnabled()
            && _matchTimer.isPeriodEndNear(System.getTimer())
            && _mainScreenRenderer.isIconTouched(x, y, width, _whistleIcon);
    }

    // True during the added time of the last period: once paused, Save or a new match closes the
    // match as full time would.
    function isInFinalAddedTime() {
        return _matchTimer.isFinalPeriod() && _matchTimer.isInAddedTime(System.getTimer());
    }

    // The referee whistles the end of a period played in added time: the break starts now, with its
    // full length, or full time after the last period. A transition already due is settled first.
    // The goalie timer and the exclusions stop at that instant, and the period's lap closes. The hold
    // gives its own vibration: the end alert was felt when the time was up. Returns false (nothing
    // changed) outside added time.
    function whistlePeriodEnd() {
        var now = System.getTimer();
        dispatchMatchEvents(_matchTimer.update(now));
        if (!activityStarted || !isRecording || !_matchTimer.canEndPeriod(now)) {
            return false;
        }
        _whistleEnd = true;
        dispatchMatchEvents(_matchTimer.endPeriod(now));
        _whistleEnd = false;
        syncExclusionClockAt(now);
        return true;
    }

    // Ends the stoppage: everything it stopped goes on from the same instant. Returns false when none is on.
    function restartMatchClock() {
        var now = System.getTimer();
        if (!isRecording || !_matchTimer.restartClock(now)) {
            return false;
        }
        onMatchClockRestarted(now);
        return true;
    }

    function resetMatchTimer() as Void {
        _matchTimer.reset();
        _matchAlertPulsesLeft = 0;
        _countUpEndGameTimeMs = null;
        _periodLapPending = false;
    }

    // "New match" in the same activity: the latest format starts again from its first period.
    function restartMatchTimer() as Void {
        var now = System.getTimer();
        resetMatchTimer();
        if (_matchFormat != null) {
            var format = _matchFormat as Lang.Array<Lang.Number>;
            _matchTimer.configure(format[0], format[1], format[2], format[3], format[4] == 1);
        }
        dispatchMatchEvents(_matchTimer.kickOff(now));
        if (!isRecording) {
            _matchTimer.pause(now);
        }
    }

    function dispatchMatchEvents(events as Lang.Array<Lang.Array<Lang.Number> >) as Void {
        _requestedMatchAlert = MATCH_ALERT_NONE;
        _periodLapRequested = false;
        for (var i = 0; i < events.size(); i += 1) {
            var event = events[i];
            var eventType = event[0];
            var periodIndex = event[1];
            if (eventType == UrbanFootballMatch.EVENT_PERIOD_START) {
                onMatchPeriodStarted(periodIndex);
            } else if (eventType == UrbanFootballMatch.EVENT_PRE_ALERT) {
                onMatchPreAlert(periodIndex);
            } else if (eventType == UrbanFootballMatch.EVENT_PERIOD_END) {
                // The last period, or the one the goal limit ended the match in (the match end follows it).
                var endsMatch = periodIndex >= _matchTimer.getPeriodCount()
                    || ((i + 1) < events.size() && events[i + 1][0] == UrbanFootballMatch.EVENT_MATCH_END);
                onMatchPeriodEnded(periodIndex, endsMatch);
            } else if (eventType == UrbanFootballMatch.EVENT_MATCH_END) {
                onMatchFinished();
            } else if (eventType == UrbanFootballMatch.EVENT_MATCH_REOPEN) {
                onMatchReopened(periodIndex);
            } else if (eventType == UrbanFootballMatch.EVENT_PERIOD_TIME_UP) {
                onMatchPeriodTimeUp(periodIndex);
            }
        }

        // One lap per batch: when a period end and the next kick-off land on the same tick (0-minute
        // break, or a whole break between two refreshes), no empty lap is recorded for the break.
        if (_periodLapRequested && !closeScoredLap() && activityStarted && !isRecording) {
            // Only a goal-limit end can come while paused (the match clock is paused): its lap
            // closes at the resume.
            _periodLapPending = true;
        }

        // One alert per batch: the most important transition wins (a 0-minute break ends one period
        // and starts the next on the same tick).
        if (_requestedMatchAlert != MATCH_ALERT_NONE) {
            startMatchAlert(_requestedMatchAlert);
        }
    }

    // Match hooks, called in order for every transition. Features that act per period
    // (laps, foul counts, side switch, end-of-match summary) belong here.
    function onMatchPeriodStarted(periodIndex) as Void {
        // Accumulated fouls count per period: the next period starts from zero.
        _fouls.startPeriod(periodIndex);
        if (periodIndex > 1) {
            releaseGoalieTimerForMatch();
            requestMatchAlert(MATCH_ALERT_PERIOD_START);
            // The break keeps its own lap.
            requestPeriodLap();
        }
    }

    function onMatchPreAlert(periodIndex) as Void {
        requestMatchAlert(MATCH_ALERT_PRE);
    }

    // Added time: the period's time is up and play goes on until its end is whistled. Same alert as
    // the end of the period without added time; nothing else stops (goalie timer, exclusions, lap).
    function onMatchPeriodTimeUp(periodIndex) as Void {
        requestMatchAlert(periodIndex >= _matchTimer.getPeriodCount() ? MATCH_ALERT_FULL_TIME : MATCH_ALERT_PERIOD_END);
    }

    function onMatchPeriodEnded(periodIndex, isFinalPeriod) as Void {
        freezeGoalieTimerForMatch();
        // Every period keeps its own lap; after the last one, the time until Save or New match does too.
        requestPeriodLap();
        if (!isFinalPeriod && !_whistleEnd) {
            requestMatchAlert(MATCH_ALERT_PERIOD_END);
        }
    }

    // Full time, on the clock (or whistled after the added time) or at the goal limit
    // (getMatchEndReason() tells which).
    function onMatchFinished() as Void {
        if (!_whistleEnd) {
            requestMatchAlert(MATCH_ALERT_FULL_TIME);
        }
        // The time after the match gets its own lap: the period end already asked for it in the same
        // batch, except after a goal-limit end during the half-time break, where it closes the break lap.
        requestPeriodLap();
    }

    // A match the goal limit had ended goes on (score corrected under the limit): back in the period
    // or the break where it stopped, with the period-start pulse. No lap: the one opened at the end
    // goes on until the period really ends, so the period is split in two laps at the moment of the
    // end rather than leaving a lap of a few seconds. A lap still pending from an end during the same
    // pause is dropped.
    function onMatchReopened(periodIndex) as Void {
        _countUpEndGameTimeMs = null;
        _periodLapPending = false;
        if (_matchTimer.getPhase() == UrbanFootballMatch.PHASE_PLAYING) {
            resumeGoalieTimerAfterReopen();
        }
        requestMatchAlert(MATCH_ALERT_PERIOD_START);
    }

    // Stoppage hooks: the ball is out of play, like during the half-time break. The goalie timer and
    // the exclusions stop and restart at the exact instant of the command.
    function onMatchClockStopped(nowMs) as Void {
        if (_goaliePausedRemainingSeconds == null) {
            freezeGoalieTimerAt(nowMs);
        }
        syncExclusionClockAt(nowMs);
    }

    function onMatchClockRestarted(nowMs) as Void {
        releaseGoalieTimerAt(nowMs);
        syncExclusionClockAt(nowMs);
    }

    // A match played in halves gets one FIT lap per period and one per break, so heart rate and
    // distance read per period in Garmin Connect; the lap fields keep the match score at the end of
    // each lap. A match in one period, or without the match timer, records no extra lap.
    // The lap closes on the refresh tick that sees the transition, up to a second after it.
    function requestPeriodLap() as Void {
        if (_matchTimer.getPeriodCount() > 1) {
            _periodLapRequested = true;
        }
    }

    function requestMatchAlert(level) as Void {
        if (level > _requestedMatchAlert) {
            _requestedMatchAlert = level;
        }
    }

    // Replaces an alert still running from an earlier tick. Pulses are played by onTimerTick().
    function startMatchAlert(level) as Void {
        if (level == MATCH_ALERT_PRE) {
            _matchAlertPulsesLeft = MATCH_PRE_ALERT_PULSES;
            _matchAlertPulseMs = MATCH_PRE_ALERT_PULSE_MS;
        } else if (level == MATCH_ALERT_PERIOD_START) {
            _matchAlertPulsesLeft = MATCH_PERIOD_START_PULSES;
            _matchAlertPulseMs = MATCH_PERIOD_START_PULSE_MS;
        } else if (level == MATCH_ALERT_PERIOD_END) {
            _matchAlertPulsesLeft = MATCH_PERIOD_END_PULSES;
            _matchAlertPulseMs = MATCH_PERIOD_END_PULSE_MS;
        } else {
            _matchAlertPulsesLeft = MATCH_END_PULSES;
            _matchAlertPulseMs = MATCH_END_PULSE_MS;
        }
    }

    // Fires the next pulse of the current match alert. Returns true when a pulse was played this tick.
    function maybePulseMatchAlert() {
        if (_matchAlertPulsesLeft <= 0) {
            return false;
        }
        if (isExclusionEndAlertPlaying() || isFoulLimitAlertPlaying()) {
            // Keep the remaining pulses for the next ticks rather than cut the exclusion or foul alert short.
            return false;
        }

        _matchAlertPulsesLeft -= 1;
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(MATCH_ALERT_STRENGTH, _matchAlertPulseMs)]);
        }
        return true;
    }

    // The match timer's line, as on the pre-start screen ("Period 1/2: 22:30").
    function formatMatchLine(nowMs) {
        var parts = getMatchLineParts(nowMs);
        return formatTimeLine(parts[0], parts[1]);
    }

    // The match timer's clock as [label, time or null]: "Period 1/2" or "Game" with the period countdown,
    // or with the time played past its length in added time ("+01:12"), "Break" with the break
    // countdown, or "Full time" with no time.
    function getMatchLineParts(nowMs) as Array<String or Null> {
        var phase = _matchTimer.getPhase();
        if (phase == UrbanFootballMatch.PHASE_FINISHED) {
            return [_matchFullTimeLabel, null] as Array<String or Null>;
        }

        var label = _gameTimeLabel;
        if (phase == UrbanFootballMatch.PHASE_BREAK) {
            label = _matchBreakLabel;
        } else if (_matchTimer.isClockStopped()) {
            // Stoppage: the label says the time is stopped, the time stays where it stopped.
            label = _matchStoppedLabel;
        } else if (_matchTimer.getPeriodCount() > 1) {
            var periodIndex = _matchTimer.getPeriodIndex();
            if (periodIndex < 1) {
                periodIndex = 1;
            }
            label = _matchPeriodLabel + " " + periodIndex.toString() + "/" + _matchTimer.getPeriodCount().toString();
        }

        if (_matchTimer.isInAddedTime(nowMs)) {
            return [label, formatAddedTime(_matchTimer.getAddedTimeMs(nowMs))] as Array<String or Null>;
        }
        return [label, formatGoalieTime(_matchTimer.getRemainingSeconds(nowMs))] as Array<String or Null>;
    }

    // Added time as "+01:12", counted in whole seconds from the moment the time is up, held at +99:59.
    function formatAddedTime(addedMs) {
        var seconds = addedMs / 1000;
        if (seconds > ADDED_TIME_DISPLAY_MAX_SECONDS) {
            seconds = ADDED_TIME_DISPLAY_MAX_SECONDS;
        }
        return "+" + (seconds / 60).format("%02d") + ":" + (seconds % 60).format("%02d");
    }

    // The reminder of how to whistle the end of a period in added time, when the game line shows it
    // now: during the added time of a period that is not the last, for a moment every few seconds, and
    // never while Score Adjust Mode or the referee picker gives START another job. Null otherwise.
    function getAddedTimeHint(dc, nowMs) {
        if (!activityStarted || !isRecording || _matchTimer.isFinalPeriod() || !_matchTimer.isInAddedTime(nowMs)
            || isScoreAdjustModeActive() || isExclusionPickerActive()) {
            return null;
        }
        var parts = getAddedTimeHintParts(dc);
        // One more part lengthens the cycle by as much: the time keeps its share of it.
        var cycle = ADDED_TIME_HINT_CYCLE_SECONDS + ((parts.size() - 1) * ADDED_TIME_HINT_SECONDS);
        var part = ((_matchTimer.getAddedTimeMs(nowMs) / 1000) % cycle) / ADDED_TIME_HINT_SECONDS;
        return (part < parts.size()) ? parts[part] : null;
    }

    // The reminder as one text, or cut at its colon when it is too wide for the screen; worked out once.
    function getAddedTimeHintParts(dc) as Array<String> {
        if (_addedTimeHintParts != null) {
            return _addedTimeHintParts;
        }
        var hint = _addedTimeHint as String;
        var parts = [hint] as Array<String>;
        if (dc.getTextWidthInPixels(hint, Graphics.FONT_XTINY) > dc.getWidth() * ADDED_TIME_HINT_WIDTH_PERCENT / 100) {
            var colon = hint.find(":");
            if (colon == null) {
                // Full-width colon (Chinese).
                colon = hint.find("\uFF1A");
            }
            if (colon != null) {
                parts = [hint.substring(0, colon), hint.substring(colon + 1, hint.length())] as Array<String>;
            }
        }
        _addedTimeHintParts = parts;
        return parts;
    }

    // Widest time the timer layout can show in the period being played: with added time, the time
    // with its "+", so the large time keeps its size when the time is up. Null without added time.
    function getTimerClockMeasureText(timeText) {
        if (timeText == null || !_matchTimer.isAddedTimeEnabled()
            || _matchTimer.getPhase() != UrbanFootballMatch.PHASE_PLAYING
            || UrbanFootballLayout.hasPlusSign(timeText)) {
            return null;
        }
        return "+" + timeText;
    }

    // The ball icon of the match screen, or the whistle near the end of a period and through its added time.
    function getScoreIcon(nowMs) {
        return _matchTimer.isPeriodEndNear(nowMs) ? _whistleIcon : _footIcon;
    }

    function configureGoalieTimer(enabled, durationMinutes, resetTimer) as Void {
        goalieTimerEnabled = enabled;

        if (durationMinutes < 1) {
            goalieTimerDurationSeconds = 60;
        } else {
            goalieTimerDurationSeconds = durationMinutes * 60;
        }

        if (resetTimer == null || resetTimer) {
            // Preserve timer only when returning from in-activity settings.
            goalieTimerStart = System.getTimer();
            _goaliePausedRemainingSeconds = null;
            _goalieFrozenElapsedMs = null;
            if (activityStarted && !isGoalieClockRunning()) {
                _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
            }
            _lastGoalieAlertAt = null;
            rearmGoaliePreAlert();
            // Neither a goal nor a reset may move this new countdown back.
            _undo.dropGoalieCycles();
        }
    }

    function computeGoalieRemainingFromClock(nowMs) {
        var elapsedSeconds = (nowMs - goalieTimerStart) / 1000;
        return goalieTimerDurationSeconds - elapsedSeconds;
    }

    function getGoalieRemainingSeconds() {
        if (!activityStarted) {
            return goalieTimerDurationSeconds;
        }

        if (!isGoalieClockRunning() && _goaliePausedRemainingSeconds != null) {
            return _goaliePausedRemainingSeconds;
        }

        return computeGoalieRemainingFromClock(System.getTimer());
    }

    // The goalie timer runs while the activity records and the ball is in play: with the match
    // timer it stops for the half-time break and after full time.
    function isGoalieClockRunning() {
        return isRecording && isMatchInPlay();
    }

    // Clock time at which the match timer entered its current phase. The refresh tick notices a
    // transition up to a second late; the goalie timer stops and restarts at the exact moment.
    function getMatchPhaseStartedAt(nowMs) {
        return nowMs - _matchTimer.getPhaseElapsedMs(nowMs);
    }

    // Match hook side: snapshot the goalie time when a period ends (break or full time).
    // A paused activity has already taken its snapshot.
    function freezeGoalieTimerForMatch() as Void {
        if (!activityStarted || !isRecording) {
            return;
        }

        var phase = _matchTimer.getPhase();
        if (phase != UrbanFootballMatch.PHASE_BREAK && phase != UrbanFootballMatch.PHASE_FINISHED) {
            // The whole break went by between two refreshes and the next period has started:
            // the goalie timer keeps running.
            return;
        }
        if (_goaliePausedRemainingSeconds != null) {
            // Already frozen at the instant of a stoppage that the goal limit has just ended.
            _lastGoalieAlertAt = null;
            return;
        }

        freezeGoalieTimerAt(getMatchPhaseStartedAt(System.getTimer()));
    }

    // Snapshots the goalie time the clock reached at endedAt, to the millisecond (end of a period,
    // or the instant of a stoppage).
    function freezeGoalieTimerAt(endedAt) as Void {
        if (endedAt < goalieTimerStart) {
            // Goalie timer restarted after the end of the period, before the refresh noticed it.
            endedAt = goalieTimerStart;
        }
        _goaliePausedRemainingSeconds = computeGoalieRemainingFromClock(endedAt);
        _goalieFrozenElapsedMs = endedAt - goalieTimerStart;
        _lastGoalieAlertAt = null;
    }

    // Match hook side: the goalie timer runs again when the next period kicks off, from the exact
    // kick-off, so it runs exactly as long as the match clock and keeps its phase (no second skipped
    // or repeated after the break).
    function releaseGoalieTimerForMatch() as Void {
        if (!activityStarted || !isRecording) {
            return;
        }

        var now = System.getTimer();
        var startedAt = now;
        if (_matchTimer.getPhase() == UrbanFootballMatch.PHASE_PLAYING) {
            startedAt = getMatchPhaseStartedAt(now);
        }
        releaseGoalieTimerAt(startedAt);
    }

    // Restarts a frozen goalie timer as if it had run since startedAt (kick-off of a period, or the
    // end of a stoppage), keeping its millisecond phase.
    function releaseGoalieTimerAt(startedAt) as Void {
        if (_goalieFrozenElapsedMs != null && _goaliePausedRemainingSeconds != null) {
            goalieTimerStart = startedAt - _goalieFrozenElapsedMs;
            _goaliePausedRemainingSeconds = null;
            _goalieFrozenElapsedMs = null;
            _lastGoalieAlertAt = null;
            return;
        }
        if (_goaliePausedRemainingSeconds != null) {
            // A whole-second snapshot: the goalie timer was reset or reconfigured during the break or the stoppage.
            var elapsedSeconds = goalieTimerDurationSeconds - _goaliePausedRemainingSeconds;
            goalieTimerStart = startedAt - (elapsedSeconds * 1000);
            _goaliePausedRemainingSeconds = null;
            _lastGoalieAlertAt = null;
        }
    }

    // Match hook side: the goal limit's end is taken back and play goes on. The goalie countdown runs
    // again from the time it was frozen at, starting now: like the match clock, it does not count the
    // time the match was over. While the activity is paused, the snapshot simply waits for the resume.
    function resumeGoalieTimerAfterReopen() as Void {
        if (!activityStarted || _goaliePausedRemainingSeconds == null) {
            return;
        }
        if (!isRecording) {
            _goalieFrozenElapsedMs = null;
            return;
        }

        var elapsedMs = _goalieFrozenElapsedMs;
        if (elapsedMs == null) {
            // A whole-second snapshot: paused at the end, or reset or reconfigured while the match was over.
            elapsedMs = (goalieTimerDurationSeconds - _goaliePausedRemainingSeconds) * 1000;
        }
        goalieTimerStart = System.getTimer() - elapsedMs;
        _goaliePausedRemainingSeconds = null;
        _goalieFrozenElapsedMs = null;
        _lastGoalieAlertAt = null;
    }

    function pauseGoalieTimer() as Void {
        if (!activityStarted) {
            return;
        }
        // Pausing closes the goalie reset undo, as it closes the goal undo.
        _undo.clearGoalieReset();
        scheduleUndoTimer();
        if (!isMatchInPlay() && _goaliePausedRemainingSeconds != null) {
            // Already frozen for the break or full time; the clock reference is stale.
            _lastGoalieAlertAt = null;
            return;
        }

        _goaliePausedRemainingSeconds = computeGoalieRemainingFromClock(System.getTimer());
        _lastGoalieAlertAt = null;
    }

    function resumeGoalieTimer() as Void {
        // During the break or after full time it stays frozen until the next period starts.
        if (!activityStarted || _goaliePausedRemainingSeconds == null || !isMatchInPlay()) {
            return;
        }

        var elapsedSeconds = goalieTimerDurationSeconds - _goaliePausedRemainingSeconds;
        goalieTimerStart = System.getTimer() - (elapsedSeconds * 1000);
        _goaliePausedRemainingSeconds = null;
        _lastGoalieAlertAt = null;
    }

    // Starts a new goalie cycle: the countdown restarts from the full duration.
    function restartGoalieCycle() as Void {
        goalieTimerStart = System.getTimer();
        _goaliePausedRemainingSeconds = null;
        _goalieFrozenElapsedMs = null;
        if (activityStarted && !isGoalieClockRunning()) {
            _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
        }
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
    }

    // Manual reset (BACK, bottom of the screen). During the match it can be undone for a moment,
    // in the half-time break and after full time too (the countdown then stays frozen).
    // Once the countdown is restarted by hand, undoing the last goal keeps the new countdown.
    function resetGoalieTimer() as Void {
        var now = System.getTimer();
        var elapsedBefore = getGoalieElapsedMs(now);
        var preAlertArmedBefore = _goaliePreAlertArmed;
        var preAlertFiredBefore = _goaliePreAlertFired;
        restartGoalieCycle();
        if (activityStarted && isRecording) {
            _undo.recordGoalieReset(
                elapsedBefore,
                preAlertArmedBefore,
                preAlertFiredBefore,
                now + GOALIE_RESET_UNDO_WINDOW_MS
            );
        } else {
            _undo.dropGoalieCycles();
        }
        scheduleUndoTimer();
    }

    function isGoalieResetUndoActive() {
        return _undo.isGoalieResetOpen(System.getTimer());
    }

    // Puts the goalie countdown back as if the last manual reset had not happened: the previous
    // cycle goes on, with the time run since the reset, and its pre-alert state.
    // Returns false when there is no reset to undo.
    function undoGoalieReset() {
        var now = System.getTimer();
        if (!_undo.isGoalieResetOpen(now)) {
            return false;
        }

        restoreGoalieCycle(
            _undo.getGoalieResetOffsetMs(),
            _undo.getGoalieResetPreAlertArmed(),
            _undo.getGoalieResetPreAlertFired()
        );
        _undo.finishGoalieResetUndo(now);
        scheduleUndoTimer();
        return true;
    }

    // Puts back a goalie cycle that had run for offsetMs when the cycle in progress replaced it.
    // The new cycle started at zero; whatever ran since (nothing while frozen) adds up with offsetMs.
    // The clock keeps its state: a period that ended inside the undo window stays frozen and
    // restarts after the break with the restored time. Overtime and its pulses follow the countdown.
    function restoreGoalieCycle(offsetMs, preAlertArmed, preAlertFired) as Void {
        var now = System.getTimer();
        setGoalieElapsedMs(now, getGoalieElapsedMs(now) + offsetMs);
        // Keep the pre-alert where that cycle left it: no second warning, none skipped.
        _goaliePreAlertArmed = preAlertArmed;
        _goaliePreAlertFired = preAlertFired;
        _lastGoalieAlertAt = null;
    }

    function rearmGoaliePreAlert() as Void {
        // Each goalie cycle warns at most once, and only after its countdown is seen above the threshold.
        _goaliePreAlertArmed = false;
        _goaliePreAlertFired = false;
    }

    // Goalie time run in the current cycle, whether the clock runs or holds a snapshot
    // (paused activity, half-time break, full time).
    function getGoalieElapsedMs(nowMs) {
        if (!isGoalieClockRunning() && _goaliePausedRemainingSeconds != null) {
            if (_goalieFrozenElapsedMs != null) {
                return _goalieFrozenElapsedMs;
            }
            return (goalieTimerDurationSeconds - _goaliePausedRemainingSeconds) * 1000;
        }
        return nowMs - goalieTimerStart;
    }

    // Moves the current cycle to the given elapsed time without starting or stopping the clock:
    // a snapshot stays a snapshot, and one taken by the match timer keeps its millisecond phase.
    function setGoalieElapsedMs(nowMs, elapsedMs) as Void {
        if (!isGoalieClockRunning() && _goaliePausedRemainingSeconds != null) {
            _goaliePausedRemainingSeconds = goalieTimerDurationSeconds - (elapsedMs / 1000);
            if (!isMatchInPlay()) {
                _goalieFrozenElapsedMs = elapsedMs;
            }
            return;
        }
        goalieTimerStart = nowMs - elapsedMs;
    }

    function resetGoalieTimerForConcededGoal() as Void {
        // Same restart as a manual reset, but remember the previous goalie cycle for the score undo.
        // A goal in the half-time break or after full time restarts the cycle without starting
        // the clock: the goalie timer shows the full duration until the next period kicks off.
        var elapsedBeforeGoal = getGoalieElapsedMs(System.getTimer());
        var preAlertArmedBeforeGoal = _goaliePreAlertArmed;
        var preAlertFiredBeforeGoal = _goaliePreAlertFired;
        restartGoalieCycle();
        // A manual reset made before this goal no longer points at the cycle in progress.
        _undo.clearGoalieReset();
        _undo.setGoalGoalieCycle(elapsedBeforeGoal, preAlertArmedBeforeGoal, preAlertFiredBeforeGoal);
    }

    function restoreGoalieTimerBeforeUndoneGoal() as Void {
        if (!_undo.hasGoalGoalieCycle()) {
            return;
        }

        restoreGoalieCycle(
            _undo.getGoalGoalieOffsetMs(),
            _undo.getGoalGoaliePreAlertArmed(),
            _undo.getGoalGoaliePreAlertFired()
        );
        _undo.dropGoalGoalieCycle();
    }

    // One timer for every undo record: it fires when the next one expires, so its highlight goes
    // right away (the 1-second heartbeat would leave it up to a second longer).
    function scheduleUndoTimer() as Void {
        _undoTimer.stop();
        var now = System.getTimer();
        var nextExpiry = null;
        if (_undo.getTeamKind(now) != UNDO_TEAM_NONE) {
            nextExpiry = _undo.getTeamExpiresAt();
        }
        if (_undo.isGoalieResetOpen(now)) {
            var resetExpiry = _undo.getGoalieResetExpiresAt();
            if (nextExpiry == null) {
                nextExpiry = resetExpiry;
            } else if (resetExpiry != null && resetExpiry < nextExpiry) {
                nextExpiry = resetExpiry;
            }
        }
        if (nextExpiry != null) {
            _undoTimer.start(method(:onUndoTimerTick), nextExpiry - now + 30, false);
        }
    }

    function startScoreUndoWindow(isLeft) as Void {
        _undo.recordGoal(isLeft, System.getTimer() + SCORE_UNDO_WINDOW_MS);
        scheduleUndoTimer();
    }

    // Closes the undo of the last goal, exclusion or foul.
    function clearScoreUndoWindow() as Void {
        _undo.clearTeam();
        scheduleUndoTimer();
    }

    // Nothing done so far can be undone any more: goal, exclusion and goalie reset.
    function clearUndoRecords() as Void {
        _undo.clearGoalieReset();
        clearScoreUndoWindow();
    }

    function maybeExpireUndoRecords() as Void {
        _undo.expire(System.getTimer());
    }

    function enterScoreAdjustMode(isLeft) as Void {
        clearUndoRecords();
        clearExclusionPicker();

        var selectedSide = isLeft;
        if (selectedSide == null) {
            selectedSide = true;
        }

        _scoreAdjustModeSide = selectedSide;
        _scoreAdjustModeExpiresAt = System.getTimer() + SCORE_ADJUST_MODE_TIMEOUT_MS;
        _scoreAdjustModeTimer.start(method(:onScoreAdjustModeEndTick), SCORE_ADJUST_MODE_TIMEOUT_MS + 30, false);
        WatchUi.requestUpdate();
    }

    function clearScoreAdjustMode() as Void {
        _scoreAdjustModeSide = null;
        _scoreAdjustModeExpiresAt = null;
        _scoreAdjustModeTimer.stop();
    }

    function refreshScoreAdjustModeTimeout() as Void {
        if (!isScoreAdjustModeActive()) {
            return;
        }

        _scoreAdjustModeExpiresAt = System.getTimer() + SCORE_ADJUST_MODE_TIMEOUT_MS;
        _scoreAdjustModeTimer.start(method(:onScoreAdjustModeEndTick), SCORE_ADJUST_MODE_TIMEOUT_MS + 30, false);
    }

    function switchScoreAdjustModeSide() as Void {
        if (!isScoreAdjustModeActive() || _scoreAdjustModeSide == null) {
            return;
        }

        _scoreAdjustModeSide = !_scoreAdjustModeSide;
        refreshScoreAdjustModeTimeout();
        WatchUi.requestUpdate();
    }

    function maybeExpireScoreAdjustMode() as Void {
        if (_scoreAdjustModeExpiresAt == null) {
            return;
        }

        if (!isScoreAdjustModeActive()) {
            clearScoreAdjustMode();
        }
    }

    // The start overlay's timer has not fired yet (it runs a little past the overlay itself).
    function isStartAnimationTimerPending() {
        return _startAnimationTimerPending;
    }

    // Score Adjust Mode is on, or has just timed out and its timer has not fired yet.
    function isScoreAdjustModePending() {
        return _scoreAdjustModeExpiresAt != null;
    }

    function isScoreAdjustModeActive() {
        return (_scoreAdjustModeExpiresAt != null) && (System.getTimer() < _scoreAdjustModeExpiresAt);
    }

    function isScoreAdjustModeLeftSide() {
        return isScoreAdjustModeActive() && (_scoreAdjustModeSide != null) && _scoreAdjustModeSide;
    }

    function isScoreAdjustModeRightSide() {
        return isScoreAdjustModeActive() && (_scoreAdjustModeSide != null) && !_scoreAdjustModeSide;
    }

    function isScoreUndoWindowActive() {
        return _undo.getTeamKind(System.getTimer()) == UNDO_TEAM_GOAL;
    }

    function shouldHighlightLeftScore() {
        return isScoreUndoSide(true);
    }

    function shouldHighlightRightScore() {
        return isScoreUndoSide(false);
    }

    function isScoreUndoSide(isLeft) {
        return _undo.isTeamAction(UNDO_TEAM_GOAL, isLeft, System.getTimer());
    }

    function undoLastScoreIncrease() {
        if (!isScoreUndoWindowActive()) {
            return false;
        }

        if (_undo.isTeamLeft()) {
            if (scoreA > 0) {
                scoreA -= 1;
                goalTimeline.removeLatestGoal(true);
            }
        } else {
            if (scoreB > 0) {
                scoreB -= 1;
                goalTimeline.removeLatestGoal(false);
            }
        }

        syncScoreToFit();
        restoreGoalieTimerBeforeUndoneGoal();
        _undo.finishGoalUndo();
        scheduleUndoTimer();
        maybeReopenMatchAfterCorrection();
        return true;
    }

    // Mirrors a real scoreboard change into the goal timeline: increases are stamped with
    // the current game time, decreases remove that side's latest goal.
    function recordScoreChange(isLeft, change) as Void {
        if (change > 0) {
            var gameTimeMs = getGoalGameTimeMs(Activity.getActivityInfo());
            var addedTimeMs = _matchTimer.getGoalAddedMs(System.getTimer());
            for (var i = 0; i < change; i += 1) {
                goalTimeline.addGoal(isLeft, gameTimeMs, addedTimeMs);
            }
        } else {
            for (var i = 0; i < -change; i += 1) {
                goalTimeline.removeLatestGoal(isLeft);
            }
            maybeReopenMatchAfterCorrection();
        }
    }

    // Game time stamped on a goal. With the match timer it is the time played in the match,
    // half-time break excluded, so a goal 1:30 into the second half of 2 x 45 reads 47'.
    // A goal entered during the break or after full time takes the last minute of that period.
    // With added time, a goal past the period's length gets its last second here and the time into
    // the added time beside it (UrbanFootballMatchTimer.getGoalAddedMs), so it reads 45+2'.
    function getGoalGameTimeMs(activityInfo) {
        return getPlayedGameTimeMs(activityInfo);
    }

    // Time played in the match being played, frozen once it is over: with the match timer, the
    // periods played (breaks excluded, 1 ms short of the end of a period that ran out, or the exact
    // time of a goal-limit end); without it, the game time, which stops at a goal-limit end.
    function getPlayedGameTimeMs(activityInfo) {
        if (_matchTimer.isPeriodMode()) {
            return _matchTimer.getPlayedMs(System.getTimer());
        }
        if (_countUpEndGameTimeMs != null) {
            // Count-up match ended by the goal limit: later goals take its last minute.
            return _countUpEndGameTimeMs;
        }
        return getCurrentGameTimeMs(activityInfo);
    }

    function setRecordingSession(newSession) as Void {
        session = newSession;
        _fitContributor = null;
        if (newSession != null) {
            // The foul and team fields exist only when the foul counter / winner stays is on as the
            // recording is created.
            var app = Application.getApp() as UrbanFootballApp;
            _fitContributor = new UrbanFootballFitContributor(newSession, app.areFoulsEnabled(), isWinnerStaysOn());
            syncScoreToFit();
        }
    }

    function clearRecordingSession() as Void {
        session = null;
        _fitContributor = null;
        isRecording = false;
        activityStarted = false;
        matchHistory.clear();
        goalTimeline.clear();
        _fouls.clear();
        _undo.clear();
        _kickOffTimerMs = 0;
        _lapFieldsHeldUntil = null;
        clearWarmUp();
    }

    function syncScoreToFit() as Void {
        // Keep the FIT fields equal to the score at all times, so whatever is on screen when a lap
        // is closed or the activity is saved is what gets recorded: the lap holds the match being
        // played, the session adds it to the matches already finished (just this match until the
        // first "New match"). Foul fields (when they exist) follow the same rule: the lap holds the
        // fouls counted since it opened, the session those of the whole activity.
        if (_fitContributor != null) {
            var leftTeam = getMatchTeamOnSide(true);
            var rightTeam = getMatchTeamOnSide(false);
            if (_lapFieldsHeldUntil == null) {
                _fitContributor.setMatchScore(scoreA, scoreB);
                _fitContributor.setLapFouls(_fouls.getLapCount(leftTeam), _fouls.getLapCount(rightTeam));
                syncTeamsToFit();
            }
            _fitContributor.setSessionScore(
                matchHistory.getFinishedLeftTotal() + scoreA,
                matchHistory.getFinishedRightTotal() + scoreB
            );
            _fitContributor.setSessionFouls(_fouls.getActivityCount(leftTeam), _fouls.getActivityCount(rightTeam));
        }
    }

    function canStartNewMatch() {
        return activityStarted && session != null;
    }

    // Snapshot of the match being played for the end-of-match summary: score, time played
    // (pauses and half-time breaks excluded) and goals per period. Taken while the activity is
    // paused, so it does not change while it is shown.
    function buildMatchSummary() as UrbanFootballMatchSummaryModel {
        var playedMs = 0;
        if (activityStarted) {
            if (_matchTimer.isPeriodMode()) {
                playedMs = _matchTimer.getPlayedDurationMs(System.getTimer());
            } else if (_countUpEndGameTimeMs != null) {
                // Count-up match ended by the goal limit: the game time of the end.
                playedMs = _countUpEndGameTimeMs;
            } else {
                playedMs = getCurrentGameTimeMs(Activity.getActivityInfo());
            }
        }

        return new UrbanFootballMatchSummaryModel(
            goalTimeline,
            scoreA,
            scoreB,
            _matchTimer.getPeriodCount(),
            _matchTimer.getPeriodSeconds(),
            _matchTimer.getPeriodIndex(),
            playedMs,
            matchHistory.getCurrentMatchNumber(),
            activityStarted
        );
    }

    // Closes the match being played and kicks off the next one, without stopping the recording.
    // The caller resumes the session first: the closed match keeps its own FIT lap, with its score
    // in the lap fields, and the next lap starts now. Score, game clock, goalie timer,
    // exclusions and goal timeline restart.
    // leftLeaves: with winner stays, true when the left team goes off (null: the default leaver, see
    // UrbanFootballWinnerStaysModel); ignored without the mode.
    // Returns false (nothing changed) before kick-off.
    function startNewMatch(leftLeaves) {
        if (!canStartNewMatch()) {
            return false;
        }

        // The closed lap carries this match's score (and teams).
        closeScoredLap();
        finishMatchInHistory(leftLeaves);
        // Fouls belong to the match too; the activity keeps their total for its FIT field.
        _fouls.finishMatch();

        scoreA = 0;
        scoreB = 0;
        clearUndoRecords();
        clearScoreAdjustMode();
        // Exclusions belong to the match: running countdowns and their pending end alerts are dropped.
        clearExclusions();
        // So does the goal timeline: its minutes count from this match's kick-off.
        goalTimeline.clear();
        restartMatchTimer();
        syncScoreToFit();

        _kickOffTimerMs = getSessionTimerMs(Activity.getActivityInfo());
        goalieTimerStart = System.getTimer();
        _goaliePausedRemainingSeconds = null;
        _goalieFrozenElapsedMs = null;
        if (!isRecording) {
            _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
        }
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
        triggerStartAnimation();
        return true;
    }

    // Closes the FIT lap with the score on screen in its lap fields. The SDK writes field data "at the
    // next opportunity" and a later setData() replaces a value not yet written, so the lap fields keep
    // that score for a moment after addLap() before following the score again (a new match starts at
    // 0-0 right away). Returns true when a lap was closed.
    function closeScoredLap() {
        releaseLapFields();
        if (addSessionLap()) {
            _lapFieldsHeldUntil = System.getTimer() + LAP_FIELDS_HOLD_MS;
            return true;
        }
        return false;
    }

    // Lets the lap fields follow the match being played again, and writes its score into them.
    // Saving calls it too, so the last lap always gets the score on screen.
    function releaseLapFields() as Void {
        _lapFieldsHeldUntil = null;
        syncScoreToFit();
    }

    function maybeReleaseLapFields() as Void {
        if (_lapFieldsHeldUntil != null && System.getTimer() >= _lapFieldsHeldUntil) {
            releaseLapFields();
        }
    }

    // Single entry point for FIT laps: closes the current lap at the session's current time and opens
    // a new one. Kick-off after the warm-up, period and break boundaries and match boundaries use it.
    function addSessionLap() {
        if (session == null || !isRecording) {
            return false;
        }

        try {
            var added = session.addLap();
            if (added) {
                // The lap foul fields count from the lap that opens now.
                _fouls.startLap();
            }
            return added;
        } catch (ex) {
            return false;
        }
    }

    function maybeGoaliePreAlert() as Void {
        // Stays armed through the half-time break: the frozen countdown can still cross the threshold later.
        if (!goalieTimerEnabled || !isGoalieClockRunning() || !(Attention has :vibrate)) {
            return;
        }

        var app = Application.getApp() as UrbanFootballApp;
        var thresholdSeconds = app.getGoaliePreAlertSeconds();
        if (thresholdSeconds != _goaliePreAlertThresholdSeconds) {
            // A threshold changed mid-cycle only warns if the countdown later crosses it.
            _goaliePreAlertThresholdSeconds = thresholdSeconds;
            _goaliePreAlertArmed = false;
        }

        if (thresholdSeconds <= 0) {
            return;
        }

        var remainingSeconds = getGoalieRemainingSeconds();
        if (remainingSeconds > thresholdSeconds) {
            _goaliePreAlertArmed = true;
            return;
        }

        // Zero and below belong to the overtime pulse; never stack the warning on it.
        if (!_goaliePreAlertArmed || _goaliePreAlertFired || remainingSeconds <= 0) {
            return;
        }

        // A playing or queued exclusion end alert, or a foul limit alert, keeps priority; warn on a
        // later tick, once it is over.
        if (isExclusionEndAlertPlaying() || _pendingExclusionEndAlerts > 0 || isFoulLimitAlertPlaying()) {
            return;
        }

        var vibeData = [
            new Attention.VibeProfile(GOALIE_PRE_ALERT_DUTY_CYCLE, GOALIE_PRE_ALERT_BUZZ_MS),
            new Attention.VibeProfile(0, GOALIE_PRE_ALERT_GAP_MS),
            new Attention.VibeProfile(GOALIE_PRE_ALERT_DUTY_CYCLE, GOALIE_PRE_ALERT_BUZZ_MS)
        ];
        Attention.vibrate(vibeData);
        _goaliePreAlertFired = true;
    }

    function maybePulseGoalieAlert() as Void {
        if (!goalieTimerEnabled || !isGoalieClockRunning() || !(Attention has :vibrate)) {
            _lastGoalieAlertAt = null;
            return;
        }

        if (isExclusionEndAlertPlaying() || isFoulLimitAlertPlaying()) {
            // Resume overtime pulses on the next tick, once the exclusion or foul alert has finished.
            return;
        }

        var remainingSeconds = getGoalieRemainingSeconds();
        if (remainingSeconds >= 0) {
            _lastGoalieAlertAt = null;
            return;
        }

        var now = System.getTimer();
        if (_lastGoalieAlertAt != null && ((now - _lastGoalieAlertAt) < GOALIE_ALERT_PULSE_INTERVAL_MS)) {
            return;
        }

        var vibeData = [new Attention.VibeProfile(GOALIE_ALERT_PULSE_DURATION_MS, GOALIE_ALERT_PULSE_STRENGTH)];
        Attention.vibrate(vibeData);
        _lastGoalieAlertAt = now;
    }

    function getExclusions() as UrbanFootballExclusionModel {
        return _exclusions;
    }

    function isExclusionPickerActive() {
        return (_exclusionPickerExpiresAt != null) && (System.getTimer() < _exclusionPickerExpiresAt);
    }

    // The referee picker (exclusions and fouls). Modal like Score Adjust Mode: the next UP/DOWN chooses
    // the team instead of scoring, for the action shown; it opens on the first enabled action.
    function openExclusionPicker() as Void {
        clearUndoRecords();
        clearScoreAdjustMode();
        var actions = getRefereeActions();
        _pickerAction = (actions.size() > 0) ? actions[0] : REFEREE_ACTION_EXCLUSION;
        _exclusionPickerExpiresAt = System.getTimer() + EXCLUSION_PICKER_TIMEOUT_MS;
        WatchUi.requestUpdate();
    }

    // Referee picker actions in the order START walks through them: a foul first (the frequent one),
    // then an exclusion, then taking a foul back (only while a team has one in this period).
    function getRefereeActions() as Array<Number> {
        var app = Application.getApp() as UrbanFootballApp;
        var foulsEnabled = app.areFoulsEnabled();
        var actions = [] as Array<Number>;
        if (foulsEnabled) {
            actions.add(REFEREE_ACTION_FOUL_ADD);
        }
        if (app.areExclusionsEnabled()) {
            actions.add(REFEREE_ACTION_EXCLUSION);
        }
        if (foulsEnabled && _fouls.hasFouls()) {
            actions.add(REFEREE_ACTION_FOUL_REMOVE);
        }
        return actions;
    }

    // The action the picker opens on, or null when no referee action is enabled.
    function getFirstRefereeAction() {
        var actions = getRefereeActions();
        return (actions.size() > 0) ? actions[0] : null;
    }

    function getPickerAction() {
        return _pickerAction;
    }

    // START in the open picker: the next action, with the timeout restarted. False when there is no
    // other action; the caller then closes the picker, as START did with exclusions alone.
    function showNextPickerAction() {
        var actions = getRefereeActions();
        if (actions.size() <= 1) {
            return false;
        }

        var index = actions.indexOf(_pickerAction);
        _pickerAction = (index >= 0) ? actions[(index + 1) % actions.size()] : actions[0];
        _exclusionPickerExpiresAt = System.getTimer() + EXCLUSION_PICKER_TIMEOUT_MS;
        WatchUi.requestUpdate();
        return true;
    }

    function clearExclusionPicker() as Void {
        _exclusionPickerExpiresAt = null;
    }

    function maybeExpireExclusionPicker() as Void {
        if (_exclusionPickerExpiresAt != null && !isExclusionPickerActive()) {
            clearExclusionPicker();
        }
    }

    function startExclusion(isLeft, durationMs) {
        clearExclusionPicker();
        syncExclusionClock();
        var now = System.getTimer();
        var started = _exclusions.add(isLeft, durationMs, now);
        if (started) {
            // That team's control can take it back for a moment, like a goal.
            _undo.recordExclusion(isLeft, _exclusions.getLastAddedId(), now + EXCLUSION_UNDO_WINDOW_MS);
            scheduleUndoTimer();
        }
        return started;
    }

    function isExclusionUndoSide(isLeft) {
        return _undo.isTeamAction(UNDO_TEAM_EXCLUSION, isLeft, System.getTimer());
    }

    // Exclusion that its team's control would take back now, or null.
    function getUndoableExclusionId() {
        if (_undo.getTeamKind(System.getTimer()) != UNDO_TEAM_EXCLUSION) {
            return null;
        }
        return _undo.getTeamExclusionId();
    }

    // [0 for the left team or 1 for the right team, position in its countdown list] of the exclusion
    // its team's control would take back now, or null.
    function getUndoableExclusionMark(nowMs) {
        var exclusionId = getUndoableExclusionId();
        if (exclusionId == null) {
            return null;
        }
        var index = _exclusions.getListIndex(exclusionId, nowMs);
        if (index < 0) {
            return null;
        }
        return [_undo.isTeamLeft() ? 0 : 1, index];
    }

    // Takes back the exclusion just started: its countdown goes, and its place in the team's limit
    // with it. Returns false when there is none to undo, or when it is no longer running.
    function undoLastExclusion() {
        var exclusionId = getUndoableExclusionId();
        if (exclusionId == null) {
            return false;
        }

        var removedSide = _exclusions.remove(exclusionId);
        clearScoreUndoWindow();
        return removedSide != null;
    }

    function getFoulCount(isLeft) {
        return _fouls.getCount(getMatchTeamOnSide(isLeft));
    }

    // Counts a foul for the team on that side and closes the picker. Returns null when nothing was
    // counted (99 already), otherwise whether this foul gives the limit alert.
    function addFoul(isLeft, limit) {
        clearExclusionPicker();
        var team = getMatchTeamOnSide(isLeft);
        var before = _fouls.getCount(team);
        if (_fouls.add(team) == before) {
            return null;
        }
        // That team's control can take it back for a moment, like a goal or an exclusion; it replaces
        // the goal or exclusion that could still be undone.
        _undo.recordTeamAction(UNDO_TEAM_FOUL, isLeft, System.getTimer() + FOUL_UNDO_WINDOW_MS);
        scheduleUndoTimer();
        syncScoreToFit();
        return _fouls.isLimitAlert(team, limit);
    }

    // Late correction ("Foul -1" in the picker): one foul less for that side in the current period.
    function removeFoul(isLeft) {
        clearExclusionPicker();
        if (!_fouls.remove(getMatchTeamOnSide(isLeft))) {
            return false;
        }
        syncScoreToFit();
        return true;
    }

    // True while that side's control would take back the foul just counted (UNDO_TEAM_FOUL record).
    function isFoulUndoSide(isLeft) {
        return _undo.isTeamAction(UNDO_TEAM_FOUL, isLeft, System.getTimer());
    }

    // Takes back the foul just counted, from the period and lap it was counted in. Returns false when
    // there is none to undo.
    function undoLastFoul() {
        if (_undo.getTeamKind(System.getTimer()) != UNDO_TEAM_FOUL) {
            return false;
        }

        var undone = _fouls.undoLast(getMatchTeamOnSide(_undo.isTeamLeft()));
        _undo.clearTeam();
        scheduleUndoTimer();
        if (undone) {
            syncScoreToFit();
        }
        return undone;
    }

    function isFoulLimitAlertPlaying() {
        return (_foulLimitAlertPlayingUntil != null) && (System.getTimer() < _foulLimitAlertPlayingUntil);
    }

    // A foul that reaches the limit, and every foul past it: one long buzz then two short ones.
    // Goalie pulses, match alert pulses and exclusion end alerts wait until it is over.
    function playFoulLimitAlert() as Void {
        _foulLimitAlertPlayingUntil = System.getTimer() + FOUL_LIMIT_ALERT_MS;
        if (Attention has :vibrate) {
            Attention.vibrate([
                new Attention.VibeProfile(100, FOUL_LIMIT_LONG_BUZZ_MS),
                new Attention.VibeProfile(0, FOUL_LIMIT_BUZZ_GAP_MS),
                new Attention.VibeProfile(100, FOUL_LIMIT_SHORT_BUZZ_MS),
                new Attention.VibeProfile(0, FOUL_LIMIT_BUZZ_GAP_MS),
                new Attention.VibeProfile(100, FOUL_LIMIT_SHORT_BUZZ_MS)
            ]);
        }
    }

    // Settings turned the foul counter off: the counts stay (switching it back on shows them again),
    // the picker and the undo of the latest foul end.
    function onFoulCounterDisabled() as Void {
        clearExclusionPicker();
        _undo.clearTeamIfKind(UNDO_TEAM_FOUL);
        scheduleUndoTimer();
    }

    // [left count, right count, limit, left latest foul undoable, right latest foul undoable] for the
    // match and always-on renderers. Watches without undo marks (monochrome) get no undo flag.
    function getFoulMarks(app) as Array {
        var marks = UrbanFootballMatchPalette.showsUndoMarks();
        return [
            getFoulCount(true),
            getFoulCount(false),
            app.getFoulLimit(),
            marks && isFoulUndoSide(true),
            marks && isFoulUndoSide(false)
        ];
    }

    // Single place deciding whether exclusion countdowns run.
    // Exclusions only run while the ball is in play: like temporary dismissals in the laws of the game,
    // the rest is served after half-time or after a stoppage, and nothing counts after full time.
    function shouldExclusionClockRun() {
        return activityStarted && isRecording && isMatchInPlay();
    }

    // False during the half-time break, a stoppage and after full time; always true in count-up mode
    // once started (a stoppage needs the match timer).
    function isMatchInPlay() {
        var phase = _matchTimer.getPhase();
        return phase != UrbanFootballMatch.PHASE_BREAK
            && phase != UrbanFootballMatch.PHASE_FINISHED
            && !_matchTimer.isClockStopped();
    }

    function syncExclusionClock() as Void {
        syncExclusionClockAt(System.getTimer());
    }

    // Starts or stops every exclusion countdown at the given instant.
    function syncExclusionClockAt(now) as Void {
        if (shouldExclusionClockRun()) {
            _exclusions.resumeAll(now);
        } else {
            _exclusions.pauseAll(now);
        }
    }

    function clearExclusions() as Void {
        _exclusions.clear();
        _undo.clearTeamIfKind(UNDO_TEAM_EXCLUSION);
        clearExclusionPicker();
        _pendingExclusionEndAlerts = 0;
    }

    function isExclusionEndAlertPlaying() {
        return (_exclusionEndAlertPlayingUntil != null) && (System.getTimer() < _exclusionEndAlertPlayingUntil);
    }

    function maybeAlertExclusionEnd() as Void {
        var now = System.getTimer();
        _pendingExclusionEndAlerts += _exclusions.collectEnded(now);
        if (_pendingExclusionEndAlerts <= 0) {
            return;
        }

        // Exclusions ending close together are announced one after the other, never merged.
        if (_nextExclusionEndAlertAt != null && now < _nextExclusionEndAlertAt) {
            return;
        }
        if (isFoulLimitAlertPlaying()) {
            // Announced on a later tick, once the foul limit alert is over.
            return;
        }

        _pendingExclusionEndAlerts -= 1;
        _exclusionEndAlertPlayingUntil = now + EXCLUSION_END_ALERT_MS;
        _nextExclusionEndAlertAt = _exclusionEndAlertPlayingUntil + EXCLUSION_END_ALERT_SPACING_MS;
        if (Attention has :vibrate) {
            Attention.vibrate([
                new Attention.VibeProfile(100, EXCLUSION_END_BUZZ_MS),
                new Attention.VibeProfile(0, EXCLUSION_END_BUZZ_GAP_MS),
                new Attention.VibeProfile(100, EXCLUSION_END_BUZZ_MS),
                new Attention.VibeProfile(0, EXCLUSION_END_BUZZ_GAP_MS),
                new Attention.VibeProfile(100, EXCLUSION_END_BUZZ_MS)
            ]);
        }
    }

    function formatExclusionTime(remainingMs as Number) as String {
        // Round up so the last second reads 0:01 and an exclusion never shows 0:00.
        var totalSeconds = (remainingMs + 999) / 1000;
        return (totalSeconds / 60).toString() + ":" + (totalSeconds % 60).format("%02d");
    }

    function formatExclusionTexts(remainingList as Array<Number>) as Array<String> {
        var texts = [] as Array<String>;
        for (var i = 0; i < remainingList.size(); i += 1) {
            texts.add(formatExclusionTime(remainingList[i]));
        }
        return texts;
    }

    function formatExclusionPickerLine(durationMs) {
        var label = "Exclusion";
        if (_exclusionPickerLabel != null) {
            label = _exclusionPickerLabel;
        }
        return label + " " + formatExclusionTime(durationMs);
    }

    function formatGoalieTime(remainingSeconds) {
        var isOvertime = remainingSeconds < 0;
        var displaySeconds = remainingSeconds;
        var signPrefix = "";
        if (isOvertime) {
            displaySeconds = -displaySeconds;
            signPrefix = "-";
        }

        var minutes = displaySeconds / 60;
        var seconds = displaySeconds % 60;
        return signPrefix + minutes.format("%02d") + ":" + seconds.format("%02d");
    }

    function formatGameTime(activityInfo) {
        if (!activityStarted) {
            return "--:--";
        }

        return formatDuration(getCurrentGameTimeMs(activityInfo) / 1000);
    }

    function formatDuration(totalSeconds) {
        if (totalSeconds < 0) {
            totalSeconds = 0;
        }

        var hours = totalSeconds / 3600;
        var minutes = (totalSeconds % 3600) / 60;
        var seconds = totalSeconds % 60;

        if (hours > 0) {
            return hours.toString() + ":" + minutes.format("%02d") + ":" + seconds.format("%02d");
        }

        return minutes.format("%02d") + ":" + seconds.format("%02d");
    }

    // One line "label: time" (the label alone when there is no time), with the locale's separator.
    function formatTimeLine(label, timeText) {
        var lineLabel = "Game";
        if (label != null) {
            lineLabel = label;
        }
        if (timeText == null) {
            return lineLabel;
        }

        var separator = ": ";
        if (_gameTimeSeparator != null) {
            separator = _gameTimeSeparator;
        }

        return lineLabel + separator + timeText;
    }

    // The match clock as [label, time or null]: the single source of the clock text. The match timer's
    // period, break or full time when it is on, the count-up game time otherwise. The score layout joins
    // both into the game line ("Game: 12:34"); the timer layout draws the time large under the label.
    function getMatchClockParts(activityInfo) as Array<String or Null> {
        if (showsMatchLine()) {
            return getMatchLineParts(System.getTimer());
        }
        return [_gameTimeLabel, formatGameTime(activityInfo)] as Array<String or Null>;
    }

    function formatGoalieLine(goalieTimeText) {
        var prefix = "Goalie: ";
        if (_goalieTimePrefix != null) {
            prefix = _goalieTimePrefix;
        }

        return prefix + goalieTimeText;
    }

    // Match time only: the session timer minus whatever was recorded before this match's kick-off.
    function getCurrentGameTimeMs(activityInfo) {
        var gameMs = getSessionTimerMs(activityInfo) - _kickOffTimerMs;
        if (gameMs < 0) {
            gameMs = 0;
        }
        return gameMs;
    }

    function getSessionTimerMs(activityInfo) {
        var liveSessionMs = 0;
        if (session != null && activityInfo != null) {
            if (activityInfo.timerTime != null) {
                liveSessionMs = activityInfo.timerTime;
            } else if (activityInfo.elapsedTime != null) {
                liveSessionMs = activityInfo.elapsedTime;
            }
        }

        if (liveSessionMs < 0) {
            liveSessionMs = 0;
        }

        return liveSessionMs;
    }

    function triggerStartAnimation() as Void {
        _startAnimationUntil = System.getTimer() + START_ANIMATION_DURATION_MS;
        _startAnimationTimerPending = true;
        _startAnimationTimer.start(method(:onStartAnimationEndTick), START_ANIMATION_DURATION_MS + 30, false);
        WatchUi.requestUpdate();
    }

    function triggerPauseAnimation() as Void {
        _pauseAnimationUntil = System.getTimer() + PAUSE_ANIMATION_DURATION_MS;
        _pauseAnimationTimer.start(method(:onPauseAnimationEndTick), PAUSE_ANIMATION_DURATION_MS + 30, false);
        WatchUi.requestUpdate();
    }

    function markActivityStarted() as Void {
        // Goalie timing starts at kick-off (first START, or the end of the warm-up), not from screen entry.
        activityStarted = true;
        goalieTimerStart = System.getTimer();
        _goaliePausedRemainingSeconds = null;
        _goalieFrozenElapsedMs = null;
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
        clearUndoRecords();
        clearScoreAdjustMode();
        kickOffMatch();
        triggerStartAnimation();
    }

    function startWarmUp() as Void {
        // The session records from here; game clock, goalie timer and scoring wait for kickOff().
        _warmUpActive = true;
        _kickOffTimerMs = 0;
        clearScoreUndoWindow();
        clearScoreAdjustMode();
        triggerStartAnimation();
    }

    function isWarmUpActive() {
        return _warmUpActive;
    }

    // Pre-start screen: setup is done but START has not been pressed yet (no session, no warm-up,
    // no kick-off). The setup answers can still be changed from here.
    function isPreStart() {
        return session == null && !activityStarted && !_warmUpActive;
    }

    // Ends the warm-up: it keeps its own lap and the match starts from 00:00.
    function kickOff() as Void {
        if (!_warmUpActive) {
            return;
        }

        // The warm-up lap closes with 0-0 in its lap fields.
        closeScoredLap();
        _kickOffTimerMs = getSessionTimerMs(Activity.getActivityInfo());
        _warmUpActive = false;
        markActivityStarted();
        // The match starts clean: exclusions and goals cannot be added before kick-off, and none may carry over.
        clearExclusions();
        syncExclusionClock();
        goalTimeline.clear();
    }

    function clearWarmUp() as Void {
        _warmUpActive = false;
    }

    function onStartAnimationEndTick() as Void {
        _startAnimationTimerPending = false;
        WatchUi.requestUpdate();
    }

    function onPauseAnimationEndTick() as Void {
        WatchUi.requestUpdate();
    }

    function onUndoTimerTick() as Void {
        maybeExpireUndoRecords();
        scheduleUndoTimer();
        // The goal that just left its undo window may be the one that reaches the goal limit.
        maybeEndMatchAtGoalLimit();
        WatchUi.requestUpdate();
    }

    function onScoreAdjustModeEndTick() as Void {
        maybeExpireScoreAdjustMode();
        maybeEndMatchAtGoalLimit();
        WatchUi.requestUpdate();
    }

    function isStartAnimationActive() {
        return (_startAnimationUntil != null) && (System.getTimer() <= _startAnimationUntil);
    }

    function isPauseAnimationActive() {
        return (_pauseAnimationUntil != null) && (System.getTimer() <= _pauseAnimationUntil);
    }

    function getPauseAnimationDurationMs() {
        return PAUSE_ANIMATION_DURATION_MS;
    }

    // Colors belong to teams, not sides: team 0 kicks off on the left. A half-time side switch
    // only has to change this mapping (and move the scores) for the colors to follow the teams.
    // With winner stays, the team on each side changes from match to match (team ids 0 = A ...).
    (:colorDisplay)
    function getTeamOnSide(isLeft) {
        if (isWinnerStaysOn()) {
            return (_winnerStays as UrbanFootballWinnerStaysModel).getTeamOnSide(isLeft);
        }
        return isLeft ? 0 : 1;
    }

    (:monochromeDisplay)
    function getTeamOnSide(isLeft) {
        return isLeft ? 0 : 1;
    }

    // Team of the match being played on a side, for counts that belong to the match (fouls): 0 is the
    // team that kicked off on the left. Same as getTeamOnSide() without winner stays; with it,
    // getTeamOnSide() gives the rotating team (A to F), which those counts do not know.
    function getMatchTeamOnSide(isLeft) {
        return isLeft ? 0 : 1;
    }

    // Records the match being closed in the history and, with winner stays, rotates the teams.
    (:colorDisplay)
    function finishMatchInHistory(leftLeaves) as Void {
        if (!isWinnerStaysOn()) {
            matchHistory.finishMatch(scoreA, scoreB, null, null);
            return;
        }
        var model = _winnerStays as UrbanFootballWinnerStaysModel;
        matchHistory.finishMatch(scoreA, scoreB, model.getLeftTeam(), model.getRightTeam());
        if (leftLeaves == null) {
            leftLeaves = model.isLeftDefaultLeaver(scoreA, scoreB);
        }
        model.rotate(scoreA, scoreB, leftLeaves, matchHistory.getCurrentMatchNumber());
    }

    (:monochromeDisplay)
    function finishMatchInHistory(leftLeaves) as Void {
        matchHistory.finishMatch(scoreA, scoreB, null, null);
    }

    // Winner stays: the teams of the match in the lap fields (1 = A), 0 once the mode is turned off.
    // The fields exist only when the mode was on as the recording was created.
    (:colorDisplay)
    function syncTeamsToFit() as Void {
        var leftTeam = 0;
        var rightTeam = 0;
        if (isWinnerStaysOn()) {
            var model = _winnerStays as UrbanFootballWinnerStaysModel;
            leftTeam = model.getLeftTeam() + 1;
            rightTeam = model.getRightTeam() + 1;
        }
        _fitContributor.setMatchTeams(leftTeam, rightTeam);
    }

    (:monochromeDisplay)
    function syncTeamsToFit() as Void {
    }

    // Winner stays: number of teams from the app (0 = off). The rotation starts with the match being
    // played as A against B; see UrbanFootballWinnerStaysModel for changes during the activity.
    (:colorDisplay)
    function configureWinnerStays(teams) as Void {
        if (_winnerStays == null) {
            if (teams == null || teams <= 0) {
                return;
            }
            _winnerStays = new UrbanFootballWinnerStaysModel();
        }
        (_winnerStays as UrbanFootballWinnerStaysModel).setTeamCount(teams, matchHistory.getCurrentMatchNumber());
        syncScoreToFit();
    }

    (:colorDisplay)
    function isWinnerStaysOn() {
        return _winnerStays != null && (_winnerStays as UrbanFootballWinnerStaysModel).isEnabled();
    }

    (:monochromeDisplay)
    function isWinnerStaysOn() {
        return false;
    }

    // The winner-stays model while the mode is on, otherwise null.
    function getWinnerStays() {
        return isWinnerStaysOn() ? _winnerStays : null;
    }

    // [left, right] team letters for the match screen, or null without winner stays.
    (:colorDisplay)
    function getSideTeamLetters() {
        if (!isWinnerStaysOn()) {
            return null;
        }
        var model = _winnerStays as UrbanFootballWinnerStaysModel;
        return [
            UrbanFootballWinnerStays.getLetter(model.getLeftTeam()),
            UrbanFootballWinnerStays.getLetter(model.getRightTeam())
        ];
    }

    (:monochromeDisplay)
    function getSideTeamLetters() {
        return null;
    }

    // [left, right] team colors for the match screen, or null when neither team has one.
    function getSideTeamColors(app) {
        var leftColor = app.getTeamColor(getTeamOnSide(true));
        var rightColor = app.getTeamColor(getTeamOnSide(false));
        if (leftColor == TEAM_COLOR_NONE && rightColor == TEAM_COLOR_NONE) {
            return null;
        }
        return [leftColor, rightColor];
    }

    // The warm-up screen is always dark, whatever the match theme, so its heart-rate header uses the dark colors.
    function getWarmUpHeaderPalette() {
        if (_warmUpHeaderPalette == null) {
            _warmUpHeaderPalette = new UrbanFootballMatchPalette(MATCH_THEME_DARK);
        }
        return _warmUpHeaderPalette;
    }

    // Rebuilt only when the theme setting changes.
    function getMatchPalette(theme) {
        if (_matchPalette == null || _matchPalette.theme != theme) {
            _matchPalette = new UrbanFootballMatchPalette(theme);
        }
        return _matchPalette;
    }

    function onLayout(dc) {
    }

    function onShow() {
    }

    // True only while an AMOLED watch shows the app in its low-power (always-on) mode.
    // MIP watches have no display mode API, so this is always false there.
    function isLowPowerDisplay() {
        if (!_burnInProtected || !(System has :getDisplayMode)) {
            return false;
        }
        return System.getDisplayMode() == System.DISPLAY_MODE_LOW_POWER;
    }

    // Running countdowns of one team on one line, or null when the team has none.
    function joinExclusionTexts(texts as Array<String>) {
        if (texts.size() == 0) {
            return null;
        }
        var line = texts[0];
        for (var i = 1; i < texts.size(); i += 1) {
            line = line + " " + texts[i];
        }
        return line;
    }

    function drawLowPowerScreen(dc, width, height, showTimeOfDay, exclusionsEnabled, timerLayout, foulMarks) as Void {
        var clockTime = System.getClockTime();
        var remainingSeconds = getGoalieRemainingSeconds();
        var gameTimeText = null;
        // Timer layout, once the match is on: the clock label in gameTimeText, the time drawn large.
        var bigTimeText = null;
        // The match countdown takes the game time's place, before kick-off too, as on the bright screens.
        if (showsMatchLine() || activityStarted) {
            var clockParts = getMatchClockParts(Activity.getActivityInfo());
            gameTimeText = formatTimeLine(clockParts[0], clockParts[1]);
            if (timerLayout && activityStarted && clockParts[1] != null) {
                gameTimeText = clockParts[0];
                bigTimeText = clockParts[1];
            }
        }
        // Only running countdowns are kept: the exclusion picker and its highlighted scores
        // last a few seconds while the user is pressing buttons, so the screen is already bright.
        var leftExclusionText = null;
        var rightExclusionText = null;
        if (activityStarted && exclusionsEnabled) {
            var now = System.getTimer();
            leftExclusionText = joinExclusionTexts(formatExclusionTexts(_exclusions.list(true, now)));
            rightExclusionText = joinExclusionTexts(formatExclusionTexts(_exclusions.list(false, now)));
        }
        var clockText = null;
        if (showTimeOfDay) {
            clockText = _clockRenderer.formatClockTime(clockTime, System.getDeviceSettings().is24Hour);
        }

        // Warm-up: its title and running duration instead of the pre-start title; no goalie line,
        // since the goalie timer only starts at kick-off (and fewer lit pixels).
        var titleText = _preStartTitle;
        var showGoalieLine = goalieTimerEnabled;
        if (_warmUpActive) {
            titleText = _warmUpTitle;
            gameTimeText = formatDuration(getSessionTimerMs(Activity.getActivityInfo()) / 1000);
            bigTimeText = null;
            showGoalieLine = false;
        }

        _lowPowerRenderer.drawScreen(
            dc,
            width,
            height,
            clockTime.min,
            activityStarted,
            scoreA,
            scoreB,
            leftExclusionText,
            rightExclusionText,
            titleText,
            gameTimeText,
            showGoalieLine,
            formatGoalieLine(formatGoalieTime(remainingSeconds)),
            remainingSeconds < 0,
            clockText,
            gameTimeText != null && !_warmUpActive && isMatchClockStopped(),
            bigTimeText,
            foulMarks
        );
    }

    function onUpdate(dc) {
        maybeExpireUndoRecords();
        maybeExpireScoreAdjustMode();
        maybeExpireExclusionPicker();
        var width = dc.getWidth();
        var height = dc.getHeight();
        var app = Application.getApp() as UrbanFootballApp;
        var showTimeOfDay = app.isTimeOfDayVisible();
        if (isLowPowerDisplay()) {
            drawLowPowerScreen(dc, width, height, showTimeOfDay, app.areExclusionsEnabled(), app.getMatchLayout() == MATCH_LAYOUT_TIMER, app.areFoulsEnabled() ? getFoulMarks(app) : null);
            return;
        }
        var palette = getMatchPalette(app.getMatchTheme());
        var clockTop = showTimeOfDay ? _clockRenderer.getTop(dc, height) : null;
        var remainingSeconds = getGoalieRemainingSeconds();
        var goalieTimeText = formatGoalieTime(remainingSeconds);
        var formattedGoalieTimeText = formatGoalieLine(goalieTimeText);
        var matchLineText = showsMatchLine() ? formatMatchLine(System.getTimer()) : null;
        // Pre-start layout stays visible during the start overlay to mimic Garmin flow.
        var showPreStartScreen = (!activityStarted && !_warmUpActive) || isStartAnimationActive();
        var showWarmUpScreen = !showPreStartScreen && _warmUpActive;

        if (showPreStartScreen) {
            _preStartRenderer.drawScreen(dc, width, height, _footIcon, _preStartTitle, goalieTimerEnabled, formattedGoalieTimeText, matchLineText, formatGoalLimitLine(), !activityStarted && !_warmUpActive, clockTop);
        } else if (showWarmUpScreen) {
            var warmUpInfo = Activity.getActivityInfo();
            _warmUpRenderer.drawScreen(
                dc,
                width,
                height,
                _heartRateRenderer,
                getWarmUpHeaderPalette(),
                _heartRateRenderer.getHeartRateValue(warmUpInfo),
                _warmUpTitle,
                formatDuration(getSessionTimerMs(warmUpInfo) / 1000),
                _warmUpKickOffHint,
                clockTop
            );
        } else {
            var activityInfo = Activity.getActivityInfo();
            var hrValue = _heartRateRenderer.getHeartRateValue(activityInfo);
            var nowMs = System.getTimer();
            // Period mode replaces the count-up game time with the match countdown, in the same slot.
            var clockParts = getMatchClockParts(activityInfo);
            var gameTimeText = formatTimeLine(clockParts[0], clockParts[1]);
            // Prompt shown instead of the clock label in the timer layout (exclusion picker, Score Adjust,
            // the added time reminder).
            var clockPrompt = null;
            var addedTimeHint = getAddedTimeHint(dc, nowMs);
            if (addedTimeHint != null) {
                gameTimeText = addedTimeHint;
                clockPrompt = addedTimeHint;
            }
            // A stopped match clock is drawn on a band (the game line, or the timer layout's label); a
            // prompt in its place (exclusions) is not.
            var gameLineStopped = isMatchClockStopped();
            var toggleLeftScore = isScoreAdjustModeLeftSide();
            var toggleRightScore = isScoreAdjustModeRightSide();
            var exclusionRows = null;
            var foulsEnabled = app.areFoulsEnabled();
            var exclusionUndoMark = null;
            if (app.areExclusionsEnabled()) {
                var now = System.getTimer();
                exclusionRows = [
                    formatExclusionTexts(_exclusions.list(true, now)),
                    formatExclusionTexts(_exclusions.list(false, now))
                ];
                if (UrbanFootballMatchPalette.showsUndoMarks()) {
                    exclusionUndoMark = getUndoableExclusionMark(now);
                }
            }
            if (exclusionRows != null || foulsEnabled) {
                if (isExclusionPickerActive()) {
                    // Teams that can take the action shown are highlighted; the prompt replaces the game line.
                    if (_pickerAction == REFEREE_ACTION_FOUL_ADD) {
                        gameTimeText = _foulAddPickerLabel;
                        toggleLeftScore = true;
                        toggleRightScore = true;
                    } else if (_pickerAction == REFEREE_ACTION_FOUL_REMOVE) {
                        gameTimeText = _foulRemovePickerLabel;
                        toggleLeftScore = getFoulCount(true) > 0;
                        toggleRightScore = getFoulCount(false) > 0;
                    } else {
                        gameTimeText = formatExclusionPickerLine(app.getExclusionDurationMs());
                        toggleLeftScore = _exclusions.canAdd(true);
                        toggleRightScore = _exclusions.canAdd(false);
                    }
                    clockPrompt = gameTimeText;
                    gameLineStopped = false;
                } else if (isScoreAdjustModeActive()) {
                    // Reminder: in Score Adjust Mode, START opens the referee picker, on a foul when the
                    // foul counter is on.
                    var hint = foulsEnabled ? _foulScoreAdjustHint : _exclusionScoreAdjustHint;
                    if (hint != null) {
                        gameTimeText = hint;
                        clockPrompt = gameTimeText;
                        gameLineStopped = false;
                    }
                }
            }
            // Timer layout: the clock stays on screen, large; a prompt only replaces its label.
            var timerClock = null;
            if (app.getMatchLayout() == MATCH_LAYOUT_TIMER) {
                timerClock = [(clockPrompt != null) ? clockPrompt : clockParts[0], clockParts[1]] as Array<String or Null>;
                var measureText = getTimerClockMeasureText(clockParts[1]);
                if (measureText != null) {
                    timerClock.add(measureText);
                }
            }
            if (timerClock != null && exclusionRows != null && goalieTimerEnabled && showTimeOfDay && _mainScreenRenderer.lacksRoomForExclusionsAndClock()) {
                if (exclusionRows[0].size() == 0 && exclusionRows[1].size() == 0) {
                    // No countdown running: its line is not kept free.
                    exclusionRows = null;
                } else {
                    // The time of day comes back when the last countdown ends.
                    showTimeOfDay = false;
                    clockTop = null;
                }
            }
            _mainScreenRenderer.drawScreen(
                dc,
                width,
                height,
                palette,
                _heartRateRenderer,
                hrValue,
                getScoreIcon(nowMs),
                scoreA,
                scoreB,
                shouldHighlightLeftScore(),
                shouldHighlightRightScore(),
                toggleLeftScore,
                toggleRightScore,
                gameTimeText,
                goalieTimerEnabled,
                formattedGoalieTimeText,
                remainingSeconds < 0,
                clockTop,
                exclusionRows,
                getSideTeamColors(app),
                goalieTimerEnabled && isGoalieResetUndoActive() && UrbanFootballMatchPalette.showsUndoMarks(),
                exclusionUndoMark,
                gameLineStopped,
                timerClock,
                foulsEnabled ? getFoulMarks(app) : null,
                getSideTeamLetters(),
                addedTimeHint != null
            );
        }

        if (showTimeOfDay) {
            // The pre-start and warm-up screens are always dark; the match screen follows the theme.
            var clockColor = (showPreStartScreen || showWarmUpScreen) ? Graphics.COLOR_WHITE : palette.timeOfDay;
            var timeText = _clockRenderer.formatClockTime(System.getClockTime(), System.getDeviceSettings().is24Hour);
            _clockRenderer.drawFooter(dc, width, clockTop, timeText, clockColor);
        }

        // Keep overlay and pre-start background together during start transition.
        if (isStartAnimationActive()) {
            _preStartRenderer.drawStartAnimationOverlay(dc, width, height);
        } else if (isPauseAnimationActive()) {
            // The outline keeps the red sign apart from team panels; the dark warm-up screen has none,
            // and a light theme's white outline would stand out on it.
            _mainScreenRenderer.drawPauseAnimationOverlay(dc, width, height, palette, !showWarmUpScreen && getSideTeamColors(app) != null);
        }
    }

    function onHide() {
        lastHiddenAt = System.getTimer();
    }
}
