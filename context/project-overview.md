# DevWizard — Project Overview

## 1. Project Introduction

### Project Name

DevWizard ("Naswenda Business Consultants — Enterprise Development & Support Platform" on the login page)

### Project Vision

One place for a consultancy to run enterprise development work: the small businesses it supports, the programmes and courses they are on, the service providers who deliver the work, and the training, coaching and mentorship that happens along the way.

## 2. Glossary

- **SMME**: small, medium and micro enterprise. The businesses being supported. In the app they are called **Beneficiaries**.
- **Beneficiary**: an SMME (company) or a person that receives support. A beneficiary company has employees, compliance records and documents.
- **BDSP**: business development service provider. A company (with employees) that is appointed to deliver support. Managed under **Business Development**.
- **Service provider**: a supplier the consultancy can use, with ratings.
- **Programme**: a funded piece of work with its own courses, appointed beneficiaries, appointed BDSPs and documents.
- **Generic company**: a general company record used across the app.

## 3. Target Users

Roles are a single string in `user.role`. There is no roles table.

The roles below are today's. During the upgrade they will be replaced by a new set of roles (to be decided), defined once as constants in `backend/app/Entities/User.php` the way Timesheet does it. Existing users' roles will need mapping to the new ones.

### 1. Administrator (`admin`)

- Everything staff can do
- Users page: approves or declines sign-ups, changes roles, deactivates and reactivates accounts

### 2. Staff (any role other than `admin` or `consultant`)

- Uses all the business features: beneficiaries, programmes, business development, service providers, courses, training, coaching, mentorship

### 3. Consultant (`consultant`)

- The default role for anyone who signs up
- Has no access to business pages or data; lands on their profile page
- This role existed for timesheets, which have moved to their own app. Whether to keep it is an open decision.

## 4. Core Modules

### 4.1 Authentication & Authorization

- Email and password login; JWT access token (1 h) and refresh token (7 days), both HS256, stored in `localStorage`
- Sign-up creates an inactive `consultant`; an admin must approve it on the Users page. Admins are emailed about new sign-ups.
- 3 wrong passwords lock the account for 15 minutes
- Forgot password emails a one-time reset link
- Backend: filters `auth` (any signed-in user), `staff` (not consultant) and `admin` in `backend/app/Filters/`, applied per route group in `backend/app/Config/Routes.php`
- Frontend: `AuthGuard`, `StaffGuard` and `AdminGuard` in `src/app/core/authentication/` (UX only; the backend enforces access)
- The sidebar menu is built by the backend (`backend/app/Controllers/Menu.php`) and filtered by role

**Target: the same authentication and authorization as Timesheet, with devWizard's own roles.** Reference: `C:\Projects\Timesheet\backend\README.md` ("Authentication and authorization").

- Login returns `{ token, refreshToken, expiresIn, user }`; access token 1 h, refresh token 14 days
- Lockout: 3 wrong passwords lock the account for 15 minutes (`423`); an admin can unlock early. Login is rate-limited per IP (`429`)
- Deactivated accounts get `403`, only once the correct password is given
- Revocation: every token carries the user's `token_version`; logout, password change, password reset and deactivation bump it, signing the user out on every device
- `JWTFilter` re-reads the user on every request, so deactivation and role changes apply immediately
- Temporary passwords: admin-created users and admin resets get a generated password and must change it before using anything else (`PASSWORD_CHANGE_REQUIRED`)
- Password policy: 10–72 characters, at least one letter and one number, different from the current one
- Roles enforced per route with `role:...` (`RoleFilter`); record ownership checked in services
- Admins can't deactivate or demote themselves, and the last active admin can't be deactivated or demoted
- Audit log (`audit_logs`) of logins, failed logins, lockouts, logouts, password changes and user-management actions
- Frontend: functional guards and interceptors (auth, token refresh, error), as in Timesheet's `src/app/core/`

Open decisions, because devWizard has these today and Timesheet doesn't:

- **Self sign-up with admin approval.** Timesheet only has admin-created accounts.
- **Forgot password by email.** Timesheet has admin resets with a temporary password instead.

### 4.2 Administration

- **Generic Company**
- **Beneficiaries**: SMMEs, persons, employees, compliance, documents
- **Programme**: courses, appointed beneficiaries, appointed BDSPs, documents
- **Business Development**: BDSP companies and their employees
- **Service Provider** and **Service Provider (more)**, with ratings
- **Course**
- **Users** (admin only)

### 4.3 Business Support

- **Training**: events, venues, attendance register, invitations (sent by SMS through MyMobile; see `docs/training-invitations-migration.md`)
- **Coaching**
- **Mentorship**

### 4.4 Dashboard

- Currently shows static or sample data.

## 5. Technical Stack

Current:

- **Frontend**: Angular 14 with NgModules, Angular Material 13, SCSS, Karma + Jasmine; jsPDF and xlsx for exports
- **Backend**: CodeIgniter 4.4 (PHP 7.4+), JSON API under `/api`, controllers talk to models directly
- **Database**: MySQL; no migrations, only hand-run SQL in `database/migrations/`
- **Hosting**: Apache (cPanel). `api.wozaweb.co.za` is the dev site that `npm start` uses, safe for testing. No CI.

Target (same as SheperdFlow and Timesheet), see @context/coding-standards.md:

- Angular 21, standalone components, signals, Tailwind 4, Vitest
- CodeIgniter 4 with Controllers → Services → Repositories, CodeIgniter migrations

## 6. Out of Scope

- Timesheets, disbursements and invoices: moved to the Timesheet app. The old `timesheet*` tables are still in the devWizard database until their data is migrated.
