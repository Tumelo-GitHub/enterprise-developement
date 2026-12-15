# Coding Standards

DevWizard is partway between two sets of standards:

- **Current**: Angular 14 with NgModules on the frontend, controllers that talk to models directly on the backend.
- **Target**: the same architecture and conventions as SheperdFlow and Timesheet (Angular 21, Controllers → Services → Repositories). `C:\Projects\Timesheet\context\coding-standards.md` is the reference.

## Which rules apply

| You are… | Follow |
|---|---|
| Fixing a bug or making a small change in a feature that hasn't been converted yet | **Current** patterns of that feature. Don't half-convert it. |
| Converting a feature (a "modernise" PR) | **Target** standards, for the whole feature, in one PR |
| Writing a brand-new feature after the Angular upgrade | **Target** standards |

`context/current-feature.md` lists which features have been converted.

## Current codebase (until a feature is converted)

### Frontend

- Feature areas live under `src/app/routes/` (`administration`, `business-support`, `dashboard`, `profile`, `sessions`), each with a routing module and a module that declares its components
- HTTP calls go through services in `src/app/routes/<area>/services/`, never from a component
- Shared interfaces live in `src/app/shared/interfaces/index.ts` (`I` prefix, e.g. `ICourse`). Responses use `IResponseModelBase<T>` (`{ message, data }`)
- API URLs are relative (`api/...`) and reach the backend through `proxy.config.json` in development
- The JWT is attached by `core/interceptors/token.interceptor.ts`, which also refreshes once on a 401
- Toasts: `shared/services/toast.service.ts`. Table exports (Excel/PDF/CSV): `shared/utils/tableUtil.ts`
- Use `takeUntil`/`async` pipe or unsubscribe on destroy. Don't leave naked subscriptions in new code.
- TypeScript strict mode and strict templates are on. Don't add new `any`.
- Remove `console.log` calls you add before opening a PR

### Backend

- Routes are grouped by filter in `backend/app/Config/Routes.php`: `auth` (any signed-in user), `staff` (not consultant), `admin`. Every new route goes in the right group.
- Controllers extend `BaseController` and use `getRequestInput()`, `validateRequest()` and `getResponse()`. Error responses always carry a `message`.
- Models are CodeIgniter models in `backend/app/Models/`
- Check record ownership in the controller for anything that isn't the caller's own data
- Schema changes: write a SQL file in `database/migrations/` for now, and say in the PR that it must be run on the dev site and production

## Target standards (converted features and all new work)

### TypeScript and Angular

- Angular 21, **standalone components only** (no NgModules)
- Use `inject()` for dependencies
- Use signals (`signal`, `computed`, `input()`, `output()`) for component state; RxJS for HTTP and streams
- Use the new control flow (`@if`, `@for`, `@switch`) in templates
- Reactive forms, not template-driven forms
- Unsubscribe with `takeUntilDestroyed()` or the `async` pipe
- Lazy-load routed pages with `loadComponent` / `loadChildren`
- Functional route guards (`CanActivateFn`) and functional interceptors registered in `app.config.ts`
- No `any`; use proper types or `unknown`
- State: services holding signals; no state library unless it becomes necessary

### File organization

Feature-based, Angular 21 file naming (no `.component` suffix):

- Routed pages: `src/app/features/[feature]/pages/page-name/page-name.ts` (+ `.html`, `.css`)
- Feature components: `src/app/features/[feature]/components/component-name/component-name.ts`
- Feature services: `src/app/features/[feature]/services/[feature].service.ts`
- Feature models: `src/app/features/[feature]/models/`
- Shared components, pipes, directives: `src/app/shared/`
- Core (singletons, interceptors, guards, layout, models): `src/app/core/`

### Naming

- Components: PascalCase class, kebab-case file (`CourseList` → `course-list.ts`)
- Models: PascalCase, **no `I` prefix** (`Course`, not `ICourse`)
- Services `*.service.ts`, guards `*.guard.ts`, interceptors `*.interceptor.ts`, pipes `*.pipe.ts`
- Constants: SCREAMING_SNAKE_CASE; selectors: `app-` prefix, kebab-case

### Styling

- Plain CSS for component styles, Tailwind CSS 4 for utilities, Angular Material for complex UI (dialogs, tables, datepickers)
- Colours from Material system variables (`--mat-sys-*`) so dark mode works
- No inline styles; avoid `::ng-deep`

### Testing

- Vitest, `*.spec.ts` next to the file under test
- Every converted feature service gets a spec; components get one when they hold logic

### Backend (CodeIgniter 4)

- **Controllers**: thin; read the request, call a service, return JSON
- **Services** (`app/Services/`): business rules and ownership checks
- **Repositories** (`app/Repositories/`): all database access; controllers and services never touch models directly
- **Models** (`app/Models/`): used only by repositories
- **Entities** (`app/Entities/`): typed row objects where helpful
- **Validation** rule sets in `app/Validation/`, not long inline arrays in controllers
- Validation failures → `422` with an `errors` map; `401` for a missing or invalid token; `403` for the wrong role
- Never leak stack traces or SQL in responses; log them
- **Auth** works exactly as in Timesheet: `JWTFilter`, `RoleFilter` (`role:ADMIN,...`), `ThrottleFilter`, `AuthService`, `AuthContext` for ownership checks, `token_version` revocation, temporary passwords, `PasswordPolicy`, audit log. Copy Timesheet's code and adapt the roles; don't write a new variant. Roles are constants in `app/Entities/User.php`.
- **Keep the API contract while refactoring.** The one exception is auth, which changes on both sides at once (see `context/current-feature.md`). URLs stay under `/api/...` (no `/api/v1` rename) and responses keep their current shape until the frontend for that feature is converted and both sides move together.

### Database

- CodeIgniter migrations for every schema change, once the baseline migration exists
- Never edit a migration that has run in a shared environment; write a new one
- Foreign keys on relational columns; indexes on foreign keys and on columns used in `WHERE`/`ORDER BY`

## Always

- Passwords with `password_hash()`; secrets only in `backend/.env`, never committed, never in `src/environments/*`
- Validate every request input
- Format frontend code with Prettier once it is set up; PSR-12 in PHP
- No commented-out code without a `TODO(name): reason`; no unused imports or variables
- Keep functions under about 50 lines where possible
