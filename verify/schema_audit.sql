-- Verify ff2b_db:schema_audit on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'logs'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'audit'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma audit', missing_count;
    END IF;
END $$;


ROLLBACK;
