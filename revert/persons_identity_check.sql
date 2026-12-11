-- Revert ff2b_db:persons_identity_check from pg

BEGIN;

ALTER TABLE directory.persons
  DROP CONSTRAINT IF EXISTS chk_persons_identity;

COMMIT;
