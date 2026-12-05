-- Verify ff2b_db:schema_documents on pg

BEGIN;

DO $$
DECLARE
    expected_tables text[] := ARRAY[
        'documents',
        'documents_persons',
        'documents_commissions',
        'documents_competitions',
        'documents_licenses',
        'documents_organizations',
        'documents_practices_sites',
        'documents_projects',
        'document_types',
        'persons_documents_mentions'
    ];
    missing_count int;
BEGIN
    SELECT count(*)
    INTO missing_count
    FROM unnest(expected_tables) AS t(name)
    LEFT JOIN information_schema.tables ist
        ON ist.table_schema = 'documents'
        AND ist.table_name = t.name
    WHERE ist.table_name IS NULL;

    IF missing_count > 0 THEN
        RAISE EXCEPTION 'Vérification échouée : % table(s) manquante(s) dans le schéma facilities', missing_count;
    END IF;
END $$;

ROLLBACK;
