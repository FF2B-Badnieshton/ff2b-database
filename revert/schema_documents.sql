-- Revert ff2b_db:schema_documents from pg

BEGIN;

ALTER TABLE documents.documents
SET SCHEMA "public";

ALTER TABLE documents.documents_commissions
SET SCHEMA "public";

ALTER TABLE documents.documents_competitions  
SET SCHEMA "public";

ALTER TABLE documents.documents_licenses
SET SCHEMA "public";

ALTER TABLE documents.documents_organizations
SET SCHEMA "public";

ALTER TABLE documents.documents_persons
SET SCHEMA "public";

ALTER TABLE documents.documents_practices_sites
SET SCHEMA "public";

ALTER TABLE documents.documents_projects
SET SCHEMA "public";

ALTER TABLE documents.document_types
SET SCHEMA "public";

ALTER TABLE documents.persons_documents_mentions
SET SCHEMA "public";

COMMIT;
