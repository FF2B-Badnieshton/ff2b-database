-- Verify ff2b_db:location-enhancement on pg

BEGIN;

DO $$
DECLARE
    r record;
BEGIN
    -- Contraintes d'unicité attendues
    FOR r IN
        SELECT * FROM (VALUES
            ('countries',      'countries_code_key'),
            ('departments',    'departments_code_key'),
            ('regions',        'regions_country_code_key'),
            ('municipalities', 'municipalities_insee_code_key')
        ) AS v(tbl, con)
    LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM pg_constraint c
            JOIN pg_class t ON t.oid = c.conrelid
            JOIN pg_namespace n ON n.oid = t.relnamespace
            WHERE n.nspname = 'shared'
              AND t.relname = r.tbl
              AND c.conname = r.con
              AND c.contype = 'u'
        ) THEN
            RAISE EXCEPTION 'Contrainte unique manquante : shared.%.%', r.tbl, r.con;
        END IF;
    END LOOP;

    -- Les anciens index simples ne doivent plus exister
    IF to_regclass('shared.idx_countries_code') IS NOT NULL
       OR to_regclass('shared.idx_departments_code') IS NOT NULL
       OR to_regclass('shared.idx_regions_code') IS NOT NULL
       OR to_regclass('shared.idx_municipalities_insee_code') IS NOT NULL THEN
        RAISE EXCEPTION 'Des anciens index *_code sont toujours présents dans le schéma shared';
    END IF;

    -- insee_code : VARCHAR(5) NOT NULL
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'shared'
          AND table_name = 'municipalities'
          AND column_name = 'insee_code'
          AND data_type = 'character varying'
          AND character_maximum_length = 5
          AND is_nullable = 'NO'
    ) THEN
        RAISE EXCEPTION 'shared.municipalities.insee_code doit être VARCHAR(5) NOT NULL';
    END IF;

    -- Renommage departement_id -> department_id
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'shared'
          AND table_name = 'municipalities'
          AND column_name IN ('departement_id', 'zip_code')
    ) THEN
        RAISE EXCEPTION 'shared.municipalities contient encore departement_id ou zip_code';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint c
        JOIN pg_class t ON t.oid = c.conrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = 'shared'
          AND t.relname = 'municipalities'
          AND c.conname = 'municipalities_department_id_fkey'
          AND c.contype = 'f'
    ) THEN
        RAISE EXCEPTION 'Clé étrangère manquante : shared.municipalities.municipalities_department_id_fkey';
    END IF;

    -- Table des codes postaux et son index
    IF to_regclass('shared.idx_municipality_zip_codes_zip_code') IS NULL THEN
        RAISE EXCEPTION 'Index manquant : shared.idx_municipality_zip_codes_zip_code';
    END IF;
END
$$;

-- Échoue si la table ou une colonne manque
SELECT municipality_id, zip_code
FROM shared.municipality_zip_codes
WHERE FALSE;

SELECT department_id
FROM shared.municipalities
WHERE FALSE;

ROLLBACK;
