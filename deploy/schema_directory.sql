-- Deploy ff2b_db:schema_directory to pg

BEGIN;

ALTER TABLE public.persons
SET SCHEMA "directory";

ALTER TABLE public.person_status
SET SCHEMA "directory";

ALTER TABLE public.person_roles
SET SCHEMA "directory";

ALTER TABLE public.roles
SET SCHEMA "directory";

ALTER TABLE public.organizations
SET SCHEMA "directory";

ALTER TABLE public.organization_types
SET SCHEMA "directory";

ALTER TABLE public.organizations_contact
SET SCHEMA "directory";

ALTER TABLE public.contacts
SET SCHEMA "directory";



COMMIT;
