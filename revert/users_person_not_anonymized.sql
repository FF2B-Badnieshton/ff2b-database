-- Revert ff2b_db:users_person_not_anonymized from pg

BEGIN;

DROP TRIGGER users_person_not_anonymized ON iam.users;
DROP FUNCTION iam.forbid_user_for_anonymized_person();

COMMIT;
