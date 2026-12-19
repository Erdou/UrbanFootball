using Toybox.FitContributor;
using Toybox.WatchUi;

// Writes the match score into the activity FIT file as developer fields so it
// appears in the activity summary on Garmin Connect.
//
// Field ids must match the <fitField> ids in resources/fit/fitContributions.xml.
// Session fields hold the score of the whole activity and are written once, when
// the recording ends, using the last value passed to setData(). Lap-level fields
// (one score per match) can be added later with new ids and their own create/set
// calls, without renumbering the session fields.
class UrbanFootballFitContributor {

    const FIELD_ID_SESSION_SCORE_LEFT = 0;
    const FIELD_ID_SESSION_SCORE_RIGHT = 1;

    var _sessionScoreLeftField = null;
    var _sessionScoreRightField = null;

    function initialize(session) {
        var units = WatchUi.loadResource(Rez.Strings.fitScoreUnitLabel);
        _sessionScoreLeftField = createScoreField(session, "left_team_score", FIELD_ID_SESSION_SCORE_LEFT, FitContributor.MESG_TYPE_SESSION, units);
        _sessionScoreRightField = createScoreField(session, "right_team_score", FIELD_ID_SESSION_SCORE_RIGHT, FitContributor.MESG_TYPE_SESSION, units);
        setScore(0, 0);
    }

    function createScoreField(session, name, fieldId, mesgType, units) {
        if (session == null) {
            return null;
        }

        try {
            // Scores are clamped to 0-99, so an unsigned byte is enough.
            return session.createField(name, fieldId, FitContributor.DATA_TYPE_UINT8, {
                :mesgType => mesgType,
                :units => units
            });
        } catch (ex) {
            // Recording must keep working even if the device refuses the field.
            return null;
        }
    }

    function setScore(scoreLeft, scoreRight) as Void {
        setFieldValue(_sessionScoreLeftField, scoreLeft);
        setFieldValue(_sessionScoreRightField, scoreRight);
    }

    function setFieldValue(field, value) as Void {
        if (field == null || value == null) {
            return;
        }

        try {
            field.setData(value);
        } catch (ex) {
            // A FIT write failure must never interrupt scoring.
        }
    }
}
