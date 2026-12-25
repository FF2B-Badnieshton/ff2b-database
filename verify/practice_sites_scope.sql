-- Verify ff2b_db:practice_sites_scope on pg

BEGIN;

SELECT practice_site_id FROM finance.licenses WHERE false;

SELECT 1/count(*) FROM pg_trigger
WHERE tgname IN ('licenses_practice_site_required', 'referents_person_not_anonymized')
HAVING count(*) = 2;

SELECT 1/count(*) FROM pg_constraint
WHERE conrelid = 'facilities.referents'::regclass
  AND conname = 'referents_no_overlap';

ROLLBACK;
