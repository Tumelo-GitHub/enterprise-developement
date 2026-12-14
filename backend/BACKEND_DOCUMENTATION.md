# Backend Technical Documentation — Naswenda

This handover describes the backend implementation in this repository. It distinguishes routes and behavior visible in source from behavior that would require a running deployment, a database schema, or business confirmation. No production database was accessed.

## 1. Project Overview

The backend is a PHP API application built on CodeIgniter 4. It serves the Angular frontend with JSON endpoints for account/authentication workflows, programme and business records, service providers, training, and timesheets. It also serves a CodeIgniter welcome page at `/`.

The backend's responsibilities include:

- Dispatching HTTP requests to controllers through CodeIgniter routes.
- Validating selected request fields and applying application rules.
- Reading and writing relational records through CodeIgniter models and the database Query Builder.
- Enforcing JWT authentication and selected role/ownership checks.
- Issuing access, refresh, and password-reset tokens.
- Sending account emails and, for the training notification path, attempting an external SMS call.

**Technology and version evidence**

| Item | Evidence |
|---|---|
| PHP requirement | `composer.json` declares `^7.4 || ^8.0`; `spark` and `public/index.php` check for PHP 7.4 or newer. The PHP CLI available during this inspection reported 8.2.36; that does not establish the deployed PHP version. |
| CodeIgniter | `composer.lock` resolves `codeigniter4/framework` to v4.4.3. |
| JWT library | `composer.lock` resolves `firebase/php-jwt` to v6.9.0. |
| Database driver | `app/Config/Database.php` sets the default driver to `MySQLi`. The MySQL server version is not identifiable from source. |
| Tests | PHPUnit is configured; the checked-in tests are CodeIgniter starter/example tests rather than an observed full API test suite. |

The repository includes both `backend/` and an Angular frontend at the repository root. Frontend-to-backend request paths and known contract differences are discussed in Section 13.

## 2. Backend Architecture

The public front controller is `public/index.php`. It loads path configuration, Composer and CodeIgniter bootstrap code, then runs the framework application. The `spark` CLI entry point uses the same application paths/bootstrap for command-line tasks.

`app/Config/Routing.php` identifies `app/Config/Routes.php` as the route file and disables automatic controller routing. Explicit route entries therefore define the public web/API surface; controller methods without a route are not established as reachable endpoints.

Most API controllers extend `BaseController`. Routes select a controller method, the controller reads query/body input and invokes one or more CodeIgniter models, and the controller returns a JSON response through `BaseController::getResponse()`. Models extend CodeIgniter `Model` and use table names, `allowedFields`, and helper queries. A few controllers issue direct Query Builder or bound SQL queries.

```mermaid
flowchart LR
  Browser[Angular browser app] --> Web[Web server / PHP front controller]
  Web --> Index[backend/public/index.php]
  Index --> CI[CodeIgniter 4 bootstrap]
  CI --> Routes[app/Config/Routes.php]
  Routes --> Filters[JWT / staff / admin filters]
  Filters --> Controllers[app/Controllers]
  Controllers --> Base[BaseController input, validation, JSON response]
  Controllers --> Models[app/Models]
  Models --> DB[(MySQL via MySQLi)]
  Controllers --> Libraries[AccountMailer / MyMobileAPI]
  Libraries --> External[Email and SMS providers]
  Controllers --> JSON[JSON or file response]
  JSON --> Browser
```

The PHP API does not host the Angular development server. In local development the Angular CLI proxy forwards `/api` requests to the configured CodeIgniter URL. In deployment, the frontend interceptor constructs a backend path on the same origin; the actual web-server mapping is not present in the backend source.

## 3. Project File Structure

Generated, installed, and writable content such as `vendor/`, `writable/`, cache, and logs is excluded from this source-focused tree.

```text
backend/
├── composer.json
├── composer.lock
├── env
├── spark
├── preload.php
├── phpunit.xml.dist
├── public/
│   ├── index.php
│   ├── .htaccess
│   └── robots.txt
├── app/
│   ├── .htaccess
│   ├── Common.php
│   ├── Config/
│   │   ├── App.php
│   │   ├── Database.php
│   │   ├── Filters.php
│   │   ├── Paths.php
│   │   ├── Routes.php
│   │   └── ... CodeIgniter configuration
│   ├── Controllers/
│   │   ├── API/
│   │   └── ... feature controllers
│   ├── Database/
│   │   ├── Migrations/
│   │   └── Seeds/
│   ├── Filters/
│   ├── Helpers/
│   ├── Libraries/
│   ├── Models/
│   ├── Validation/
│   ├── Views/
│   └── Language/
└── tests/
    ├── database/
    ├── session/
    ├── unit/
    └── _support/

../database/migrations/  # SQL migration scripts stored at repository root
```

| Directory/file | Purpose |
|---|---|
| `public/` | Web document root and PHP front controller. Configure the web server to serve this directory, not the backend project root. |
| `app/Config/` | CodeIgniter configuration for app paths, database, routing, filters, security, sessions, logging, email, and related framework services. |
| `app/Controllers/` | HTTP endpoint implementation. API-specific account/token controllers are in `app/Controllers/API/`. |
| `app/Models/` | CodeIgniter database models, table names, mass-assignment field lists, and some custom query methods. |
| `app/Filters/` | JWT, role, and CORS filter implementations. Whether a filter runs depends on `Filters.php` and the route declaration. |
| `app/Helpers/` | Global helper functions; `jwt_helper.php` implements JWT creation, decoding, and user resolution. |
| `app/Libraries/` | Application integrations, including account email and an SMS API wrapper. |
| `app/Validation/` | Custom validation rule classes, including login/password validation. |
| `app/Database/Migrations/`, `Seeds/` | Framework-default migration/seed locations; only `.gitkeep` files were found here. |
| `app/Views/` | Default CodeIgniter welcome and error views. |
| `tests/` | PHPUnit test configuration, starter/example tests, and test support fixtures. |
| `../database/migrations/` | Repository-root SQL scripts for ratings and timesheet schema changes. The training invitation migration file is empty. |
| `env` | CodeIgniter environment template. No active `.env` file was present in the backend root during inspection. |
| `composer.json`, `composer.lock` | Composer requirements, autoload metadata, scripts, and locked dependency versions. |
| `spark` | CodeIgniter command-line entry point. |
| `phpunit.xml.dist` | Test bootstrap, suite path, test configuration, and output locations. |
| `preload.php` | Optional PHP preload configuration; its presence does not establish that production PHP-FPM loads it. |

## 4. Application Configuration

| File | Actual role and relevant behavior |
|---|---|
| `public/index.php` | Web entry point. Checks the minimum PHP version, loads `app/Config/Paths.php`, framework bootstrap, environment file loader, chooses `CI_ENVIRONMENT` (defaulting to production), initializes CodeIgniter and runs the request. |
| `spark` | CLI entry point; checks PHP 7.4+, sets the front-controller path, bootstraps CodeIgniter, and loads the environment file. |
| `app/Config/Paths.php` | Points to the installed CodeIgniter framework under `vendor/`, the app folder, writable folder, tests, and views. |
| `app/Config/App.php` | Base site URL is configured for local development; locale is English, timezone UTC, charset UTF-8. `forceGlobalSecureRequests` is false; CSP is enabled in the config. Environment overrides may alter configuration at runtime. |
| `app/Config/Routes.php` | Explicit root and API routes, route groups, controller handlers, and auth/staff/admin filter assignments. Full route inventory is in Section 5. |
| `app/Config/Routing.php` | Uses `Routes.php`, default controller `Home`, default method `index`, and `autoRoute = false`. |
| `app/Config/Database.php` | Default connection uses CodeIgniter's `MySQLi` driver; test mode switches to a SQLite in-memory group. Connection values are environment-configurable. No values are reproduced here. |
| `app/Config/Filters.php` | Aliases for `auth`, `admin`, `staff`, and `cors`, among framework filters. The global-before list is empty; global-after includes `toolbar`. CSRF and CORS are not enabled globally in this file. |
| `app/Config/Services.php` | Provides `getSecretKey()`, obtaining the JWT signing key from an environment variable. The key itself is not included in this document. |
| `app/Config/Autoload.php` | PSR-4 autoload mapping for `App` and `Config`; no global helper files or helper groups configured here. |
| `app/Config/Security.php` | Defines CodeIgniter CSRF configuration (cookie mode, header and cookie names, token regeneration). This configuration alone does not mean CSRF is active on routes; the filter is commented out in global filters and not assigned in `Routes.php`. |
| `app/Config/Session.php` | CodeIgniter file-backed session configuration. The account logout handler destroys a CodeIgniter session, while API authentication itself is JWT-based. |
| `app/Config/ContentSecurityPolicy.php` | Defines CSP policy defaults; `App.php` has CSP enabled. Effective response headers depend on CodeIgniter/runtime configuration. |
| `app/Config/Boot/{development,production,testing}.php` | Environment-specific CodeIgniter boot files. |
| `app/Config/Email.php` | CodeIgniter email service configuration; actual mail transport values are deployment configuration and are not documented here. |
| `composer.json` | PHP/package constraints, runtime and development dependencies, autoload declarations, and the `test` script. |
| `composer.lock` | Locked dependency versions, including CodeIgniter 4.4.3 and `firebase/php-jwt` 6.9.0. |
| `env` | Template for `CI_ENVIRONMENT`, database, JWT lifetime/key, frontend URL, CORS allow-list, mail, and SMS settings. Values are intentionally omitted. |
| `phpunit.xml.dist` | PHPUnit bootstrap, test suite, app coverage include/exclude configuration, and test output destinations. |

