# Current Feature

<!-- Describe the feature or fix being worked on. Replace this section when starting a new one,
     and move a one-line summary to History when it's done. -->

**Now: Phase 0, preparation for the interns and the modernisation.**

## Status

Not started.

## Roadmap

### Phase 0: Preparation (owner)

- [ ] Baseline CodeIgniter migration from the existing schema (there is no DDL in the repo today), so anyone can also build a local database
- [ ] Branch protection on `main`: changes only through reviewed pull requests
- [ ] GitHub Actions: `npm ci` + `ng build` on every pull request
- [ ] GitHub Project board with columns for each phase below
- [ ] Decide what happens to the `consultant` role now that timesheets have moved

### Phase 1: Interns get familiar (weeks 1–2)

- [ ] Both interns run the app locally
- [ ] `docs/feature-map.md`: every page, what it does, its API calls and tables (doubles as the regression checklist)
- [ ] Each intern traces one feature end to end and presents it
- [ ] First small fixes merged through pull requests

### Phase 2: Angular upgrade 14 → 21 (owner, short freeze on other frontend PRs)

One `ng update` step per commit; build and check against the feature map after each.

- [ ] Material/CDK 13 → 14 (match Angular 14)
- [ ] 14 → 15 (Material 15 rebuilt its components: expect visual fixes)
- [ ] 15 → 16
- [ ] 16 → 17
- [ ] 17 → 18
- [ ] 18 → 19
- [ ] 19 → 20
- [ ] 20 → 21
- [ ] Node 24 in README and CI; Karma replaced by Vitest

Later, move devWizard, SheperdFlow and Timesheet to Angular 22 together.

### Phase 3: Frontend modernisation, one feature per PR (interns)

Run `ng generate @angular/core:standalone`, `:control-flow` and `:inject`, then move each feature to `src/app/features/` per @context/coding-standards.md.

| Feature | Frontend converted | Backend restructured |
|---|---|---|
| Auth (login, register, reset, profile) | | |
| Users | | |
| Generic Company | | |
| Beneficiaries | | |
| Programme | | |
| Business Development | | |
| Service Provider (+ more, ratings) | | |
| Course | | |
| Training (events, venues, register, invitations) | | |
| Coaching | | |
| Mentorship | | |
| Dashboard | | |

### Phase 4: Backend restructure, one feature per PR (in parallel with Phase 3)

Controllers → Services → Repositories, as in Timesheet. The API contract must not change.

- [ ] PHP 8.2 → 8.4 on the host (8.2 security support ends 2026-12-31)
- [ ] Shared pieces first: response helper, exception classes, validation folder
- [ ] Auth, before any other feature (see below)
- [ ] Then one feature at a time (tracked in the table above)

#### Auth: same as Timesheet, new roles

Authentication and authorization are copied from Timesheet (details in @context/project-overview.md, 4.1), with devWizard's own roles. Unlike other features, auth can't keep its old API, so the backend and frontend change together in one release:

- [ ] Decide the new roles and how each existing user's role maps to them
- [ ] Decide on self sign-up and forgot-password email (Timesheet has neither)
- [ ] Migration: add `must_change_password`, `locked_until`, `token_version` to `user`; create `audit_logs`; map old roles to new ones
- [ ] Backend: `JWTFilter`, `RoleFilter`, `ThrottleFilter`, `AuthService`, `AuthContext`, `PasswordPolicy`, `AuditService` from Timesheet; every route group moved to `role:...`
- [ ] Frontend: Timesheet's auth pages, guards and interceptors; role checks in the menu and pages updated
- [ ] Release note: everyone is signed out once and signs in again

## Notes

- The old `timesheet*` tables are still in the database. Drop them only after their data has been migrated to the Timesheet app.
- `proxy.config.json` points at the dev site (`api.wozaweb.co.za`), which is safe for testing. Never commit a change to it that points somewhere else.

## History

<!-- Keep this updated. Earliest to latest -->

- 2026-12-15: Timesheet, timesheet setup and disbursements removed from devWizard (`2528753`); they live in the Timesheet app. Consultants now land on their profile page.
- 2026-12-15: Added `CLAUDE.md`, `context/` and `ONBOARDING.md`.
