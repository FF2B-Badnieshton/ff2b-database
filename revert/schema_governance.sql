-- Revert ff2b_db:schema_governance from pg

BEGIN;

ALTER TABLE governance.commissions
SET SCHEMA "public";

ALTER TABLE governance.commissions_members
SET SCHEMA "public";

ALTER TABLE governance.projects
SET SCHEMA "public";

ALTER TABLE governance.projects_status
SET SCHEMA "public";

ALTER TABLE governance.projects_members
SET SCHEMA "public";

ALTER TABLE governance.projects_members_role
SET SCHEMA "public";


COMMIT;
