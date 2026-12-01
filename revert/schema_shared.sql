-- Revert ff2b_db:schema_shared from pg

BEGIN;

ALTER TABLE shared.countries
SET SCHEMA "public";

ALTER TABLE shared.departments
SET SCHEMA "public";

ALTER TABLE shared.regions
SET SCHEMA "public";

ALTER TABLE shared.municipalities
SET SCHEMA "public";

ALTER TABLE shared.development_status
SET SCHEMA "public";

ALTER TABLE shared.seasons
SET SCHEMA "public";



COMMIT;
