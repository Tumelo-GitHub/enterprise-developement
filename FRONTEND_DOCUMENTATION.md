# Frontend Technical Documentation

This document describes the Angular frontend as it exists in this repository. It is based on the checked-in source and configuration, not on assumed product requirements. Backend references are included only to explain the frontend integration boundary.

## 1. Project Overview

The frontend is the `dev-wizard` Angular single-page application. Its routes and screens cover sign-in and account workflows, a dashboard and profile, administration of programme and business entities, timesheets, and business-support activities such as training, coaching, and mentorship.

The application is responsible for:

- Rendering the browser UI and navigating between authenticated and public areas.
- Collecting and validating user input in Angular forms.
- Calling the PHP API through Angular `HttpClient`.
- Retaining client-side authentication state and attaching access tokens to API requests.
- Presenting tables, dialogs, notifications, and loading state.
- Producing exports and generated documents where feature code invokes the relevant libraries.

It does not connect directly to MySQL. The PHP/CodeIgniter backend owns API processing and persistence. A `database/migrations/` folder is present in the repository, but the Angular app has no database client.

**Technology observed:** Angular 14 (CLI 14.2.9), TypeScript 4.7, RxJS 7.5, Angular Material/CDK, SCSS, and a PHP CodeIgniter backend. The frontend is organized around Angular `NgModule`s and `RouterModule`, not the standalone bootstrap/configuration pattern.

## 2. Frontend Architecture

### Application shape

- `AppModule` is the root Angular module. It imports the browser, animation, HTTP, shared, theme, and route modules, registers HTTP interceptors and popup providers, and bootstraps `AppComponent`.
- `AppComponent` is a shell containing a single `<router-outlet>`.
- `RoutesModule` declares the main route components and imports the root router configuration.
- `AdministrationModule` and `BusinessSupportModule` contain feature-specific components and child route definitions. Both are loaded lazily from the main route configuration.
- `SharedModule` exports common Angular forms, Material modules, and reusable UI components.
- Feature services encapsulate API calls or feature-local state. Interfaces are centralized in `src/app/shared/interfaces/index.ts`.

### Startup and request flow

`src/main.ts` conditionally enables Angular production mode and calls `platformBrowserDynamic().bootstrapModule(AppModule)`. At startup, Angular instantiates the root component and resolves the route tree. `angular.json` selects the app entry point and environment-file replacement for production builds.

```mermaid
flowchart LR
  Browser[Browser] --> Main[src/main.ts]
  Main --> AppModule[AppModule]
  AppModule --> AppComponent[AppComponent / router-outlet]
  AppComponent --> Router[RoutesRoutingModule]
  Router --> Auth[Sessions and profile]
  Router --> Admin[AdministrationModule - lazy loaded]
  Router --> Support[BusinessSupportModule - lazy loaded]
  Auth --> Services[Feature and core services]
  Admin --> Services
  Support --> Services
  Services --> Http[Angular HttpClient]
  Http --> Interceptors[LoaderInterceptor and TokenInterceptor]
  Interceptors --> API[PHP CodeIgniter API]
  API --> DB[(MySQL configured by backend)]
```

Services return RxJS observables, which components subscribe to or compose. Forms and view state are generally owned by individual components; there is no app-wide Redux/NgRx store in the inspected source.

## 3. Project File Structure

The following is a focused tree of source and configuration. Generated and installed content (`node_modules/`, `dist/`, `.angular/`) is intentionally excluded.

```text
.
├── angular.json
├── package.json
├── package-lock.json
├── proxy.config.json
├── tsconfig.json
├── tsconfig.app.json
├── tsconfig.spec.json
├── karma.conf.js
├── db.json
├── database/
│   └── migrations/
├── backend/
│   ├── app/Config/Routes.php
│   ├── app/Controllers/
│   ├── app/Models/
│   └── public/
├── docs/
└── src/
    ├── main.ts
    ├── index.html
    ├── polyfills.ts
    ├── styles.scss
    ├── _app-theme.scss
    ├── environments/
    │   ├── environment.ts
    │   └── environment.prod.ts
    ├── assets/
    │   └── images/
    └── app/
        ├── app.component.ts
        ├── app.module.ts
        ├── core/
        │   ├── authentication/
        │   ├── interceptors/
        │   └── loader/
        ├── routes/
        │   ├── routes-routing.module.ts
        │   ├── routes.module.ts
        │   ├── sessions/
        │   ├── dashboard/
        │   ├── profile/
        │   ├── administration/
        │   │   ├── administration.module.ts
        │   │   ├── administration-routing.module.ts
        │   │   └── services/
        │   └── business-support/
        │       ├── business-support.module.ts
        │       ├── business-support-routing.module.ts
        │       └── services/
        ├── shared/
        │   ├── common/
        │   ├── components/
        │   ├── interfaces/
        │   ├── services/
        │   ├── styles/
        │   └── utils/
        └── theme/
            ├── admin-layout/
            └── auth-layout/
```

| Directory or file group | Purpose |
|---|---|
| `src/app/core/` | Authentication/token services, authorization guards, HTTP interceptors, and request loading state. |
| `src/app/routes/sessions/` | Login, registration, password recovery, and password reset screens. |
| `src/app/routes/administration/` | Administration pages and their domain-specific API services. |
| `src/app/routes/business-support/` | Training, coaching, and mentorship pages and services. |
| `src/app/routes/dashboard/`, `profile/` | Dashboard and signed-in user profile pages. |
| `src/app/shared/components/` | Reused address, contact, employee, event-form, and table-action UI. |
| `src/app/shared/interfaces/` | Shared frontend data contracts and response types. |
| `src/app/shared/common/`, `utils/` | Domain constants and formatting/notification/table/date helpers. |
| `src/app/shared/styles/` | SCSS shared by UI components and authentication screens. |
| `src/app/theme/` | Authenticated and unauthenticated layouts plus logout warning dialog. |
| `src/environments/` | Build-time `production` and `isProduction` flags. |
| `src/assets/` | Static images and other browser assets. |
| `backend/app/Controllers/`, `Models/`, `Config/` | PHP API route/controller/model implementation and backend configuration; not part of the Angular build. |
| `database/migrations/` | SQL migration scripts used by the backend/database workflow. |
| `db.json` | Data file referenced by the optional `json-server` npm script. |
| `proxy.config.json` | Angular development-server proxy for `/api` requests. |

