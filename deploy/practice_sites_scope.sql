-- Deploy ff2b_db:practice_sites_scope to pg
-- requires: licenses-enhancement
-- requires: schema_facilities
-- requires: users_roles_no_overlap

BEGIN;

-- 1. Une licence se prend sur un site de pratique. Les licences d'avant n'ont
-- pas de site connu : la colonne reste nullable pour elles, mais une nouvelle
-- licence en exige un, et on ne peut pas le retirer ensuite.
ALTER TABLE finance.licenses
    ADD COLUMN practice_site_id integer
        REFERENCES facilities.practice_sites(id) ON DELETE RESTRICT;

COMMENT ON COLUMN finance.licenses.practice_site_id IS 'Practice site of the license (NULL only for licenses created before this column).';

CREATE INDEX idx_licenses_practice_site_id ON finance.licenses (practice_site_id);

CREATE FUNCTION finance.require_license_practice_site()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.practice_site_id IS NULL THEN
        RAISE EXCEPTION 'Une licence doit être rattachée à un site de pratique.'
            USING ERRCODE = 'not_null_violation',
                  CONSTRAINT = 'licenses_practice_site_required';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER licenses_practice_site_required
    BEFORE INSERT OR UPDATE OF practice_site_id ON finance.licenses
    FOR EACH ROW
    EXECUTE FUNCTION finance.require_license_practice_site();

-- 2. Mandats de référent. Les contacts professionnels deviennent facultatifs
-- (ils sont effacés quand la personne est anonymisée), et une personne ne peut
-- pas avoir deux mandats qui se chevauchent sur le même site. end_date NULL =
-- sans fin, et la date de fin est incluse.
ALTER TABLE facilities.referents
    ALTER COLUMN professional_phone DROP NOT NULL,
    ALTER COLUMN professional_mail DROP NOT NULL,
    ADD CONSTRAINT referents_no_overlap
        EXCLUDE USING gist (
            person_id WITH =,
            site_id WITH =,
            daterange(start_date, end_date, '[]') WITH &&
        );

-- 3. Une personne anonymisée ne peut pas recevoir de mandat (même modèle que
-- licenses_person_not_anonymized et users_person_not_anonymized).
CREATE FUNCTION facilities.forbid_referent_for_anonymized_person()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_status smallint;
BEGIN
    -- FOR SHARE bloque une anonymisation concurrente jusqu'à la fin de la
    -- transaction.
    SELECT p.status
    INTO v_status
    FROM directory.persons p
    WHERE p.ff2b_id = NEW.person_id
    FOR SHARE;

    IF v_status = 2 THEN
        RAISE EXCEPTION 'La personne % est anonymisée : elle ne peut pas être référente.',
            NEW.person_id
            USING ERRCODE = 'foreign_key_violation',
                  CONSTRAINT = 'referents_person_not_anonymized';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER referents_person_not_anonymized
    BEFORE INSERT OR UPDATE OF person_id ON facilities.referents
    FOR EACH ROW
    EXECUTE FUNCTION facilities.forbid_referent_for_anonymized_person();

COMMIT;
