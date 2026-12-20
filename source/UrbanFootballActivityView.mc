import Toybox.Lang;
using Toybox.Activity;
using Toybox.Application;
using Toybox.Attention;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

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
    const SCORE_ADJUST_MODE_TIMEOUT_MS = 5000;
    const EXCLUSION_PICKER_TIMEOUT_MS = 5000;
    // End-of-exclusion alert: three long buzzes (about 1.3 s), unlike any other cue in the app.
    const EXCLUSION_END_BUZZ_MS = 350;
    const EXCLUSION_END_BUZZ_GAP_MS = 150;
    const EXCLUSION_END_ALERT_MS = 1350;
    // Silence kept between two queued end alerts so each ended exclusion is felt separately.
    const EXCLUSION_END_ALERT_SPACING_MS = 400;
    // How long the lap fields keep a closed match's score after its lap is closed (see startNewMatch).
    const LAP_FIELDS_HOLD_MS = 2000;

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
    // While set, the lap fields keep the score of the match whose lap was just closed.
    var _lapFieldsHeldUntil = null;
    // Warm-up: the session records but the match (game clock, goalie timer, scoring) waits for kick-off.
    var _warmUpActive = false;
    // When the view last left the screen (another screen, or a system overlay on top): a key press
    // that went down before then is no longer the match screen's.
    var lastHiddenAt = null;

    var _footIcon = null;
    var _gameTimeLabel = null;
    var _gameTimeSeparator = null;
    var _goalieTimePrefix = null;
    var _preStartTitle = null;
    var _startAnimationUntil = null;
    var _pauseAnimationUntil = null;
    var _lastGoalieAlertAt = null;
    var _goaliePreAlertArmed = false;
    var _goaliePreAlertFired = false;
    var _goaliePreAlertThresholdSeconds = 0;
    var _goaliePausedRemainingSeconds = null;
    var _scoreUndoSide = null;
    var _scoreUndoExpiresAt = null;
    // Goalie clock reference before the goal under undo restarted it; null if that goal did not.
    var _scoreUndoGoalieTimerStart = null;
    var _scoreUndoGoaliePreAlertArmed = false;
    var _scoreUndoGoaliePreAlertFired = false;
    var _scoreAdjustModeSide = null;
    var _scoreAdjustModeExpiresAt = null;
    var _exclusionPickerExpiresAt = null;
    var _pendingExclusionEndAlerts = 0;
    var _exclusionEndAlertPlayingUntil = null;
    var _nextExclusionEndAlertAt = null;
    var _exclusionPickerLabel = null;
    var _exclusionScoreAdjustHint = null;
    var _exclusions as UrbanFootballExclusionModel;

    var _refreshTimer;
    var _startAnimationTimer;
    var _pauseAnimationTimer;
    var _scoreUndoTimer;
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
        _gameTimeLabel = WatchUi.loadResource(Rez.Strings.gameTimeLabel);
        _gameTimeSeparator = WatchUi.loadResource(Rez.Strings.gameTimeSeparator);
        _goalieTimePrefix = WatchUi.loadResource(Rez.Strings.goalieTimePrefix);
        _preStartTitle = WatchUi.loadResource(Rez.Strings.preStartTitle);
        _exclusionPickerLabel = WatchUi.loadResource(Rez.Strings.exclusionPickerLabel);
        _exclusionScoreAdjustHint = WatchUi.loadResource(Rez.Strings.exclusionScoreAdjustHint);
        _exclusions = new UrbanFootballExclusionModel();
        _warmUpTitle = WatchUi.loadResource(Rez.Strings.warmUpTitle);
        _warmUpKickOffHint = WatchUi.loadResource(Rez.Strings.warmUpKickOffHint);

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
        _scoreUndoTimer = new Timer.Timer();
        _scoreAdjustModeTimer = new Timer.Timer();
    }

    function onTimerTick() as Void {
        // Central heartbeat for time-based UI updates and goalie pre-alert/overtime vibrations.
        maybeExpireScoreUndoWindow();
        maybeExpireScoreAdjustMode();
        maybeExpireExclusionPicker();
        syncExclusionClock();
        // Exclusion alerts go first so goalie pre-alerts and overtime pulses never cut them short.
        maybeAlertExclusionEnd();
        maybeReleaseLapFields();
        maybeGoaliePreAlert();
        maybePulseGoalieAlert();
        WatchUi.requestUpdate();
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
            if (activityStarted && !isRecording) {
                _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
            }
            _lastGoalieAlertAt = null;
            rearmGoaliePreAlert();
            _scoreUndoGoalieTimerStart = null;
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

        if (!isRecording && _goaliePausedRemainingSeconds != null) {
            return _goaliePausedRemainingSeconds;
        }

        return computeGoalieRemainingFromClock(System.getTimer());
    }

    function pauseGoalieTimer() as Void {
        if (!activityStarted) {
            return;
        }

        _goaliePausedRemainingSeconds = computeGoalieRemainingFromClock(System.getTimer());
        _lastGoalieAlertAt = null;
    }

    function resumeGoalieTimer() as Void {
        if (!activityStarted || _goaliePausedRemainingSeconds == null) {
            return;
        }

        var elapsedSeconds = goalieTimerDurationSeconds - _goaliePausedRemainingSeconds;
        goalieTimerStart = System.getTimer() - (elapsedSeconds * 1000);
        _goaliePausedRemainingSeconds = null;
        _lastGoalieAlertAt = null;
    }

    function resetGoalieTimer() as Void {
        goalieTimerStart = System.getTimer();
        _goaliePausedRemainingSeconds = null;
        if (activityStarted && !isRecording) {
            _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
        }
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
        // Once the countdown is restarted by hand, undoing the last goal keeps the new countdown.
        _scoreUndoGoalieTimerStart = null;
    }

    function rearmGoaliePreAlert() as Void {
        // Each goalie cycle warns at most once, and only after its countdown is seen above the threshold.
        _goaliePreAlertArmed = false;
        _goaliePreAlertFired = false;
    }

    function resetGoalieTimerForConcededGoal() as Void {
        // Same restart as a manual reset, but remember the previous goalie cycle for the score undo.
        // Goals only count while recording and pausing closes the undo window, so the running
        // clock reference and the pre-alert state are all the undo needs to put back.
        var startBeforeGoal = goalieTimerStart;
        var preAlertArmedBeforeGoal = _goaliePreAlertArmed;
        var preAlertFiredBeforeGoal = _goaliePreAlertFired;
        resetGoalieTimer();
        _scoreUndoGoalieTimerStart = startBeforeGoal;
        _scoreUndoGoaliePreAlertArmed = preAlertArmedBeforeGoal;
        _scoreUndoGoaliePreAlertFired = preAlertFiredBeforeGoal;
    }

    function restoreGoalieTimerBeforeUndoneGoal() as Void {
        if (_scoreUndoGoalieTimerStart == null) {
            return;
        }

        goalieTimerStart = _scoreUndoGoalieTimerStart;
        // Keep the pre-alert where that cycle left it: no second warning, none skipped.
        _goaliePreAlertArmed = _scoreUndoGoaliePreAlertArmed;
        _goaliePreAlertFired = _scoreUndoGoaliePreAlertFired;
        _scoreUndoGoalieTimerStart = null;
        _lastGoalieAlertAt = null;
    }

    function startScoreUndoWindow(isLeft) as Void {
        _scoreUndoSide = isLeft;
        _scoreUndoExpiresAt = System.getTimer() + SCORE_UNDO_WINDOW_MS;
        _scoreUndoGoalieTimerStart = null;
        _scoreUndoTimer.start(method(:onScoreUndoEndTick), SCORE_UNDO_WINDOW_MS + 30, false);
    }

    function clearScoreUndoWindow() as Void {
        _scoreUndoSide = null;
        _scoreUndoExpiresAt = null;
        _scoreUndoGoalieTimerStart = null;
        _scoreUndoTimer.stop();
    }

    function maybeExpireScoreUndoWindow() as Void {
        if (_scoreUndoExpiresAt == null) {
            return;
        }

        if (!isScoreUndoWindowActive()) {
            clearScoreUndoWindow();
        }
    }

    function enterScoreAdjustMode(isLeft) as Void {
        clearScoreUndoWindow();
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
        return (_scoreUndoExpiresAt != null) && (System.getTimer() < _scoreUndoExpiresAt);
    }

    function shouldHighlightLeftScore() {
        return isScoreUndoWindowActive() && (_scoreUndoSide != null) && _scoreUndoSide;
    }

    function shouldHighlightRightScore() {
        return isScoreUndoWindowActive() && (_scoreUndoSide != null) && !_scoreUndoSide;
    }

    function isScoreUndoSide(isLeft) {
        return isScoreUndoWindowActive() && (_scoreUndoSide != null) && (_scoreUndoSide == isLeft);
    }

    function undoLastScoreIncrease() {
        if (!isScoreUndoWindowActive() || _scoreUndoSide == null) {
            return false;
        }

        if (_scoreUndoSide) {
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
        clearScoreUndoWindow();
        return true;
    }

    // Mirrors a real scoreboard change into the goal timeline: increases are stamped with
    // the current game time, decreases remove that side's latest goal.
    function recordScoreChange(isLeft, change) as Void {
        if (change > 0) {
            var gameTimeMs = getCurrentGameTimeMs(Activity.getActivityInfo());
            for (var i = 0; i < change; i += 1) {
                goalTimeline.addGoal(isLeft, gameTimeMs);
            }
        } else {
            for (var i = 0; i < -change; i += 1) {
                goalTimeline.removeLatestGoal(isLeft);
            }
        }
    }

    function setRecordingSession(newSession) as Void {
        session = newSession;
        _fitContributor = null;
        if (newSession != null) {
            _fitContributor = new UrbanFootballFitContributor(newSession);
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
        _kickOffTimerMs = 0;
        _lapFieldsHeldUntil = null;
        clearWarmUp();
    }

    function syncScoreToFit() as Void {
        // Keep the FIT fields equal to the score at all times, so whatever is on screen when a lap
        // is closed or the activity is saved is what gets recorded: the lap holds the match being
        // played, the session adds it to the matches already finished (just this match until the
        // first "New match").
        if (_fitContributor != null) {
            if (_lapFieldsHeldUntil == null) {
                _fitContributor.setMatchScore(scoreA, scoreB);
            }
            _fitContributor.setSessionScore(
                matchHistory.getFinishedLeftTotal() + scoreA,
                matchHistory.getFinishedRightTotal() + scoreB
            );
        }
    }

    function canStartNewMatch() {
        return activityStarted && session != null;
    }

    // Closes the match being played and kicks off the next one, without stopping the recording.
    // The caller resumes the session first: the closed match keeps its own FIT lap, with its score
    // in the lap fields, and the next lap starts now. Score, game clock, goalie timer,
    // exclusions and goal timeline restart.
    // Returns false (nothing changed) before kick-off.
    function startNewMatch() {
        if (!canStartNewMatch()) {
            return false;
        }

        // The closed lap must carry this match's score. The SDK writes field data "at the next
        // opportunity" and a later setData() replaces a value not yet written, so the lap fields
        // keep this score for a moment after addLap() before following the new match.
        releaseLapFields();
        if (addSessionLap()) {
            _lapFieldsHeldUntil = System.getTimer() + LAP_FIELDS_HOLD_MS;
        }
        matchHistory.finishMatch(scoreA, scoreB);

        scoreA = 0;
        scoreB = 0;
        clearScoreUndoWindow();
        clearScoreAdjustMode();
        // Exclusions belong to the match: running countdowns and their pending end alerts are dropped.
        clearExclusions();
        // So does the goal timeline: its minutes count from this match's kick-off.
        goalTimeline.clear();
        syncScoreToFit();

        _kickOffTimerMs = getSessionTimerMs(Activity.getActivityInfo());
        goalieTimerStart = System.getTimer();
        _goaliePausedRemainingSeconds = null;
        if (!isRecording) {
            _goaliePausedRemainingSeconds = goalieTimerDurationSeconds;
        }
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
        triggerStartAnimation();
        return true;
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
    // a new one. Kick-off after the warm-up and match boundaries use it; period boundaries should too.
    function addSessionLap() {
        if (session == null || !isRecording) {
            return false;
        }

        try {
            return session.addLap();
        } catch (ex) {
            return false;
        }
    }

    function maybeGoaliePreAlert() as Void {
        if (!goalieTimerEnabled || !isRecording || !(Attention has :vibrate)) {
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

        // A playing or queued exclusion end alert keeps priority; warn on a later tick, once it is over.
        if (isExclusionEndAlertPlaying() || _pendingExclusionEndAlerts > 0) {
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
        if (!goalieTimerEnabled || !isRecording || !(Attention has :vibrate)) {
            _lastGoalieAlertAt = null;
            return;
        }

        if (isExclusionEndAlertPlaying()) {
            // Resume overtime pulses on the next tick, once the exclusion alert has finished.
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

    function openExclusionPicker() as Void {
        // Modal like Score Adjust Mode: the next UP/DOWN chooses the team instead of scoring.
        clearScoreUndoWindow();
        clearScoreAdjustMode();
        _exclusionPickerExpiresAt = System.getTimer() + EXCLUSION_PICKER_TIMEOUT_MS;
        WatchUi.requestUpdate();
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
        return _exclusions.add(isLeft, durationMs, System.getTimer());
    }

    // Single place deciding whether exclusion countdowns run (match clock stoppages can join here).
    function shouldExclusionClockRun() {
        return activityStarted && isRecording;
    }

    function syncExclusionClock() as Void {
        var now = System.getTimer();
        if (shouldExclusionClockRun()) {
            _exclusions.resumeAll(now);
        } else {
            _exclusions.pauseAll(now);
        }
    }

    function clearExclusions() as Void {
        _exclusions.clear();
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

    // The match clock as [label, time or null]: the single source of the clock text. The score layout
    // joins both into the game line ("Game: 12:34"); the timer layout draws the time large under the label.
    function getMatchClockParts(activityInfo) as Array<String or Null> {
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
        _lastGoalieAlertAt = null;
        rearmGoaliePreAlert();
        clearScoreUndoWindow();
        clearScoreAdjustMode();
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

    // Ends the warm-up: it keeps its own lap and the match starts from 00:00.
    function kickOff() as Void {
        if (!_warmUpActive) {
            return;
        }

        // The warm-up lap closes with 0-0 in its lap fields, held like a finished match's (see startNewMatch).
        releaseLapFields();
        if (addSessionLap()) {
            _lapFieldsHeldUntil = System.getTimer() + LAP_FIELDS_HOLD_MS;
        }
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
        WatchUi.requestUpdate();
    }

    function onPauseAnimationEndTick() as Void {
        WatchUi.requestUpdate();
    }

    function onScoreUndoEndTick() as Void {
        maybeExpireScoreUndoWindow();
        WatchUi.requestUpdate();
    }

    function onScoreAdjustModeEndTick() as Void {
        maybeExpireScoreAdjustMode();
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
    function getTeamOnSide(isLeft) {
        return isLeft ? 0 : 1;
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

    function drawLowPowerScreen(dc, width, height, showTimeOfDay, exclusionsEnabled, timerLayout) as Void {
        var clockTime = System.getClockTime();
        var remainingSeconds = getGoalieRemainingSeconds();
        var gameTimeText = null;
        // Timer layout: the clock label in gameTimeText, the time drawn large.
        var bigTimeText = null;
        if (activityStarted) {
            var clockParts = getMatchClockParts(Activity.getActivityInfo());
            gameTimeText = formatTimeLine(clockParts[0], clockParts[1]);
            if (timerLayout && clockParts[1] != null) {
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
            bigTimeText
        );
    }

    function onUpdate(dc) {
        maybeExpireScoreUndoWindow();
        maybeExpireScoreAdjustMode();
        maybeExpireExclusionPicker();
        var width = dc.getWidth();
        var height = dc.getHeight();
        var app = Application.getApp() as UrbanFootballApp;
        var showTimeOfDay = app.isTimeOfDayVisible();
        if (isLowPowerDisplay()) {
            drawLowPowerScreen(dc, width, height, showTimeOfDay, app.areExclusionsEnabled(), app.getMatchLayout() == MATCH_LAYOUT_TIMER);
            return;
        }
        var palette = getMatchPalette(app.getMatchTheme());
        var clockTop = showTimeOfDay ? _clockRenderer.getTop(dc, height) : null;
        var remainingSeconds = getGoalieRemainingSeconds();
        var goalieTimeText = formatGoalieTime(remainingSeconds);
        var formattedGoalieTimeText = formatGoalieLine(goalieTimeText);
        // Pre-start layout stays visible during the start overlay to mimic Garmin flow.
        var showPreStartScreen = (!activityStarted && !_warmUpActive) || isStartAnimationActive();
        var showWarmUpScreen = !showPreStartScreen && _warmUpActive;

        if (showPreStartScreen) {
            _preStartRenderer.drawScreen(dc, width, height, _footIcon, _preStartTitle, goalieTimerEnabled, formattedGoalieTimeText, !activityStarted && !_warmUpActive, clockTop);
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
            var clockParts = getMatchClockParts(activityInfo);
            var gameTimeText = formatTimeLine(clockParts[0], clockParts[1]);
            // Prompt shown instead of the clock label in the timer layout (exclusion picker, Score Adjust).
            var clockPrompt = null;
            var toggleLeftScore = isScoreAdjustModeLeftSide();
            var toggleRightScore = isScoreAdjustModeRightSide();
            var exclusionRows = null;
            if (app.areExclusionsEnabled()) {
                var now = System.getTimer();
                exclusionRows = [
                    formatExclusionTexts(_exclusions.list(true, now)),
                    formatExclusionTexts(_exclusions.list(false, now))
                ];
                if (isExclusionPickerActive()) {
                    // Teams that can still take an exclusion are highlighted; the prompt replaces the game line.
                    gameTimeText = formatExclusionPickerLine(app.getExclusionDurationMs());
                    clockPrompt = gameTimeText;
                    toggleLeftScore = _exclusions.canAdd(true);
                    toggleRightScore = _exclusions.canAdd(false);
                } else if (isScoreAdjustModeActive() && _exclusionScoreAdjustHint != null) {
                    // Reminder: in Score Adjust Mode, START opens the exclusion picker.
                    gameTimeText = _exclusionScoreAdjustHint;
                    clockPrompt = gameTimeText;
                }
            }
            // Timer layout: the clock stays on screen, large; a prompt only replaces its label.
            var timerClock = null;
            if (app.getMatchLayout() == MATCH_LAYOUT_TIMER) {
                timerClock = [(clockPrompt != null) ? clockPrompt : clockParts[0], clockParts[1]] as Array<String or Null>;
            }
            _mainScreenRenderer.drawScreen(
                dc,
                width,
                height,
                palette,
                _heartRateRenderer,
                hrValue,
                _footIcon,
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
                isRecording,
                activityStarted,
                clockTop,
                exclusionRows,
                getSideTeamColors(app),
                timerClock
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