Important files are described in Sections 4, 7, and 13.

## 4. Application Entry Points and Configuration

| File | Observed implementation |
|---|---|
| `src/main.ts` | Enables production mode when the environment flag is true, then bootstraps `AppModule`; logs bootstrap rejection to the browser console. |
| `src/app/app.module.ts` | Root module; imports `BrowserModule`, `HttpClientModule`, `BrowserAnimationsModule`, `SharedModule`, `ThemeModule`, and `RoutesModule`. Registers `BnNgIdleService`, the HTTP interceptor providers, default currency code `R`, and popup/toast/dialog configuration. |
| `src/app/routes/routes-routing.module.ts` | Root route tree. Uses authenticated and auth layouts, guards, child routes, lazy-loaded administration/support modules, and a wildcard redirect. See Section 7. |
| `src/app/app.component.ts` | Root component with selector `app-root`, one router outlet, and `app.component.scss`. It has no additional startup logic in `ngOnInit`. |
| `angular.json` | Angular CLI project `devWizard`; source root `src`; browser builder entry `src/main.ts`; global styles include `src/styles.scss` and the popup theme CSS. Production build replaces the environment file and hashes output; serve defaults to development. Karma is configured for tests. |
| `package.json` | Declares the Angular app, dependencies, and scripts (Section 12). |
| `tsconfig.json` | TypeScript strict mode and Angular strict template/injection checks are enabled; target/module are ES2020. |
| `tsconfig.app.json` | Extends the root TypeScript config, compiles `src/main.ts` and `src/polyfills.ts`, and includes declaration files under `src`. |
| `src/environments/environment.ts` | Sets `production: false` and `isProduction: false`. |
| `src/environments/environment.prod.ts` | Sets both flags to `true`; selected through the production file replacement in `angular.json`. |
| `proxy.config.json` | Proxies `/api` to `http://localhost:8080/` for the `npm start` development command. |

There is **no** `app.config.ts` or `app.routes.ts` in the frontend source. Their responsibilities are handled by `AppModule`, `RoutesModule`, and `routes-routing.module.ts`.

## 5. Components

The feature modules declare many list, form, dialog, and wrapper components. The table below describes the important route-level and reusable components. Route-level screens obtain route parameters from Angular Router and are not generally designed as reusable input/output components. Inputs/outputs listed for shared and nested components are the decorators visible in source.

| Component / location | Purpose and responsibilities | Inputs / outputs | Services and interactions | Reuse |
|---|---|---|---|---|
| `AppComponent` — `src/app/app.component.ts` | Root shell and router outlet. | None declared. | Angular Router renders the active layout/route. | Application-wide shell. |
| `AdminLayoutComponent` — `src/app/theme/admin-layout/` | Authenticated navigation/layout; contains the signed-in application frame and idle/logout-related UI. | No component inputs/outputs declared in the inspected class. | Uses HTTP, menu/authentication-related state, idle service, and logout warning dialog. | Authenticated shell. |
| `AuthLayoutComponent` — `src/app/theme/auth-layout/` | Layout for public authentication pages. | None declared. | Hosts its child routes. | Auth screen shell. |
| `LoginComponent` — `src/app/routes/sessions/login/` | Reactive email/password login form; displays success/failure notifications and navigates after authentication. | None declared. | `AuthService`, `ToastService`; uses `ILoginRequest`. | Page-specific. |
| `RegisterComponent` — `src/app/routes/sessions/register/` | Registration form with reactive validation and terms acceptance. | None declared. | `AuthService` and toast UI. | Page-specific. |
| `ForgotPasswordComponent`, `PasswordResetComponent` — `src/app/routes/sessions/` | Request a reset and submit a new password. | Route/page components; no reusable inputs/outputs observed. | `AuthService`; form controls and validators. | Page-specific. |
| `DashboardComponent` — `src/app/routes/dashboard/` | Dashboard route and summary UI. | None declared. | Loads its displayed data through feature services as implemented in the component. | Page-specific. |
| `ProfileComponent` — `src/app/routes/profile/` | Edit user profile and change password with reactive forms. | None declared. | `AuthService`, token/user state, and toast UI. | Page-specific. |
| Administration route components — `src/app/routes/administration/` | Feature screens for timesheets, users, programmes, beneficiaries, courses, companies, business-development providers, service providers, compliance, and disbursements. Includes list/form wrappers and dialogs declared in `AdministrationModule`. | Most are router pages. Nested SMME/BDSP/table/form components also emit events; see the specific examples below. | Administration services for the corresponding domain. | Page-specific feature components; some forms/dialogs are nested reusable pieces. |
| `TrainingComponent`, `TrainingEventListComponent`, wrappers — `src/app/routes/business-support/training/` | Training event listing, creation/edit wrappers, registration, venue management, invitations, and shortcomings screens. | Wrapper components coordinate child forms and event/list components. | `TrainingEventService`, registration/invitation services, and venue service. | Feature/page-specific, with nested forms reusable within the training feature. |
| `CoachingComponent`, `MentorshipComponent` — `src/app/routes/business-support/` | Coaching and mentorship event screens. | Their form components emit save/cancel events. | `CoachingEventService`, `MentorshipEventService`; these currently use in-memory mock data (Section 6). | Page-specific feature components. |
| `AddressFormComponent` — `src/app/shared/components/address-form/` | Reusable form section for address fields. | `@Input() group: FormGroup`. | No service required by the component contract. | Reusable. |
| `ContactPersonFormComponent` — `src/app/shared/components/contact-person-form/` | Reusable contact-person subsection in a parent form array. | Inputs: `group`, `index`; output: `remove(index)`. | Parent supplies form-group state. | Reusable. |
| `CompanyEmployeeComponent` and `CompanyEmployeeFormComponent` — `src/app/shared/components/company-employee/` | Employee listing and employee create/edit form UI. | List: `companyId`, `employeeService`; outputs `showForm`, `editForm`. Form: `employee`, `companyId`, `isEditMode`, `employeeService`; outputs `formSubmit`, `formCancel`. | The service is passed into these components rather than fixed to one employee domain. | Reusable across company/employee features. |
| `TableActionBarComponent` — `src/app/shared/components/table-action-bar/` | Shared table filtering, column selection, add action, and export action bar. | Inputs configure columns, loading state, filter labels, and add button; outputs include filter, column selection, CSV/PDF export, and dialog-open events. | Parent handles data and export implementation. | Reusable. |
| `UnifiedEventFormComponent` — `src/app/shared/components/unified-event-form/` | Shared form for coaching or mentorship events. | Inputs: `eventType`, `eventData`, `isEditMode`; outputs: `save`, `cancel`. | `CoachingEventService` or `MentorshipEventService`, selected by event type. | Reusable across coaching and mentorship screens. |
| `LogoutWarningDialogComponent` — `src/app/theme/admin-layout/logout-warning-dialog/` | Idle/logout warning dialog. | Receives dialog data through Angular Material dialog data injection. | Used by authenticated layout and idle flow. | Reusable dialog within the shell. |

