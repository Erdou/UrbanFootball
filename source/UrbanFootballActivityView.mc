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
    const START_ANIMATION_DURATION_MS = 1400;
    const PAUSE_ANIMATION_DURATION_MS = 900;
    const SCORE_UNDO_WINDOW_MS = 3000;
    const SCORE_ADJUST_MODE_TIMEOUT_MS = 5000;

    var scoreA = 0;
    var scoreB = 0;
    var goalieTimerStart = 0;
    var goalieTimerEnabled = true;
    var goalieTimerDurationSeconds = 420;

    var session = null;
    var isRecording = false;
    var activityStarted = false;
    var _fitContributor = null;

    // Warm-up: the session records but the match (game clock, goalie timer, scoring) waits for kick-off.
    var _warmUpActive = false;
    // Session timer value at kick-off; the game clock counts from here (0 when there was no warm-up).
    var _kickOffTimerMs = 0;

    var _footIcon = null;
    var _gameTimeLabel = null;
    var _gameTimeSeparator = null;
    var _goalieTimePrefix = null;
    var _preStartTitle = null;
    var _startAnimationUntil = null;
    var _pauseAnimationUntil = null;
    var _lastGoalieAlertAt = null;
    var _goaliePausedRemainingSeconds = null;
    var _scoreUndoSide = null;
    var _scoreUndoExpiresAt = null;
    var _scoreAdjustModeSide = null;
    var _scoreAdjustModeExpiresAt = null;

    var _refreshTimer;
    var _startAnimationTimer;
    var _pauseAnimationTimer;
    var _scoreUndoTimer;
    var _scoreAdjustModeTimer;

    var _heartRateRenderer;
    var _preStartRenderer;
    var _mainScreenRenderer;
    var _clockRenderer;
    var _warmUpRenderer;
    var _warmUpTitle = null;
    var _warmUpKickOffHint = null;

    function initialize() {
        View.initialize();

        goalieTimerStart = System.getTimer();
        _footIcon = WatchUi.loadResource(Rez.Drawables.FootIconScore) as Graphics.BitmapType;
        _gameTimeLabel = WatchUi.loadResource(Rez.Strings.gameTimeLabel);
        _gameTimeSeparator = WatchUi.loadResource(Rez.Strings.gameTimeSeparator);
        _goalieTimePrefix = WatchUi.loadResource(Rez.Strings.goalieTimePrefix);
        _preStartTitle = WatchUi.loadResource(Rez.Strings.preStartTitle);
        _warmUpTitle = WatchUi.loadResource(Rez.Strings.warmUpTitle);
        _warmUpKickOffHint = WatchUi.loadResource(Rez.Strings.warmUpKickOffHint);

        _heartRateRenderer = new UrbanFootballHeartRateRenderer();
        _preStartRenderer = new UrbanFootballPreStartRenderer();
        _mainScreenRenderer = new UrbanFootballMainScreenRenderer();
        _clockRenderer = new UrbanFootballClockRenderer();
        _warmUpRenderer = new UrbanFootballWarmUpRenderer();

        _refreshTimer = new Timer.Timer();
        _refreshTimer.start(method(:onTimerTick), 1000, true);

        _startAnimationTimer = new Timer.Timer();
        _pauseAnimationTimer = new Timer.Timer();
        _scoreUndoTimer = new Timer.Timer();
        _scoreAdjustModeTimer = new Timer.Timer();
    }

    function onTimerTick() as Void {
        // Central heartbeat for time-based UI updates and goalie overtime vibration.
        maybeExpireScoreUndoWindow();
        maybeExpireScoreAdjustMode();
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
    }

    function startScoreUndoWindow(isLeft) as Void {
        _scoreUndoSide = isLeft;
        _scoreUndoExpiresAt = System.getTimer() + SCORE_UNDO_WINDOW_MS;
        _scoreUndoTimer.start(method(:onScoreUndoEndTick), SCORE_UNDO_WINDOW_MS + 30, false);
    }

    function clearScoreUndoWindow() as Void {
        _scoreUndoSide = null;
        _scoreUndoExpiresAt = null;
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
            }
        } else {
            if (scoreB > 0) {
                scoreB -= 1;
            }
        }

        syncScoreToFit();
        clearScoreUndoWindow();
        return true;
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
        clearWarmUp();
    }

    function syncScoreToFit() as Void {
        // Keep the FIT session fields equal to the displayed score at all times,
        // so whatever is on screen when the activity is saved is what gets recorded.
        if (_fitContributor != null) {
            _fitContributor.setScore(scoreA, scoreB);
        }
    }

    function maybePulseGoalieAlert() as Void {
        if (!goalieTimerEnabled || !isRecording || !(Attention has :vibrate)) {
            _lastGoalieAlertAt = null;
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

    function formatGameLine(gameTimeText) {
        var label = "Game";
        if (_gameTimeLabel != null) {
            label = _gameTimeLabel;
        }

        var separator = ": ";
        if (_gameTimeSeparator != null) {
            separator = _gameTimeSeparator;
        }

        return label + separator + gameTimeText;
    }

    function formatGoalieLine(goalieTimeText) {
        var prefix = "Goalie: ";
        if (_goalieTimePrefix != null) {
            prefix = _goalieTimePrefix;
        }

        return prefix + goalieTimeText;
    }

    // Match time only: the session timer minus whatever was recorded before kick-off.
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

        addSessionLap();
        _kickOffTimerMs = getSessionTimerMs(Activity.getActivityInfo());
        _warmUpActive = false;
        markActivityStarted();
    }

    function clearWarmUp() as Void {
        _warmUpActive = false;
        _kickOffTimerMs = 0;
    }

    // Single entry point for FIT laps: closes the current lap at the session's current time and opens
    // a new one. Kick-off uses it; period and match boundaries should go through it too.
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

    function onLayout(dc) {
    }

    function onShow() {
    }

    function onUpdate(dc) {
        maybeExpireScoreUndoWindow();
        maybeExpireScoreAdjustMode();
        var width = dc.getWidth();
        var height = dc.getHeight();
        var app = Application.getApp() as UrbanFootballApp;
        var showTimeOfDay = app.isTimeOfDayVisible();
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
                _heartRateRenderer.getHeartRateValue(warmUpInfo),
                _warmUpTitle,
                formatDuration(getSessionTimerMs(warmUpInfo) / 1000),
                _warmUpKickOffHint,
                clockTop
            );
        } else {
            var activityInfo = Activity.getActivityInfo();
            var hrValue = _heartRateRenderer.getHeartRateValue(activityInfo);
            var gameTime = formatGameTime(activityInfo);
            var gameTimeText = formatGameLine(gameTime);
            _mainScreenRenderer.drawScreen(
                dc,
                width,
                height,
                _heartRateRenderer,
                hrValue,
                _footIcon,
                scoreA,
                scoreB,
                shouldHighlightLeftScore(),
                shouldHighlightRightScore(),
                isScoreAdjustModeLeftSide(),
                isScoreAdjustModeRightSide(),
                gameTimeText,
                goalieTimerEnabled,
                formattedGoalieTimeText,
                remainingSeconds < 0,
                isRecording,
                activityStarted,
                clockTop
            );
        }

        if (showTimeOfDay) {
            var clockColor = (showPreStartScreen || showWarmUpScreen) ? Graphics.COLOR_WHITE : Graphics.COLOR_BLACK;
            var timeText = _clockRenderer.formatClockTime(System.getClockTime(), System.getDeviceSettings().is24Hour);
            _clockRenderer.drawFooter(dc, width, clockTop, timeText, clockColor);
        }

        // Keep overlay and pre-start background together during start transition.
        if (isStartAnimationActive()) {
            _preStartRenderer.drawStartAnimationOverlay(dc, width, height);
        } else if (isPauseAnimationActive()) {
            _mainScreenRenderer.drawPauseAnimationOverlay(dc, width, height);
        }
    }

    function onHide() {
    }
}
