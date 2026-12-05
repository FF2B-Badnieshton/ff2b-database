-- Deploy ff2b_db:schema_finance to pg

BEGIN;

ALTER TABLE public.payments
SET SCHEMA "finance";

ALTER TABLE public.payments_history
SET SCHEMA "finance";

ALTER TABLE public.licenses
SET SCHEMA "finance";

ALTER TABLE public.license_types
SET SCHEMA "finance";

ALTER TABLE public.license_type_prices
SET SCHEMA "finance";

COMMIT;