No MySQL server version or deployment-specific `php.ini` configuration is present in the repository. PHP extensions are not explicitly enumerated as a Composer platform requirement. The CodeIgniter starter README identifies `intl`, `mbstring`, and JSON as relevant, and `mysqlnd` for MySQL; `curl` is used by the SMS integration.

## 5. API Endpoints

Routes below are transcribed from `app/Config/Routes.php`. A path parameter such as `{id}` represents the numeric `(:num)` route segment. The root `/` renders the welcome view and is listed separately from JSON API endpoints.

### Common request and response conventions

- `BaseController::getRequestInput()` reads form POST data first and otherwise decodes the request body as JSON. Query-string values are read with CodeIgniter request accessors.
- Most successful JSON responses use `{ "message": "...", "data": ... }`; some add top-level fields such as `refresh_token` or `summary`.
- `BaseController::getResponse()` normalizes HTTP 4xx/5xx bodies to include a readable `message`, preserving original `error`/`errors` fields when possible. Error response bodies from the JWT filters are produced directly and may instead contain `{ "error": "..." }`.
- Unless a handler-specific contract is listed, GET has no request body; POST bodies are the request fields consumed by the controller; DELETE uses the path ID. A service's presence is not proof that the frontend currently calls it.
- Validation is not uniform: some create/update methods call `validateRequest()`, while several mutations accept model-allowed fields without explicit controller validation. The validation matrix following the endpoint inventory describes observable validation.
- `Routes::add()` is used for register/login/logout without a verb argument. The route source does not constrain those entries to a single HTTP method.

### Public and account endpoints

| HTTP method | Endpoint | Controller::method | Purpose / request and response | Validation / errors | Authentication |
|---|---|---|---|---|---|
| GET | `/` | `Home::index` | CodeIgniter landing page. | Framework view/error behavior. | Public |
| Any (`add`) | `/api/register` | `API\User::register` | JSON/form fields: `first_name`, `last_name`, `email`, `password`, `phone_number`; returns message and boolean `data`. Creates inactive consultant account and attempts admin notification email. | Required names (3–50 chars), valid unique email (6–50 chars), password (6–255 chars), phone (10–15 chars); validation error 400. | Public |
| Any (`add`) | `/api/login` | `API\User::login` | Body: `email`, `password`; returns a signed access token in `data` and refresh token at top level. | Valid email and custom `validateUser` password rule; invalid credentials 401, inactive/locked account 403, unexpected error 500. | Public |
| Any (`add`) | `/api/logout` | `API\User::logout` | Destroys the CodeIgniter session and returns message/boolean data. | No request validation. Does not revoke stateless access JWTs; see Section 10. | No route filter |
| POST | `/api/refresh-token` | `API\User::refreshToken` | Body: `refresh_token`; returns a new access/refresh token response. | Invalid, expired, wrong-purpose, inactive-user, or password-stale token returns 401. | Public route; refresh token required in body |
| POST | `/api/forgot-password` | `API\User::forgotPassword` | Body/form: `email`; returns a generic success message whether or not an active account exists; sends a one-hour reset link when eligible. | Required valid email; 400 on validation, 500 if sending the reset email fails. | Public |
| POST | `/api/reset-password` | `API\User::resetPassword` | Body/form: `token`, `password`; updates password and resets failed-login state. | Required token and password length 6–255; invalid/expired/used token returns 400. | Public route; reset-purpose token required |

### Authenticated user, menu, timesheet, and claim endpoints

All rows in this table are under the `/api` group protected by `auth`, unless the controller applies an additional check. `auth` validates a JWT, but some resources additionally check role or ownership.

| HTTP method | Endpoint | Controller::method | Purpose / request and response | Validation / errors | Authentication |
|---|---|---|---|---|---|
| POST | `/api/user/update/{id}` | `API\User::updateUser` | Update profile fields; body supports `first_name`, `last_name`, `phone_number`, `job_title`, `department`, `bio`. Returns message. | First/last name required, 2–50 chars; phone required, 10–15 chars; 400 invalid, 403 not own profile unless admin, 404 missing user. Role, active state, password, and email are filtered out. | JWT; self or admin |
| POST | `/api/change-password` | `API\User::changePassword` | Body: `current_password`, `new_password`; returns message and replacement refresh token. | Current required; new password 6–255 chars; incorrect current password 400. | JWT |
| GET | `/api/users` | `API\User::getAllUsers` | Returns selected user fields. | Controller also checks admin; non-admin 403. | JWT + admin role in controller |
| GET | `/api/menu` | `Menu::index` | Returns navigation tree filtered by the current database user role. | JWT errors are returned if identity cannot be resolved. | JWT |
| GET | `/api/timesheet` | `Timesheet::index` | Query: optional `start_date`, `end_date`, `user_id`, `company_id`; defaults date range to current month and user to caller. Returns `timesheetItems` and `disbursementItems`. | No explicit date validator in this method; requesting another user's entries requires admin (403). | JWT; admin needed for other `user_id` |
| GET | `/api/timesheet/company-report` | `Timesheet::companyReport` | Required query `start_date`, `end_date`; optional positive integer `project_id`, `company_id`, `user_id`; returns grouped rows and aggregate duration/comment data. | Invalid or absent date range/filter returns 400; non-admin returns 403. | JWT + admin role |
| GET | `/api/timesheet/companies` | `Timesheet::getCompanies` | Returns company IDs/names. | No request validation. | JWT |
| GET | `/api/timesheet/projects` | `Timesheet::getProjects` | Returns project lookup rows. | No request validation. | JWT |
| GET | `/api/timesheet/companies/{id}` | `Timesheet::getCompaniesByProjectId` | Returns companies linked to a project. | No explicit validation beyond query/model behavior. | JWT |
| GET | `/api/timesheet/activities` | `Timesheet::getActivities` | Returns activity IDs, names, active state. | No request validation. | JWT |
| GET | `/api/timesheet/work-types` | `Timesheet::getWorkTypes` | Returns work-type IDs, names, active state. | No request validation. | JWT |
| POST | `/api/timesheet` | `Timesheet::create` | Accepts a list of timesheet rows. Required per row: `date`, `project_id`, `company_id`, `duration`; user ID is assigned from JWT. Supports activity/work-type IDs or legacy text. Returns created rows. | Wildcard required validation; unknown lookup ID returns 400. Inserts are performed row by row, not inside an explicit transaction. | JWT |
| POST | `/api/timesheet/{id}` | `Timesheet::update` | Body updates fields for one entry; `id` and `user_id` are removed from payload. Returns updated item. | Lookup errors 404; unknown lookup ID 400; owner/admin check 403. | JWT + owner or admin |
| DELETE | `/api/timesheet/{id}` | `Timesheet::delete` | Deletes one time entry; returns message. | Missing entry 404; owner/admin check 403. | JWT + owner or admin |
| POST | `/api/disbursement` | `TimesheetDisbursement::create` | Body: `item_name`, `price_per_unit`, `units`, `date`; user ID comes from JWT; returns created item. | All four fields required; invalid body 400. | JWT |
| POST | `/api/disbursement/{id}` | `TimesheetDisbursement::update` | Updates an existing claim/disbursement item; `id` and `user_id` are stripped. | Missing row 404; non-owner/non-admin 403. | JWT + owner or admin |
| DELETE | `/api/disbursement/{id}` | `TimesheetDisbursement::delete` | Deletes a claim/disbursement item. | Missing row 404; non-owner/non-admin 403. | JWT + owner or admin |

### Staff-filtered business and programme endpoints

All rows in this table are within the `/api` group protected by `staff`. `StaffAuth` validates the JWT and permits any role except `consultant`. Some controller actions have additional validation or role/ownership checks.

