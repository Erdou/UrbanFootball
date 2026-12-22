import Toybox.Lang;
using Toybox.Graphics;
using Toybox.Math;

// Values stored by the "matchTheme" app setting.
enum {
    MATCH_THEME_LIGHT = 0,
    MATCH_THEME_DARK = 1
}

// Values stored by the "leftTeamColor" and "rightTeamColor" app settings.
// Keep them stable: they are saved in the user's settings.
enum {
    TEAM_COLOR_NONE = 0,
    TEAM_COLOR_WHITE = 1,
    TEAM_COLOR_BLACK = 2,
    TEAM_COLOR_RED = 3,
    TEAM_COLOR_ORANGE = 4,
    TEAM_COLOR_YELLOW = 5,
    TEAM_COLOR_GREEN = 6,
    TEAM_COLOR_SKY_BLUE = 7,
    TEAM_COLOR_BLUE = 8,
    TEAM_COLOR_PURPLE = 9,
    TEAM_COLOR_PINK = 10
}

// Number of TEAM_COLOR_* values, "None" included.
const TEAM_COLOR_COUNT = 11;

// Every color drawn on the live match screen, for one theme.
// Renderers read colors from here instead of hard-coding them, so a new theme
// (or per-team colors) only has to supply a different set of values.
class UrbanFootballMatchPalette {

    const SCORE_ADJUST_ORANGE = 0xFF8C00;

    // Team panel fills, indexed by TEAM_COLOR_*. Every channel is 0x00, 0x55, 0xAA or 0xFF so the
    // 64-color MIP screens show exactly the same color as AMOLED ones (other values get rounded,
    // e.g. 0x87CEEB sky blue turns lavender). Score digits on each fill are black or white, whichever
    // contrasts more; every fill must reach 4.5:1 with one of them (see the team-colors standard).
    const TEAM_COLOR_FILLS = [
        null,
        0xFFFFFF,
        0x000000,
        0xFF0000,
        0xFF5500,
        0xFFFF00,
        0x00AA00,
        0x00AAFF,
        0x0000FF,
        0xAA00FF,
        0xFF00FF
    ];
    // Below this contrast with the background (WCAG minimum for non-text elements), a team panel
    // gets an edge in the secondary text color so it still stands out (white on light, black on dark).
    const TEAM_PANEL_MIN_CONTRAST = 3.0;

    var theme;
    var background;
    // Scores, heart rate value and heart rate gauge cursor.
    var primaryText;
    // Game time line.
    var secondaryText;
    // What can still be undone (3-second window): the score after a goal, the countdown of an
    // exclusion just started, the goalie line after a reset.
    var scoreUndo;
    // Score selected in Score Adjust Mode.
    var scoreAdjust;
    var goalie;
    var goalieOvertime;
    // Running exclusion countdowns under each score.
    var exclusionCountdown;
    // Foul pips of a team at its foul limit, and its foul count past the limit.
    var foulLimit;
    // Band behind the match clock line during a stoppage, and the text drawn on it.
    var clockStoppedFill;
    var clockStoppedText;
    // Heart rate gauge arcs; zones 2 to 5 also color the heart glyph.
    var heartRateZone1;
    var heartRateZone2;
    var heartRateZone3;
    var heartRateZone4;
    var heartRateZone5;
    // Heart glyph when there is no reading or the reading is in zone 1.
    var heartRateRestGlyph;
    // Border around the gauge cursor, or null for none. Keeps a light cursor
    // visible on bright arcs such as the green zone.
    var heartRateCursorBorder;
    var timeOfDay;
    var recordingDot;
    var pausedDot;
    var pauseOverlay;
    // Per TEAM_COLOR_*: score digits drawn on the team panel, and the panel edge color
    // (the fill itself, or secondaryText when the fill is too close to the background).
    var _teamTexts as Array<Number or Null> = [] as Array<Number or Null>;
    var _teamEdges as Array<Number or Null> = [] as Array<Number or Null>;

    function initialize(themeId) {
        theme = (themeId == MATCH_THEME_DARK) ? MATCH_THEME_DARK : MATCH_THEME_LIGHT;

        // Colors shared by both themes.
        scoreAdjust = SCORE_ADJUST_ORANGE;
        exclusionCountdown = Graphics.COLOR_RED;
        foulLimit = Graphics.COLOR_RED;
        recordingDot = Graphics.COLOR_GREEN;
        pausedDot = Graphics.COLOR_RED;
        pauseOverlay = Graphics.COLOR_RED;
        heartRateZone2 = Graphics.COLOR_BLUE;
        heartRateZone3 = Graphics.COLOR_GREEN;
        heartRateZone4 = Graphics.COLOR_ORANGE;
        heartRateZone5 = Graphics.COLOR_RED;

        if (theme == MATCH_THEME_DARK) {
            // Neutral text tones mirror the light theme so muted elements stay muted.
            background = Graphics.COLOR_BLACK;
            primaryText = Graphics.COLOR_WHITE;
            secondaryText = Graphics.COLOR_LT_GRAY;
            scoreUndo = Graphics.COLOR_LT_GRAY;
            // Dark gray would fade next to the bright zone 2-5 arcs on black.
            heartRateZone1 = Graphics.COLOR_LT_GRAY;
            heartRateRestGlyph = Graphics.COLOR_LT_GRAY;
            heartRateCursorBorder = Graphics.COLOR_BLACK;
            timeOfDay = Graphics.COLOR_WHITE;
        } else {
            background = Graphics.COLOR_WHITE;
            primaryText = Graphics.COLOR_BLACK;
            secondaryText = Graphics.COLOR_DK_GRAY;
            scoreUndo = Graphics.COLOR_DK_GRAY;
            heartRateZone1 = Graphics.COLOR_LT_GRAY;
            heartRateRestGlyph = Graphics.COLOR_DK_GRAY;
            heartRateCursorBorder = null;
            timeOfDay = Graphics.COLOR_BLACK;
        }

        initGoalieColors();
        initClockStoppedColors();
        initTeamStyles();
    }

