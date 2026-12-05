-- Revert ff2b_db:schema_sport from pg

BEGIN;

ALTER TABLE sport.players
SET SCHEMA "public";

ALTER TABLE sport.player_contacts
SET SCHEMA "public";

ALTER TABLE sport.player_medical_information  
SET SCHEMA "public";

ALTER TABLE sport.teams
SET SCHEMA "public";

ALTER TABLE sport.team_members
SET SCHEMA "public";

ALTER TABLE sport.sessions
SET SCHEMA "public";

ALTER TABLE sport.slots
SET SCHEMA "public";

ALTER TABLE sport.session_participants
SET SCHEMA "public";

ALTER TABLE sport.competitions
SET SCHEMA "public";

ALTER TABLE sport.competition_formats
SET SCHEMA "public";

ALTER TABLE sport.competition_status
SET SCHEMA "public";

ALTER TABLE sport.competition_participant
SET SCHEMA "public";

ALTER TABLE sport.games
SET SCHEMA "public";

ALTER TABLE sport.game_format
SET SCHEMA "public";

ALTER TABLE sport.game_side
SET SCHEMA "public";

ALTER TABLE sport.game_side_result
SET SCHEMA "public";

ALTER TABLE sport.game_participant
SET SCHEMA "public";

ALTER TABLE sport.competition_participant_status
SET SCHEMA "public";

ALTER TABLE sport.competition_participant_category
SET SCHEMA "public";

ALTER FUNCTION sport.validate_game_integrity
SET SCHEMA "public";

ALTER FUNCTION sport.validate_game_participant
SET SCHEMA "public";

ALTER FUNCTION sport.validate_team_competition_change
SET SCHEMA "public";

ALTER FUNCTION sport.validate_team_membership_change
SET SCHEMA "public";


COMMIT;
