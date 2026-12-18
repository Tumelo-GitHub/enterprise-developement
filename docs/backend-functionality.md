# Backend Functionality Documentation

**Goal:** know exactly what this system does, and what still lives only in WordPress.

**Status key:** ✅ Confirmed in code · 🟡 Assumed, needs checking · ❌ Not migrated · ❓ Unknown

---

## 1. Overview

- **Project:** migration of an old WordPress system to a custom PHP backend
- **Path:** `~/enterprise-developement/backend`
- **Framework:** CodeIgniter 4 (v4.7.7) ✅
- **PHP version:** `^7.4 || ^8.0` allowed ✅; PHP 8.5 locally; version on the server ❓
- Angular Core: v17 ✅
- Angular CDK: v17 ✅
- Angular Material: v16 ✅
- **Auth:** JWT access and refresh tokens ✅
- **Tests:** PHPUnit is set up (`composer test`); what they cover ❓
- **Database:** shared by everyone, on cPanel 
- **Purpose of the system :** 🟡 manages an enterprise development operation: SMMEs, business development service providers (BDSPs), programmes, training, compliance and staff timesheets

## 2. Folder map

Roles below are the CodeIgniter 4 conventions, not yet checked against this code.

| Item | Usual role | Notes on this project |
|---|---|---|
| `app/` | Application code: routes, controllers, models, config | |
| `public/` | Web root (`index.php`, public assets) | |
| `tests/` | PHPUnit tests | |
| `writable/` | Logs, cache, sessions, uploads | |
| `vendor/` | Composer dependencies (don't document) | |
| `builds` | Script for switching framework release builds | |
| `env` | Template for the `.env` config file | |
| `spark` | Command-line tool | |
| `composer.json` / `composer.lock` | Dependencies | |
| `preload.php` | PHP preloading setup | |
| `phpunit.xml.dist` | Test configuration | |

## 3. Features

### Feature: Accounts and login ✅ (from `API/User.php`)

- **Register:** 
    - anyone can
    -  always role `consultant`
    - inactive until an admin approves
    - admins are emailed (best effort)

- **Login:** 
    - returns access and refresh tokens, records `last_login`
    -  account locks after repeated wrong passwords

- **Forgot / reset password:** 
    - emailed link
    - single use
    -  expires in 1 hour
    -  same reply for unknown emails

- **Change password:**
    -  needs the current password
    - revokes old refresh tokens

- **Update profile:**
    - own profile or any if admin
    -  name, phone, job title, department, bio only

- **List users:** 
    - admin only (checked in the controller, not by the route filter)

- **Logout:** 
    - destroys the PHP session only
    -  it does not revoke tokens (there is a TODO)
    
- **Database:** `user` table

### Access levels (from `app/Filters`)

| Filter | Who gets in |
|---|---|
| none | Anyone |
| `auth` | Any valid token; further checks are up to the controller |
| `staff` | Valid token and role is not `consultant` (role read from the database) |
| `admin` | Valid token and role is `admin` (role read from the database) |

### Template

### Feature: _name_

- **What it does:**
- **Who uses it:**
- **Endpoints:**
- **Controller / model:**
- **Database tables:**
- **External services:**
- **Auth / permissions:**
- **Status:**
- **Notes / bugs:**

## 4. Endpoints

From `php spark routes`. A route existing doesn't prove it works or is used. Access is the filter name; what each filter actually allows is still to be checked.

| Module | Access | Base path | Endpoints |
|---|---|---|---|
| Accounts | public | `api` | ANY register, login, logout · POST refresh-token, forgot-password, reset-password |
| Users | auth | `api` | GET users, menu · POST user/update/{id}, change-password |
| User administration | admin | `api/admin/users` | GET / · POST /{id} · DELETE /{id} |
| Timesheets | auth | `api/timesheet` | GET /, /company-report, /companies, /companies/{projectId}, /projects, /activities, /work-types · POST /, /{id} · DELETE /{id} |
| Disbursements | auth | `api/disbursement` | POST /, /{id} · DELETE /{id} |
| Timesheet administration | admin | `api/timesheet-admin` | GET /statuses · projects, companies, activities, work-types: GET, POST, POST /{id}, DELETE /{id} · GET, POST projects/{id}/companies · POST, DELETE project-companies/{id} |
| Generic companies | staff | `api/generic-company` | GET / · POST /, /{id} · DELETE /{id} |
| SMMEs | staff | `api/smme` | GET /, /{id} · POST /, /{id} · DELETE /{id} |
| SMME employees | staff | `api/smmeemp` | GET /{id}, /employee/{id} · POST /, /{id} · DELETE /{id} |
| BDSPs | staff | `api/bdsp` | GET /, /{id} · POST /, /{id} · DELETE /{id} |
| BDSP employees | staff | `api/bdspemp` | GET /{id} · POST /, /{id} · DELETE /{id} |
| Compliance | staff | `api/compliance` | GET /status, /types, /{id} · POST /, /{id} · DELETE /{id} |
| Documents | staff | `api` | GET document/{id}, programme-documents/programme/{id} · POST document, programme-documents |
| Programmes | staff | `api` | GET programme, programme/{id}, programme-types · POST programme, programme/{id} · DELETE programme/{id} |
| Courses | staff | `api` | GET course, programme/course/{id} · POST course, course/{id}, programme/course, programme/course/{id} · DELETE course/{id}, programme/course/{id} |
| SMME appointments | staff | `api/appoint/smme` | GET /{id} (also a non-numeric show route) · POST /, /{id} · DELETE /{id} |
| BDSP appointments | staff | `api/appoint/bdsp` | GET /{id} · POST /, /{id} · DELETE /{id} |
| Service providers | staff | `api/service-provider` | GET /, /role/{id} · POST /, /{id} · DELETE /{id} |
| Other service providers | staff | `api/other-service-provider (alias: api/service-provider-more)` | GET /, /{id} · POST /, /{id} · DELETE /{id} |
| Service provider ratings | staff | `api/service-provider-rating` | GET /{id} · POST /, /{id} · DELETE /{id} |
| Training events | staff | `api/training` | GET event, event/{id}, venue, smme/{id} · POST event, event/{id}, register/autofill/{id} · DELETE event/{id} |
| Training venues | staff | `api/training-venue` | GET / · POST /, /{id} · DELETE /{id} |
| Training register | staff | `api/training/register` | GET / · POST /, /{id} · DELETE /{id} |
| Training invitations | staff | `api/training` | GET event/{id}/invitations, event/{id}/invitation-stats, invitation/{id} · POST invitation, invitation/{id}, invitation/{id}/status, invitation/remove · DELETE invitation/{id} |
| Lookup lists | staff | `api` | GET business-industry, banking, smme-programs |

### To check in the code

- [x] `register` cannot set role or status
- [x] `user/update/{id}` only allows yourself or an admin, and cannot change role
- [x] `users` is admin only
- [ ] `staff` lets in any role except `consultant`, including an empty one
- [ ] Do deactivated users keep access until their token expires? (check `jwt_helper`)
- [ ] `Cors` filter is defined but not applied in `Filters.php` or on any route: is CORS handled elsewhere?
- [ ] `timesheet/company-report` is only `auth`: can consultants see it?
- [ ] Timesheet and disbursement update/delete: is ownership checked?
- [ ] No rate limit visible on `register` or `forgot-password`
- [ ] `register` reveals whether an email already has an account
- [ ] `login`, `register` and `logout` accept any HTTP method
- [ ] Is the server running with `CI_ENVIRONMENT = production`?
- [ ] `api/appoint/smme/{number}` always hits `index`, so `show` only gets non-numeric values
- [ ] Are both "other service provider" paths and both venue paths used?

## 5. Data

| Table | Purpose | Model | Used by |
|---|---|---|---|
| | | | |

## 6. Background jobs, commands, emails, integrations

| Name | Type | Trigger | What it does |
|---|---|---|---|
| | | | |

## 7. WordPress vs new backend

| Functionality | In WordPress | In new backend | Notes |
|---|---|---|---|
| | | | |

## 8. Open questions

- [ ] Where does the deployed code run?
- [ ] What is Azure DevOps used for?
- [ ] How do we run everything locally?
- [ ] Do we have access to the old WordPress admin and code?
- [ ] Which functionality is still only on WordPress?