    (:colorDisplay)
    function initGoalieColors() as Void {
        goalie = Graphics.COLOR_YELLOW;
        goalieOvertime = Graphics.COLOR_RED;
    }

    // Monochrome screens turn yellow into white, invisible on the light theme, and red into black: the
    // goalie line takes the text color. The minus sign tells the overtime.
    (:monochromeDisplay)
    function initGoalieColors() as Void {
        goalie = primaryText;
        goalieOvertime = primaryText;
    }

    // Stopped match clock: the Score Adjust orange with black text (9:1) in both themes.
    (:colorDisplay)
    function initClockStoppedColors() as Void {
        clockStoppedFill = SCORE_ADJUST_ORANGE;
        clockStoppedText = Graphics.COLOR_BLACK;
    }

    // Monochrome screens cannot show orange: the band is the text color and the text the background.
    (:monochromeDisplay)
    function initClockStoppedColors() as Void {
        clockStoppedFill = primaryText;
        clockStoppedText = background;
    }

    // Score text and panel edge color of every team color, for this theme.
    (:colorDisplay)
    function initTeamStyles() as Void {
        _teamTexts = new [TEAM_COLOR_COUNT] as Array<Number or Null>;
        _teamEdges = new [TEAM_COLOR_COUNT] as Array<Number or Null>;
        for (var i = 1; i < TEAM_COLOR_COUNT; i += 1) {
            var fill = TEAM_COLOR_FILLS[i];
            var onBlack = getContrastRatio(fill, Graphics.COLOR_BLACK);
            var onWhite = getContrastRatio(fill, Graphics.COLOR_WHITE);
            _teamTexts[i] = (onBlack >= onWhite) ? Graphics.COLOR_BLACK : Graphics.COLOR_WHITE;
            _teamEdges[i] = (getContrastRatio(fill, background) >= TEAM_PANEL_MIN_CONTRAST) ? fill : secondaryText;
        }
    }

    // Monochrome builds never show team colors.
    (:monochromeDisplay)
    function initTeamStyles() as Void {
    }

    // Watches with a color screen; monochrome ones are built with the other variant (see monkey.jungle).
    (:colorDisplay)
    static function supportsTeamColors() {
        return true;
    }

    (:monochromeDisplay)
    static function supportsTeamColors() {
        return false;
    }

    // Gray marks on what can still be undone (goalie line after a reset, countdown of a new
    // exclusion). Monochrome screens have no gray: it comes out like the normal text, so it would
    // mark nothing. Those watches rely on the vibration.
    (:colorDisplay)
    static function showsUndoMarks() {
        return true;
    }

    (:monochromeDisplay)
    static function showsUndoMarks() {
        return false;
    }

    (:colorDisplay)
    function getTeamFill(colorId) {
        return TEAM_COLOR_FILLS[colorId];
    }

    function getTeamText(colorId) {
        return _teamTexts[colorId];
    }

    (:colorDisplay)
    function getTeamEdge(colorId) {
        return _teamEdges[colorId];
    }

    // True when the panel needs its edge drawn to stand out from the background.
    (:colorDisplay)
    function isTeamPanelOutlined(colorId) {
        return _teamEdges[colorId] != TEAM_COLOR_FILLS[colorId];
    }

    // WCAG 2 contrast ratio between two 0xRRGGBB colors, from 1 (same) to 21 (black on white).
    (:colorDisplay)
    function getContrastRatio(colorA, colorB) {
        var lumA = getRelativeLuminance(colorA);
        var lumB = getRelativeLuminance(colorB);
        if (lumA < lumB) {
            var swap = lumA;
            lumA = lumB;
            lumB = swap;
        }
        return (lumA + 0.05) / (lumB + 0.05);
    }

    (:colorDisplay)
    function getRelativeLuminance(color) {
        return (0.2126 * getLinearChannel((color >> 16) & 0xFF))
            + (0.7152 * getLinearChannel((color >> 8) & 0xFF))
            + (0.0722 * getLinearChannel(color & 0xFF));
    }

    (:colorDisplay)
    function getLinearChannel(value) {
        var channel = value / 255.0;
        if (channel <= 0.04045) {
            return channel / 12.92;
        }
        return Math.pow((channel + 0.055) / 1.055, 2.4);
    }
}
