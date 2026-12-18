-- Revert ff2b_db:iam_anonymization_users from pg

BEGIN;

ALTER TABLE iam.users_roles
  DROP CONSTRAINT users_roles_user_id_fkey,
  ADD  CONSTRAINT users_roles_user_id_fkey
       FOREIGN KEY (user_id) REFERENCES iam.users(id) ON DELETE CASCADE;
DROP TRIGGER users_anonymized_frozen ON iam.users;
DROP TRIGGER users_no_delete ON iam.users;
DROP FUNCTION iam.users_forbid_update_anonymized();
DROP FUNCTION iam.users_forbid_delete();
ALTER TABLE iam.users DROP CONSTRAINT users_anonymized_check;
ALTER TABLE iam.users
  ALTER COLUMN email     SET NOT NULL,
  ALTER COLUMN password  SET NOT NULL,
  ALTER COLUMN person_id SET NOT NULL,
  DROP COLUMN anonymized_at;

COMMIT;
