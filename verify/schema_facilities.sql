-- Verify ff2b_db:schema_facilities on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'practice_sites',
        'referents',
        'referent_status',
        'courts',
        'courts_sizes',
        'court_categories',
        'equipments',
        'equipment_status',
        'equipment_categories'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'facilities'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma facilities', missing_count;
    END IF;
END $$;

ROLLBACK;
