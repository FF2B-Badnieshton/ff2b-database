-- Deploy ff2b_db:licenses-enhancement to pg
-- Messages en ASCII : pas de souci d'encodage au deploiement.

BEGIN;

-- 1. Une personne n'a qu'une licence par type et par saison.
ALTER TABLE finance.licenses
    ADD CONSTRAINT licenses_person_season_type_key
    UNIQUE (person_id, season_id, license_type);

-- L'index unique (person_id, season_id, license_type) couvre les recherches
-- par personne et saison : l'ancien index fait doublon.
DROP INDEX IF EXISTS finance.idx_licenses_person_season;

-- 2. Refuse une licence pour une personne anonymisee (status = 2, comme l'API).
CREATE FUNCTION finance.forbid_license_for_anonymized_person()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_status smallint;
BEGIN
    -- FOR SHARE bloque une anonymisation concurrente jusqu'a la fin de la
    -- transaction.
    SELECT p.status
    INTO v_status
    FROM directory.persons p
    WHERE p.ff2b_id = NEW.person_id
    FOR SHARE;

    IF v_status = 2 THEN
        RAISE EXCEPTION 'Person % is anonymized and cannot hold a license',
            NEW.person_id
            USING ERRCODE = 'check_violation',
                  CONSTRAINT = 'licenses_person_not_anonymized';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER licenses_person_not_anonymized
    BEFORE INSERT OR UPDATE OF person_id ON finance.licenses
    FOR EACH ROW
    EXECUTE FUNCTION finance.forbid_license_for_anonymized_person();

COMMIT;
