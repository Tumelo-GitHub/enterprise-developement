# Welcome to DevWizard

This guide gets you from a fresh laptop to your first merged pull request, and explains what you'll work on after that. Read it top to bottom once, then keep it open as a reference.

## What DevWizard is

DevWizard is the internal system Naswenda Business Consultants uses to run enterprise development work. Staff use it to manage:

- the small businesses they support (**SMMEs**, called **Beneficiaries** in the app), with their employees, compliance records and documents
- **programmes** and the courses, businesses and service providers attached to them
- **service providers** and **BDSPs** (business development service providers), with ratings
- **training** events (venues, invitations by SMS, attendance), **coaching** and **mentorship**

New words are explained in the glossary in [context/project-overview.md](context/project-overview.md#2-glossary).

The app has two parts in one repository:

| Part | Tech | Folder |
|---|---|---|
| Frontend | Angular 14, Angular Material, SCSS | `src/` |
| Backend (API) | PHP, CodeIgniter 4, MySQL | `backend/` |

## What you'll be doing

DevWizard is about to be modernised so it matches our two newer apps, **SheperdFlow** and **Timesheet**. You'll help with that.

| When | You | Meanwhile |
|---|---|---|
| Weeks 1–2 | Set up, learn the app, write the feature map, first small fixes | |
| Short freeze | Learn modern Angular from the Timesheet code | The owner upgrades Angular 14 → 21, step by step |
| After that | Convert features to the new structure, one per pull request | Backend features get restructured in parallel |

You start on the frontend. Later, one of you moves to the backend restructure.

## Ground rules

Read these before you touch anything.

1. **Play around freely on the dev site.** `npm start` sends API calls to the dev site (`api.wozaweb.co.za`), not production. Create, edit and delete as much as you like there; that's how you learn what each page does.
2. **Never commit `proxy.config.json` changes, `backend/.env` or any password or key.**
3. **Never push to `main`.** Every change goes on a branch and through a pull request that the owner reviews.
4. **Small pull requests.** One fix or one feature per PR. A PR you can explain in two sentences is the right size.
5. **Ask early.** Stuck for more than an hour? Ask. That's expected, not a failure.

## Day 1: get set up

### Accounts

Ask the owner for:

- access to the GitHub repository `Tumelo-GitHub/enterprise-developement`
- a DevWizard login with a staff role. Sign up on the login page, then ask the owner to approve you and change your role. New sign-ups get the `consultant` role, which can't see any business pages.

### Tools

- **Git**
- **Node.js and npm.** The README recommends Node 16 for Angular 14. If `npm ci` or `npm start` fails on a newer Node, install [nvm-windows](https://github.com/coreybutler/nvm-windows) and run `nvm install 16` then `nvm use 16`. After the Angular upgrade this becomes Node 24.
- **VS Code** with the **Angular Language Service** extension (VS Code suggests it when you open the folder)
- For the backend (later): PHP 8, Composer, and MySQL (XAMPP or Laragon is the easiest way on Windows)

### Run it

Follow [README.md](README.md). In short:

```powershell
git clone https://github.com/Tumelo-GitHub/enterprise-developement.git
cd enterprise-developement
npm ci
npm start
```

Open http://localhost:4200 and sign in.

**Done when:** you can sign in and open every page in the sidebar.

## Find your way around the code

### Frontend (`src/app/`)

| Folder | What's in it |
|---|---|
| `core/authentication/` | Login service, token storage, route guards (`AuthGuard`, `StaffGuard`, `AdminGuard`) |
| `core/interceptors/` | Adds the login token to every API call; shows the loading bar |
| `theme/` | The page shell: sidebar, header, login layout |
| `routes/sessions/` | Login, register, forgot and reset password |
| `routes/administration/` | Beneficiaries, Programme, Business Development, Service Provider, Course, Generic Company, Users |
| `routes/administration/services/` | The services that call the API for those pages |
| `routes/business-support/` | Training, Coaching, Mentorship |
| `routes/dashboard/`, `routes/profile/` | Dashboard (sample data for now) and the user's profile |
| `shared/` | Reusable components, interfaces (`interfaces/index.ts`), toasts, export helpers |

### Backend (`backend/app/`)

| Folder | What's in it |
|---|---|
| `Config/Routes.php` | Every API URL and which controller method handles it, grouped by who may call it |
| `Filters/` | Login check (`JWTAuth`) and role checks (`StaffAuth`, `AdminAuth`) |
| `Controllers/` | One controller per area; reads the request, talks to models, returns JSON |
| `Models/` | Database access, one model per table |
| `Libraries/` | Email (`AccountMailer`) and SMS (`MyMobileAPI`) |

### How one request flows: the Course page

Follow this once with the files open. Every other page works the same way.

1. You open **Administration › Course**. The route in `routes/administration/administration-routing.module.ts` shows `CourseComponent`.
2. `course.component.ts` calls `getCourseList()`, which calls `CourseService.getCourseList()` in `routes/administration/services/course.service.ts`.
3. The service does `GET api/course`. The token interceptor adds your login token; in development the proxy forwards the call to the API server.
4. On the server, `Config/Routes.php` maps `GET api/course` to `Course::index`. The route sits in the `staff` group, so the `StaffAuth` filter checks your token and role first.
5. `Controllers/Course.php` → `index()` asks `CourseModel` for the courses and returns `{ message, data }` as JSON.
6. The component puts `data` in its table.

## Week 1: the feature map

Your main task this week: write `docs/feature-map.md`, a description of every page in the app. Split the sidebar between the two of you.

For each page, write:

```markdown
## Course  (/administration/course)

**What it's for:** one or two sentences.
**Who can use it:** admin / staff
**What you can do:** list, search, add, edit, delete, export…

| Action | API call | Backend method | Tables |
|---|---|---|---|
| Load list | GET api/course | Course::index | course, … |
| Add | POST api/course | Course::create | course |

**Checks after a change:** the 3–5 things to click through to know the page still works.
**Odd things noticed:** bugs, confusing UI, dead buttons.
```

Try every action on the page in the dev site, then find the API calls in the page's service, the backend method in `Routes.php`, and the tables in the controller and model.

This map is how you learn the app. It also becomes the checklist everyone uses after each upgrade step, because the app has almost no automated tests.

**Done when:** every sidebar page has an entry, and you've opened a pull request with it.

## Week 2: go deeper

1. **Trace one feature end to end.** Each of you picks a different feature (for example Programme and Training), follows it from the page to the database, and explains it to the other intern and the owner in 15 minutes.
2. **Learn modern Angular from the Timesheet code.** Ask for access to the Timesheet repository. It's written the way DevWizard will end up. Compare the two using the table below.
3. **First fixes.** Pick small issues from the GitHub Project board, or the "Odd things noticed" from your feature map, and fix them through pull requests.

### Old vs new Angular

| In DevWizard today (Angular 14) | In Timesheet / after the upgrade (Angular 21) |
|---|---|
| `NgModule` declares components | Standalone components; each imports what it uses |
| `constructor(private http: HttpClient)` | `private http = inject(HttpClient)` |
| `@Input() name` / `@Output()` | `name = input()` / `output()` |
| Component fields for state | `signal()` and `computed()` |
| `*ngIf`, `*ngFor` | `@if`, `@for` |
| Class-based guards and interceptors | Functional guards (`CanActivateFn`) and interceptors |
| `course.component.ts`, SCSS | `course-list.ts`, plain CSS + Tailwind |
| `ICourse` interfaces in one big shared file | `Course` models inside the feature folder |
| Karma + Jasmine tests | Vitest |
| `routes/<area>/…` | `features/<feature>/pages|components|services|models` |

The official tutorial at https://angular.dev/tutorials teaches the new style. Do it in week 2.

The rules for when to use which style are in [context/coding-standards.md](context/coding-standards.md#which-rules-apply). Short version: in a feature that hasn't been converted yet, copy what's already there.

## How we work: branches and pull requests

```powershell
git checkout main
git pull
git checkout -b fix/course-search-empty-state   # feat/…, fix/…, chore/…, docs/…
# make your change, then
npm run build                                   # must pass
git add <files>
git commit -m "fix: show empty state when course search has no results"
git push -u origin fix/course-search-empty-state
```

Then open a pull request on GitHub. In the description, write:

- **What** changed and **why**
- **How you tested it**: which pages you clicked through (use the feature map's checks)
- **Screenshots** for anything visual

The owner reviews it. Expect comments; answer them with new commits on the same branch. Once it's approved, the owner merges it.

Commit messages use conventional prefixes: `feat:`, `fix:`, `chore:`, `refactor:`, `docs:`.

## Using Claude Code

You may use Claude Code in this repository. It reads [CLAUDE.md](CLAUDE.md) and the files in [context/](context/) automatically, so it knows the project's rules.

- Use it to explain code you don't understand ("walk me through how login works"). That's one of the fastest ways to learn this app.
- Read and understand everything it writes. **You must be able to explain every line of your pull request**, including the lines Claude wrote.
- Don't let it commit or push for you, and don't put "Claude" in commit messages.

## Where to find more

- [README.md](README.md): setup details
- [context/project-overview.md](context/project-overview.md): roles, modules, glossary
- [context/coding-standards.md](context/coding-standards.md): how code should be written, now and after modernisation
- [context/current-feature.md](context/current-feature.md): the roadmap and what's being worked on right now
- [docs/](docs/): notes on specific changes

Questions go to the project owner. There are no silly questions in your first month.
