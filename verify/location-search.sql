-- Verify ff2b_db:location-search on pg

BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'unaccent') THEN
        RAISE EXCEPTION 'Extension manquante : unaccent';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_trgm') THEN
        RAISE EXCEPTION 'Extension manquante : pg_trgm';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'shared'
          AND p.proname = 'normalize_name'
          AND p.provolatile = 'i'
    ) THEN
        RAISE EXCEPTION 'Fonction IMMUTABLE manquante : shared.normalize_name(text)';
    END IF;

    -- Accents, majuscules, tirets et apostrophes (droite et typographique)
    IF shared.normalize_name('Saint-Étienne') <> 'saint etienne'
       OR shared.normalize_name('L''Haÿ-les-Roses') <> 'l hay les roses'
       OR shared.normalize_name('Villeneuve-d’Ascq') <> 'villeneuve d ascq' THEN
        RAISE EXCEPTION 'shared.normalize_name ne normalise pas correctement';
    END IF;

    IF to_regclass('shared.idx_municipalities_name_trgm') IS NULL THEN
        RAISE EXCEPTION 'Index manquant : shared.idx_municipalities_name_trgm';
    END IF;
END
$$;

ROLLBACK;
