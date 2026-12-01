-- Verify ff2b_db:schema_iam on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'users',
        'users_roles',
        'access_roles',
        'users_roles',
        'consents',
        'consents_type'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'iam'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma iam', missing_count;
    END IF;
END $$;


ROLLBACK;