| HTTP method | Endpoint | Controller::method | Purpose / request and response | Validation / errors | Authentication |
|---|---|---|---|---|---|
| GET, POST | `/api/generic-company` | `GenericCompany::index`, `create` | List companies; create uses company model fields. | Create defines a validator but the validation call is commented out; body assumptions may fail if expected fields are absent. | Staff filter |
| POST, DELETE | `/api/generic-company/{id}` | `GenericCompany::update`, `delete` | Update or delete a company. | Model lookup failures return 404; no explicit body validator on update. | Staff filter |
| GET | `/api/smme` | `Smme::index` | List SMME/business records and associated data assembled by the model/controller. | No explicit request body. | Staff filter |
| GET | `/api/smme/{id}` | `Smme::show` | Fetch one SMME and related address/contact/turnover/employee data. | Missing item is handled by controller response. | Staff filter |
| POST | `/api/smme` | `Smme::create` | Create SMME plus related address/contact/turnover/employee data where supplied. | `smme_name` required and unique. | Staff filter |
| POST, DELETE | `/api/smme/{id}` | `Smme::update`, `delete` | Update SMME and synchronize related records, or delete it. | Update uses controller/model behavior; delete removes primary record and related rows according to controller logic. | Staff filter |
| GET | `/api/bdsp` | `BusinessDevCompany::index` | List business-development provider companies. | No body. | Staff filter |
| GET | `/api/bdsp/{id}` | `BusinessDevCompany::show` | Fetch one BDSP. | Missing item response handled by controller. | Staff filter |
| POST | `/api/bdsp` | `BusinessDevCompany::create` | Create BDSP record. | Requires/uniqueness-checks `bdsp_name`; remaining validation is limited. | Staff filter |
| POST, DELETE | `/api/bdsp/{id}` | `BusinessDevCompany::update`, `delete` | Update or delete BDSP. | No complete update validator observed; missing record handled in controller. | Staff filter |
| GET | `/api/smmeemp/{id}` | `SmmeEmp::index` | Lists SMME employees for company ID. | No body. | Staff filter |
| GET | `/api/smmeemp/employee/{id}` | `SmmeEmp::show` | Fetch one employee record. | No explicit request validation. | Staff filter |
| POST | `/api/smmeemp` | `SmmeEmp::create` | Create SMME employee. | Requires name, surname, valid email, cell number, and company. | Staff filter |
| POST, DELETE | `/api/smmeemp/{id}` | `SmmeEmp::update`, `delete` | Update or delete employee. | Update validation is not equivalent to create validation; delete errors handled by controller. | Staff filter |
| GET | `/api/bdspemp/{id}` | `BdspEmp::index` | Lists BDSP employees by company ID. | No body. | Staff filter |
| POST | `/api/bdspemp` | `BdspEmp::create` | Create BDSP employee. | Requires name, surname, valid email, cell number, and company. | Staff filter |
| POST, DELETE | `/api/bdspemp/{id}` | `BdspEmp::update`, `delete` | Update or delete employee. | Controller-specific; no complete update validator observed. | Staff filter |
| GET | `/api/compliance/status`, `/api/compliance/types` | `Compliance::getComplianceStatus`, `getComplianceTypes` | Returns compliance lookup values. | No body. | Staff filter |
| GET | `/api/compliance/{id}` | `Compliance::index` | Lists a company's compliance records (the ID is interpreted by the controller as company ID). | No body. | Staff filter |
| POST | `/api/compliance` | `Compliance::create` | Creates company compliance record, with optional document association behavior. | `type_id` is the explicit required rule. | Staff filter |
| POST, DELETE | `/api/compliance/{id}` | `Compliance::update`, `delete` | Updates or deletes compliance record. | Controller-specific model lookup/error handling. | Staff filter |
| POST | `/api/document` | `Document::create` | Multipart body: `file`, `category`, `category_id`; stores file bytes as base64 in `documents`. Returns ID/name. | Requires a valid uploaded file and non-empty category/category ID; 400 otherwise. No source-level size or file-type allowlist found. | Staff filter |
| GET | `/api/document/{id}` | `Document::display` | Returns stored file bytes with content type and attachment filename (not the JSON envelope). | Missing ID returns 404; filename header characters are stripped. | Staff filter |
| GET | `/api/programme` | `Programme::index` | List programmes with lookup/company display data. | No body. | Staff filter |
| GET | `/api/programme/{id}` | `Programme::show` | Fetch programme by ID. | Missing item handling in controller/model. | Staff filter |
| POST | `/api/programme` | `Programme::create` | Create programme. | `programme_name` required/unique; other validation is limited. | Staff filter |
| POST, DELETE | `/api/programme/{id}` | `Programme::update`, `delete` | Update or delete programme. | Controller/model handling; no complete update validator observed. | Staff filter |
| GET | `/api/programme-types` | `Programme::getProgrammeTypes` | Return programme type options. | No body. | Staff filter |
| GET | `/api/appoint/smme/{id}` | `SmmeAppointment::index` (explicit route) | Lists appointments by programme ID. | No body. Resource declaration excludes `index`; the explicit GET pattern also overlaps its possible `show` route pattern, so the effective matching handler depends on route registration precedence. | Staff filter |
| POST | `/api/appoint/smme` | `SmmeAppointment::create` | Create appointment. | Requires SMME ID, programme ID, appointment date, and status. | Staff filter |
| POST | `/api/appoint/smme/{id}` | `SmmeAppointment::update` | Update appointment. | Controller/model behavior. | Staff filter |
| DELETE | `/api/appoint/smme/{id}` | `SmmeAppointment::delete` | Delete appointment. | Controller/model behavior. | Staff filter |
| GET | `/api/programme/course/{id}` | `ProgrammeCourse::index` | List course associations for programme ID. | No body. | Staff filter |
| POST | `/api/programme/course` | `ProgrammeCourse::create` | Create programme/course association. | Requires programme ID, course ID, status, budget. | Staff filter |
| POST, DELETE | `/api/programme/course/{id}` | `ProgrammeCourse::update`, `delete` | Update or delete association. | Controller-specific. | Staff filter |
| GET | `/api/course` | `Course::index` | List courses. | No body. | Staff filter |
| POST | `/api/course` | `Course::create` | Create course. | Required course fields are declared; the `training_institute_id ` rule key includes trailing whitespace in source and may not validate the intended field. | Staff filter |
| POST, DELETE | `/api/course/{id}` | `Course::update`, `delete` | Update or delete course. | Update/delete controller behavior. | Staff filter |
| GET | `/api/appoint/bdsp/{id}` | `BdspAppointment::index` | Lists BDSP appointments by programme ID. | No body. | Staff filter |
| POST | `/api/appoint/bdsp` | `BdspAppointment::create` | Create BDSP appointment. | Requires BDSP ID, programme ID, appointment date, contract start/end dates, description. | Staff filter |
| POST, DELETE | `/api/appoint/bdsp/{id}` | `BdspAppointment::update`, `delete` | Update or delete appointment. | Controller-specific. | Staff filter |
| GET | `/api/service-provider` | `ServiceProvider::index` | Lists registered service providers. | No body. | Staff filter |
| GET | `/api/service-provider/role/{id}` | `ServiceProvider::getByRole` | Filters providers by service type/role ID. | Numeric path ID. | Staff filter |
| POST | `/api/service-provider` | `ServiceProvider::create` | Create service provider and related role mapping. | Requires name, surname, email, telephone/cell, qualification, service type. | Staff filter |
| POST, DELETE | `/api/service-provider/{id}` | `ServiceProvider::update`, `delete` | Update or delete service provider. | Controller-specific. | Staff filter |
| GET, POST | `/api/other-service-provider` | `MoreServiceProvider::index`, `create` | List or create raw/additional service providers; list includes rating aggregates. | Create requires name, surname, company, location, telephone/cell, email, service type. | Staff filter |
| GET, POST, DELETE | `/api/other-service-provider/{id}` | `MoreServiceProvider::show`, `update`, `delete` | Read/update/delete additional provider. | Create validation as above; update normalizes selected legacy field names but has no comparable complete validator. | Staff filter |
| GET, POST | `/api/service-provider-more` | `MoreServiceProvider::index`, `create` | Backward-compatible alias for `/api/other-service-provider`. | Same behavior as alias target. | Staff filter |
| GET, POST, DELETE | `/api/service-provider-more/{id}` | `MoreServiceProvider::show`, `update`, `delete` | Backward-compatible alias for provider-by-ID operations. | Same behavior as alias target. | Staff filter |
| GET | `/api/service-provider-rating/{providerId}` | `ServiceProviderRating::index` | Returns feedback list and summary. Response adds top-level `summary`. | Provider ID required; missing value returns 400. | Staff filter |
| POST | `/api/service-provider-rating` | `ServiceProviderRating::create` | Body: `service_provider_id`, `focus_area`, `rating`, optional `comment`, `rated_by`. | Provider ID positive, focus required, rating 1–5; unknown provider 404. | Staff filter |
| POST, DELETE | `/api/service-provider-rating/{id}` | `ServiceProviderRating::update`, `delete` | Update or delete feedback. | Update requires focus and rating 1–5; missing record 404. | Staff filter |
| GET, POST | `/api/training/event` | `TrainingEvent::index`, `create` | List or create training events. Create associates a programme/course and may include SMME IDs and notification settings. | Required event fields are declared; `programme_id ` has a trailing space in the rule key. Invalid fields 400, missing programme-course association 404. | Staff filter |
| GET, POST, DELETE | `/api/training/event/{id}` | `TrainingEvent::show`, `update`, `delete` | Read/update/delete event. | Some lookup failures return 404. Update has no complete validator observed. | Staff filter |
| GET | `/api/training/venue` | `TrainingEvent::getTrainingVenue` | Returns training venue options. | No body. | Staff filter |
| GET, POST | `/api/training-venue` | `TrainingVenue::index`, `create` | List/create venues. | Venue name and address required on create. | Staff filter |
| POST, DELETE | `/api/training-venue/{id}` | `TrainingVenue::update`, `delete` | Update/delete venue. | Controller/model behavior. | Staff filter |
| GET | `/api/training/register` | `TrainingEventRegister::index` | Returns attendance/registration data assembled from event, SMME, address, programme, course, and venue tables. | No request body. | Staff filter |
| POST | `/api/training/register` | `TrainingEventRegister::create` | Create attendance record. | Requires event ID, SMME ID, attendee, email, telephone, age, gender, qualification. | Staff filter |
| POST, DELETE | `/api/training/register/{id}` | `TrainingEventRegister::update`, `delete` | Update/delete registration. | Controller/model behavior. | Staff filter |
| POST | `/api/training/register/autofill/{eventId}` | `TrainingEvent::autofillRegister` | Creates registration rows from confirmed/attended invitations if the event register is empty. | 409 if register already has rows; 404 if no qualifying invitations. | Staff filter |
| GET | `/api/training/smme/{eventId}` | `TrainingEvent::getSmmeByEventId` | Returns invited SMME records for an event. | No body. | Staff filter |
| GET | `/api/training/event/{eventId}/invitations` | `TrainingEvent::getEventInvitations` | Lists invitations and joined SMME name. | No body. | Staff filter |
| GET | `/api/training/event/{eventId}/invitation-stats` | `TrainingEvent::getEventInvitationStats` | Returns invitation summary data. | No body. | Staff filter |
| GET | `/api/training/invitation/{id}` | `TrainingEvent::getInvitationById` | Fetch invitation by ID. | No explicit missing-record error check observed. | Staff filter |
| POST | `/api/training/invitation` | `TrainingEvent::inviteBeneficiary` | Body: required `training_event_id`, `smme_ids`, `invitation_status`; optional `notes`, `invited_by`; supports one or many SMME IDs. Returns matching invitation rows. | Required three fields; validation failure 400. | Staff filter |
| POST | `/api/training/invitation/{id}/status` | `TrainingEvent::UpdateInvitationStatus` | Updates invitation from request body. | No explicit input validation observed. | Staff filter |
| POST | `/api/training/invitation/{id}` | `TrainingEvent::UpdateInvitationStatus` | Alternate route to same status/update method. | No explicit input validation observed. | Staff filter |
| POST | `/api/training/invitation/remove` | `TrainingEvent::deleteInvitation` | Body requires `invitation_ids`; batch deletion. | Requires IDs; handler's exact accepted shape is an array as consumed by the controller. | Staff filter |
| DELETE | `/api/training/invitation/{id}` | `TrainingEvent::deleteSingleInvitation` | Deletes invitation and matching attendance record. | Missing invitation 404; exception 500. | Staff filter |
| GET | `/api/business-industry`, `/api/banking`, `/api/smme-programs` | `Home::business_industries`, `banking_options`, `smme_program_options` | Returns option data from backend implementation. | No request body. | Staff filter |
| GET | `/api/programme-documents/programme/{id}` | `ProgrammeDocument::index` | Returns documents filtered by programme ID. | No request body. | Staff filter |
| POST | `/api/programme-documents` | `ProgrammeDocument::create` | Body: category, document content/name/type, file size, programme ID. | All listed fields required; invalid body 400. | Staff filter |

