using Toybox.Activity;
using Toybox.ActivityRecording;
using Toybox.Application;
using Toybox.Attention;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

class UrbanFootballActivityDelegate extends WatchUi.BehaviorDelegate {

    const MAX_SCORE = 99;
    const LONG_PRESS_THRESHOLD_MS = 550;
    const BACK_LONG_PRESS_THRESHOLD_MS = 700;
    const LONG_PRESS_DEDUPE_MS = 300;
    const BACK_RESET_DEDUPE_MS = 250;
    // A touch hold may be followed by a tap from the same contact; ignore it.
    const HOLD_RELEASE_TAP_GUARD_MS = 400;

    var _view;
    var _leftButtonDownAt = null;
    var _holdOpenedExclusionPicker = false;
    var _consumeBackReleasePressedAt = null;
    var _exclusionPickerClosedByBackAt = null;
    var _ignoreTapsUntil = null;
    var _backButtonDownAt = null;
    var _lastLeftLongPressAt = -LONG_PRESS_DEDUPE_MS;
    var _consumeNextUpRelease = false;
    var _suppressNextOnBack = false;
    var _lastBackResetAt = -BACK_RESET_DEDUPE_MS;
    var _lastKickOffAt = -BACK_RESET_DEDUPE_MS;
    var _pauseMenuTimer = null;
    var _sessionNameGeneric = null;
    var _sessionNameIndoor = null;
    var _sessionNameOutdoor = null;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
        _pauseMenuTimer = new Timer.Timer();
        _sessionNameGeneric = WatchUi.loadResource(Rez.Strings.sessionNameGeneric);
        _sessionNameIndoor = WatchUi.loadResource(Rez.Strings.sessionNameIndoor);
        _sessionNameOutdoor = WatchUi.loadResource(Rez.Strings.sessionNameOutdoor);
    }

    function vibrate(durationMs, strength) {
        if (Attention has :vibrate) {
            var vibeData = [new Attention.VibeProfile(durationMs, strength)];
            Attention.vibrate(vibeData);
        }
    }

    function playStartFeedback() as Void {
        // Mirrors the official activity start cue: one tone + a short light haptic pulse.
        if (Attention has :playTone) {
            try {
                Attention.playTone(Attention.TONE_START);
            } catch (ex) {
                // Some devices may not expose tone output at runtime.
            }
        }

        if (Attention has :vibrate) {
            try {
                Attention.vibrate([new Attention.VibeProfile(20, 60)]);
            } catch (ex) {
                // Keep start flow alive even if haptics are unavailable.
            }
        }
    }

    function playPauseFeedback() as Void {
        // Matches Garmin-style pause cue: stop tone with a light pulse.
        if (Attention has :playTone) {
            try {
                Attention.playTone(Attention.TONE_STOP);
            } catch (ex) {
                // Some devices may not expose tone output at runtime.
            }
        }

        if (Attention has :vibrate) {
            try {
                Attention.vibrate([new Attention.VibeProfile(24, 65)]);
            } catch (ex) {
                // Keep pause flow alive even if haptics are unavailable.
            }
        }
    }

    function showPauseMenuAfterOverlay() as Void {
        _pauseMenuTimer.start(method(:onPauseOverlayFinished), _view.getPauseAnimationDurationMs() + 40, false);
    }

    function onPauseOverlayFinished() as Void {
        var app = Application.getApp() as UrbanFootballApp;
        if (app != null) {
            app.openPauseMenuView();
        }
    }

    function adjustScore(isLeft, delta, withVibration) {
        // Ignore scoring inputs on the pre-start screen.
        if (!_view.activityStarted || !_view.isRecording) {
            return;
        }

        if (_view.isScoreUndoWindowActive()) {
            if (delta > 0 && _view.isScoreUndoSide(isLeft)) {
                if (_view.undoLastScoreIncrease()) {
                    vibrate(25, 60);
                }
                WatchUi.requestUpdate();
            }
            return;
        }

        var previousScore = isLeft ? _view.scoreA : _view.scoreB;

        if (isLeft) {
            _view.scoreA += delta;
            if (_view.scoreA < 0) {
                _view.scoreA = 0;
            } else if (_view.scoreA > MAX_SCORE) {
                _view.scoreA = MAX_SCORE;
            }
        } else {
            _view.scoreB += delta;
            if (_view.scoreB < 0) {
                _view.scoreB = 0;
            } else if (_view.scoreB > MAX_SCORE) {
                _view.scoreB = MAX_SCORE;
            }
        }

        var updatedScore = isLeft ? _view.scoreA : _view.scoreB;
        if (updatedScore == previousScore) {
            return;
        }

        _view.syncScoreToFit();
        _view.recordScoreChange(isLeft, updatedScore - previousScore);

        if (delta > 0) {
            _view.startScoreUndoWindow(isLeft);
            maybeResetGoalieTimerOnGoal(isLeft);
        }

        if (withVibration) {
            vibrate(25, 60);
        }
        WatchUi.requestUpdate();
    }

    function maybeResetGoalieTimerOnGoal(scorerIsLeft) as Void {
        // Optional rotation rule (app setting): a conceded goal sends a new goalie in.
        if (!_view.goalieTimerEnabled) {
            return;
        }

        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp && (baseApp as UrbanFootballApp).doesGoalResetGoalieTimer(scorerIsLeft)) {
            _view.resetGoalieTimerForConcededGoal();
        }
    }

    function handleToggleModeLongPress() {
        // No score to adjust before kick-off.
        if (_view.isWarmUpActive()) {
            return;
        }

        var now = System.getTimer();
        // Ignore repeated key-repeat events while the same long press is held.
        if ((now - _lastLeftLongPressAt) < LONG_PRESS_DEDUPE_MS) {
            return;
        }

        _lastLeftLongPressAt = now;
        if (_view.isScoreAdjustModeActive()) {
            _view.clearScoreAdjustMode();
        } else {
            _view.enterScoreAdjustMode(true);
        }
        WatchUi.requestUpdate();
    }

    function decreaseSelectedScoreFromToggleMode(withVibration) as Void {
        if (!_view.isScoreAdjustModeActive()) {
            return;
        }

        var selectedLeft = _view.isScoreAdjustModeLeftSide();
        adjustScore(selectedLeft, -1, withVibration);
        _view.refreshScoreAdjustModeTimeout();
        WatchUi.requestUpdate();
    }

    function resetGoalieTimer(withVibration) {
        if (!_view.goalieTimerEnabled) {
            return;
        }

        _view.resetGoalieTimer();
        if (withVibration) {
            vibrate(50, 100);
        }
        WatchUi.requestUpdate();
    }

    function handleBackReset() {
        if (!_view.goalieTimerEnabled) {
            return;
        }

        var now = System.getTimer();
        // ESC may arrive through multiple paths; de-dupe to avoid double resets.
        if ((now - _lastBackResetAt) < BACK_RESET_DEDUPE_MS) {
            return;
        }

        _lastBackResetAt = now;
        resetGoalieTimer(true);
    }

    function areExclusionsEnabled() {
        var baseApp = Application.getApp();
        return (baseApp instanceof UrbanFootballApp) && (baseApp as UrbanFootballApp).areExclusionsEnabled();
    }

    // True when the live match can take a new exclusion command right now.
    function canStartExclusionCommand() {
        return areExclusionsEnabled()
            && _view.activityStarted
            && _view.isRecording
            && !_view.isPauseAnimationActive()
            && !_view.isStartAnimationActive()
            && !_view.isExclusionPickerActive();
    }

    function canOpenExclusionPicker() {
        return canStartExclusionCommand() && !_view.isScoreAdjustModeActive();
    }

    function vibrateProfiles(profiles) as Void {
        if (Attention has :vibrate) {
            Attention.vibrate(profiles);
        }
    }

    // VibeProfile takes (duty cycle %, length ms).
    function playExclusionRefusedFeedback() as Void {
        vibrateProfiles([
            new Attention.VibeProfile(60, 70),
            new Attention.VibeProfile(0, 90),
            new Attention.VibeProfile(60, 70)
        ]);
    }

    function openExclusionPicker() as Void {
        var exclusions = _view.getExclusions();
        if (!exclusions.canAdd(true) && !exclusions.canAdd(false)) {
            // Both teams already have the maximum number of exclusions running.
            playExclusionRefusedFeedback();
            return;
        }

        _view.openExclusionPicker();
        vibrateProfiles([new Attention.VibeProfile(50, 60)]);
        WatchUi.requestUpdate();
    }

    function startExclusionFromPicker(isLeft) as Void {
        var app = Application.getApp() as UrbanFootballApp;
        if (_view.startExclusion(isLeft, app.getExclusionDurationMs())) {
            vibrateProfiles([new Attention.VibeProfile(100, 200)]);
        } else {
            // This team already has the maximum number of exclusions running.
            playExclusionRefusedFeedback();
        }
        WatchUi.requestUpdate();
    }

    function cancelExclusionPicker() as Void {
        _view.clearExclusionPicker();
        WatchUi.requestUpdate();
    }

    function createSessionForCurrentMode() {
        var sessionName = _sessionNameGeneric;
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp) {
            var app = baseApp as UrbanFootballApp;
            if (app.isGpsEnabled()) {
                sessionName = _sessionNameOutdoor;
            } else {
                sessionName = _sessionNameIndoor;
            }
            app.applyGpsMode();
        }

        // The FIT score fields are created with the session, before it is first started.
        _view.setRecordingSession(ActivityRecording.createSession({
            :name => sessionName,
            :sport => Activity.SPORT_SOCCER
        }));
    }

    function isWarmUpEnabled() {
        var baseApp = Application.getApp();
        return (baseApp instanceof UrbanFootballApp) && (baseApp as UrbanFootballApp).isWarmUpEnabled();
    }

    // BACK during the warm-up: the warm-up keeps its own lap and the match starts.
    function kickOff() as Void {
        if (!_view.isWarmUpActive() || !_view.isRecording) {
            return;
        }
        if (_view.isStartAnimationActive() || _view.isPauseAnimationActive()) {
            return;
        }

        _lastKickOffAt = System.getTimer();
        _view.kickOff();
        playStartFeedback();
        WatchUi.requestUpdate();
    }

    function openGoalieConfiguration() as Void {
        var app = Application.getApp() as UrbanFootballApp;
        app.openGoalieModeView(true);
    }

    function onTap(clickEvent) {
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp && (baseApp as UrbanFootballApp).isTouchscreenDisabled()) {
            return true;
        }
        if (!_view.activityStarted || !_view.isRecording || _view.isPauseAnimationActive()) {
            return true;
        }

        if (_ignoreTapsUntil != null) {
            var ignoreTap = System.getTimer() < _ignoreTapsUntil;
            _ignoreTapsUntil = null;
            if (ignoreTap) {
                return true;
            }
        }

        var coords = clickEvent.getCoordinates();
        var x = coords[0];
        var y = coords[1];
        var width = System.getDeviceSettings().screenWidth;
        var height = System.getDeviceSettings().screenHeight;

        if (_view.goalieTimerEnabled && y > height * 0.7) {
            resetGoalieTimer(true);
            return true;
        }

        if (_view.isScoreAdjustModeActive()) {
            return true;
        }

        if (_view.isExclusionPickerActive()) {
            startExclusionFromPicker(x < width / 2);
            return true;
        }

        if (_view.isScoreUndoWindowActive()) {
            var tappedLeftScore = x < width / 2;
            if (_view.isScoreUndoSide(tappedLeftScore)) {
                if (_view.undoLastScoreIncrease()) {
                    vibrate(25, 60);
                }
                WatchUi.requestUpdate();
            }
            return true;
        }

        if (x < width / 2) {
            adjustScore(true, 1, false);
        } else {
            adjustScore(false, 1, false);
        }

        return true;
    }

    // Touch alternative (the only one on two-button watches): hold the screen to open the exclusion picker.
    function onHold(clickEvent) {
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp && (baseApp as UrbanFootballApp).isTouchscreenDisabled()) {
            return false;
        }
        if (!canOpenExclusionPicker()) {
            return false;
        }

        _holdOpenedExclusionPicker = true;
        openExclusionPicker();
        return true;
    }

    function onRelease(clickEvent) {
        if (!_holdOpenedExclusionPicker) {
            return false;
        }

        _holdOpenedExclusionPicker = false;
        _ignoreTapsUntil = System.getTimer() + HOLD_RELEASE_TAP_GUARD_MS;
        return true;
    }

    function onKeyPressed(keyEvent) {
        var key = keyEvent.getKey();
        var now = System.getTimer();

        if (key == WatchUi.KEY_UP) {
            _consumeNextUpRelease = false;
            _leftButtonDownAt = now;
            return true;
        }

        if (key == WatchUi.KEY_DOWN) {
            return true;
        }

        if (key == WatchUi.KEY_ESC) {
            _backButtonDownAt = now;
            return true;
        }

        return false;
    }

    function onKeyReleased(keyEvent) {
        var key = keyEvent.getKey();
        var now = System.getTimer();

        if (key == WatchUi.KEY_UP) {
            if (_consumeNextUpRelease) {
                _consumeNextUpRelease = false;
                _leftButtonDownAt = null;
                return true;
            }

            var leftLongPress = (_leftButtonDownAt != null) && ((now - _leftButtonDownAt) >= LONG_PRESS_THRESHOLD_MS);
            _leftButtonDownAt = null;

            if (leftLongPress) {
                handleToggleModeLongPress();
            } else if (_view.isScoreAdjustModeActive()) {
                _view.switchScoreAdjustModeSide();
            } else if (_view.isExclusionPickerActive()) {
                startExclusionFromPicker(true);
            } else {
                adjustScore(true, 1, false);
            }
            return true;
        }

        if (key == WatchUi.KEY_DOWN) {
            if (_view.isScoreAdjustModeActive()) {
                decreaseSelectedScoreFromToggleMode(true);
            } else if (_view.isExclusionPickerActive()) {
                startExclusionFromPicker(false);
            } else {
                adjustScore(false, 1, false);
            }
            return true;
        }

        if (key == WatchUi.KEY_ESC) {
            if (_consumeBackReleasePressedAt != null) {
                // onBack already closed the exclusion picker for this very press.
                var sameBackPress = (_consumeBackReleasePressedAt == _backButtonDownAt);
                _consumeBackReleasePressedAt = null;
                if (sameBackPress) {
                    _backButtonDownAt = null;
                    return true;
                }
            }

            if (_view.isScoreAdjustModeActive()) {
                _view.clearScoreAdjustMode();
                WatchUi.requestUpdate();
                return true;
            }

            if (_view.isExclusionPickerActive()) {
                _backButtonDownAt = null;
                // An onBack for the same press may still follow; it must not reset the goalie timer.
                _exclusionPickerClosedByBackAt = now;
                cancelExclusionPicker();
                return true;
            }

            var backLongPress = (_backButtonDownAt != null) && ((now - _backButtonDownAt) >= BACK_LONG_PRESS_THRESHOLD_MS);
            _backButtonDownAt = null;

            if (backLongPress) {
                // Consume the paired onBack callback after opening settings.
                _suppressNextOnBack = true;
                openGoalieConfiguration();
            } else if (_view.isWarmUpActive()) {
                kickOff();
            } else {
                handleBackReset();
            }
            return true;
        }

        return false;
    }

    function onMenu() {
        _consumeNextUpRelease = true;
        _leftButtonDownAt = null;
        handleToggleModeLongPress();
        return true;
    }

    function onBack() {
        if (_suppressNextOnBack) {
            _suppressNextOnBack = false;
            return true;
        }

        if (_view.isScoreAdjustModeActive()) {
            _view.clearScoreAdjustMode();
            WatchUi.requestUpdate();
            return true;
        }

        if (_view.isExclusionPickerActive()) {
            // onBack can arrive before the key release: swallow that release so it does not reset the goalie timer.
            _consumeBackReleasePressedAt = _backButtonDownAt;
            cancelExclusionPicker();
            return true;
        }

        if (_exclusionPickerClosedByBackAt != null) {
            var closedSameBackPress = (System.getTimer() - _exclusionPickerClosedByBackAt) < BACK_RESET_DEDUPE_MS;
            _exclusionPickerClosedByBackAt = null;
            if (closedSameBackPress) {
                return true;
            }
        }

        // Kick-off only comes from the physical BACK key, never from a swipe; and the same press
        // must not also reset the goalie timer that kick-off has just started.
        if (_view.isWarmUpActive() || ((System.getTimer() - _lastKickOffAt) < BACK_RESET_DEDUPE_MS)) {
            return true;
        }

        handleBackReset();
        return true;
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        var keyType = keyEvent.getType();

        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN || key == WatchUi.KEY_ESC) {
            return true;
        }

        if (key == WatchUi.KEY_MENU) {
            _consumeNextUpRelease = true;
            _leftButtonDownAt = null;
            handleToggleModeLongPress();
            return true;
        }

        if ((key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) && keyType == WatchUi.PRESS_TYPE_ACTION) {
            if (_view.isScoreAdjustModeActive()) {
                if (canStartExclusionCommand()) {
                    // Exclusions enabled: hold UP (Score Adjust Mode), then START opens the exclusion picker.
                    openExclusionPicker();
                } else {
                    decreaseSelectedScoreFromToggleMode(true);
                }
                return true;
            }

            if (_view.isExclusionPickerActive()) {
                // START closes the picker without pausing, like it never pauses in Score Adjust Mode.
                cancelExclusionPicker();
                return true;
            }

            if (_view.isPauseAnimationActive() || _view.isStartAnimationActive()) {
                return true;
            }

            if (_view.session == null) {
                createSessionForCurrentMode();
            }

            if (_view.isRecording) {
                _view.session.stop();
                _view.pauseGoalieTimer();
                _view.pauseMatchTimer();
                _view.isRecording = false;
                _view.clearScoreUndoWindow();
                _view.clearScoreAdjustMode();
                _view.syncExclusionClock();
                _view.triggerPauseAnimation();
                playPauseFeedback();
                showPauseMenuAfterOverlay();
            } else {
                var firstStart = !_view.activityStarted && !_view.isWarmUpActive();
                _view.session.start();
                _view.isRecording = true;
                _view.clearScoreAdjustMode();
                if (firstStart) {
                    // First start initializes runtime counters and launch overlay once.
                    if (isWarmUpEnabled()) {
                        _view.startWarmUp();
                    } else {
                        _view.markActivityStarted();
                    }
                    playStartFeedback();
                } else {
                    _view.resumeGoalieTimer();
                    _view.resumeMatchTimer();
                    // Resume from an already-started activity should still use start cue/overlay.
                    _view.triggerStartAnimation();
                    playStartFeedback();
                }
                _view.syncExclusionClock();
            }

            WatchUi.requestUpdate();
            return true;
        }

        return false;
    }
}
