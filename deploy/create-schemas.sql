-- Deploy ff2b_db:create-schemas to pg

BEGIN;


CREATE SCHEMA IF NOT EXISTS shared;
COMMENT ON SCHEMA shared IS 'Global reference and lookup data (countries, regions, municipalities, seasons) shared across all domains.';


CREATE SCHEMA IF NOT EXISTS iam;
COMMENT ON SCHEMA iam IS 'Technical user accounts, API access roles, permissions, and GDPR compliance consents.';


CREATE SCHEMA IF NOT EXISTS directory;
COMMENT ON SCHEMA directory IS 'Central directory for individuals, partner organizations, contacts & federation roles.';


CREATE SCHEMA IF NOT EXISTS governance;
COMMENT ON SCHEMA governance IS 'Internal federation governance, including commissions, committee members, and project management.';


CREATE SCHEMA IF NOT EXISTS facilities;
COMMENT ON SCHEMA facilities IS 'Physical infrastructure management: practice sites, courts, equipment inventory, and site referents.';


CREATE SCHEMA IF NOT EXISTS sport;
COMMENT ON SCHEMA sport IS 'Core sporting operations: players, teams, training sessions/slots, competitions, games, and match results.';


CREATE SCHEMA IF NOT EXISTS finance;
COMMENT ON SCHEMA finance IS 'Federation licensing, pricing rules, invoicing, and payment transaction histories.';


CREATE SCHEMA IF NOT EXISTS documents;
COMMENT ON SCHEMA documents IS 'Document metadata, classifications, user mentions, and cross-domain entity attachments.';


CREATE SCHEMA IF NOT EXISTS audit;
COMMENT ON SCHEMA audit IS 'System-wide audit trails, activity logs, and historical change tracking.';
COMMIT;