The following methods exist in `ServiceProvider::show`, `TrainingVenue::show`, `ProgrammeDocument::show/update/delete`, and other controllers but are **not explicitly mapped** by the routes above. They are not documented as reachable API endpoints. Likewise `API\Token::reGenToken()` has no explicit route entry.

### Admin-only timesheet configuration and user administration

These are protected by the `admin` filter. It validates the JWT and checks the current user record's role.

| HTTP method | Endpoint | Controller::method | Purpose / request and response | Validation / errors | Authentication |
|---|---|---|---|---|---|
| GET | `/api/timesheet-admin/statuses` | `TimesheetAdmin::statuses` | Returns project-company statuses. | No body. | Admin |
| GET, POST | `/api/timesheet-admin/projects` | `TimesheetAdmin::projects`, `createProject` | List/create project; create body `{ project_name }`. | Required trimmed name, max 255; duplicate name 409. | Admin |
| POST, DELETE | `/api/timesheet-admin/projects/{id}` | `TimesheetAdmin::updateProject`, `deleteProject` | Rename or delete project. | Rename validates name and duplicate; delete 404 if absent, 409 if timesheet entries exist, 500 on transaction failure. | Admin |
| GET, POST | `/api/timesheet-admin/projects/{projectId}/companies` | `TimesheetAdmin::projectCompanies`, `addProjectCompanies` | Read/add project-company associations; add body `{ company_ids: number[], status?: number }`. | Project and companies must exist; non-empty ID list; valid status. Existing associations skipped. | Admin |
| POST, DELETE | `/api/timesheet-admin/project-companies/{id}` | `TimesheetAdmin::updateProjectCompany`, `deleteProjectCompany` | Set status using `{ status }`, or remove association. | Invalid/missing IDs return 400/404; removal conflicts with captured time entries. | Admin |
| GET, POST | `/api/timesheet-admin/companies` | `TimesheetAdmin::companies`, `createCompany` | List/create timesheet companies; create body `{ company_name }`. | Required trimmed name, max 255; duplicate name 409. | Admin |
| POST, DELETE | `/api/timesheet-admin/companies/{id}` | `TimesheetAdmin::updateCompany`, `deleteCompany` | Rename or delete company. | Missing 404, duplicate 409, deletion conflicts with time entries, transaction failure 500. | Admin |
| GET, POST | `/api/timesheet-admin/activities` | `TimesheetAdmin::activities`, `createActivity` | List/create activity lookup; create body `{ name }`. | Required name up to 150 chars; duplicate 409. | Admin |
| POST, DELETE | `/api/timesheet-admin/activities/{id}` | `TimesheetAdmin::updateActivity`, `deleteActivity` | Rename/archive/restore or delete activity. Body can contain `name` and/or `is_active`. | Missing 404; duplicate 409; no changes 400; used lookup cannot be deleted (409); DB transaction failure 500. | Admin |
| GET, POST | `/api/timesheet-admin/work-types` | `TimesheetAdmin::workTypes`, `createWorkType` | List/create work-type lookup; create body `{ name }`. | Required name up to 150 chars; duplicate 409. | Admin |
| POST, DELETE | `/api/timesheet-admin/work-types/{id}` | `TimesheetAdmin::updateWorkType`, `deleteWorkType` | Rename/archive/restore or delete work type. | Same lookup validation and conflict pattern as activities. | Admin |
| GET | `/api/admin/users` | `UserAdmin::index` | Returns users and available roles; password field is not selected. | No request body. | Admin |
| POST | `/api/admin/users/{id}` | `UserAdmin::update` | Optional body fields: `active` (`0`/`1`) and `role`; may send approval email when activating a user. | 400 invalid/empty update or attempt to remove own admin status; 404 missing user. | Admin |
| DELETE | `/api/admin/users/{id}` | `UserAdmin::delete` | Declines and removes a pending, never-logged-in account. | 404 missing user; 409 unless account is pending. | Admin |

### Validation rules and response errors

`BaseController::validateRequest()` uses CodeIgniter's validator. Exact rules visible in controller code include:

| Controller/action family | Explicit rules/observations |
|---|---|
| Account registration | `first_name`, `last_name`, `email`, `password`, and `phone_number` required; names 3–50, valid unique email 6–50, password 6–255, phone 10–15. |
| Login | Valid email and `validateUser[email, password]`; custom rule checks active account/password, increments failures, and clears failures after successful login. |
| Reset/change password | Reset token and new password required; password 6–255. Change-password current password required and new password 6–255. |
| Profile update | Required first/last name (2–50) and phone (10–15); only selected profile fields are accepted after validation. |
| SMME/BDSP/Programme | Mostly uniqueness/required name checks on creation; update paths do not consistently declare full field validation. |
| Employees | Name, surname, valid email, cell number, company required on creation. |
| Compliance | `type_id` required on create. |
| Course | Required training institute ID, course name/code, duration, credits, NQF level, description, exam, and target audience are declared. The training-institute rule key contains trailing whitespace in source. |
| Programme-course association | Programme ID, course ID, status, and budget required. |
| Programme documents | Category, content, name, type, file size, and programme ID required. |
| Service provider | Name, surname, email, telephone, cell, qualification, and service type required. |
| Service-provider rating | Positive service provider ID, focus area, and integer-like rating constrained to 1–5. |
| Timesheet | For each input row, date, project ID, company ID, and duration required. Lookup IDs are separately resolved and rejected if unknown. |
| Training event | Programme/course, status, provider, venue, date, start/end time required are declared. The `programme_id ` key has trailing whitespace. |
| Training invitation | Training event ID, SMME IDs, and invitation status required; remove operation requires invitation IDs. |
| Training registration/venue | Registration fields are required by the registration create validator; venue name and address required for venue creation. |
| Timesheet admin | Names are trimmed/required and limited to 255, or 150 for activity/work type; duplicate names and references produce conflict/bad-request responses. |
| Generic company | A rules array exists but its validation call is commented out; its rule names do not match the model's company fields. |

Controller/model behavior may reject additional values, but the table above only describes explicit rules and checks found in source. Typical HTTP statuses are 400 for validation/bad input, 401 for invalid/missing JWT, 403 for role/ownership restrictions, 404 for missing records, 409 for conflicting data, and 500 for selected internal failures. Exact status behavior varies by method.

## 6. Controllers

All paths below are relative to `backend/`. Public methods that are not referenced by `Routes.php` are noted as unrouted; private helpers are not endpoints.

