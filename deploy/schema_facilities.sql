-- Deploy ff2b_db:schema_facilities to pg

BEGIN;

ALTER TABLE public.practice_sites
SET SCHEMA "facilities";

ALTER TABLE public.referents
SET SCHEMA "facilities";

ALTER TABLE public.referent_status
SET SCHEMA "facilities";

ALTER TABLE public.courts
SET SCHEMA "facilities";

ALTER TABLE public.court_categories
SET SCHEMA "facilities";

ALTER TABLE public.courts_sizes
SET SCHEMA "facilities";

ALTER TABLE public.equipments
SET SCHEMA "facilities";

ALTER TABLE public.equipment_status
SET SCHEMA "facilities";

ALTER TABLE public.equipment_categories
SET SCHEMA "facilities";

COMMIT;
