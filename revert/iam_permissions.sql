-- Revert ff2b_db:iam_permissions from pg

BEGIN;

DROP TABLE iam.role_permissions;
DROP TABLE iam.permissions;

COMMIT;