| Controller | Responsibility, methods and routes | Main models/libraries and handling |
|---|---|---|
| `Controllers/BaseController.php` — `BaseController` | Shared input extraction, validation, and JSON response creation. Not itself an endpoint. | `getRequestInput`, `validateRequest`, `getResponse`, and error-body normalization. |
| `Controllers/API/User.php` — `API\User` | Registration, login, logout, forgot/reset/change password, profile update, user list, refresh. Maps to account routes in Section 5. | `UserModel`, `AccountMailer`, JWT helper. Performs account, lockout, ownership, and admin checks; normalizes validation/business failures via `getResponse`. |
| `Controllers/API/Token.php` — `API\Token` | `reGenToken()` accepts email and attempts to return an access token; no explicit route maps to it. | `UserModel`, JWT helper. Its use of the token helper appears inconsistent with the helper's expected user payload; dormant unless routed. |
| `Controllers/Home.php` — `Home` | `index`, `business_industries`, `banking_options`, `smme_program_options`; landing page and reference data. | Uses backend data/query implementation where declared; no model dependencies are established from the route alone. |
| `Controllers/Menu.php` — `Menu` | `index` serves role-filtered navigation; private helpers filter menu permissions. | JWT helper resolves current user. Menu structure is hard-coded in the controller. |
| `Controllers/GenericCompany.php` — `GenericCompany` | List/create/show/update/delete generic companies; `show` exists but no explicit show-by-ID route is declared. | `GenericCompanyModel`; create validator is commented out; controller catches not-found/update/delete exceptions. |
| `Controllers/Smme.php` — `Smme` | SMME list/detail/create/update/delete; synchronizes associated address, contacts, turnover, employee stats. | `SmmeModel`, `AddressModel`, `SmmeContactModel`, `AnnualTurnoverModel`, `SmmeEmpStatsModel`; name uniqueness check and related-record synchronization. |
| `Controllers/BusinessDevCompany.php` — `BusinessDevCompany` | BDSP list/create/show/update/delete. | `BusinessDevCompanyModel`; validates/uniqueness-checks name on create, catches missing-record errors. |
| `Controllers/SmmeEmp.php` — `SmmeEmp` | List employees by company, show one, create/update/delete. | `SmmeEmpModel`; creation validation for required contact/company fields. |
| `Controllers/BdspEmp.php` — `BdspEmp` | List BDSP employees by company, create/update/delete. | `BdspEmpModel`; creation validation for required contact/company fields. |
| `Controllers/Compliance.php` — `Compliance` | List company compliance records, create/show/update/delete, return status/type options. | `ComplianceModel`, `DocumentModel`; selected create validation and document-record updates. |
| `Controllers/Document.php` — `Document` | Multipart document upload and binary download. | `DocumentModel`; stores content base64-encoded, returns download with sanitized filename header. |
| `Controllers/Programme.php` — `Programme` | Programme CRUD and programme-type lookup. | `ProgrammeModel`; programme-name uniqueness check on create. |
| `Controllers/ProgrammeCourse.php` — `ProgrammeCourse` | Programme/course association CRUD/list. | `ProgrammeCourseModel`; validates required relationship/status/budget fields on create. |
| `Controllers/ProgrammeDocument.php` — `ProgrammeDocument` | Programme document list/create plus unexposed show/update/delete methods. | `ProgrammeDocumentModel`; create validator. Several unexposed methods call model method names not found in the model inventory and should be treated as incomplete unless verified elsewhere. |
| `Controllers/Course.php` — `Course` | Course CRUD. | `CourseModel`; create validation includes a trailing-space validation key for training institute ID. |
| `Controllers/BdspAppointment.php` — `BdspAppointment` | List/create/show/update/delete BDSP appointments; route configuration maps list/create/update/delete but not the show method explicitly. | `BdspAppointmentModel`; create validation for provider/programme/date/contract fields. |
| `Controllers/SmmeAppointment.php` — `SmmeAppointment` | List/create/show/update/delete SMME appointments; routes map list/create/update/delete and include resource-generated routes. | `SmmeAppointmentModel`; validates required appointment data on create. |
| `Controllers/ServiceProvider.php` — `ServiceProvider` | List/create/show/update/delete and provider-by-role; explicit routes map list/create/update/delete and role lookup, but not a plain show route. | `ServiceProviderModel`, `ServiceProviderRoleModel`; create validation. |
| `Controllers/MoreServiceProvider.php` — `MoreServiceProvider` | CRUD for raw/additional providers and output shaping with rating summary. | `RawServiceProviderModel`, `ServiceProviderRatingModel`; input normalizer supports legacy telephone/cell field names. |
| `Controllers/ServiceProviderRating.php` — `ServiceProviderRating` | Rating list/create/update/delete, and summary response formatting. | `RawServiceProviderModel`, `ServiceProviderRatingModel`; validates provider and 1–5 rating values. |
| `Controllers/Timesheet.php` — `Timesheet` | Entry list/create/update/delete, reports, project/company/activity/work-type lookup. | `TimesheetModel`, `TimesheetDisbursementModel`, direct Query Builder/SQL; filters ownership and admin-only reports, resolves lookup IDs. |
| `Controllers/TimesheetDisbursement.php` — `TimesheetDisbursement` | Create/update/delete claim/disbursement entries. | `TimesheetDisbursementModel`; create validation and owner/admin mutation check. |
| `Controllers/TimesheetAdmin.php` — `TimesheetAdmin` | Admin CRUD for projects, companies, project-company links, activity/work-type lookups, and statuses. | `TimesheetProjectModel`, `TimesheetCompanyModel`, `TimesheetProjectCompanyModel`, Query Builder. Uses transactions for multi-table deletes/renames; protects referenced data with 409 conflicts. |
| `Controllers/TrainingEvent.php` — `TrainingEvent` | Event CRUD/list, event lookups, invitation operations, autofill attendance, and notification initiation. | `TrainingEventModel`, `TrainingEventInvitedSmmeModel`, `ProgrammeCourseModel`, `SmmeContactModel`, `TrainingEventRegisterModel`, `MyMobileAPI`, email service. Selected validation; some mutation handlers lack explicit validation. |
| `Controllers/TrainingEventRegister.php` — `TrainingEventRegister` | Attendance list/create/update/delete. | `TrainingEventRegisterModel`; list query joins event, SMME, address, programme, course, and venue data; create validates required attendee fields. |
| `Controllers/TrainingVenue.php` — `TrainingVenue` | Venue list/create/show/update/delete. | `TrainingVenueModel`; create validation for name/address. Explicit route file maps list/create/update/delete, not show. |
| `Controllers/UserAdmin.php` — `UserAdmin` | Admin account list, status/role updates, and decline of pending signups. | `UserModel`, `AccountMailer`; prevents an admin from deactivating/demoting themselves and only deletes pending accounts. |

## 7. Models and Database Interaction

All listed models are under `app/Models/` and extend CodeIgniter's `Model`. The table and field lists below are model declarations, not a complete database schema. Unless overridden, a CodeIgniter model uses its framework default primary-key convention; actual columns/types must be confirmed against a schema source.

| Model | Table | Declared writable fields / role |
|---|---|---|
| `AddressModel` | `address` | SMME address fields; custom address read/update queries. |
| `AnnualTurnoverModel` | `smme_turnover` | SMME ID, turnover, year. |
| `BdspAppointmentModel` | `bdsp_appointment` | BDSP/programme IDs, appointment and contract dates, description; custom joins/lookups. |
| `BdspEmpModel` | `bdsp_emp` | Company, name, surname, position, role, phone/email. |
| `BusinessDevCompanyModel` | `bdsp` | BDSP name, addresses, contact fields, description, registration/tax, BBBEE, products. |
| `ComplianceModel` | `company_compliance` | Type, registration, SMME, dates/status/verification fields; joins documents and lookup tables. |
| `CourseModel` | `course` | Institute, course name/code, duration, credits, NQF level, description, exam, target audience. |
| `DocumentModel` | `documents` | Category/category ID, name/type, base64 content; helper lookup/existence query. |
| `GenericCompanyModel` | `generic_company` | Company, address, department, contact fields. |
| `ProgrammeCourseModel` | `programme_course` | Programme/course IDs, status, budget; custom joins for display results. |
| `ProgrammeDocumentModel` | `programme_documents` | Programme/category metadata, base64 content, file size/uploader. |
| `ProgrammeModel` | `programme` | Name/description/type/company, dates/budget, sponsor fields; custom list/detail/type queries. |
| `RawServiceProviderModel` | `raw_service_providers` | Explicit primary key `ID`; name/company/location/contact/service/comment fields. |
| `ServiceProviderModel` | `service_provider` | Name/contact/qualification/specialization fields. |
| `ServiceProviderRatingModel` | `service_provider_ratings` | Explicit primary key `id`; provider, focus, rating, comment, rater; timestamps and aggregate methods. |
| `ServiceProviderRoleModel` | `service_provider_role` | Provider ID and service type ID; custom role/provider joins. |
| `SmmeAppointmentModel` | `smme_appointment` | SMME/programme IDs, appointment date, status. |
| `SmmeContactModel` | `smme_contacts` | SMME ID and contact details. |
| `SmmeEmpModel` | `smme_emp` | Company, employee name/position/role/contact details. |
| `SmmeEmpStatsModel` | `smme_employee_stats` | SMME ID, full/part-time/casual counts and updated date. |
| `SmmeModel` | `smme` | Business profile fields; custom query joins address data. |
| `TimesheetCompanyModel` | `timesheet_companies` | Company name; custom project/company queries. |
| `TimesheetDisbursementModel` | `timesheet_disbursement` | User, item, units/price/date. |
| `TimesheetModel` | `timesheet` | Date/project/company/activity/work type/duration/comment/user; lookup fields added by SQL migration. |
| `TimesheetProjectCompanyModel` | `timesheet_project_companies` | Project/company/status association; return type is array. |
| `TimesheetProjectModel` | `timesheet_project` | Project name; return type is array. |
| `TrainingEventInvitedSmmeModel` | `training_event_invitations` | Event/SMME/status/inviter/response/notes; invitation summary and SMME queries. |
| `TrainingEventModel` | `training_event` | Programme-course/status/provider/venue/date/time; event and venue joins. |
| `TrainingEventRegisterModel` | `training_event_attendance` | Event/SMME/attendee/contact/demographic/qualification data; registration queries. |
| `TrainingVenueModel` | `training_venue` | Venue name, address, telephone, email. |
| `UserModel` | `user` | User profile, role/active/password, login counters, lockout and last-login fields; BCrypt password hooks and account lockout helpers. |