Administration feature component families declared in `AdministrationModule` include `Beneficiaries*`, `Person*`, `Compliance*`, `Programme*`, `Course*`, `GenericCompany*`, `Bdsp*`, `ServiceProvider*`, `Timesheet*`, `ClaimDisbursement*`, and `UsersComponent`. Business-support declarations include training event/register/venue/invitation components and the coaching and mentorship screens. Their route associations are listed in Section 7.

## 6. Services

Services are predominantly `providedIn: 'root'`. HTTP-backed services inject Angular `HttpClient` and return typed RxJS observables. The principal response contract is `IResponseModelBase<T>`, defined as `{ message: string; data: T }`; individual methods sometimes use `any` or endpoint-specific response interfaces.

| Service and file | Purpose and principal methods | Dependencies / API area | Component consumers |
|---|---|---|---|
| `AuthService` — `src/app/core/authentication/auth.service.ts` | `login`, `register`, `forgotPassword`, `updateProfile`, `changePassword`, `resetPassword`, `refreshToken`, `getAllUsers`, `user`, `logout`; maintains `isAuthenticated` and user `BehaviorSubject`s. | `HttpClient`, `TokenService`, `Router`; `/api` authentication/user endpoints. | Login/register/reset/profile pages, authentication guard, admin shell/user workflows. |
| `TokenService` — `src/app/core/authentication/token.service.ts` | `decode`, save/remove/get access and refresh tokens, `getUser`, `check`, role helpers `role`, `isAdmin`, `isConsultant`. | `jwt-decode`, browser `localStorage`. | Auth service, guards, token interceptor. |
| `AuthGuard`, `AdminGuard`, `StaffGuard` — `src/app/core/authentication/` | Route authorization; see Section 7. | Router and token/auth services. | Root, administration, dashboard, and support route tree. |
| `LoaderService` — `src/app/core/loader/loader.service.ts` | Exposes `isLoading$` and `isLoginLoading$` `BehaviorSubject<boolean>` state. | RxJS. | Loader interceptor and shell UI. |
| `LoaderInterceptor`, `TokenInterceptor` — `src/app/core/interceptors/` | Production API URL rewrite/loading state; bearer token injection, 401 refresh, retry, and sign-out on failed refresh. | `LoaderService`, environment flags, auth/token services, Router. | Automatically applied to `HttpClient` requests. |
| `MenuService` — `src/app/shared/services/menu.service.ts` | `getMenu()`. | `HttpClient`; `GET api/menu`. | Authenticated navigation/layout. |
| `ToastService` — `src/app/shared/services/toast.service.ts` | `toastNotification`, `openConfirmBox`. | `@costlydeveloper/ngx-awesome-popup`. | Forms and pages that present notifications/confirmations. |
| `BdspAppointmentService` — `src/app/routes/administration/services/bdsp-appointment.service.ts` | `getAppointedBSDP`, `getAppointmentById`, `create`, `update`, `delete`. | `HttpClient`; `api/appoint/bdsp` paths. | Programme BDSP appointment screens. |
| `BdspEmpService` — `.../administration/services/bdsp-emp.service.ts` | `getEmpByCompany`, `create`, `update`, `delete`. | `HttpClient`; `api/bdspemp`. | BDSP employee feature screens. |
| `BdspService` — `.../administration/services/bdsp.service.ts` | `getBdsp`, `create`, `update`, `delete`. | `HttpClient`; `api/bdsp`. | Business-development/BDSP pages and forms. |
| `ClaimDisbursementService` — `.../administration/services/claim-disbursement.service.ts` | `create`, `update`, `delete`. | `HttpClient`; `api/disbursement`. | Claim/disbursement and timesheet workflows. |
| `CompanyCacheService` — `.../administration/services/company-cache.service.ts` | `setCompany`, `getCompany`, `clearCompany`, `clearAll`; in-memory five-minute cache. | `Map`; no API dependency. | Administration screens that share company details. |
| `ComplianceService` — `.../administration/services/compliance.service.ts` | `getComplienceListByCompany`, `create`, `update`, `delete`, `getStatus`, `getTypes`, `displayDoc`. | `HttpClient`; compliance and document endpoints. | Compliance pages/forms and beneficiary detail screens. |
| `CourseService` — `.../administration/services/course.service.ts` | `getCourseList`, `add`, `update`, `delete`. | `HttpClient`; `api/course`. | Course pages/forms. |
| `GenericCompanyService` — `.../administration/services/generic-company.service.ts` | `getCompanyList`, `add`, `update`, `delete`. | `HttpClient`; `api/generic-company`. | Generic-company administration. |
| `MoreServiceProviderService` — `.../administration/services/more-service-provider.service.ts` | `getList`, `getById`, `add`, `update`, `delete`; has local HTTP error normalization. | `HttpClient`; `api/other-service-provider`. | Additional service-provider list/form and rating workflows. |
| `PersonService` — `.../administration/services/person.service.ts` | `getPersonList`, `add`, `update`, `delete`. | `HttpClient`; code currently targets `api/course` despite the person-oriented service/type names. | Person/beneficiary-person screens. |
| `ProgrammeCourseService` — `.../administration/services/programme-course.service.ts` | `getProgrammeCourse`, `add`, `update`, `delete`. | `HttpClient`; `api/programme/course`. | Programme course pages/forms. |
| `ProgrammeDocumentService` — `.../administration/services/programme-document.service.ts` | `getDocumentsByProgramme`, `getDocumentById`, `uploadDocument`, `updateDocument`, `deleteDocument`, `convertFileToBase64`, `downloadDocument`, `calculateFileSize`, `validateFileSize`. | `HttpClient`, browser file APIs; `api/programme-documents`. | Programme document table and form. |
| `ProgrammeService` — `.../administration/services/programme.service.ts` | Programme CRUD/list/types plus appointed-beneficiary list/detail/create/update/delete methods. | `HttpClient`; `api/programme`, `api/programme-types`, and `api/appoint/smme`. | Programme and appointed-beneficiary feature components. |
| `ServiceProviderRatingService` — `.../administration/services/service-provider-rating.service.ts` | `getByProviderId`, `add`, `update`, `delete`; normalizes HTTP errors. | `HttpClient`; `api/service-provider-rating`. | Service-provider rating dialog/list. |
| `ServiceProviderService` — `.../administration/services/service-provider.service.ts` | `getServiceProviderList`, `getServiceProvidersByType`, `getServiceProviderById`, `add`, `update`, `delete`; local error handling. | `HttpClient`; `api/service-provider`. | Service-provider page and form. |
| `SmmeEmpService` — `.../administration/services/smme-emp.service.ts` | `getEmpByCompany`, `getEmployeeById`, `create`, `update`, `delete`. | `HttpClient`; `api/smmeemp`. | Beneficiary employee views/forms and shared employee component. |
| `SmmeService` — `.../administration/services/smme.service.ts` | `getSmme`, `getCompanyById`, `create`, `update`, `deleteCompany`, `getOptions`. | `HttpClient`; `api/smme` and option endpoints. | Beneficiary/SMME pages and forms. |
| `TimesheetService` — `.../administration/services/timesheet.service.ts` | Filtered timesheet list, company report, create/update/delete, project/company/activity/work-type lookups. | `HttpClient`; `api/timesheet` endpoints. | Timesheet entry/list, report, and invoice workflows. |
| `TimesheetAdminService` — `.../administration/services/timesheet-admin.service.ts` | Status/project/company/project-company CRUD and lookup CRUD (`getLookups`, `createLookup`, `updateLookup`, `deleteLookup`). | `HttpClient`; `api/timesheet-admin`. | Timesheet manager, dialogs, and lookup panel. |
| `UserAdminService` — `.../administration/services/user-admin.service.ts` | `getUsers`, `update`, `decline`. | `HttpClient`; `api/admin/users`. | `UsersComponent`. |
| `TrainingEventService` — `src/app/routes/business-support/services/training-event.service.ts` | `getTrainingEvents`, `getTrainingEvent`, `create`, `update`, `delete`, `getTrainingVenue`. | `HttpClient`; `api/training/event` and `api/training/venue`. | Training event list/form, invitations wrapper, registration screens. |
| `TrainingEventRegisterService` — `.../business-support/services/training-event-register.service.ts` | `getTrainingRegister`, `create`, `autoFillFromInvitations`, `update`, `delete`. | `HttpClient`; `api/training/register`. | Training registration list/form. |
| `TrainingEventInvitationService` — `.../business-support/services/training-event-invitation.service.ts` | Event invitations/detail/create/update/delete/bulk delete, status, invitation stats, reminder operations, programme beneficiaries, confirmed beneficiaries. | `HttpClient`; singular `api/training/invitation` paths. | Invitation list/form and event invitation screens. |
| `TrainingVenueService` — `.../business-support/services/training-venue.service.ts` | `getTrainingVenueList`, `add`, `update`, `delete`. | `HttpClient`; `api/training-venue`. | Training venue page/form. |
| `TrainingEventVenueService` — `.../business-support/services/training-event-venue.service.ts` | Declares an injectable service with an empty constructor and no service methods. | None. | No use was established from the inspected source. |
| `CoachingEventService` — `.../business-support/services/coaching-event.service.ts` | In-memory event CRUD, coach/programme/SMME lookups, and status options. | RxJS `of`/`delay` and embedded mock arrays; the `apiUrl` field is not used for HTTP requests. | Coaching page and unified event form. |
| `MentorshipEventService` — `.../business-support/services/mentorship-event.service.ts` | In-memory event CRUD/filtering and programme/mentor/beneficiary lookups. | RxJS `of`/`delay` and embedded mock arrays; injected `HttpClient` is not used by these methods. | Mentorship page/form and unified event form. |
| `CoachingEventService` and `MentorshipEventService` error/data behavior | These services simulate observables but do not persist data to the PHP backend; their state is held in service instance arrays. | This is an observed implementation detail, not a claim about intended product behavior. | — |
| `TrainingEventService` duplicate — `.../business-support/services/training-event.service.updated.ts` | Defines a second class of the same name, adds invitation methods, and refers to a different plural invitation URL set. | `HttpClient`; file is present but no consumer import was found; do not treat it as the active service without confirming. | No consumer import observed. |

