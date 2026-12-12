-- Deploy ff2b_db:location-search to pg
-- requires: location-enhancement

BEGIN;

-- Extensions "trusted" depuis PG 13 : le propriétaire de la base peut les installer
CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;

-- unaccent(text) n'est que STABLE (elle dépend du search_path pour trouver
-- son dictionnaire), donc inutilisable dans un index. En passant le dictionnaire
-- explicitement et en qualifiant tout par le schéma, on peut déclarer la
-- fonction IMMUTABLE sans risque.
CREATE OR REPLACE FUNCTION shared.normalize_name(text)
  RETURNS text
  LANGUAGE sql
  IMMUTABLE PARALLEL SAFE STRICT
AS $$
  SELECT lower(translate(public.unaccent('public.unaccent'::regdictionary, $1), '-''’', '   '))
$$;

COMMENT ON FUNCTION shared.normalize_name(text) IS
    'Lowercases, strips accents, remove apostrophes and dashes from a name, for accent-insensitive search. IMMUTABLE so it can be indexed.';

-- Index trigrammes pour les recherches LIKE/ILIKE '%...%' et la similarité (%)
CREATE INDEX idx_municipalities_name_trgm
    ON shared.municipalities
    USING gin (shared.normalize_name(name) public.gin_trgm_ops);

COMMIT;