### Query and relationship patterns

- CRUD is mainly performed through CodeIgniter model methods such as `findAll`, `find`, `insert`, `insertBatch`, `update`, and `delete`.
- Related display data is assembled with Query Builder joins and custom model methods rather than declared ORM relationships.
- Several raw SQL queries use bound parameters for values. `TimesheetAdmin` also builds a few SQL identifiers from fixed internal lookup definitions; callers do not directly supply those table/column names.
- `TimesheetAdmin` uses explicit database transactions when deleting projects/companies and changing lookup names across related records.
- `Timesheet::create` inserts multiple rows in a loop without an explicit transaction in that method.
- SMME create/update synchronizes associated address/contact/turnover/employee-stat rows. Referential behavior outside the SQL migrations is not fully verifiable without schema or a database.
- No production database connection or query was made for this documentation.

## 8. Database Documentation

### Evidence available

There is no full schema dump in the backend project. `backend/app/Database/Migrations/` and `Seeds/` contain only `.gitkeep`; repository-root `database/migrations/` contains SQL files. Model `$table` and `$allowedFields` definitions provide additional table/field-name evidence but not SQL data types, indexes, or constraints.

The migration `database/migrations/migrate_training_event_smme_to_invitations.sql` is zero bytes. Although `TrainingEventInvitedSmmeModel` targets `training_event_invitations`, the migration does not document its schema.

### Tables/columns established by SQL migrations

| Table | Columns/data types established by source | Keys, indexes and constraints |
|---|---|---|
| `service_provider_ratings` | `id INT`; `service_provider_id INT`; `focus_area VARCHAR(100)`; `rating TINYINT UNSIGNED`; nullable `comment TEXT`; nullable `rated_by VARCHAR(150)`; nullable timestamp `created_at`, `updated_at`. | Primary key `id`; FK `service_provider_id` → `raw_service_providers.ID` with `ON DELETE CASCADE`; check `rating BETWEEN 1 AND 5`; index on provider ID. |
| `timesheet_activity` | `id INT`; `name VARCHAR(150)`; `is_active TINYINT(1)`; nullable `created_at`, `updated_at` timestamps. | Primary key `id`; unique key on `name`. |
| `timesheet_work_type` | `id INT`; `name VARCHAR(150)`; `is_active TINYINT(1)`; nullable `created_at`, `updated_at` timestamps. | Primary key `id`; unique key on `name`. |
| `timesheet` additions | Nullable `activity_id INT` and `work_type_id INT` added by migration. Existing `general_activity` and `work_type` text columns are explicitly retained. | Indexes on both ID columns; FKs to `timesheet_activity.id` and `timesheet_work_type.id`. Existing table's other columns are not defined by the checked-in migration. |
| `timesheet_project_companies` constraints | Migration references existing `id`, `project_id`, `company_id`, `status`; their full types are not declared in the script and must match their referenced IDs. | Unique `(project_id, company_id)`; indexes on `company_id`, `status`; FKs to `timesheet_project.id`, `timesheet_companies.id`, `timesheet_company_status.id`. |

`timesheet_project_companies_constraints.sql` also contains data cleanup statements that remove duplicate/orphan association rows before adding constraints. It is a migration instruction and was not executed as part of this task.

### Relationships supported by explicit foreign-key definitions

```mermaid
erDiagram
  RAW_SERVICE_PROVIDERS ||--o{ SERVICE_PROVIDER_RATINGS : "service_provider_id -> ID; ON DELETE CASCADE"
  TIMESHEET_PROJECT ||--o{ TIMESHEET_PROJECT_COMPANIES : "project_id -> id"
  TIMESHEET_COMPANIES ||--o{ TIMESHEET_PROJECT_COMPANIES : "company_id -> id"
  TIMESHEET_COMPANY_STATUS ||--o{ TIMESHEET_PROJECT_COMPANIES : "status -> id"
  TIMESHEET_ACTIVITY ||--o{ TIMESHEET : "activity_id -> id"
  TIMESHEET_WORK_TYPE ||--o{ TIMESHEET : "work_type_id -> id"
```

The diagram only includes relationships explicitly established by the available SQL migration. Controller/model joins indicate additional logical associations (for example programme-course, SMME-address/contact, and training attendance), but without DDL they are not represented here as confirmed foreign keys.

### Not established from available database source

- Full column lists and types for most application tables.
- Primary keys, indexes, unique constraints, and foreign keys outside the migrations above.
- Views, stored procedures, or triggers. None are defined in the inspected SQL files, but there may be database objects outside the repository.
- Actual schema state, migration history, production records, server version, and whether every SQL script has been applied.

## 9. Business Logic

The following are technical behaviors visible in code; they do not establish all business policies or intended outcomes.

| Functionality | Trigger and implementation | Models/data operations | Observed outcome and limits |
|---|---|---|---|
| Account registration and approval | `API\User::register`; `UserAdmin::update/delete`. | Inserts a user; emails active admins. Admin can activate/change role; activation attempts approval email. | New signups are assigned consultant role and inactive. Admin list derives pending/active/deactivated from active/last-login fields. |
| Authentication and lockout | `API\User::login`, `UserRules::validateUser`, `UserModel`. | Reads active user; verifies password; increments failed attempts; updates last login. | Three consecutive failed attempts lock account for 15 minutes; successful login clears attempts. Exact deployment rate limits are not configured in inspected code. |
| Password reset/change | `API\User` and `jwt_helper.php`. | Reset tokens contain a password-hash fingerprint; password changes update user and issue refresh token. | Reset link is one-hour and becomes invalid after password change; forgot-password response is generic for unknown/inactive email. |
| Role-filtered navigation | `Menu::index`. | Reads user via JWT helper; filters a hard-coded menu by role permissions. | Controls displayed menu only; route/API authorization is separate. |
| Beneficiary/SMME records | `Smme` controller and associated models. | Creates/updates business record and synchronizes address, contact, turnover, and employee-stat data. | Returned business records are assembled from multiple tables. No complete DDL is present. |
| Programme and provider management | Programme, course, appointment, and service-provider controllers. | CRUD, joins, and lookup operations via feature models. | Endpoint behavior is listed in Section 5; create validation is uneven across controllers. |
| Compliance/document handling | `Compliance` and `Document`. | Compliance records may link to document rows; uploaded document content is base64 stored. | `Document::display` streams bytes as an attachment. No upload size/type allowlist was found. |
| Timesheet capture and reports | `Timesheet` controller. | Stores user-owned entries and disbursements, maps activity/work-type IDs, builds report aggregates. | Ordinary timesheet reads default to caller; non-admin cannot request another user. Company reports are admin-only. |
| Timesheet setup | `TimesheetAdmin`. | Admin manages projects, companies, associations, activities, work types; transactions protect related multi-table changes. | Existing time entries prevent deletion of referenced entities; links/lookups may be archived rather than deleted. |
| Training events/invitations/attendance | `TrainingEvent`, `TrainingEventRegister`. | Creates events, invitations, attendance; joins SMME contacts; optional SMS/email path. | Autofill refuses when register already has entries and uses confirmed/attended invitations. Notification templates contain placeholder/test text in source and should not be treated as finished communication behavior. |
| Service-provider feedback | `ServiceProviderRating`, `MoreServiceProvider`. | Stores rating records; computes provider summaries and joins them into provider responses. | SQL migration establishes rating range and provider FK. |
| External account email | `AccountMailer`. | Uses CodeIgniter email service; reads admin addresses from `user`. | Sending is best effort; failures are logged and return false. |
| External SMS | `MyMobileAPI`, called from training event communication. | Sends form-encoded request through cURL to configured service. | Credentials/settings are environment-driven. Delivery and provider behavior are not verifiable from repository source. |

## 10. Authentication and Authorisation

### JWT behavior

- `jwt_helper.php` signs access tokens with HS256 using a secret obtained through `Config\Services::getSecretKey()`. Token lifetimes come from environment settings; a refresh lifetime has a code default if unset.
- Access tokens contain user data; the password field is removed before the access token is created.
- Refresh and reset tokens have distinct `typ` claims. Refresh/reset validation also compares a keyed fingerprint of the stored password hash, invalidating those purpose tokens after a password change.
- `JWTAuth` reads the `Authorization` header and validates the token. `RoleAuth` performs the same token check and resolves the current user from the database, so role changes can take effect without waiting for token expiry.
- Route groups use `auth`, `staff`, or `admin` filters. `staff` allows authenticated roles other than `consultant`; `admin` requires role `admin`.
- The timesheet controller additionally enforces record owner/admin checks for entry and claim updates/deletes and admin checks for company reports/other-user timesheet reads.
- Registration assigns `consultant` and `active = 0`. The admin management controller approves/activates accounts and restricts sign-up deletion to pending users.

### Sessions and logout

CodeIgniter configures file-backed sessions, but API access is JWT-based. `API\User::logout()` destroys the CodeIgniter session and returns success; its source comment still contains a TODO about destroying sessions. It does not revoke already issued stateless access tokens. The Angular client clears its local storage on logout, but a copied access token remains usable until expiration unless another server-side rule rejects it.

