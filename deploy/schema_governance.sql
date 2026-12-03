-- Deploy ff2b_db:schema_governance to pg

BEGIN;

ALTER TABLE public.commissions
SET SCHEMA "governance";

ALTER TABLE public.commissions_members
SET SCHEMA "governance";

ALTER TABLE public.projects
SET SCHEMA "governance";

ALTER TABLE public.projects_status
SET SCHEMA "governance";

ALTER TABLE public.projects_members
SET SCHEMA "governance";

ALTER TABLE public.projects_members_role
SET SCHEMA "governance";

COMMIT;