Services’ consumers are grouped above by feature family; component source imports the corresponding service from its feature directory. Most CRUD services do not share a generic base class. Most API methods propagate `HttpClient` errors directly; `AuthService`, `ServiceProviderService`, `MoreServiceProviderService`, and `ServiceProviderRatingService` contain explicit error handling.

## 7. Routing and Navigation

The router is configured with `RouterModule.forRoot` in `routes-routing.module.ts`. Administration and business-support feature modules use `RouterModule.forChild` and are lazy-loaded. Other routes use eagerly declared page components.

### Root paths

| Path | Component / module | Access and behavior |
|---|---|---|
| `/` | `AdminLayoutComponent` with child routes | `AuthGuard` on parent and child. Empty child redirects to `dashboard`. |
| `/dashboard` | `DashboardComponent` | Also has `StaffGuard`; consultant role is redirected to `/administration/timesheet`. |
| `/user/profile` | `ProfileComponent` | Authenticated route. |
| `/administration/**` | Lazy `AdministrationModule` | Authenticated parent; feature child guard restricts most administration routes to staff. |
| `/support/**` | Lazy `BusinessSupportModule` | Authenticated parent and `StaffGuard`. |
| `/auth` | `AuthLayoutComponent` | Public layout. |
| `/auth/login` | `LoginComponent` | Public. |
| `/auth/register` | `RegisterComponent` | Public. |
| `/auth/forgot-password` | `ForgotPasswordComponent` | Public. |
| `/auth/password-reset` | `PasswordResetComponent` | Public. |
| `/**` | Redirect to `dashboard` | Wildcard fallback. |

