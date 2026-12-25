-- Revert ff2b_db:practice_sites_scope from pg

BEGIN;

DROP TRIGGER referents_person_not_anonymized ON facilities.referents;
DROP FUNCTION facilities.forbid_referent_for_anonymized_person();

ALTER TABLE facilities.referents DROP CONSTRAINT referents_no_overlap;
-- Les contacts redeviennent obligatoires : échoue s'il reste des mandats sans
-- contact, à compléter avant le revert.
ALTER TABLE facilities.referents
    ALTER COLUMN professional_phone SET NOT NULL,
    ALTER COLUMN professional_mail SET NOT NULL;

DROP TRIGGER licenses_practice_site_required ON finance.licenses;
DROP FUNCTION finance.require_license_practice_site();
ALTER TABLE finance.licenses DROP COLUMN practice_site_id;

COMMIT;
