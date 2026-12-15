# DevWizard

An enterprise development and support platform for Naswenda Business Consultants. Staff use it to manage small businesses (SMMEs), service providers, programmes, courses and training events. Timesheets used to live here and now have their own app (`C:\Projects\Timesheet`).

The app is being modernised to match SheperdFlow and Timesheet: Angular 14 → 21, and the backend moved to Controllers → Services → Repositories. Until a feature has been moved over, follow the patterns already in that feature. See @context/coding-standards.md for which rules apply when.

## Context Files

Read the following to get the full context of the project:

- @context/project-overview.md
- @context/coding-standards.md
- @context/ai-interaction.md
- @context/current-feature.md

## Commands

### Frontend (Angular 14, for now)

Run from the repository root.

- **Install**: `npm ci`
- **Dev server**: `npm start` — http://localhost:4200. Uses `proxy.config.json` to forward `/api`. By default it points at the **dev site** (`api.wozaweb.co.za`), which is safe for testing. To use a local backend, switch it to `http://127.0.0.1:8080/` and don't commit that change.
- **Build**: `npm run build` (production) or `npx ng build --configuration development`
- **Unit tests**: `npm test` (Karma + Jasmine; most specs are empty scaffolds)

Use `npx ng ...` so the project's own CLI version runs.

### Backend (CodeIgniter 4.4 / PHP 7.4+)

Lives in `backend/`. Run from that folder.

- **Install dependencies**: `composer install`, then `Copy-Item env .env` and fill in the database and JWT settings
- **Dev server**: `php spark serve --host 127.0.0.1 --port 8080`
- **Tests**: `composer test` (PHPUnit; only CodeIgniter's example tests so far)

There are no CodeIgniter migrations yet. Schema changes so far are hand-run SQL files in `database/migrations/`. Turning the existing schema into migrations is part of the modernisation (see @context/current-feature.md).

PHP is not installed on the owner's machine. Don't install it there; PHP changes are checked on the server after upload. Interns may have PHP locally.

**IMPORTANT:** Do not add Claude to any commit messages