### Administration child paths

Paths below are relative to `/administration`.

| Path | Page/component |
|---|---|
| `timesheet` | `TimesheetComponent` |
| `timesheet-manager` | `TimesheetManagerComponent`; `AdminGuard` |
| `users` | `UsersComponent`; `AdminGuard` |
| `course` | `CourseComponent` |
| `beneficiaries` | `BeneficiariesComponent` with nested list at empty child path |
| `beneficiaries/persons` | `BeneficiariesPersonsComponent` |
| `beneficiaries/new` | `BeneficiariesDetailComponent` |
| `beneficiaries/:companyId/employees/new` | `BeneficiariesEmployeeFormComponent` |
| `beneficiaries/:companyId/employees/:employeeId` | `BeneficiariesEmployeeFormComponent` |
| `beneficiaries/:companyId/employees` | `BeneficiariesEmployeesComponent` |
| `beneficiaries/:companyId/compliance/new` | `BeneficiariesComplianceFormComponent` |
| `beneficiaries/:companyId/compliance/:complianceId` | `BeneficiariesComplianceFormComponent` |
| `beneficiaries/:companyId/compliance` | `BeneficiariesComplianceComponent` |
| `beneficiaries/:id` | `BeneficiariesDetailComponent` |
| `programme` | `ProgrammeComponent` with nested list at empty child path |
| `programme/new`, `programme/:id` | `ProgrammeFormWrapperComponent` |
| `programme/:programmeId/courses` | `ProgrammeCoursesComponent` |
| `programme/:programmeId/courses/new`, `programme/:programmeId/courses/:courseId` | `ProgrammeCourseFormWrapperComponent` |
| `programme/:programmeId/beneficiaries` | `ProgrammeBeneficiariesComponent` |
| `programme/:programmeId/beneficiaries/new`, `programme/:programmeId/beneficiaries/:beneficiaryId` | `ProgrammeBeneficiaryFormWrapperComponent` |
| `programme/:programmeId/bdsp` | `ProgrammeBdspComponent` |
| `programme/:programmeId/bdsp/new`, `programme/:programmeId/bdsp/:bdspId` | `ProgrammeBdspFormWrapperComponent` |
| `programme/:programmeId/documents` | `ProgrammeDocumentsComponent` |
| `generic-company` | `GenericCompanyComponent` |
| `business-development` | `BusinessDevelopmemtComponent` |
| `service-provider` | `ServiceProviderComponent` |
| `service-provider-more` | `ServiceProviderMoreComponent` |

The administration module applies `StaffGuard` to the remaining administration child routes. The timesheet, timesheet-manager, and users routes are defined outside that guarded child group; timesheet manager and users have their own `AdminGuard`.

### Business-support child paths

Paths below are relative to `/support`.

| Path | Page/component |
|---|---|
| `training` | `TrainingComponent` with `TrainingEventListComponent` at empty child path |
| `training/new` | `TrainingEventFormWrapperComponent` |
| `training/register` | `TrainingRegisterWrapperComponent` |
| `training/:eventId/edit` | `TrainingEventFormWrapperComponent` |
| `training/:eventId/invitations` | `TrainingEventInvitationsWrapperComponent` |
| `training/venue` | `TrainingVenueComponent` |
| `coaching` | `CoachingComponent` |
| `mentorship` | `MentorshipComponent` |

### Guards and lazy loading

- `AuthGuard` checks the access token; if it is expired but a refresh token exists, it attempts renewal before deciding access. With no usable refresh path, it returns a URL tree to `/auth/login`.
- `AdminGuard` permits the admin role and otherwise redirects to `/dashboard`. Its comments explicitly describe this as a user-experience check; backend authorization remains necessary.
- `StaffGuard` redirects consultants to `/administration/timesheet`. Its comments likewise describe UI gating, not a security boundary.
- `AdministrationModule` and `BusinessSupportModule` are lazy-loaded using dynamic `import()` functions in the root routing configuration.

## 8. Models and Interfaces

