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
    // A BACK press held longer than this is a hold. The app never uses BACK holds: on some watches
    // (fenix 7 Pro) the system takes them for its glances, so a hold that reaches the app does nothing.
    const BACK_SHORT_PRESS_MAX_MS = 700;
    const LONG_PRESS_DEDUPE_MS = 300;
    const BACK_RESET_DEDUPE_MS = 250;
    // The onBack of a BACK press that follows its key release comes right after it, or not at all.
    const BACK_PRESS_ON_BACK_AFTER_RELEASE_MS = 500;
    // A BACK press still down after this was taken by the system: onBack stops waiting for its release.
    const BACK_PRESS_MAX_MS = 5000;
    // A touch hold may be followed by a tap from the same contact; ignore it.
    const HOLD_RELEASE_TAP_GUARD_MS = 400;
    // A START press held this long or more is a hold (match clock stoppage); a shorter one is the usual START.
    const START_SHORT_PRESS_MAX_MS = 700;
    // On watches without UP and DOWN buttons, a touch hold stops the match clock only when the finger stays
    // this much longer than the system's own hold delay (about 1 s in the simulator).
    const CLOCK_TOUCH_HOLD_EXTRA_MS = 500;
    // Clock stoppage cues, VibeProfile(duty cycle %, length ms): one long buzz when the clock stops
    // (like a whistle), a shorter one when it restarts.
    const CLOCK_STOP_BUZZ_MS = 500;
    const CLOCK_RESTART_BUZZ_MS = 250;
    // The onKey action of a START press that follows its key release comes right after it, or not at all.
    const START_ACTION_AFTER_RELEASE_MS = 500;

    var _view;
    var _leftButtonDownAt = null;
    var _holdOpenedExclusionPicker = false;
    var _ignoreTapsUntil = null;
    // One BACK button press reaches this delegate as onKeyPressed(ESC), then onBack and
    // onKeyReleased(ESC) in either order. A short press acts once, on its release, which knows how
    // long it was held; a hold does nothing. onBack acts on its own only when no button press
    // accounts for it (swipe right).
    var _backButtonDownAt = null;
    var _backPressOnBackSeen = false;
    var _backPressActed = false;
    var _backPressReleasedAt = null;
    var _lastLeftLongPressAt = -LONG_PRESS_DEDUPE_MS;
    var _consumeNextUpRelease = false;
    var _lastBackResetAt = -BACK_RESET_DEDUPE_MS;
    var _pauseMenuTimer = null;
    // While a period of the match timer is played or stopped, one START press acts once, on its release,
    // which knows how long it was held (as BACK does): a hold stops or restarts the match clock. Everywhere
    // else START acts on its onKey action, as it always has.
    var _startButtonDownAt = null;
    var _startActionSeen = false;
    var _startReleasedAt = null;
    var _replayingStartAction = false;
    // A hold acts as soon as it reaches START_SHORT_PRESS_MAX_MS, while START is still down: no key event
    // comes during a hold, so a one-shot timer marks the threshold (the release still acts if it does not
    // fire). Timer budget: with the refresh tick and the view's undo timer, at most 3 run at once
    // (Score Adjust Mode and the start and pause overlays, until their timers have fired, keep START on
    // its usual path; entering Score Adjust Mode while START is held closes the undo window first).
    var _startHoldTimer = null;
    var _startHoldActed = false;
    // Watches without UP and DOWN buttons (Venu, vivoactive, Approach S50/S7x, D2 Air X10) keep START
    // exactly as before: their top-button hold is the system's controls menu. They stop the match clock
    // by holding the lower half of the screen instead (see onHold).
    var _startHoldAvailable = false;
    // A touch hold on the match clock is in progress: from onHold until the finger leaves the screen.
    // Whether or not it lasted long enough to act, that contact never scores nor resets the goalie timer.
    var _clockTouchHeld = false;
    var _clockTouchHoldAt = null;
    // The START press or clock touch hold in progress began during added time: its hold whistles the end
    // of the period. One that began before the time was up stays a stoppage hold, so it never whistles.
    var _holdWhistles = false;
    var _sessionNameGeneric = null;
    var _sessionNameIndoor = null;
    var _sessionNameOutdoor = null;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
        _pauseMenuTimer = new Timer.Timer();
        _startHoldTimer = new Timer.Timer();
        var buttons = System.getDeviceSettings().inputButtons;
        _startHoldAvailable = ((buttons & System.BUTTON_INPUT_UP) != 0) && ((buttons & System.BUTTON_INPUT_DOWN) != 0);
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

        // An exclusion just started is taken back by its team's control, like a goal.
        if (delta > 0 && _view.isExclusionUndoSide(isLeft)) {
            if (_view.undoLastExclusion()) {
                vibrate(25, 60);
            }
            WatchUi.requestUpdate();
            return;
        }

        // So is a foul just counted (UNDO_TEAM_FOUL).
        if (delta > 0 && _view.isFoulUndoSide(isLeft)) {
            if (_view.undoLastFoul()) {
                vibrate(25, 60);
            }
            WatchUi.requestUpdate();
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
        // No score to adjust before kick-off (pre-start screen or warm-up).
        if (!_view.activityStarted) {
            return;
        }

        var now = System.getTimer();
        // Ignore repeated key-repeat events while the same long press is held.
        if ((now - _lastLeftLongPressAt) < LONG_PRESS_DEDUPE_MS) {
            return;
        }

        _lastLeftLongPressAt = now;
        cancelClockTouchHold();
        if (_view.isScoreAdjustModeActive()) {
            _view.clearScoreAdjustMode();
        } else {
            // A START press still down gives way to Score Adjust Mode: its hold timer stops (timer
            // budget) and its release does nothing.
            if (_startButtonDownAt != null) {
                _startHoldTimer.stop();
                _startHoldActed = true;
            }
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

        // The same control again within 3 seconds takes the reset back.
        if (_view.isGoalieResetUndoActive()) {
            if (_view.undoGoalieReset() && withVibration) {
                vibrate(25, 60);
            }
            WatchUi.requestUpdate();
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

    // A BACK press still down is lost when the match screen was hidden since it went down (another
    // screen, or a system overlay that took the button, such as the glances a BACK hold opens on some
    // watches) or when it is older than any deliberate press: its release, if it ever comes, is not
    // a command here, and onBack no longer waits for it.
    function isBackPressLost(now) {
        if (_backButtonDownAt == null) {
            return false;
        }
        var hiddenAt = _view.lastHiddenAt;
        return ((now - _backButtonDownAt) > BACK_PRESS_MAX_MS)
            || ((hiddenAt != null) && (hiddenAt >= _backButtonDownAt));
    }

    // The single action of one short BACK press or swipe right: before the first START, go back to
    // the setup questions; otherwise close the open mode, kick off after the warm-up, or reset the
    // goalie timer.
    function handleBackCommand() as Void {
        if (_view.isPreStart()) {
            returnToSetup();
        } else if (_view.isScoreAdjustModeActive()) {
            _view.clearScoreAdjustMode();
            WatchUi.requestUpdate();
        } else if (_view.isExclusionPickerActive()) {
            cancelExclusionPicker();
        } else if (_view.isWarmUpActive()) {
            kickOff();
        } else {
            handleBackReset();
        }
    }

    // True when a START press now waits for its release: a period of the match timer is being played
    // or stopped, so a hold can stop or restart its clock, or whistle its end in added time.
    // Too Many Timers is a fatal error that cannot be caught: the hold timer may only start when at most
    // the refresh tick and the undo timer run. Hence the pending checks, which also cover the few
    // milliseconds between the end of Score Adjust Mode or of the start overlay and their timer firing.
    function shouldStartActOnRelease() {
        return _startHoldAvailable && canHoldMatchClock();
    }

    function canHoldMatchClock() {
        return (_view.canStopMatchClock() || (_view.isMatchClockStopped() && _view.isRecording) || _view.canWhistlePeriodEnd())
            && !_view.isScoreAdjustModePending()
            && !_view.isExclusionPickerActive()
            && !_view.isPauseAnimationActive()
            && !_view.isStartAnimationTimerPending();
    }

    // Same rule as a BACK press: a START press is lost when the match screen was hidden since it went
    // down, or when it is older than any deliberate press.
    function isStartPressLost(now) {
        if (_startButtonDownAt == null) {
            return false;
        }
        var hiddenAt = _view.lastHiddenAt;
        return ((now - _startButtonDownAt) > BACK_PRESS_MAX_MS)
            || ((hiddenAt != null) && (hiddenAt >= _startButtonDownAt));
    }

    // START still down at the threshold: the hold acts now, so the vibration tells when to let go.
    function onStartHoldThreshold() as Void {
        if (_startButtonDownAt == null || _startHoldActed || isStartPressLost(System.getTimer())) {
            return;
        }
        _startHoldActed = true;
        handleStartHold();
    }

    // Same rule as a button press: a hold is lost when the match screen was hidden since it began.
    function isClockTouchLost() {
        var hiddenAt = _view.lastHiddenAt;
        return (hiddenAt != null) && (_clockTouchHoldAt != null) && (hiddenAt >= _clockTouchHoldAt);
    }

    // The finger stayed on the match clock long enough: same action and vibrations as a START hold.
    function onClockTouchHoldThreshold() as Void {
        if (_clockTouchHeld && !isClockTouchLost() && canHoldMatchClock()) {
            handleStartHold();
        }
    }

    // A button pressed meanwhile takes over: the hold no longer acts, and its timer is freed (timer budget).
    function cancelClockTouchHold() as Void {
        if (_clockTouchHeld) {
            _startHoldTimer.stop();
        }
    }

    // True for a touch event that ends a hold of the match clock, which is then over.
    function isClockTouchContact() {
        if (_clockTouchHeld) {
            _startHoldTimer.stop();
            _clockTouchHeld = false;
            return !isClockTouchLost();
        }
        return false;
    }

    // The usual START command, run on the release of a short press.
    function runStartAction() as Void {
        _replayingStartAction = true;
        onKey(new WatchUi.KeyEvent(WatchUi.KEY_ENTER, WatchUi.PRESS_TYPE_ACTION));
        _replayingStartAction = false;
    }

    // A START hold during a period: stops the match clock, or restarts it during a stoppage; in added
    // time, whistles the end of the period (one long buzz, like a stop). The activity keeps recording
    // either way. If the period ended, or its time ran out, while START was held, nothing happens.
    function handleStartHold() as Void {
        if (_view.isMatchClockStopped()) {
            if (_view.restartMatchClock()) {
                vibrateProfiles([new Attention.VibeProfile(100, CLOCK_RESTART_BUZZ_MS)]);
            }
        } else if (_holdWhistles) {
            if (_view.whistlePeriodEnd()) {
                vibrateProfiles([new Attention.VibeProfile(100, CLOCK_STOP_BUZZ_MS)]);
            } else {
                playCommandRefusedFeedback();
            }
        } else if (_view.stopMatchClock()) {
            vibrateProfiles([new Attention.VibeProfile(100, CLOCK_STOP_BUZZ_MS)]);
        } else {
            playCommandRefusedFeedback();
        }
        WatchUi.requestUpdate();
    }

    // The whistle on the screen, touched in added time: starts the half-time break like a START hold; in
    // the last period it does what START does there (pause the activity and open its menu). Before the
    // time is up it only gives the refused feedback, so a stray touch never ends a period early.
    function blowWhistle() as Void {
        if (!_view.canWhistlePeriodEnd()) {
            playCommandRefusedFeedback();
            return;
        }
        if (_view.isInFinalAddedTime()) {
            if (!_view.isStartAnimationActive()) {
                runStartAction();
            }
            return;
        }
        if (_view.whistlePeriodEnd()) {
            vibrateProfiles([new Attention.VibeProfile(100, CLOCK_STOP_BUZZ_MS)]);
        }
        WatchUi.requestUpdate();
    }

    // Pre-start screen: back to the last setup question to change an answer. Nothing is recorded yet,
    // so nothing else changes (no kick-off, no goalie reset, no vibration).
    function returnToSetup() as Void {
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp) {
            (baseApp as UrbanFootballApp).returnToSetupFromPreStart();
        }
    }

    function areExclusionsEnabled() {
        var baseApp = Application.getApp();
        return (baseApp instanceof UrbanFootballApp) && (baseApp as UrbanFootballApp).areExclusionsEnabled();
    }

    function areFoulsEnabled() {
        var baseApp = Application.getApp();
        return (baseApp instanceof UrbanFootballApp) && (baseApp as UrbanFootballApp).areFoulsEnabled();
    }

    // True when the live match can open the referee picker (exclusions, fouls) right now.
    function canStartExclusionCommand() {
        return (areExclusionsEnabled() || areFoulsEnabled())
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

    // Same double short buzz for any command that cannot act now.
    function playCommandRefusedFeedback() as Void {
        playExclusionRefusedFeedback();
    }

    function openExclusionPicker() as Void {
        var firstAction = _view.getFirstRefereeAction();
        if (firstAction == null) {
            return;
        }
        var exclusions = _view.getExclusions();
        if (firstAction == REFEREE_ACTION_EXCLUSION && !exclusions.canAdd(true) && !exclusions.canAdd(false)) {
            // Exclusions alone (a foul would come first), and both teams already have the maximum running.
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

    // UP / DOWN or a tap on a half in the referee picker: the action shown, for that side's team.
    function applyPickerAction(isLeft) as Void {
        var action = _view.getPickerAction();
        if (action == REFEREE_ACTION_FOUL_ADD) {
            addFoulFromPicker(isLeft);
        } else if (action == REFEREE_ACTION_FOUL_REMOVE) {
            removeFoulFromPicker(isLeft);
        } else {
            startExclusionFromPicker(isLeft);
        }
    }

    function addFoulFromPicker(isLeft) as Void {
        var app = Application.getApp() as UrbanFootballApp;
        var limitAlert = _view.addFoul(isLeft, app.getFoulLimit());
        if (limitAlert == null) {
            playExclusionRefusedFeedback();
        } else if (limitAlert) {
            // The limit is reached, or passed (in futsal: a free kick from 10 m).
            _view.playFoulLimitAlert();
        } else {
            vibrateProfiles([new Attention.VibeProfile(100, 150)]);
        }
        WatchUi.requestUpdate();
    }

    function removeFoulFromPicker(isLeft) as Void {
        if (_view.removeFoul(isLeft)) {
            vibrate(50, 100);
        } else {
            // That team has no foul in this period.
            playExclusionRefusedFeedback();
        }
        WatchUi.requestUpdate();
    }

    // START in the referee picker: the next action, or close it when there is no other.
    function showNextPickerAction() as Void {
        if (_view.showNextPickerAction()) {
            vibrateProfiles([new Attention.VibeProfile(50, 60)]);
        } else {
            cancelExclusionPicker();
        }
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

        _view.kickOff();
        playStartFeedback();
        WatchUi.requestUpdate();
    }

    function onTap(clickEvent) {
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp && (baseApp as UrbanFootballApp).isTouchscreenDisabled()) {
            return true;
        }
        if (!_view.activityStarted || !_view.isRecording || _view.isPauseAnimationActive()) {
            return true;
        }

        if (isClockTouchContact()) {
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
            applyPickerAction(x < width / 2);
            return true;
        }

        if (_view.isWhistleTouched(x, y, width)) {
            blowWhistle();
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
    // On those watches, while the match clock can be stopped or restarted, a hold on the lower half (the
    // match time) does that instead, once it has lasted CLOCK_TOUCH_HOLD_EXTRA_MS more.
    function onHold(clickEvent) {
        var baseApp = Application.getApp();
        if (baseApp instanceof UrbanFootballApp && (baseApp as UrbanFootballApp).isTouchscreenDisabled()) {
            return false;
        }
        if (!_startHoldAvailable
            && clickEvent.getCoordinates()[1] >= System.getDeviceSettings().screenHeight / 2
            && canHoldMatchClock()) {
            _clockTouchHeld = true;
            _clockTouchHoldAt = System.getTimer();
            _holdWhistles = _view.canWhistlePeriodEnd();
            _startHoldTimer.stop();
            _startHoldTimer.start(method(:onClockTouchHoldThreshold), CLOCK_TOUCH_HOLD_EXTRA_MS, false);
            return true;
        }
        if (!canOpenExclusionPicker()) {
            return false;
        }

        _holdOpenedExclusionPicker = true;
        openExclusionPicker();
        return true;
    }

    function onRelease(clickEvent) {
        if (isClockTouchContact()) {
            _ignoreTapsUntil = System.getTimer() + HOLD_RELEASE_TAP_GUARD_MS;
            return true;
        }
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
        cancelClockTouchHold();

        if (key == WatchUi.KEY_UP) {
            _consumeNextUpRelease = false;
            _leftButtonDownAt = now;
            return true;
        }

        if (key == WatchUi.KEY_DOWN) {
            return true;
        }

        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            if (_startButtonDownAt != null && !isStartPressLost(now)) {
                // Key repeat of a press already held: it keeps its start time.
                return true;
            }
            _startButtonDownAt = null;
            // A new press: the onKey action of the previous one has come by now.
            _startReleasedAt = null;
            if (!shouldStartActOnRelease()) {
                return false;
            }
            _startButtonDownAt = now;
            _startActionSeen = false;
            _startHoldActed = false;
            _holdWhistles = _view.canWhistlePeriodEnd();
            _startHoldTimer.stop();
            _startHoldTimer.start(method(:onStartHoldThreshold), START_SHORT_PRESS_MAX_MS, false);
            return true;
        }

        if (key == WatchUi.KEY_ESC) {
            _backButtonDownAt = now;
            _backPressOnBackSeen = false;
            _backPressActed = false;
            _backPressReleasedAt = null;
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
                applyPickerAction(true);
            } else {
                adjustScore(true, 1, false);
            }
            return true;
        }

        if (key == WatchUi.KEY_DOWN) {
            if (_view.isScoreAdjustModeActive()) {
                decreaseSelectedScoreFromToggleMode(true);
            } else if (_view.isExclusionPickerActive()) {
                applyPickerAction(false);
            } else {
                adjustScore(false, 1, false);
            }
            return true;
        }

        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            if (_startButtonDownAt == null) {
                // START acted on its onKey action (no period being played when it went down).
                return false;
            }
            _startHoldTimer.stop();
            if (isStartPressLost(now)) {
                _startButtonDownAt = null;
                return true;
            }
            var startShortPress = (now - _startButtonDownAt) < START_SHORT_PRESS_MAX_MS;
            _startButtonDownAt = null;
            // If this press's onKey action has not come yet, it must not act again.
            _startReleasedAt = _startActionSeen ? null : now;
            if (_startHoldActed) {
                // The hold already acted when it reached the threshold.
                _startHoldActed = false;
            } else if (startShortPress) {
                runStartAction();
            } else {
                handleStartHold();
            }
            return true;
        }

        if (key == WatchUi.KEY_ESC) {
            if (_backButtonDownAt == null || isBackPressLost(now)) {
                // The press went down on another screen (pause menu, goalie settings) whose BACK
                // brought the match screen back, or the system took it: it is not a command here.
                _backButtonDownAt = null;
                return true;
            }

            var shortPress = (now - _backButtonDownAt) < BACK_SHORT_PRESS_MAX_MS;
            _backButtonDownAt = null;
            // If this press's onBack has not come yet, it must not act again.
            _backPressReleasedAt = _backPressOnBackSeen ? null : now;
            // A hold does nothing, and neither does a press whose hold already acted as the menu behavior.
            if (shortPress && !_backPressActed) {
                handleBackCommand();
            }
            return true;
        }

        return false;
    }

    function onMenu() {
        _consumeNextUpRelease = true;
        _leftButtonDownAt = null;
        // On watches whose menu behavior is a BACK button hold (Venu 2), that press has now acted.
        if (_backButtonDownAt != null) {
            _backPressActed = true;
        }
        handleToggleModeLongPress();
        return true;
    }

    function onBack() {
        var now = System.getTimer();
        if (isBackPressLost(now)) {
            _backButtonDownAt = null;
        }

        if (_backButtonDownAt != null) {
            // The release of this press has not been handled yet: it decides for the whole press.
            _backPressOnBackSeen = true;
            return true;
        }

        if (_backPressReleasedAt != null) {
            var sameBackPress = (now - _backPressReleasedAt) < BACK_PRESS_ON_BACK_AFTER_RELEASE_MS;
            _backPressReleasedAt = null;
            if (sameBackPress) {
                // The release of this press has already acted.
                return true;
            }
        }

        // A finger that slides off the match clock after holding it is not a swipe.
        if (isClockTouchContact()) {
            return true;
        }

        // Swipe right on touch watches: no key events, so onBack is the command. During the warm-up
        // it does nothing: kick-off only comes from the BACK button, so a touch cannot start the match.
        if (!_view.isWarmUpActive()) {
            handleBackCommand();
        }
        return true;
    }

    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        var keyType = keyEvent.getType();

        if (key == WatchUi.KEY_UP || key == WatchUi.KEY_DOWN || key == WatchUi.KEY_ESC) {
            return true;
        }

        if (key == WatchUi.KEY_MENU) {
            return onMenu();
        }

        if ((key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) && keyType == WatchUi.PRESS_TYPE_ACTION
            && !_replayingStartAction) {
            var now = System.getTimer();
            if (isStartPressLost(now)) {
                _startButtonDownAt = null;
            }
            if (_startButtonDownAt != null) {
                // The release of this press decides for the whole press.
                _startActionSeen = true;
                return true;
            }
            if (_startReleasedAt != null) {
                var sameStartPress = (now - _startReleasedAt) < START_ACTION_AFTER_RELEASE_MS;
                _startReleasedAt = null;
                if (sameStartPress) {
                    // The release of this press has already acted.
                    return true;
                }
            }
        }

        if ((key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) && keyType == WatchUi.PRESS_TYPE_ACTION) {
            if (_view.isScoreAdjustModeActive()) {
                if (canStartExclusionCommand()) {
                    // Exclusions or fouls enabled: hold UP (Score Adjust Mode), then START opens the referee picker.
                    openExclusionPicker();
                } else {
                    decreaseSelectedScoreFromToggleMode(true);
                }
                return true;
            }

            if (_view.isExclusionPickerActive()) {
                // START shows the next action (closes the picker when there is none), never pauses,
                // like it never pauses in Score Adjust Mode.
                showNextPickerAction();
                return true;
            }

            if (_view.isPauseAnimationActive() || _view.isStartAnimationActive()) {
                return true;
            }

            if (_view.session == null) {
                createSessionForCurrentMode();
            }

            if (_view.isRecording) {
                // A period or break that ended since the last refresh is settled while the session
                // still records, so its lap closes before the recording stops and the goalie timer
                // is paused in the phase that follows.
                _view.pauseMatchTimer();
                _view.session.stop();
                _view.pauseGoalieTimer();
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
