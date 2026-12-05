-- Revert ff2b_db:schema_finance from pg

BEGIN;

ALTER TABLE finance.payments
SET SCHEMA "public";

ALTER TABLE finance.payments_history
SET SCHEMA "public";

ALTER TABLE finance.licenses
SET SCHEMA "public";

ALTER TABLE finance.license_types
SET SCHEMA "public";

ALTER TABLE finance.license_type_prices
SET SCHEMA "public";

COMMIT;
