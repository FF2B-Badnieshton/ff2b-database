-- Revert ff2b_db:schema_facilities from pg

BEGIN;

ALTER TABLE facilities.practice_sites
SET SCHEMA "public";

ALTER TABLE facilities.referents
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.referent_status
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.courts
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.court_categories
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.courts_sizes
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.equipments
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.equipment_status
SET SCHEMA "public";

ALTER TABLE IF EXISTS facilities.equipment_categories
SET SCHEMA "public";

COMMIT;