### Access-control observations

- Admin checks in `UserAdmin`, `Timesheet`, and route filters are server-side.
- `GET /api/users` uses the general `auth` filter and then checks admin role in its controller.
- The frontend also applies route guards, but those are not a security boundary.
- `API\Token::reGenToken()` is not routed in `Routes.php`.
- The logout route is not assigned the `auth` filter in `Routes.php`.

## 11. Validation and Error Handling

- `BaseController::getRequestInput()` accepts form fields or JSON body data.
- Controllers apply CodeIgniter validation rules directly, with `UserRules::validateUser` as a custom login validator. Validation coverage differs across endpoint families.
- `BaseController::getResponse()` sets HTTP status and JSON output. For error statuses it adds a readable `message` where possible and retains original fields.
- Typical controller errors include field maps (`errors`), a message/data envelope, and auth errors (`error`). The JWT filters return raw JSON containing `error` for 401 responses.
- Missing-record handling varies: some custom model methods throw exceptions caught as 404, while some reads return `null` data without an explicit not-found response.
- Selected methods catch `Exception`; not every controller operation has a local catch. Framework exception handling is configured in `app/Config/Exceptions.php`.
- `log_message()` is used for login/auth/email errors; CodeIgniter's logger is configured in `app/Config/Logger.php`. Login attempts include the submitted email in logs.
- SQL transactions are explicitly used in timesheet setup operations; general CRUD and bulk operations are not consistently wrapped in transactions.
- API status codes used include 200, 400, 401, 403, 404, 409, and 500. Exact response shape depends on whether the response comes from `BaseController` or a filter.

## 12. Security

These are source-level observations, not the result of a penetration test. Items described as potential risks depend on deployment and should be verified before classifying as exploitable vulnerabilities.

### Positive controls visible in source

- Passwords are hashed through `password_hash(..., PASSWORD_BCRYPT)` in `UserModel` hooks and checked with `password_verify`.
- Login failures are counted and lock an account after three sequential failures for 15 minutes.
- Reset responses avoid revealing whether an email is registered; reset tokens are time-limited and fingerprint-bound to the password hash.
- Role filters query the current user from the database; controller checks enforce owner/admin restrictions for timesheet entries and claims.
- Most dynamic queries use CodeIgniter Query Builder or bound parameters. In reviewed raw SQL, values are passed as binds or identifiers derive from internal constants. No direct unbound user-value interpolation was established in those inspected paths; this is not a proof that every query is safe.
- Document download strips quote, slash, and CR/LF characters from the `Content-Disposition` filename.
- Account email markup escapes user-facing text and URLs.

### Gaps and risks to verify

| Observation | Evidence and impact | Classification |
|---|---|---|
| Logout does not revoke access JWTs | `API\User::logout()` destroys a CodeIgniter session only; access JWT validation is stateless and `UserModel` has no token revocation list. | Verified implementation limitation; exposure depends on token theft and expiry policy. |
| CORS filter is not wired into the visible route/global configuration | `cors` alias exists, but `Filters.php` does not apply it globally and `Routes.php` does not assign it to groups. Any server-level CORS behavior is unknown. | Verified source observation; deployment-dependent integration risk. |
| CORS class defaults to wildcard when no allow-list is configured | `Cors` emits `Access-Control-Allow-Origin: *` if `cors.allowedOrigins` is empty. If it is activated without an allow-list, credentialed cross-origin behavior and browser compatibility need validation. | Verified default behavior; not evidence the filter currently runs. |
| CSRF filter is not enabled on API routes in checked configuration | CSRF is aliased and configured but commented out in global filters and absent from route groups. API uses Authorization JWT, though frontend requests may set credentials. | Verified configuration; risk depends on cookie/session use and deployment. |
| Uploaded document validation is limited | `Document::create` checks uploaded file validity and required category fields, then reads the entire file into memory/base64. No size, extension, or server-verified MIME allowlist is present in the controller. | Verified missing checks; potential resource/content risk requiring deployment review. |
| Login identifiers are included in logs | Login attempts and selected errors log the submitted email. | Verified data-handling observation; log retention/access policy is unknown. |
| Some validation keys have trailing spaces | Course and training-event validators contain `training_institute_id ` / `programme_id ` keys. These may fail to validate the actual incoming field. | Verified likely validation defect; confirm with runtime tests before impact assessment. |
| Generic-company validation is commented out | A rules array exists but its call is commented, and its names refer to fields not matching `GenericCompanyModel`'s allowed fields. | Verified weak/inactive validation path. |
| Role/menu checks are not uniformly identical | `StaffAuth` excludes only consultants; menu visibility is separate UI metadata. Route filters still protect actual API routes, but new routes must be assigned deliberately. | Verified convention; authorization policy for any future roles is unknown. |
| TLS/security headers depend on deployment | `forceGlobalSecureRequests` is false; secureheaders is available but commented out of global filters. Web-server TLS and response-header configuration are not in source. | Verified config state; production exposure cannot be determined. |

The source does not provide evidence to conclude that SQL injection is present. A full security assessment would additionally require runtime configuration, effective web-server headers, dependency scanning, and tests of each input path.

## 13. Frontend Integration

### API URL and transport

- The Angular services call relative `api/...` endpoints. The frontend development proxy forwards `/api` to the local CodeIgniter server configured in `proxy.config.json`.
- In the production frontend build, `LoaderInterceptor` rewrites requests to the current origin plus `/backend/public/` and the request URL. Backend `App.php` has a local base URL, but no production host mapping is included in source.
- Most API requests are JSON; `Document::create` expects multipart form data and `Document::display` returns a file response.
- `BaseController` commonly returns `{ message, data }`; auth login/refresh adds `refresh_token`; rating listing adds `summary`; document display is binary.
- The Angular `TokenInterceptor` adds a bearer token when available, sets `withCredentials`, refreshes on 401 for most non-auth endpoints, and retries the original request.
- The frontend has a development proxy; the backend CORS filter is not visibly applied by the default route/global filter configuration. Cross-origin deployment must confirm effective CORS behavior.

### Endpoint-to-frontend mapping evidence

| Backend endpoint family | Frontend references |
|---|---|
| Login/register/forgot/reset/change/refresh | `AuthService` methods; login form sends an email field. Its shared `ILoginRequest` interface instead declares `username`, a type/contract mismatch. |
| User profile update | `AuthService.updateProfile()` sends `POST api/user/update/{id}`; `ProfileComponent` submits profile fields. |
| Menu | `MenuService.getMenu()` calls `GET api/menu`; `AdminLayoutComponent` loads the result. |
| Timesheet entries/reports/lookups | Administration `TimesheetService` calls `/api/timesheet` and lookup/report subpaths; `TimesheetAdminService` calls `/api/timesheet-admin`. |
| Disbursements | `ClaimDisbursementService` calls `/api/disbursement` routes. |
| Beneficiaries and related records | Administration services call `/api/smme`, `smmeemp`, `bdsp`, `bdspemp`, and `compliance` endpoints. |
| Programmes/courses/providers | Administration feature services reference `/api/programme`, `/api/programme/course`, `/api/course`, provider routes, appointments, and document routes. |
| Training | `TrainingEventService`, register, invitation, and venue services reference training routes. Some invitation service paths do not match the active route declarations. |
| Coaching/mentorship | Frontend coaching and mentorship services use embedded mock arrays rather than the PHP endpoints. No corresponding PHP coaching/mentorship routes were found. |

### Contract discrepancies visible in source

- `ProgrammeDocumentService` references individual GET/PUT/DELETE paths under `api/programme-documents/{id}`; the backend explicitly registers only `GET api/programme-documents/programme/{id}` and `POST api/programme-documents`.
- The active frontend invitation service uses additional reminder paths not registered in the backend. A separate unused `training-event.service.updated.ts` references plural invitation paths and PATCH; these do not match the singular-path routes in `Routes.php`.
- Some frontend appointment methods refer to `/detail/{id}` paths not declared in the backend route file.
- `PersonService` is person-named but calls `api/course` paths.
- `GenericCompany` and certain other frontend payload names should be compared with the backend model's allowed fields before assuming compatibility.

These are source-level mismatches; whether they are used in a deployed client or supplemented by web-server routes cannot be determined here.

## 14. Dependencies and Development Environment

### Composer packages

| Package | Role |
|---|---|
| `codeigniter4/framework` (`^4.0`, locked 4.4.3) | HTTP framework, routing, config, validation, models, and CLI. |
| `firebase/php-jwt` (`^6.9`, locked 6.9.0) | JWT encode/decode. |
| `fakerphp/faker` | Development/test data generation. |
| `mikey179/vfsstream` | Virtual filesystem test support. |
| `phpunit/phpunit` | Test runner. |

`composer.json` defines `"test": "phpunit"` and no dedicated Composer start script. The application requires PHP 7.4+ per the CLI entrypoint and Composer constraint.

### Environment and services

Observed configuration keys include `CI_ENVIRONMENT`, `database.default.*`, `JWT_SECRET_KEY`, `JWT_TIME_TO_LIVE`, `JWT_REFRESH_TIME_TO_LIVE`, `app.frontendURL`, `cors.allowedOrigins`, email settings, and `mymobile.*`. Values are intentionally not reproduced. The backend's `env` file is a template; no backend `.env` file was found.

The application depends on:

- PHP and Composer.
- A MySQL-compatible database for the default `MySQLi` connection.
- A writable CodeIgniter `writable/` directory for sessions, cache, logs, and runtime output.
- Email transport configuration for account emails.
- cURL and SMS-provider configuration for the training SMS path.