The shared exported interfaces and types are in `src/app/shared/interfaces/index.ts`. They are compile-time shapes; they do not themselves validate backend JSON at runtime.

| Type | Represents |
|---|---|
| `IResponseModelBase<T>` | Common `{ message, data }` API response envelope. |
| `ILoginRequest`, `IRegisterRequest` | Login and registration payload shapes. The login interface declares `username`, while the login form and PHP login validator use `email`; see Section 15. |
| `IUser`, `IAdminUser` | Signed-in user and admin user-list/update records. `IAdminUser` includes account status and optional email-sent result. |
| `IClient` | Client/company-like record with contact and date fields. |
| `ICompliance`, `IComplianceStatus`, `IComplianceType` | Company compliance record, status, and type. |
| `IMenu`, `MenuTag`, `MenuPermissions`, `MenuChildrenItem` | Navigation tree items, tags, and permission-display metadata. |
| `IEmployee`, `ISmme`, `IContact`, `ITurnover` | Company employee, SMME/business, contact, and annual turnover shapes. `ISmme` nests address/contact/turnover data. |
| `IProgramme`, `IBDSP`, `IServiceProvider`, `IMoreServiceProvider`, `IServiceProviderRating` | Programme and provider records, including ratings and provider contact/specialization fields. |
| `ITimesheet`, `ICompanyReportFilters`, `ICompanyReportRow` | Time entry, report filters, and aggregated report rows. |
| `ITimesheetLookup`, `ITimesheetProject`, `ITimesheetCompany`, `ITimesheetProjectCompany`, `ITimesheetCompanyStatus` | Timesheet administration lookups, projects, companies, associations, and statuses. |
| `ICourse`, `IPerson` | Course and individual/person record shapes. |
| `ITrainingVenue` | Training venue and contact details. |
| `IMentorshipEvent`, `ICoachingEvent`, `ICoach` | Mentorship/coaching event and coach data. |
| `IBaseEvent`, `IUnifiedEvent`, `IEventFormConfig` | Shared event fields, event union augmented with an event-type discriminator, and configuration used by the unified event form. |
| `Token` (private interface in `token.service.ts`) | Expected decoded JWT structure, including expiry and embedded data. |

Some services and components use `any` for payloads or responses, so the declared interface inventory is not a complete runtime schema for every endpoint.

## 9. Backend Integration

### Transport and configuration

Feature services call relative `api/...` URLs with Angular `HttpClient`. During `npm start`, `proxy.config.json` forwards `/api` to the configured local PHP server address. The `LoaderInterceptor` rewrites requests in production to the browser origin plus `/backend/public/` and the original request URL. Therefore the production API path is derived from the deployed frontend origin; no API host is declared in the Angular environment files.

The PHP backend is CodeIgniter 4. Routes are declared in `backend/app/Config/Routes.php` and dispatch to controllers in `backend/app/Controllers/`; models and backend database configuration are under `backend/app/Models/` and `backend/app/Config/`. The backend database configuration selects the `MySQLi` driver by default, while the test connection is SQLite in-memory. Frontend code communicates only with the HTTP API, not the database.

### API areas referenced by frontend services

The frontend source references these API path families (IDs/filters are omitted here):

| Area | Referenced path families |
|---|---|
| Authentication/account | `api/login`, `register`, `logout`, `refresh-token`, `forgot-password`, `reset-password`, `user/update`, `change-password`, `users`, `admin/users`. |
| Menu | `api/menu`. |
| Beneficiaries/business data | `api/smme`, `smmeemp`, `bdsp`, `bdspemp`, `generic-company`, `compliance`, `document`, and option endpoints such as `business-industry`. |
| Programme and training administration | `api/programme`, `programme-types`, `programme/course`, `programme-documents`, `course`, `appoint/smme`, `appoint/bdsp`. |
| Service providers | `api/service-provider`, `other-service-provider`, `service-provider-more`, `service-provider-rating`. |
| Timesheets | `api/timesheet`, `disbursement`, `timesheet-admin`. |
| Training operations | `api/training/event`, `training/venue`, `training/register`, `training/invitation`, and invitation/reminder subpaths. |
| Coaching/mentorship | The coaching service contains an unused `api/coaching-events` string, but its methods use local mock state. Mentorship methods also use local mock state; neither is evidence of a working API integration. |

The PHP route file declares public authentication routes, authenticated `/api` routes, staff-filtered business routes, and separate admin-filtered `/api/timesheet-admin` and `/api/admin` groups. It uses CodeIgniter REST resource routes for some entities. Consult `backend/app/Config/Routes.php` for the route-by-route backend list; frontend service method names do not always match the PHP route names exactly.

### Request/response shape and errors

- The common frontend response type is `{ message: string, data: T }`; authentication calls additionally expect an optional top-level `refresh_token`.
- Authentication requests send the form payload; account registration and profile types are declared in the shared interfaces. Individual CRUD services pass object payloads to `post` methods; query filters are represented as `HttpParams` or query-string fields in timesheet calls.
- The PHP API uses the common `message`/`data` response convention in normal responses, while validation or authentication failures can return error fields and non-success HTTP statuses. The login service surfaces a backend `error` field when present; not all feature services normalize error payloads.
- `AuthService` logs authentication errors and emits an `Error`; `TokenInterceptor` handles HTTP 401 by attempting refresh, retrying the original request on success, and clearing local auth state/navigating to login on failure. Auth endpoints are excluded from refresh attempts. `LoaderInterceptor` toggles loading subjects and skips asset requests.
- A blanket API error-normalizing interceptor is not present in the inspected interceptor providers.

### Authentication

`TokenService` stores access and refresh token values in browser `localStorage`; the documentation intentionally does not include token values. The `TokenInterceptor` attaches `Authorization: Bearer ...` and sets `withCredentials` when it adds an access token. On 401 responses outside the listed login/register/refresh/reset flows, it coordinates a refresh request and retries waiting requests. UI guards use decoded role/expiry data; backend filters/controllers are the authoritative enforcement boundary.

