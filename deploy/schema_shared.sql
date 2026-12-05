-- Deploy ff2b_db:schema_shared to pg

BEGIN;

ALTER TABLE public.countries
SET SCHEMA "shared";

ALTER TABLE public.departments
SET SCHEMA "shared";

ALTER TABLE public.regions
SET SCHEMA "shared";

ALTER TABLE public.municipalities
SET SCHEMA "shared";

ALTER TABLE public.development_status
SET SCHEMA "shared";

ALTER TABLE public.seasons
SET SCHEMA "shared";


COMMIT;
