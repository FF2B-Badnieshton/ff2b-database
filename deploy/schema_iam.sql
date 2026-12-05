-- Deploy ff2b_db:schema_iam to pg

BEGIN;

ALTER TABLE public.users
SET SCHEMA "iam";

ALTER TABLE public.users_status
SET SCHEMA "iam";

ALTER TABLE public.access_roles
SET SCHEMA "iam";

ALTER TABLE public.users_roles
SET SCHEMA "iam";

ALTER TABLE public.consents
SET SCHEMA "iam";

ALTER TABLE public.consents_type
SET SCHEMA "iam";

COMMIT;