## 10. State and Data Management

- **Authentication state:** `AuthService` exposes a `BehaviorSubject<boolean>` and a private user subject. It initializes from `TokenService` when constructed and updates state after login, refresh, and logout.
- **Token state:** access and refresh tokens are stored in browser `localStorage`; user details and role are extracted from decoded token data.
- **Loading state:** `LoaderService` exposes two `BehaviorSubject<boolean>` instances. The loader interceptor toggles them around API calls; login/register use the login-specific subject.
- **Feature state:** CRUD lists and forms are generally component-owned and populated through service observables. `CompanyCacheService` holds company values in a process-local `Map` with a five-minute expiry. Coaching and mentorship services hold their sample data in in-memory arrays.
- **Reactive programming:** RxJS `Observable`, `BehaviorSubject`, and operators such as `tap`, `map`, `catchError`, `switchMap`, and `finalize` are used. No signal-based state or centralized store was found.
- **Forms:** `SharedModule` imports both `ReactiveFormsModule` and `FormsModule`. Authentication/profile and many feature forms use `FormBuilder`/`FormGroup` and Angular validators; forms emit submit/cancel events where nested. Validation specifics are local to each component, not centralized.

## 11. Styling and UI

- Global styling and Angular Material theme configuration are in `src/styles.scss`; it defines Material light/dark themes, global page/table/form utilities, and popup styling.
- `src/_app-theme.scss` supplies theme mixins and is imported by the global stylesheet.
- Reusable auth and shared component style partials are `src/app/shared/styles/_auth-shared.scss` and `_shared-components.scss`.
- Components commonly have colocated `.scss` files; `angular.json` configures SCSS as the component stylesheet language.
- Angular Material/CDK provide controls, tables, dialogs, menus, date pickers, layout utilities, and other UI primitives. `@costlydeveloper/ngx-awesome-popup` supplies toast/confirmation dialogs. No separate component library beyond the declared Angular Material and popup dependencies was found.
- Global styles include Roboto font defaults, layout/table helpers, theme variables, and styles for dialogs and table action elements.

## 12. Dependencies and Development Environment

### Important dependencies

| Dependency | Use visible in the frontend |
|---|---|
| `@angular/core`, `common`, `forms`, `router`, `platform-browser` | Angular framework, HTTP, forms, routing, and browser runtime. |
| `@angular/material`, `@angular/cdk`, `@angular/animations` | Material components, CDK layout/overlay utilities, and animations. |
| `rxjs`, `zone.js`, `tslib` | Async streams, Angular change detection support, and TypeScript helpers. |
| `@costlydeveloper/ngx-awesome-popup` | Toast, confirmation, and dialog notifications. |
| `bn-ng-idle` | Idle monitoring used in the authenticated shell. |
| `jwt-decode` | Decoding client-side JWT claims for session/UI decisions. |
| `moment`, `@angular/material-moment-adapter` | Date utilities/Material date adapter. |
| `chart.js` | Charting dependency. |
| `jspdf`, `jspdf-autotable` | PDF generation and table output. |
| `xlsx` | Spreadsheet import/export support. |
| `json-server` | Optional local JSON server script. |
| Angular CLI/build, TypeScript, Karma, Jasmine | Build and unit-test toolchain. |

Package declarations specify Angular framework packages at `^14.2.0`, Angular CLI/build `~14.2.9`, TypeScript `~4.7.2`, and RxJS `~7.5.0`. Angular Material/CDK and the Material Moment adapter are separately versioned in `package.json`; their declared versions should be treated as package declarations, not as a verified compatibility assessment.

### npm scripts

| Command | Behavior |
|---|---|
| `npm start` | `ng serve --proxy-config proxy.config.json`. |
| `npm run build` | `ng build` using the production default build configuration. |
| `npm run watch` | Development build in watch mode. |
| `npm test` | Runs Angular CLI/Karma tests. |
| `npm run server` | Runs `json-server --watch db.json --port 5000`; source inspection did not establish that the Angular API services consume this server. |
| `npm run ng -- <args>` | Invokes Angular CLI through the package script. |

### Setup and run

```bash
npm install
npm start
```

The development server is provided by Angular CLI (the repository README documents the default browser URL as `http://localhost:4200/`). The API proxy target is configured in `proxy.config.json`; the backend must be reachable at that configured target for PHP API calls to succeed. Use `npm run build` for a production build and `npm test` for unit tests.

The only Angular environment values observed are `production` and `isProduction`. Development and production API paths are otherwise handled by the proxy and `LoaderInterceptor`. Backend host/database configuration is separate from the Angular environment.

## 13. Important Files and Prioritisation

The ranking reflects impact on frontend architecture and feature work, not a security or quality score.

