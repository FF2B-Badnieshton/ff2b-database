-- Verify ff2b_db:baseline on pg

-- Vérifie la structure et les statuts réservés, sans rien écrire. Les règles
-- métier sont testées par tests/baseline.sql.

BEGIN;

DO $$
DECLARE
    v_missing text;
BEGIN
    -- Nombre de tables de chaque schéma.
    SELECT string_agg(format('%s : %s tables au lieu de %s', e.name, count, e.expected), ', ')
    INTO v_missing
    FROM (VALUES
        ('audit', 1),
        ('directory', 9),
        ('documents', 11),
        ('facilities', 9),
        ('finance', 5),
        ('governance', 6),
        ('iam', 10),
        ('shared', 7),
        ('sport', 19),
        ('volunteering', 3)
    ) AS e (name, expected)
    CROSS JOIN LATERAL (SELECT count(*) FROM pg_tables WHERE schemaname = e.name) t
    WHERE t.count < e.expected;
    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'Tables manquantes : %', v_missing;
    END IF;

    -- Triggers dont dépendent les règles de la base et de l'API.
    SELECT string_agg(e.name, ', ')
    INTO v_missing
    FROM unnest(ARRAY[
        'assignments_person_not_anonymized',
        'consents_append_only',
        'consents_no_truncate',
        'consents_person_not_anonymized',
        'document_versions_file_frozen',
        'document_versions_initial_validation',
        'documents_licenses_not_anonymized',
        'documents_persons_not_anonymized',
        'documents_type_change',
        'game_integrity_on_games',
        'game_integrity_on_results',
        'game_integrity_on_sides',
        'game_participant_accepted_player',
        'game_participant_integrity',
        'game_side_accepted_player',
        'licenses_person_not_anonymized',
        'licenses_practice_site_required',
        'logs_append_only',
        'logs_no_truncate',
        'person_status_reserved',
        'persons_anonymized_final',
        'persons_erase_anonymized_data',
        'phase_game_integrity',
        'player_medical_information_not_anonymized',
        'referents_person_not_anonymized',
        'registration_game_integrity',
        'team_competition_game_integrity',
        'team_membership_game_integrity',
        'users_anonymized_frozen',
        'users_no_delete',
        'users_person_not_anonymized',
        'users_status_reserved',
        'volunteers_person_not_anonymized'
    ]) AS e (name)
    WHERE NOT EXISTS (SELECT 1 FROM pg_trigger t WHERE t.tgname = e.name AND t.tgenabled = 'O');
    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'Triggers absents ou désactivés : %', v_missing;
    END IF;

    -- Les ids des statuts réservés sont écrits en dur dans des contraintes et dans l'API.
    IF NOT EXISTS (SELECT 1 FROM directory.person_status WHERE id = 2 AND code = 'deleted')
       OR NOT EXISTS (SELECT 1 FROM iam.users_status WHERE id = 2 AND code = 'deleted')
       OR NOT EXISTS (SELECT 1 FROM iam.users_status WHERE id = 3 AND code = 'invited') THEN
        RAISE EXCEPTION 'Un statut réservé est absent ou n''a pas le bon id.';
    END IF;
END $$;

SELECT 1 / (shared.normalize_name('Saint-Élie') = 'saint elie')::int;
SELECT has_function_privilege('iam.purge_refresh_tokens(interval)', 'execute');

ROLLBACK;
