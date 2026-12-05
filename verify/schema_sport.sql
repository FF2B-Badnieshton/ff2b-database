-- Verify ff2b_db:schema_sport on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'players',
        'player_contacts',
        'player_medical_information',
        'teams',
        'team_members',
        'sessions',
        'session_participants',
        'slots',
        'competitions',
        'competition_formats',
        'competition_status',
        'games',
        'game_side',
        'game_participant',
        'game_format',
        'game_side_result',
        'competition_participant_category',
        'competition_participant_status'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'sport'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma facilities', missing_count;
    END IF;
END $$;

DO $$
DECLARE
    expected_functions text[] := ARRAY[
        'validate_game_participant',
        'validate_game_integrity',
        'validate_team_competition_change',
        'validate_team_membership_change'
    ];
    missing_count int;
BEGIN
    SELECT COUNT(*)
    INTO missing_count
    FROM unnest(expected_functions) AS t(name)
    LEFT JOIN (
        SELECT p.proname
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'sport'
    ) existing ON existing.proname = t.name
    WHERE existing.proname IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % fonction(s) manquante(s) dans le schéma sport', missing_count;
    END IF;
END $$;



ROLLBACK;
