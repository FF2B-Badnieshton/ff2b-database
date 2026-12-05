-- Deploy ff2b_db:schema_documents to pg

BEGIN;

ALTER TABLE public.documents
SET SCHEMA "documents";

ALTER TABLE public.documents_commissions
SET SCHEMA "documents";

ALTER TABLE public.documents_competitions  
SET SCHEMA "documents";

ALTER TABLE public.documents_licenses
SET SCHEMA "documents";

ALTER TABLE public.documents_organizations
SET SCHEMA "documents";

ALTER TABLE public.documents_persons
SET SCHEMA "documents";

ALTER TABLE public.documents_practices_sites
SET SCHEMA "documents";

ALTER TABLE public.documents_projects
SET SCHEMA "documents";

ALTER TABLE public.document_types
SET SCHEMA "documents";

ALTER TABLE public.persons_documents_mentions
SET SCHEMA "documents";

COMMIT;
