-- Revert ff2b_db:reference_statuses from pg

-- Les lignes de statut restent : des personnes et des comptes y renvoient.

BEGIN;

DROP TRIGGER users_status_reserved ON iam.users_status;
DROP TRIGGER person_status_reserved ON directory.person_status;
DROP FUNCTION shared.forbid_reserved_status_change();

COMMIT;
