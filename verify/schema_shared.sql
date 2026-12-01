-- Verify ff2b_db:schema_shared on pg

BEGIN;

-- Verify ff2b_db:schema_shared on pg
DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'countries',
        'departments',
        'regions',
        'municipalities',
        'development_status',
        'seasons'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'shared'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma shared', missing_count;
    END IF;
END $$;

ROLLBACK;
