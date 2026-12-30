# FF2B Diagram Documentation

Ce dictionnaire décrit la base après le change Sqitch `baseline`.

## Summary

- [Database type](#database-type)
- [Table structure](#table-structure)
  - `shared`
    - [countries](#countries)
    - [regions](#regions)
    - [departments](#departments)
    - [development_status](#development_status)
    - [municipalities](#municipalities)
    - [municipality_zip_codes](#municipality_zip_codes)
    - [seasons](#seasons)
  - `directory`
    - [person_status](#person_status)
    - [persons](#persons)
    - [roles](#roles)
    - [person_roles](#person_roles)
    - [organization_types](#organization_types)
    - [organizations](#organizations)
    - [organizations_contact](#organizations_contact)
    - [contacts](#contacts)
    - [prospects](#prospects)
  - `facilities`
    - [practice_sites](#practice_sites)
    - [court_categories](#court_categories)
    - [courts_sizes](#courts_sizes)
    - [courts](#courts)
    - [equipment_categories](#equipment_categories)
    - [equipment_status](#equipment_status)
    - [equipments](#equipments)
    - [referent_status](#referent_status)
    - [referents](#referents)
  - `iam`
    - [users_status](#users_status)
    - [users](#users)
    - [access_roles](#access_roles)
    - [permissions](#permissions)
    - [role_permissions](#role_permissions)
    - [users_roles](#users_roles)
    - [refresh_tokens](#refresh_tokens)
    - [password_reset_tokens](#password_reset_tokens)
    - [consents_type](#consents_type)
    - [consents](#consents)
  - `documents`
    - [document_types](#document_types)
    - [documents](#documents)
    - [document_versions](#document_versions)
  - `finance`
    - [license_types](#license_types)
    - [license_type_prices](#license_type_prices)
    - [licenses](#licenses)
    - [payments](#payments)
    - [payments_history](#payments_history)
  - `sport`
    - [players](#players)
    - [player_medical_information](#player_medical_information)
    - [player_contacts](#player_contacts)
    - [slots](#slots)
    - [sessions](#sessions)
    - [session_participants](#session_participants)
    - [competition_formats](#competition_formats)
    - [competition_participant_category](#competition_participant_category)
    - [competitions](#competitions)
    - [competition_arbitrators](#competition_arbitrators)
    - [competition_participant](#competition_participant)
    - [competition_phases](#competition_phases)
    - [teams](#teams)
    - [team_members](#team_members)
    - [game_format](#game_format)
    - [games](#games)
    - [game_side](#game_side)
    - [game_side_result](#game_side_result)
    - [game_participant](#game_participant)
  - `governance`
    - [commissions](#commissions)
    - [commissions_members](#commissions_members)
    - [projects_status](#projects_status)
    - [projects](#projects)
    - [projects_members_role](#projects_members_role)
    - [projects_members](#projects_members)
  - `volunteering`
    - [volunteers](#volunteers)
    - [missions](#missions)
    - [assignments](#assignments)
  - `documents`
    - [documents_persons](#documents_persons)
    - [documents_licenses](#documents_licenses)
    - [documents_competitions](#documents_competitions)
    - [documents_commissions](#documents_commissions)
    - [documents_projects](#documents_projects)
    - [documents_organizations](#documents_organizations)
    - [documents_practices_sites](#documents_practices_sites)
    - [persons_documents_mentions](#persons_documents_mentions)
  - `audit`
    - [logs](#logs)
- [Database diagram](#database-diagram)

## Database type

- **Database system:** PostgreSQL 18

## Table structure

### Schéma `shared`

#### countries

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du pays |
| **name** | TEXT | not null |  | Le nom du pays |
| **code** | TEXT | not null, unique |  | Code du pays |

#### regions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la région |
| **name** | TEXT | not null |  | Nom de la région |
| **code** | TEXT | null |  | Code de la region, si disponible |
| **country_id** | INTEGER | not null | shared.countries | ID du pays correspondant |

Uniques :

- `regions_country_code_key` : `(country_id, code)`

#### departments

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du departement |
| **name** | TEXT | not null |  | Nom du département |
| **code** | TEXT | not null, unique |  | Code du département |
| **region_id** | INTEGER | not null | shared.regions | ID de la région dans laquelle se trouve la commune |

#### development_status

Niveau de développement de la FF2B dans une commune.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |
| **description** | TEXT | null |  | Description |

#### municipalities

This table stores the municipalities with its development status as well as it's departement, zip code & name

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique de la commune |
| **name** | TEXT | not null |  | Nom de la commune |
| **insee_code** | VARCHAR(5) | not null, unique |  | Code INSEE de la commune |
| **department_id** | INTEGER | not null | shared.departments | Identifier of the associated department. |
| **development_status** | SMALLINT | null | shared.development_status | Status de développement de la commune |

#### municipality_zip_codes

Codes postaux des communes : une commune peut en avoir plusieurs.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **municipality_id** | INTEGER | 🔑 PK, not null | shared.municipalities | ID de la commune |
| **zip_code** | VARCHAR(5) | 🔑 PK, not null |  | Code postal |

#### seasons

Manages the sports timeline by defining the specific temporal boundaries for each active sports season.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique de la saison |
| **start_year** | SMALLINT | not null |  | Année de début de la saison |
| **end_year** | SMALLINT | not null |  | Année de fin de la saison |

Uniques :

- `seasons_unique_check` : `(start_year, end_year)`

### Schéma `directory`

#### person_status

Statuts des personnes. `active` (1), `deleted` (2) et `pending` (3) sont posés par la migration ; `active` et `deleted` sont verrouillés.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |
| **description** | TEXT | null |  | Description |

#### persons

Personnes connues de la FF2B. Au passage au statut 2 (anonymisée), un trigger efface les données de santé et met à la corbeille les documents de cette personne seule.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **ff2b_id** | UUID | 🔑 PK, not null |  | Identifiant unique de la personne au sein de l'organisation |
| **first_name** | TEXT | null |  | Prénom de la personne |
| **last_name** | TEXT | null |  | Nom de famille de la personne |
| **alias** | TEXT | null |  | Nickname. |
| **sex** | VARCHAR(30) | null |  | Sex. |
| **birthdate** | DATE | null |  | Date de naissance de la personne |
| **birth_place** | INTEGER | null | shared.municipalities | Municipality of birth. |
| **phone_number** | TEXT | null |  | Numéro de téléphone de la personne |
| **email** | TEXT | null |  | Adresse email de la personne |
| **address** | VARCHAR(255) | null |  | Adresse postale de la personne |
| **municipality_id** | INTEGER | null | shared.municipalities | ID de la clée primaire de la commune de la personne |
| **contact_origin** | CONTACT_ORIGIN | null |  | L'origine du contact avec la personne |
| **status** | SMALLINT | null | directory.person_status | Statut (2 : anonymisée) |
| **creation_date** | TIMESTAMPTZ | null |  | Date de création de la personne dans la base de données |

Uniques :

- `uq_persons_email` : `(lower(TRIM(BOTH FROM email))) WHERE (email IS NOT NULL)`

#### roles

Contains the catalog of the different functional roles that can be assigned within the organization.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | L'identifiant unique du role |
| **code** | TEXT | not null, unique |  | Le code unique du rôle |
| **label** | TEXT | not null, unique |  | Le texte affiché du rôle dans le système |
| **description** | TEXT | null |  | Description |

#### person_roles

A junction table used to link a specific individual to one or multiple business roles .

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du rôle de la personne |
| **role_id** | SMALLINT | not null | directory.roles | ID du rôle |
| **person_id** | UUID | not null | directory.persons | ID de la personne |

Uniques :

- `person_role_unique_0` : `(role_id, person_id)`

#### organization_types

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID du type de l'organisation |
| **code** | TEXT | not null, unique |  | Code du type de l'organisation |
| **label** | TEXT | not null, unique |  | Texte affiché du type de l'organisation |

#### organizations

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de l'organisation |
| **name** | TEXT | not null |  | Nom de l'organisation |
| **organization_type_id** | SMALLINT | not null | directory.organization_types | ID du type d'organisation |
| **municipality_id** | INTEGER | null | shared.municipalities | ID de la commune dans laquelle se trouve l'organisation |

#### organizations_contact

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du contact de l'organisation |
| **organization_id** | INTEGER | not null | directory.organizations | ID de l'organisation |
| **person_id** | UUID | not null | directory.persons | ID du gérant de l'organisation |
| **function** | TEXT | null |  | Fonction de la personne contacté |
| **start_date** | DATE | null |  | Date de début du contact |
| **end_date** | DATE | null |  | Date de fin du contact |

#### contacts

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du contact |
| **person_id** | UUID | null | directory.persons | ID de la personne |
| **organization_id** | INTEGER | null | directory.organizations | ID de l'organisation |
| **contact_at** | TIMESTAMPTZ | null |  | Date du contact |
| **responsible_id** | UUID | not null | directory.persons | ID de la personne responsable au sein de l'association |
| **subject** | TEXT | null |  | Sujet du contact |
| **notes** | TEXT | null |  | Notes de l'interaction |

#### prospects

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du prospect |
| **person_id** | UUID | null | directory.persons | UUID de la personne |
| **organization_id** | INTEGER | null | directory.organizations | ID de l'organisation |
| **type** | TEXT | null |  | Le type de prospect |
| **status** | TEXT | null |  | Statut de la prospection |
| **interest** | TEXT | null |  | Intérêt du prospect |

### Schéma `facilities`

#### practice_sites

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du site de pratique |
| **name** | TEXT | not null |  | Nom du site de pratique |
| **municipality_id** | INTEGER | not null | shared.municipalities | ID de la municipalité |
| **address** | TEXT | null |  | Adresse du site de pratique |
| **opening_date** | DATE | null |  | Date d'ouverture du site de pratique |
| **closing_date** | DATE | null |  | Date de fermeture du site de pratique |

#### court_categories

Catégories de terrains.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |
| **description** | TEXT | null |  | Description |

#### courts_sizes

Tailles de terrains.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |
| **description** | TEXT | null |  | Description |

#### courts

Terrains des sites de pratique.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **practice_site_id** | INTEGER | not null | facilities.practice_sites | Site du terrain |
| **name** | TEXT | not null |  | Nom, unique sur le site |
| **description** | TEXT | null |  | Description |
| **court_category_id** | SMALLINT | not null | facilities.court_categories | Catégorie |
| **court_size_id** | SMALLINT | not null | facilities.courts_sizes | Taille |

Uniques :

- `unique_courts_practice_site_id_name` : `(practice_site_id, name)`

#### equipment_categories

Catégories d'équipements.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |
| **description** | TEXT | null |  | Description |

#### equipment_status

États des équipements.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null, unique |  | Texte affiché |

#### equipments

Équipements des sites.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique |
| **practice_site_id** | INTEGER | null | facilities.practice_sites | Site |
| **name** | TEXT | not null |  | Nom |
| **description** | TEXT | null |  | Description |
| **category_id** | SMALLINT | not null | facilities.equipment_categories | Catégorie |
| **status_id** | SMALLINT | not null | facilities.equipment_status | État |
| **quantity** | INTEGER | not null |  | Quantité |
| **purchase_date** | DATE | null |  | Date d'achat |
| **purchase_price** | NUMERIC(8,2) | null |  | Prix d'achat |
| **notes** | TEXT | null |  | Notes |

#### referent_status

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du statut de référent |
| **code** | TEXT | not null, unique |  | Code du type de référent |
| **label** | TEXT | not null, unique |  | Texte affiché du référent |

#### referents

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du référent |
| **person_id** | UUID | not null | directory.persons | UUID de la personne |
| **site_id** | INTEGER | not null | facilities.practice_sites | ID du site de pratique |
| **start_date** | DATE | not null |  | Date de début de rôle de référent |
| **end_date** | DATE | null |  | Date de fin de référent |
| **professional_phone** | TEXT | null |  | Numéro de téléphone professionnel |
| **professional_mail** | TEXT | null |  | Adresse mail professionnelle du référent |
| **status** | INTEGER | null | facilities.referent_status | Statut du référent dans l'organisation |

### Schéma `iam`

#### users_status

Statuts des comptes. `active` (1), `deleted` (2) et `invited` (3) sont posés par la migration et verrouillés.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du statut de l'utilisateur |
| **code** | TEXT | not null, unique |  | Code unique du statut de l'utilisateur |
| **label** | TEXT | not null, unique |  | Label unique du statut de l'utilisateur |

#### users

Manages the application accounts (including login credentials and hashed passwords) that allow individuals to securely connect to the platform.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID du l'utilisateur sur les plateformes numériques de l'association |
| **person_id** | UUID | null, unique | directory.persons | UUID de la personne |
| **email** | TEXT | null, unique |  | Adresse mail de l'utilisateur sur les plateformes numériques |
| **password** | TEXT | null |  | Mot de passe hashé de l'utilisateur |
| **statut** | SMALLINT | null | iam.users_status | Le status du compte de l'utilisateur |
| **perms_version** | INTEGER | not null |  | Rights version, bumped on every role grant or revocation to invalidate issued JWTs. |
| **creation_date** | TIMESTAMPTZ | not null |  | La date de création du compte utilisateur |
| **anonymized_at** | TIMESTAMPTZ | null |  | Anonymization timestamp: the account is then frozen. |

#### access_roles

Manage application-level permissions (RBAC) to strictly define which specific modules of the application each user is authorized to access

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du rôle |
| **code** | TEXT | not null, unique |  | Code du rôle |
| **label** | TEXT | not null |  | Texte affiché du rôle |
| **description** | TEXT | null |  | Description |
| **is_system** | BOOLEAN | not null |  | Base role, defined by the API seed and locked. False: custom role. |
| **archived_at** | TIMESTAMPTZ | null |  | Archiving timestamp of a custom role, which can no longer be granted (rows are never deleted). |

Uniques :

- `uq_access_roles_label` : `(lower(label)) WHERE (archived_at IS NULL)`

#### permissions

Permissions de l'API, remplies par son seed.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique |
| **code** | TEXT | not null, unique |  | Code unique |
| **label** | TEXT | not null |  | Texte affiché |

#### role_permissions

Permissions de chaque rôle d'accès.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **role_id** | INTEGER | 🔑 PK, not null | iam.access_roles | Rôle |
| **permission_id** | INTEGER | 🔑 PK, not null | iam.permissions | Permission |

#### users_roles

A junction table that link the users table & access_roles table

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **user_id** | UUID | not null | iam.users | ID de l'utilisateur |
| **role_id** | INTEGER | not null | iam.access_roles | ID du rôle |
| **site_id** | INTEGER | null | facilities.practice_sites | Scope of the role: NULL = whole federation, otherwise this practice site only. |
| **starts_at** | TIMESTAMPTZ | not null |  | Start of validity of the role. |
| **ends_at** | TIMESTAMPTZ | null |  | End of validity of the role (NULL = no end). |
| **granted_by** | UUID | null | iam.users | Account that granted the role. |
| **revoked_at** | TIMESTAMPTZ | null |  | Revocation timestamp (rows are never deleted). |
| **revoked_by** | UUID | null | iam.users | Account that revoked the role (NULL for an active role). |

#### refresh_tokens

Jetons de rafraîchissement : seul leur SHA-256 est gardé. Une famille correspond à une connexion.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **user_id** | UUID | not null | iam.users | Compte |
| **family_id** | UUID | not null |  | Famille du jeton |
| **family_created_at** | TIMESTAMPTZ | not null |  | Date de la connexion |
| **token_hash** | BYTEA | not null, unique |  | SHA-256 du jeton |
| **expires_at** | TIMESTAMPTZ | not null |  | Expiration |
| **used_at** | TIMESTAMPTZ | null |  | Date d'utilisation |
| **revoked_at** | TIMESTAMPTZ | null |  | Date de révocation |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |

#### password_reset_tokens

Liens à usage unique envoyés par mail.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **user_id** | UUID | not null | iam.users | Compte |
| **purpose** | TEXT | not null |  | `reset`, `invitation` ou `email_change` |
| **token_hash** | BYTEA | not null, unique |  | SHA-256 du jeton |
| **new_email** | TEXT | null |  | Nouvelle adresse, pour `email_change` |
| **expires_at** | TIMESTAMPTZ | not null |  | Expiration |
| **used_at** | TIMESTAMPTZ | null |  | Date d'utilisation |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |

#### consents_type

Ensure strict GDPR compliance by verifiably storing which mandatory or optional agreements (such as image rights) each individual has accepted.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du type de consentement |
| **code** | TEXT | not null, unique |  | Code unique du type de consentement |
| **label** | TEXT | not null |  | Texte affiché du type de consentement |
| **description** | TEXT | null |  | Description du type de consentement |
| **is_mandatory** | BOOLEAN | not null |  | Champ pour savoir si l'acceptation est obligatoire pour s'inscrire |
| **current_version** | TEXT | not null |  | Version of the document a new consent accepts or refuses. |

#### consents

Ensure strict GDPR compliance by verifiably storing which mandatory or optional agreements (such as image rights) each individual has accepted.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du consentement |
| **person_id** | UUID | not null | directory.persons | UUID de la personne |
| **consent_type_id** | INTEGER | not null | iam.consents_type | Le type de consentement |
| **given_at** | TIMESTAMPTZ | not null |  | La date de l'accord donné par la personne |
| **is_accepted** | BOOLEAN | not null |  | Valeur d'acceptation de la personne |
| **version** | TEXT | not null |  | Version of the document accepted or refused. |

### Schéma `documents`

#### document_types

Types de documents.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID du type de document |
| **code** | TEXT | not null, unique |  | Le code du type de document dans la base de données |
| **label** | TEXT | not null, unique |  | Le texte affiché dans les applications |
| **default_visibility** | TEXT | not null |  | Visibilité proposée à la création : `public`, `members` ou `restricted` |
| **requires_validation** | BOOLEAN | not null |  | Vrai : chaque version déposée attend une décision de la FF2B |

#### documents

Un document garde son identité et ses rattachements quand son fichier change : les fichiers sont dans `document_versions`.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID Unique du document |
| **title** | TEXT | not null |  | Titre affiché |
| **description** | TEXT | null |  | Description |
| **document_type_id** | SMALLINT | not null | documents.document_types | ID du type de document |
| **visibility** | TEXT | not null |  | `public`, `members` (tout compte connecté) ou `restricted` (par défaut) |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |
| **created_by** | UUID | null | iam.users | Compte qui a créé le document |
| **deleted_at** | TIMESTAMPTZ | null |  | Mise à la corbeille : l'API efface ensuite les fichiers, puis la ligne |
| **deleted_by** | UUID | null | iam.users | Compte qui a mis le document à la corbeille (null : anonymisation) |

#### document_versions

Fichiers d'un document. Le plus grand `version_number` fait foi.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **document_id** | UUID | not null | documents.documents | Document |
| **version_number** | SMALLINT | not null |  | Numéro de version, à partir de 1 |
| **filename** | TEXT | not null |  | Nom du fichier |
| **storage_path** | TEXT | not null, unique |  | Chemin du fichier dans le stockage |
| **mime_type** | TEXT | not null |  | Type du fichier |
| **file_size** | BIGINT | not null |  | Taille, en octets |
| **hash** | CHARACTER(64) | not null |  | SHA-256 du fichier, en minuscules |
| **uploaded_at** | TIMESTAMPTZ | not null |  | Date de dépôt |
| **uploaded_by** | UUID | null | iam.users | Compte qui a déposé le fichier |
| **expires_at** | TIMESTAMPTZ | null |  | Fin de validité (certificat…) |
| **validation_status** | TEXT | not null |  | `not_required`, `pending`, `accepted` ou `rejected`. Mis à `pending` au dépôt si le type l'exige |
| **decided_at** | TIMESTAMPTZ | null |  | Date de la décision |
| **decided_by** | UUID | null | iam.users | Compte qui a décidé |
| **rejection_reason** | TEXT | null |  | Motif, obligatoire en cas de refus |

Uniques :

- `document_versions_number_key` : `(document_id, version_number)`

### Schéma `finance`

#### license_types

A reference catalog outlining the various categories of licenses that the federation can issue.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID Unique du type de licence |
| **license_code** | TEXT | not null, unique |  | Code du type de licence |
| **license_label** | TEXT | not null, unique |  | Texte affiché du type de licence |
| **description** | TEXT | null |  | Description |

#### license_type_prices

Tarif de chaque type de licence, par saison.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique |
| **license_type_id** | INTEGER | not null | finance.license_types | Type de licence |
| **season_id** | INTEGER | not null | shared.seasons | Saison |
| **amount** | NUMERIC(8,2) | not null |  | Montant, avec les centimes |
| **currency** | CHARACTER(3) | not null |  | Devise (code ISO 4217) |

Uniques :

- `license_type_prices_type_season_key` : `(license_type_id, season_id)`

#### licenses

Une personne a une seule licence par saison et par type, sans compter les licences annulées.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique de la licence dans l'organisation |
| **license_type** | INTEGER | not null | finance.license_types | Le type de la licence. |
| **person_id** | UUID | not null | directory.persons | ID de la personne propriétaire de la licence |
| **season_id** | INTEGER | not null | shared.seasons | Identifier of the associated season. |
| **practice_site_id** | INTEGER | null | facilities.practice_sites | Site de pratique, exigé par un trigger |
| **request_date** | DATE | not null |  | Date de demande de la licence |
| **validation_date** | DATE | null |  | Date de validation de la licence |
| **beginning_date** | DATE | null |  | Date de début de la licence |
| **end_date** | DATE | null |  | Date de fin de validité de la licence |
| **license_status** | LICENCE_STATUS | not null |  | Le statut de la licence |
| **document_id** | UUID | null | documents.documents | ID du document de certificat de la licence |

Uniques :

- `uq_licenses_id_person` : `(id, person_id)`
- `licenses_person_season_type_key` : `(person_id, season_id, license_type) WHERE (license_status <> 'annulée'::licence_status)`

#### payments

Paiements, toujours liés à une licence.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID du paiement |
| **person_id** | UUID | not null | directory.persons | UUID de la personne |
| **license_id** | UUID | not null | finance.licenses | UUID de la licence |
| **amount** | NUMERIC(8,2) | not null |  | Le montant du paiement |
| **currency** | CHARACTER(3) | not null |  | ISO 4217 code of the currency. |
| **payment_method** | PAYMENTS_METHOD | not null |  | Méthode de paiement |
| **payment_status** | PAYMENTS_STATUS | not null |  | Statut du paiement |
| **payment_date** | TIMESTAMPTZ | not null |  | Date du paiement |
| **transaction_reference** | TEXT | null, unique |  | Référence de la transaction (null pour des espèces) |
| **invoice_document** | UUID | null | documents.documents | UUID du document de facture |
| **notes** | TEXT | null |  | Notes sur le paiement |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création du paiement |
| **updated_at** | TIMESTAMPTZ | null |  | Date de mise à jour du paiement |

#### payments_history

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de l'historique |
| **payment_id** | UUID | not null | finance.payments | ID du paiement |
| **previous_status** | PAYMENTS_STATUS | not null |  | Statut précédent |
| **new_status** | PAYMENTS_STATUS | not null |  | Nouveau statut |
| **changed_by** | UUID | null | iam.users | UUID de la personne qui à changé le statut |
| **changed_at** | TIMESTAMPTZ | not null |  | Timestamp du moment du changement |
| **reason** | TEXT | null |  | Raison du changement |

### Schéma `sport`

#### players

Profil de joueur d'une personne.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **person_id** | UUID | not null, unique | directory.persons | Personne |
| **elo** | INTEGER | not null |  | ELO actuel. Le rang se calcule à partir de lui |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |

Uniques :

- `uq_players_id_person` : `(id, person_id)`

#### player_medical_information

Données de santé, effacées quand la personne est anonymisée.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **player_id** | UUID | 🔑 PK, not null | sport.players | Joueur |
| **treating_doctor_name** | TEXT | null |  | Médecin traitant |
| **treating_doctor_contact** | TEXT | null |  | Contact du médecin |
| **allergies** | TEXT | null |  | Allergies |
| **blood_group** | VARCHAR(5) | null |  | Groupe sanguin |
| **updated_at** | TIMESTAMPTZ | not null |  | Dernière modification |

#### player_contacts

Représentants légaux et contacts d'urgence d'une personne, joueuse ou non.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique |
| **person_id** | UUID | not null | directory.persons | Personne concernée |
| **player_id** | UUID | null | sport.players | Profil de joueur de cette personne |
| **contact_type** | PLAYER_CONTACT_TYPE | not null |  | `legal_representative` ou `emergency_contact` |
| **contact_person_id** | UUID | null | directory.persons | Contact, s'il est connu de la FF2B |
| **first_name** | TEXT | null |  | Prénom du contact |
| **last_name** | TEXT | null |  | Nom du contact |
| **phone_number** | TEXT | null |  | Téléphone |
| **email** | TEXT | null |  | E-mail |
| **relationship** | TEXT | null |  | Lien avec la personne |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |

#### slots

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du créneau |
| **site_id** | INTEGER | not null | facilities.practice_sites | ID du site appartenant au créneau |
| **season_id** | INTEGER | not null | shared.seasons | ID de la saison |
| **day_of_week** | SMALLINT | null |  | Le jour du créneau (entre 1 et 7) |
| **start_at** | TIME WITHOUT TIME ZONE | not null |  | Timestamp de début de créneau |
| **end_at** | TIME WITHOUT TIME ZONE | not null |  | Timestamp de fin de créneau |
| **capacity** | SMALLINT | null |  | Capacité d'effectif |

Uniques :

- `slots_unique_0` : `(site_id, season_id, day_of_week, start_at, end_at)`

#### sessions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la séance |
| **slot_id** | INTEGER | not null | sport.slots | ID du créneau pour la séance |
| **start_at** | TIMESTAMPTZ | not null |  | Start time. |
| **duration** | SMALLINT | not null |  | Durée de la séance (en minutes) |
| **referent_id** | INTEGER | null | facilities.referents | ID du référent de la séance |
| **coach_id** | UUID | null | directory.persons | ID du coach de la séance |
| **content** | TEXT | null |  | Contenu de la séance |
| **status** | SEANCE_STATUS | null |  | Statut de la séance |

#### session_participants

Participations aux séances. Sans licence, c'est un essai.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de combinaison participant séance |
| **person_id** | UUID | not null | directory.persons | ID de la personne |
| **session_id** | INTEGER | not null | sport.sessions | ID de la séance |
| **license_id** | UUID | null | finance.licenses | Licence de la personne (null : séance d'essai) |
| **presence** | BOOLEAN | null |  | Valeur enregistrant la présence d'une personne |

Uniques :

- `session_participants_unique_0` : `(person_id, session_id)`

#### competition_formats

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID du format de compétition |
| **code** | TEXT | not null, unique |  | Code du format de compétition |
| **label** | TEXT | not null, unique |  | Texte affiché du format de la compétition |

#### competition_participant_category

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la catégorie du participant de la compétition |
| **code** | TEXT | not null, unique |  | Code unique de la catégorie du participant de la compétition |
| **label** | TEXT | not null, unique |  | Label de la catégorie du participant de la compétition |

#### competitions

Compétitions. Elles se jouent toujours sur un site de la FF2B, qui donne leur commune.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la compétition |
| **name** | TEXT | not null |  | Nom |
| **description** | TEXT | null |  | Description |
| **season_id** | INTEGER | not null | shared.seasons | ID de la saison auquel la compétition appartient |
| **format_id** | SMALLINT | not null | sport.competition_formats | ID référant au format de la compétition |
| **practice_site_id** | INTEGER | not null | facilities.practice_sites | ID du site de pratique |
| **starts_on** | DATE | not null |  | Premier jour |
| **ends_on** | DATE | not null |  | Dernier jour, inclus |
| **registration_opens_at** | TIMESTAMPTZ | null |  | Ouverture des inscriptions |
| **registration_closes_at** | TIMESTAMPTZ | null |  | Clôture des inscriptions |
| **capacity** | SMALLINT | null |  | Nombre maximal de participants (null : sans limite) |
| **status** | TEXT | not null |  | `draft`, `open`, `closed`, `in_progress`, `completed` ou `cancelled` |
| **director_id** | UUID | not null | directory.persons | Directeur de la compétition |
| **organizing_organization_id** | INTEGER | null | directory.organizations | Organisation organisatrice |
| **rules_document_id** | UUID | null | documents.documents | Clée étrangère vers le document des règles dans la BDD |
| **created_at** | TIMESTAMPTZ | not null |  | Date de création |

#### competition_arbitrators

Arbitres d'une compétition, dont un seul principal.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **competition_id** | INTEGER | 🔑 PK, not null | sport.competitions | Compétition |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | Arbitre |
| **is_main** | BOOLEAN | not null |  | Arbitre principal |

Uniques :

- `uq_competition_arbitrators_main` : `(competition_id) WHERE is_main`

#### competition_participant

Inscriptions : une par personne, compétition et catégorie.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique de la participation à la compétition |
| **competition_id** | INTEGER | not null | sport.competitions | ID de la compétition |
| **person_id** | UUID | not null | directory.persons | UUID de la personne |
| **category_id** | INTEGER | not null | sport.competition_participant_category | Catégorie de la participation |
| **license_id** | UUID | not null | finance.licenses | UUID de la licence du participant |
| **status** | TEXT | not null |  | `pending`, `accepted`, `declined` ou `withdrawn` |
| **registered_at** | TIMESTAMPTZ | not null |  | Date d'inscription |
| **ranking_before** | SMALLINT | null |  | Classement avant participation |
| **ranking_after** | SMALLINT | null |  | Classement après modification |

Uniques :

- `competition_participant_unique` : `(competition_id, person_id, category_id)`

#### competition_phases

Phases d'une catégorie, dans l'ordre : poules, quarts, finale…

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique |
| **competition_id** | INTEGER | not null | sport.competitions | Compétition |
| **category_id** | INTEGER | not null | sport.competition_participant_category | Catégorie |
| **name** | TEXT | not null |  | Nom |
| **kind** | TEXT | not null |  | `pool` (poule) ou `knockout` (élimination directe) |
| **position** | SMALLINT | not null |  | Ordre dans la catégorie, à partir de 1 |

Uniques :

- `competition_phases_position_key` : `(competition_id, category_id, "position")`
- `competition_phases_id_competition_key` : `(id, competition_id)`

#### teams

Équipes d'une compétition.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique de l'équipe |
| **competition_id** | INTEGER | not null | sport.competitions | ID de la compétition dans laquelle l'équipe est inscrite |
| **category_id** | INTEGER | not null | sport.competition_participant_category | Catégorie de l'équipe |
| **name** | TEXT | not null |  | Nom de l'équipe |

Uniques :

- `teams_unique_0` : `(competition_id, name)`
- `teams_id_competition_category_key` : `(id, competition_id, category_id)`

#### team_members

Membres d'une équipe. Ils doivent être inscrits à la compétition, dans la catégorie de l'équipe.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **team_id** | INTEGER | 🔑 PK, not null |  | ID de l'équipe |
| **person_id** | UUID | 🔑 PK, not null |  | UUID du membre de l'équipe |
| **competition_id** | INTEGER | not null |  | Compétition de l'équipe |
| **category_id** | INTEGER | not null |  | Catégorie de l'équipe |

#### game_format

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID du format de match |
| **code** | TEXT | not null, unique |  | Code unique du format |
| **label** | TEXT | not null, unique |  | Label unique du format |

#### games

Matchs. Sans compétition, c'est un match amical. Des triggers vérifient les joueurs, l'arbitre et les scores en fin de transaction.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du match |
| **competition_id** | INTEGER | null | sport.competitions | ID de la compétition |
| **phase_id** | INTEGER | null |  | Phase de la compétition |
| **format_id** | SMALLINT | not null | sport.game_format | ID du format du match |
| **date** | TIMESTAMPTZ | not null |  | Timestamp du match |
| **arbitrator_id** | UUID | null | directory.persons | Arbitre : un de ceux de la compétition, qui ne joue pas le match |
| **status** | GAME_STATUS | not null |  | `planned`, `in_progress`, `completed`, `cancelled` ou `forfeited` |
| **forfeited_side** | SMALLINT | null |  | Côté qui a déclaré forfait, 1 ou 2 |

#### game_side

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du côté du match |
| **game_id** | INTEGER | not null | sport.games | ID du match |
| **side_number** | SMALLINT | not null |  | Le numéro du côté du match (1, 2) |
| **person_id** | UUID | null | directory.persons | Player of the side, for an individual game. |
| **team_id** | INTEGER | null | sport.teams | Team of the side, for a team game. |

Uniques :

- `game_side_unique_0` : `(game_id, side_number)`

#### game_side_result

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du résultat d'un côté du match |
| **game_side_id** | INTEGER | not null, unique | sport.game_side | ID du côté du match |
| **nieshs_scored** | SMALLINT | not null |  | La valeur de nieshs marqué |
| **nieshs_conceded** | SMALLINT | not null |  | La valeur de nieshs concédé |
| **result** | SMALLINT | null |  | Le résultat du côté du match |

#### game_participant

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la participation à la partie |
| **game_side_id** | INTEGER | not null | sport.game_side | ID du côté du participant |
| **person_id** | UUID | not null | directory.persons | ID de la personne |
| **ranking_before** | SMALLINT | null |  | Classement avant participation |
| **ranking_after** | SMALLINT | null |  | Classement après le match |
| **elo_before** | INTEGER | null |  | ELO avant match |
| **elo_after** | INTEGER | null |  | ELO après match |

Uniques :

- `game_participant_side_person_unique` : `(game_side_id, person_id)`

### Schéma `governance`

#### commissions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la commission |
| **name** | TEXT | not null |  | Nom de la commission |
| **code** | TEXT | not null, unique |  | Code de la commission |
| **description** | TEXT | null |  | Description de la commission |
| **president_id** | UUID | not null | directory.persons | UUID du président de la commission |
| **creation_date** | TIMESTAMPTZ | not null |  | Date de création de la commission |

#### commissions_members

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **commission_id** | INTEGER | 🔑 PK, not null | governance.commissions | ID de la commission |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | ID du membre de la commission |
| **joined_at** | DATE | not null |  | Date à laquelle le membre à joint la commission |

#### projects_status

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | SMALLINT | 🔑 PK, not null, autoincrement |  | ID du statut du projet |
| **code** | TEXT | not null, unique |  | Code du statut du projet |
| **label** | TEXT | not null, unique |  | Label du statut du projet |

#### projects

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID unique du projet |
| **name** | TEXT | not null |  | Nom du projet |
| **description** | TEXT | null |  | Description du projet |
| **status** | SMALLINT | not null | governance.projects_status | ID du statut du projet |
| **start_date** | DATE | not null |  | Date de début du projet |
| **end_date** | DATE | null |  | Date de fin du projet |

#### projects_members_role

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID du rôle de projet |
| **code** | TEXT | not null, unique |  | Code unique du rôle du projet |
| **label** | TEXT | not null, unique |  | Label du rôle de projet |

#### projects_members

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **project_id** | INTEGER | 🔑 PK, not null | governance.projects | ID du projet |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | UUID de la personne |
| **project_role** | INTEGER | not null | governance.projects_members_role | ID du rôle de la personne dans le projet |
| **joined_at** | DATE | null |  | Date à laquelle le membre à rejoint le projet |

### Schéma `volunteering`

#### volunteers

Profil de bénévole, dans le schéma `volunteering`.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | UUID de la personne |
| **site_id** | INTEGER | null | facilities.practice_sites | Site aidé (null : toute la fédération) |
| **skills** | TEXT[] | not null |  | Codes des compétences |
| **availability** | TEXT[] | not null |  | Codes des disponibilités |
| **note** | TEXT | null |  | Note des responsables |
| **is_active** | BOOLEAN | not null |  | Toujours bénévole |
| **created_at** | TIMESTAMPTZ | not null |  | Création du profil |

#### missions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la mission |
| **title** | TEXT | not null |  | Titre |
| **description** | TEXT | null |  | Ce qu'il y a à faire |
| **site_id** | INTEGER | null | facilities.practice_sites | Site (null : toute la fédération) |
| **place** | TEXT | null |  | Lieu du rendez-vous |
| **starts_at** | TIMESTAMPTZ | not null |  | Début et fin |
| **ends_at** | TIMESTAMPTZ | not null |  | Début et fin |
| **capacity** | SMALLINT | null |  | Nombre de bénévoles voulus (null : sans limite) |
| **manager_id** | UUID | null | directory.persons | Personne à contacter |
| **status** | TEXT | not null |  | `draft`, `open` ou `cancelled` |
| **created_at** | TIMESTAMPTZ | not null |  | Création de la mission |

#### assignments

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | INTEGER | 🔑 PK, not null, autoincrement |  | ID de la proposition |
| **mission_id** | INTEGER | not null | volunteering.missions | Mission. Unique avec `person_id` |
| **person_id** | UUID | not null | directory.persons | Bénévole |
| **status** | TEXT | not null |  | `pending`, `accepted`, `declined` ou `withdrawn` |
| **requested_at** | TIMESTAMPTZ | not null |  | Date de la proposition |
| **decided_at** | TIMESTAMPTZ | null |  | Date de la décision |
| **decided_by** | UUID | null | iam.users | Compte qui a décidé |

Uniques :

- `assignments_mission_person_key` : `(mission_id, person_id)`

### Schéma `documents`

#### documents_persons

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | UUID de la personne |

#### documents_licenses

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **license_id** | UUID | 🔑 PK, not null | finance.licenses | UUID de la licence |

#### documents_competitions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **competition_id** | INTEGER | 🔑 PK, not null | sport.competitions | UUID de la compétition |

#### documents_commissions

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | IUUID du document |
| **commission_id** | INTEGER | 🔑 PK, not null | governance.commissions | ID de la commission |

#### documents_projects

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **project_id** | INTEGER | 🔑 PK, not null | governance.projects | ID du projet |

#### documents_organizations

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **organization_id** | INTEGER | 🔑 PK, not null | directory.organizations | ID de l'organisation |

#### documents_practices_sites

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | UUID du document |
| **practice_site_id** | INTEGER | 🔑 PK, not null | facilities.practice_sites | ID du site de pratique |

#### persons_documents_mentions

Personnes citées dans un document qui n'est pas le leur.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **person_id** | UUID | 🔑 PK, not null | directory.persons | Personne citée |
| **document_id** | UUID | 🔑 PK, not null | documents.documents | Document |

### Schéma `audit`

#### logs

Journal d'audit. Une ligne ne se modifie ni ne se supprime.

| Name | Type | Settings | References | Note |
| --- | --- | --- | --- | --- |
| **id** | UUID | 🔑 PK, not null |  | ID unique |
| **changed_at** | TIMESTAMPTZ | not null |  | Date de l'action |
| **user_id** | UUID | null | iam.users | Compte qui a agi |
| **action** | VARCHAR(30) | not null |  | `INSERT`, `UPDATE`, `DELETE`, `LOGIN`, `LOGOUT`, `READ` ou `EXPORT` |
| **schema_name** | VARCHAR(63) | not null |  | Schéma concerné |
| **table_name** | VARCHAR(63) | not null |  | Table concernée |
| **metadata** | JSONB | null |  | Détails de l'action |
| **ip_address** | INET | null |  | Adresse IP |
| **user_agent** | TEXT | null |  | Navigateur |

## Database diagram

```mermaid
erDiagram
	assignments }o--|| missions : references
	assignments }o--|| persons : references
	assignments }o--|| users : references
	commissions }o--|| persons : references
	commissions_members }o--|| commissions : references
	commissions_members }o--|| persons : references
	competition_arbitrators }o--|| competitions : references
	competition_arbitrators }o--|| persons : references
	competition_participant }o--|| competition_participant_category : references
	competition_participant }o--|| competitions : references
	competition_participant }o--|| licenses : references
	competition_participant }o--|| persons : references
	competition_phases }o--|| competition_participant_category : references
	competition_phases }o--|| competitions : references
	competitions }o--|| competition_formats : references
	competitions }o--|| documents : references
	competitions }o--|| organizations : references
	competitions }o--|| persons : references
	competitions }o--|| practice_sites : references
	competitions }o--|| seasons : references
	consents }o--|| consents_type : references
	consents }o--|| persons : references
	contacts }o--|| organizations : references
	contacts }o--|| persons : references
	courts }o--|| court_categories : references
	courts }o--|| courts_sizes : references
	courts }o--|| practice_sites : references
	departments }o--|| regions : references
	document_versions }o--|| documents : references
	document_versions }o--|| users : references
	documents }o--|| document_types : references
	documents }o--|| users : references
	documents_commissions }o--|| commissions : references
	documents_commissions }o--|| documents : references
	documents_competitions }o--|| competitions : references
	documents_competitions }o--|| documents : references
	documents_licenses }o--|| documents : references
	documents_licenses }o--|| licenses : references
	documents_organizations }o--|| documents : references
	documents_organizations }o--|| organizations : references
	documents_persons }o--|| documents : references
	documents_persons }o--|| persons : references
	documents_practices_sites }o--|| documents : references
	documents_practices_sites }o--|| practice_sites : references
	documents_projects }o--|| documents : references
	documents_projects }o--|| projects : references
	equipments }o--|| equipment_categories : references
	equipments }o--|| equipment_status : references
	equipments }o--|| practice_sites : references
	game_participant }o--|| game_side : references
	game_participant }o--|| persons : references
	game_side }o--|| games : references
	game_side }o--|| persons : references
	game_side }o--|| teams : references
	game_side_result }o--|| game_side : references
	games }o--|| competition_phases : references
	games }o--|| competitions : references
	games }o--|| game_format : references
	games }o--|| persons : references
	license_type_prices }o--|| license_types : references
	license_type_prices }o--|| seasons : references
	licenses }o--|| documents : references
	licenses }o--|| license_types : references
	licenses }o--|| persons : references
	licenses }o--|| practice_sites : references
	licenses }o--|| seasons : references
	logs }o--|| users : references
	missions }o--|| persons : references
	missions }o--|| practice_sites : references
	municipalities }o--|| departments : references
	municipalities }o--|| development_status : references
	municipality_zip_codes }o--|| municipalities : references
	organizations }o--|| municipalities : references
	organizations }o--|| organization_types : references
	organizations_contact }o--|| organizations : references
	organizations_contact }o--|| persons : references
	password_reset_tokens }o--|| users : references
	payments }o--|| documents : references
	payments }o--|| licenses : references
	payments }o--|| persons : references
	payments_history }o--|| payments : references
	payments_history }o--|| users : references
	person_roles }o--|| persons : references
	person_roles }o--|| roles : references
	persons }o--|| municipalities : references
	persons }o--|| person_status : references
	persons_documents_mentions }o--|| documents : references
	persons_documents_mentions }o--|| persons : references
	player_contacts }o--|| persons : references
	player_contacts }o--|| players : references
	player_medical_information }o--|| players : references
	players }o--|| persons : references
	practice_sites }o--|| municipalities : references
	projects }o--|| projects_status : references
	projects_members }o--|| persons : references
	projects_members }o--|| projects : references
	projects_members }o--|| projects_members_role : references
	prospects }o--|| organizations : references
	prospects }o--|| persons : references
	referents }o--|| persons : references
	referents }o--|| practice_sites : references
	referents }o--|| referent_status : references
	refresh_tokens }o--|| users : references
	regions }o--|| countries : references
	role_permissions }o--|| access_roles : references
	role_permissions }o--|| permissions : references
	session_participants }o--|| licenses : references
	session_participants }o--|| persons : references
	session_participants }o--|| sessions : references
	sessions }o--|| persons : references
	sessions }o--|| referents : references
	sessions }o--|| slots : references
	slots }o--|| practice_sites : references
	slots }o--|| seasons : references
	team_members }o--|| competition_participant : references
	team_members }o--|| teams : references
	teams }o--|| competition_participant_category : references
	teams }o--|| competitions : references
	users }o--|| persons : references
	users }o--|| users_status : references
	users_roles }o--|| access_roles : references
	users_roles }o--|| practice_sites : references
	users_roles }o--|| users : references
	volunteers }o--|| persons : references
	volunteers }o--|| practice_sites : references
```
