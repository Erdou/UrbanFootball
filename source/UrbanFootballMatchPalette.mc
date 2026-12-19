using Toybox.Graphics;

// Values stored by the "matchTheme" app setting.
enum {
    MATCH_THEME_LIGHT = 0,
    MATCH_THEME_DARK = 1
}

// Every color drawn on the live match screen, for one theme.
// Renderers read colors from here instead of hard-coding them, so a new theme
// (or per-team colors) only has to supply a different set of values.
class UrbanFootballMatchPalette {

    const SCORE_ADJUST_ORANGE = 0xFF8C00;

    var theme;
    var background;
    // Scores, heart rate value and heart rate gauge cursor.
    var primaryText;
    // Game time line.
    var secondaryText;
    // Score that can still be undone (3-second window after a goal).
    var scoreUndo;
    // Score selected in Score Adjust Mode.
    var scoreAdjust;
    var goalie;
    var goalieOvertime;
    // Running exclusion countdowns under each score.
    var exclusionCountdown;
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

    function initialize(themeId) {
        theme = (themeId == MATCH_THEME_DARK) ? MATCH_THEME_DARK : MATCH_THEME_LIGHT;

        // Colors shared by both themes.
        scoreAdjust = SCORE_ADJUST_ORANGE;
        goalie = Graphics.COLOR_YELLOW;
        goalieOvertime = Graphics.COLOR_RED;
        exclusionCountdown = Graphics.COLOR_RED;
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
    }
}
