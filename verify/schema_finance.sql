-- Verify ff2b_db:schema_finance on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'licenses',
        'license_types',
        'license_type_prices',
        'payments',
        'payments_history'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'finance'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma finance', missing_count;
    END IF;
END $$;

ROLLBACK;