### Installation and running (development)

From `backend/`:

```bash
composer install
```

Create a local `.env` from the supplied `env` template and configure required database/JWT/mail settings privately. Do not commit credentials. Then start the CodeIgniter development server:

```bash
php spark serve
```

The checked-in app config uses a local backend base URL on port 8080, which is also the target configured in the frontend development proxy. The PHP CLI version and actual service availability in a deployment may differ.

Run the configured tests with:

```bash
composer test
```

The existing tests include starter samples; this command is documented but was not run for this documentation-only task. Do not use the destructive/cleanup statements in SQL migration files against a production database without a separately reviewed migration procedure.

## 15. Important Files and Prioritisation

Ranking is a navigation aid for new developers, not a quality or security score.

| Priority | File path | Purpose | Importance | Likely modification |
|---:|---|---|---|---|
| 1 | `app/Config/Routes.php` | Explicit route and filter map. | Defines the reachable API surface. | Often when adding endpoints. |
| 2 | `app/Controllers/BaseController.php` | Shared input, validation, JSON response/error normalization. | Most endpoint contracts depend on its behavior. | Sometimes for cross-cutting response changes. |
| 3 | `app/Filters/RoleAuth.php` | JWT validation and role lookup base filter. | Core server-side authorization behavior. | Rarely; cross-cutting security changes. |
| 4 | `app/Helpers/jwt_helper.php` | Access/refresh/reset token creation and validation. | Defines authentication token semantics. | Rarely; auth changes. |
| 5 | `app/Controllers/API/User.php` | Account/authentication endpoints. | Login, registration, password, refresh, and profile behavior. | For account/auth work. |
| 6 | `app/Models/UserModel.php` | User persistence, password hashing, and lockout tracking. | Core identity persistence and credential controls. | For identity/account changes. |
| 7 | `app/Config/Filters.php` | Filter aliases and global activation. | Determines which cross-cutting checks execute. | When changing filter behavior. |
| 8 | `app/Config/Database.php` | MySQLi/default and test database groups. | Database connectivity and test isolation. | Deployment/schema work. |
| 9 | `app/Controllers/Timesheet.php` | Timesheet CRUD, ownership rules, reports, lookups. | Large active feature surface with authorization and aggregation. | Often for timesheet features. |
| 10 | `app/Controllers/TimesheetAdmin.php` | Admin lookup/project/company management. | Contains transactions and integrity rules for timesheet setup. | Often for timesheet administration. |
| 11 | `app/Controllers/TrainingEvent.php` | Training event/invitation/notification behavior. | Central training workflow and external notifications. | Often for training features. |
| 12 | `app/Models/SmmeModel.php` | SMME data and related record logic. | Core business record persistence. | For beneficiary/business changes. |
| 13 | `app/Models/TrainingEventModel.php` | Training event query/read behavior. | Joins and assembled training event data. | For training changes. |
| 14 | `app/Controllers/UserAdmin.php` | Admin approval, role/status updates, pending-account decline. | Controls account lifecycle. | For user administration changes. |
| 15 | `app/Controllers/Document.php` | File upload/download implementation. | Handles user-provided files and response headers. | For document workflows. |
| 16 | `app/Config/App.php` | Base URL, locale/timezone, CSP/security defaults. | Affects routing/deployment and HTTP behavior. | Infrequently. |
| 17 | `app/Config/Services.php` | JWT key lookup service. | Environment-based signing key boundary. | Rarely; key provider changes. |
| 18 | `app/Controllers/ServiceProviderRating.php` | Feedback API and rating constraints. | Rating endpoints and aggregate response shape. | For rating changes. |
| 19 | `../database/migrations/` | SQL schema/data migrations. | Only checked-in source for several explicit FKs/indexes. | Whenever schema changes are required. |
| 20 | `composer.json` | PHP/platform/dependency constraints and scripts. | Controls install/runtime/test dependency graph. | Only for dependency or script changes. |

New developers should first read `Routes.php`, `BaseController.php`, the relevant route filter, the controller, and its model. For database changes, also inspect the corresponding migration and verify against the deployed schema separately.

## 16. Development Guidelines

### Existing conventions

- Namespace application classes under `App\Controllers`, `App\Models`, `App\Filters`, `App\Libraries`, or `App\Validation`.
- Controllers use PascalCase filenames/classes; route paths are lowercase kebab-case or lowercase resource names.
- New API controllers generally extend `BaseController`; `getRequestInput`, `validateRequest`, and `getResponse` are shared helpers.
- API routes are explicitly declared in `app/Config/Routes.php`; automatic routing is disabled.
- Feature database logic is usually in a CodeIgniter model, with `$table` and `$allowedFields`; some complex joins remain in models/controllers.
- Routes use one filter per group because `Feature::$multipleFilters` is described as disabled: `auth`, `staff`, or `admin`. Role filters include JWT validation.
- Controllers tend to return `message` and `data` keys. Error status responses go through `getResponse()` to normalize a message.
- Database names and relationship logic are not centralized in schema metadata; many related records are joined or synchronized manually.

### Recommendations inferred from those conventions

1. Add a new method to a feature controller and explicitly register its HTTP verb/path in `app/Config/Routes.php`; do not rely on auto-routing.
2. Select the least-privileged route filter (`auth`, `staff`, or `admin`) and retain any per-record ownership checks required by the feature. UI/menu visibility must not substitute for API authorization.
3. Validate request fields in controller-level validation before persistence. Avoid copying the existing incomplete validation patterns; ensure rule keys exactly match request fields.
4. Put reusable database operations in an appropriately scoped model. Use Query Builder or bound parameters for user values; do not concatenate user input into SQL or identifiers.
5. Return the established response envelope, use suitable HTTP statuses, and route errors through `BaseController::getResponse()`. Document any binary/non-JSON endpoint separately.
6. Add a new database change as a reviewed migration with explicit types, keys, constraints, safe upgrade/rollback considerations, and verification steps. The existing root SQL scripts are not wired into the backend's CodeIgniter migration directory.
7. Add route/controller tests for request validation, authorization, error responses, and persistence. Existing tests do not establish broad endpoint coverage.

Recommendations are not claims that every current controller follows these practices.

## 17. Current Implementation Status

“Implemented” below means that a source-code path exists; it does not mean every deployment, integration, or workflow was run or validated.

### Implemented code paths

- Explicit CodeIgniter routes for account/authentication, menu, timesheets, administration data, training, and providers.
- JWT issue/refresh/reset flow, BCrypt password hashing, custom login failure lockout, role filters, and selected owner checks.
- JSON request parsing/response helpers and CodeIgniter validation integration.
- Database-backed CRUD/query methods across the declared model tables.
- Timesheet aggregation, admin lookup management, and explicit migration files for the rating and timesheet lookup/association constraints.
- Account-email library and an SMS wrapper that reads provider settings from the environment.
- SQL migration for service-provider ratings and timesheet lookup/relationship constraints.

### Partial, unconfirmed, or visibly incomplete

- Full database schema and migration history are unavailable; SQL constraints only cover a subset of tables.
- Training invitation migration SQL is an empty file even though code uses `training_event_invitations`.
- Frontend/backend path and payload mismatches listed in Section 13 need client/server contract confirmation.
- Several controller methods exist without an explicit route, including token regeneration and selected show/update/delete operations.
- `ProgrammeDocument`'s un-routed methods refer to model methods not found in the model class; treat those methods as incomplete.
- `GenericCompany` has a disabled validator and mismatched field names; course/training validation keys contain trailing whitespace.
- Training notification source contains test/placeholder content. External email/SMS delivery and response handling are not verified.
- No full request/response API specification or complete schema document was found.

### Unused/starter material identified

- `API\Token::reGenToken()` has no route in `Routes.php`.
- `Config\Filters` defines `cors`, but no visible route/global assignment activates it.
- `app/Controllers` contains methods not explicitly registered as routes; they may be legacy or intended for future use.
- CodeIgniter default welcome/error views and starter test fixtures remain.
- Backend `app/Database/Migrations/` and `Seeds/` contain only placeholder files; database scripts currently live under repository-root `database/migrations/`.

No feature has been labelled incomplete solely because its business purpose is unclear.

## 18. Outstanding Questions

- What is the authoritative production schema, and which of the checked-in SQL migrations have been applied?
- Which MySQL version and PHP runtime are used in each deployed environment?
- Which frontend/backend mismatches are active defects versus legacy routes or deployment rewrites?
- Are unregistered controller methods intended to become API endpoints, or are they deprecated?
- What are the exact response schemas and validation expectations for endpoints that use `any`-like/untyped payloads or return null without a not-found status?
- Which roles exist beyond `admin` and `consultant`, and what should each role access?
- What are the complete ownership rules for programme, beneficiary, provider, compliance, training, and document records?
- Should logout revoke access tokens server-side, or is expiry-only invalidation intended?
- What are the expected production CORS origins, TLS/security headers, and web-server route mappings?
- Are uploads expected to have maximum size/type restrictions, antivirus scanning, or storage outside the database?
- Are account mail and SMS integrations enabled in production, and what delivery/error behavior is required?
- Are coaching and mentorship expected to be database-backed? Current frontend services use mock arrays and the backend has no corresponding routes.
- Which endpoints are actively used by supported frontend versions?
- Which application behavior is scheduled for future work versus retained only for compatibility?