| Priority | File path | Purpose | Why it matters | Likely to change for new features? |
|---:|---|---|---|---|
| 1 | `src/app/routes/routes-routing.module.ts` | Root URL tree, layouts, guards, lazy feature loading. | Defines how users reach the major application areas. | Often, for new top-level features. |
| 2 | `src/app/app.module.ts` | Root module and global providers/imports. | Controls app bootstrap dependencies, interceptors, and global currency/UI setup. | Sometimes. |
| 3 | `src/app/shared/interfaces/index.ts` | Shared API and domain types. | Connects component/service data shapes across feature areas. | Often, when introducing new API data. |
| 4 | `src/app/core/authentication/auth.service.ts` | Login, account, profile, and refresh API operations. | Central authentication behavior and state. | For auth/account changes. |
| 5 | `src/app/core/interceptors/token.interceptor.ts` | Bearer token and refresh handling. | Affects every authenticated API request. | Rarely; only for cross-cutting auth changes. |
| 6 | `src/app/core/interceptors/loader.interceptor.ts` | Production API URL rewrite and request loading state. | Affects every HTTP call and production deployment path. | Rarely; deployment/API conventions may require changes. |
| 7 | `src/app/shared/shared.module.ts` | Shared Angular/Material imports and reusable component exports. | Determines which common UI tools are available to features. | Sometimes, for shared UI capabilities. |
| 8 | `src/app/routes/administration/administration-routing.module.ts` | Administration URL and guard definitions. | Required when adding administration screens or navigation paths. | Often for administration features. |
| 9 | `src/app/routes/business-support/business-support-routing.module.ts` | Business-support URL definitions. | Required when adding training/coaching/mentorship routes. | Often for support features. |
| 10 | `src/app/routes/administration/services/` | Administration API/data services. | Domain HTTP contract implementations belong here by current convention. | Often for API-backed administration features. |
| 11 | `src/app/routes/business-support/services/` | Business-support data services. | Contains API-backed and mock-backed feature services. | Often for support-feature changes. |
| 12 | `src/app/theme/admin-layout/` | Authenticated navigation and shell. | Cross-feature layout and navigation behavior lives here. | Sometimes. |
| 13 | `src/styles.scss` | Global Material themes and global styles. | Controls cross-application visual tokens and layout helpers. | Sometimes, for global design changes. |
| 14 | `angular.json` | Build, serve, assets, global styles, environments, and tests. | Affects compilation, output, and deployment build configuration. | Infrequently for feature work. |
| 15 | `package.json` | Dependencies and npm scripts. | Changes affect install, build, and runtime capabilities. | Only when a new dependency/script is needed. |

## 14. Development Guidelines

### Observed conventions

- Feature components live under `src/app/routes/<feature>/`; administration and business-support have their own `NgModule`, routing module, and `services/` folder.
- Shared UI components live under `src/app/shared/components/`; common interfaces are exported from `src/app/shared/interfaces/index.ts`.
- Component selectors use the `app-` prefix, consistent with the Angular CLI prefix in `angular.json`. Components commonly have colocated `.html` and `.scss` files.
- Service class names use PascalCase with `Service` suffix; service filenames use kebab-case. Route/feature names and route paths are generally lowercase kebab-case.
- API calls use Angular `HttpClient`, relative `api/...` paths, and typed `IResponseModelBase<T>` return types where provided.
- Root and feature routes are declared in routing modules. Administration and business-support feature modules use lazy loading.
- Nested forms communicate through `@Input()` and `@Output()` event emitters; shared form sections often receive a parent `FormGroup`.
- Forms use Angular reactive forms and Angular validators. `SharedModule` also exports `FormsModule` for any template-driven usages.

### Recommendations based on those conventions

- Put a new administration screen/component under `src/app/routes/administration/<domain>/`, add it to `AdministrationModule`, and add its route to `administration-routing.module.ts`. For business support, use the matching `business-support/` module and routing file.
- Put a backend-backed feature service beside its feature under `services/`, inject `HttpClient`, return an observable, and type request/response data using a shared interface rather than introducing `any` where practical.
- Extend the relevant feature routing module rather than placing all routes in the root. Preserve the existing guards and use lazy loading for a substantial new feature module when it follows the current feature-module pattern.
- Add shared data shapes to `src/app/shared/interfaces/index.ts` unless a type is genuinely feature-private. Keep request and response types aligned with the PHP route/controller contract.
- Promote UI into `src/app/shared/components/` only when it is reusable across multiple feature contexts; keep page-specific orchestration in the route component.
- Confirm backend route availability and payload semantics before adding a frontend endpoint. Some current service paths do not have a corresponding route in the inspected PHP route file (see Section 15).

Recommendations above are not additional existing project rules; they are proposed guidance inferred from the current structure.

## 15. Outstanding Questions and Unknowns

- **Coaching/mentorship persistence:** both event services currently operate on embedded in-memory mock arrays. The source does not establish a production backend contract or persistence mechanism for these screens.
- **Login payload contract:** `ILoginRequest` declares `{ username, password }`, while the login form constructs an `email` field and the PHP login controller validates `email`. `login.component.ts` casts the form value to the interface, so the type declaration does not resolve the contract discrepancy.
- **Programme document route alignment:** the frontend service references individual document GET/PUT/DELETE paths under `api/programme-documents`; the inspected PHP route file declares the programme-scoped GET and collection POST routes only. Whether other routes are registered elsewhere or whether those frontend calls are stale cannot be determined from the route file alone.
- **Invitation route alignment:** the active singular-path invitation service includes reminder URLs not present in the inspected PHP route list. The separate `training-event.service.updated.ts` refers to plural invitation paths and PATCH routes; no consumer import for this duplicate was found. Runtime behavior for these paths needs backend/deployment confirmation.
- **Appointment detail routes:** `BdspAppointmentService` and `ProgrammeService` contain `.../detail/...` lookups; the inspected PHP routes show collection and ID-pattern routes but not explicit `/detail/` routes.
- **Person service endpoint:** `PersonService` is person-named and returns `IPerson`, but its HTTP paths target `api/course`; whether this is intentional or a stale mapping is not evident from the frontend alone.
- **API response contracts:** `IResponseModelBase<T>` is the common declared shape, but several operations use `any` and the exact response schema for every controller action cannot be inferred solely from the frontend types.
- **Deployment configuration:** the source shows a development proxy and a production path rewrite but not the production web-server routing, base URL, CORS policy, or how PHP is deployed relative to Angular assets.
- **Backend secrets/runtime values:** no credentials, passwords, or token values are included here. Database values and runtime environment overrides are deployment concerns and are not derivable from frontend source.
- **Business requirements and roles:** route names and role checks reveal implementation boundaries, but the source does not fully define business rules, user-role policy, or intended behavior for every feature.
- **Use of root `db.json`:** `json-server` is available as a script, but there is no evidence in the inspected Angular services that it is the active source for application data.
