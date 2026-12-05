-- Deploy ff2b_db:schema_sport to pg

BEGIN;

ALTER TABLE public.players
SET SCHEMA "sport";

ALTER TABLE public.player_contacts
SET SCHEMA "sport";

ALTER TABLE public.player_medical_information  
SET SCHEMA "sport";

ALTER TABLE public.teams
SET SCHEMA "sport";

ALTER TABLE public.team_members
SET SCHEMA "sport";

ALTER TABLE public.sessions
SET SCHEMA "sport";

ALTER TABLE public.slots
SET SCHEMA "sport";

ALTER TABLE public.session_participants
SET SCHEMA "sport";

ALTER TABLE public.competitions
SET SCHEMA "sport";

ALTER TABLE public.competition_formats
SET SCHEMA "sport";

ALTER TABLE public.competition_status
SET SCHEMA "sport";

ALTER TABLE public.competition_participant
SET SCHEMA "sport";

ALTER TABLE public.games
SET SCHEMA "sport";

ALTER TABLE public.game_format
SET SCHEMA "sport";

ALTER TABLE public.game_side
SET SCHEMA "sport";

ALTER TABLE public.game_side_result
SET SCHEMA "sport";

ALTER TABLE public.game_participant
SET SCHEMA "sport";

ALTER TABLE public.competition_participant_status
SET SCHEMA "sport";

ALTER TABLE public.competition_participant_category
SET SCHEMA "sport";

ALTER FUNCTION public.validate_game_integrity
SET SCHEMA "sport";

ALTER FUNCTION public.validate_game_participant
SET SCHEMA "sport";

ALTER FUNCTION public.validate_team_competition_change
SET SCHEMA "sport";

ALTER FUNCTION public.validate_team_membership_change
SET SCHEMA "sport";




COMMIT;
