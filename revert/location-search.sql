-- Revert ff2b_db:location-search from pg

BEGIN;

DROP INDEX IF EXISTS shared.idx_municipalities_name_trgm;
DROP FUNCTION IF EXISTS shared.normalize_name(text);

-- Les extensions sont conservées : d'autres objets peuvent en dépendre
-- et les supprimer n'apporte rien.

COMMIT;
