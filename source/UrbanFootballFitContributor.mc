using Toybox.FitContributor;

// Writes the match score into the activity FIT file as developer fields so it
// appears in Garmin Connect.
//
// Field ids must match the <fitField> ids in resources/fit/fitContributions.xml.
// Session fields hold the score of the whole activity: in a single match, that match's score;
// after "New match", the goals of all its matches added up per side. They are written once,
// when the recording ends, using the last value passed to setData().
// Lap fields hold the score of the match played in each lap, as it stands when the lap closes (a match
// in halves has a lap per period and per break). The SDK writes a value "at the next opportunity" and
// a later setData() replaces a value not yet written, so a lap's score is set before Session.addLap()
// closes it and kept for a moment afterwards (see closeScoredLap in the activity view).
// Team fields (winner stays) are created only when the mode is on as the recording is created: they
// hold the teams of the match played in each lap (1 = A ... 6 = F). Otherwise the activity carries no
// team field at all and Garmin Connect shows it as before.
class UrbanFootballFitContributor {

    const FIELD_ID_SESSION_SCORE_LEFT = 0;
    const FIELD_ID_SESSION_SCORE_RIGHT = 1;
    const FIELD_ID_LAP_SCORE_LEFT = 2;
    const FIELD_ID_LAP_SCORE_RIGHT = 3;
    // 4 to 7 are kept for the foul counter.
    const FIELD_ID_LAP_TEAM_LEFT = 8;
    const FIELD_ID_LAP_TEAM_RIGHT = 9;
    // 255 is the "invalid" value of a FIT uint8 field.
    const MAX_FIELD_VALUE = 254;

    var _sessionScoreLeftField = null;
    var _sessionScoreRightField = null;
    var _lapScoreLeftField = null;
    var _lapScoreRightField = null;
    var _lapTeamLeftField = null;
    var _lapTeamRightField = null;

    // withTeams: winner stays is on, so the team fields are created too.
    function initialize(session, withTeams) {
        _sessionScoreLeftField = createScoreField(session, "left_team_score", FIELD_ID_SESSION_SCORE_LEFT, FitContributor.MESG_TYPE_SESSION);
        _sessionScoreRightField = createScoreField(session, "right_team_score", FIELD_ID_SESSION_SCORE_RIGHT, FitContributor.MESG_TYPE_SESSION);
        _lapScoreLeftField = createScoreField(session, "match_left_team_score", FIELD_ID_LAP_SCORE_LEFT, FitContributor.MESG_TYPE_LAP);
        _lapScoreRightField = createScoreField(session, "match_right_team_score", FIELD_ID_LAP_SCORE_RIGHT, FitContributor.MESG_TYPE_LAP);
        if (withTeams) {
            _lapTeamLeftField = createScoreField(session, "match_left_team", FIELD_ID_LAP_TEAM_LEFT, FitContributor.MESG_TYPE_LAP);
            _lapTeamRightField = createScoreField(session, "match_right_team", FIELD_ID_LAP_TEAM_RIGHT, FitContributor.MESG_TYPE_LAP);
        }
        setSessionScore(0, 0);
        setMatchScore(0, 0);
    }

    function createScoreField(session, name, fieldId, mesgType) {
        if (session == null) {
            return null;
        }

        try {
            // Scores are clamped to 0-99 per match, so an unsigned byte is enough. No unit:
            // a bare number avoids "1 goals" and plural agreement issues.
            return session.createField(name, fieldId, FitContributor.DATA_TYPE_UINT8, {
                :mesgType => mesgType
            });
        } catch (ex) {
            // Recording must keep working even if the device refuses the field.
            return null;
        }
    }

    // Score of the whole activity (session message).
    function setSessionScore(scoreLeft, scoreRight) as Void {
        setFieldValue(_sessionScoreLeftField, scoreLeft);
        setFieldValue(_sessionScoreRightField, scoreRight);
    }

    // Score of the match being played (lap message).
    function setMatchScore(scoreLeft, scoreRight) as Void {
        setFieldValue(_lapScoreLeftField, scoreLeft);
        setFieldValue(_lapScoreRightField, scoreRight);
    }

    // Teams of the match being played (lap message), 1 = A; nothing without the team fields.
    function setMatchTeams(leftTeam, rightTeam) as Void {
        setFieldValue(_lapTeamLeftField, leftTeam);
        setFieldValue(_lapTeamRightField, rightTeam);
    }

    function setFieldValue(field, value) as Void {
        if (field == null || value == null) {
            return;
        }

        var fieldValue = value;
        if (fieldValue > MAX_FIELD_VALUE) {
            fieldValue = MAX_FIELD_VALUE;
        } else if (fieldValue < 0) {
            fieldValue = 0;
        }

        try {
            field.setData(fieldValue);
        } catch (ex) {
            // A FIT write failure must never interrupt scoring.
        }
    }
}
