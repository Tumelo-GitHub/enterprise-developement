# AI Interaction Guidelines

## Communication

- Be concise and direct
- Explain non-obvious decisions briefly
- Ask before large refactors or architectural changes
- Don't add features not in the project spec
- Never delete files without clarification

## Workflow

This is the common workflow for every feature or fix:

1. **Document**: describe the feature or fix in @context/current-feature.md
2. **Branch**: work on a branch (`feat/...`, `fix/...`, `chore/...`), never directly on `main`
3. **Implement**: make the change described in @context/current-feature.md
4. **Test**: check it in the browser. Run `npm run build` and fix any errors. Run `npm test` once a feature has real tests.
5. **Iterate**: change things if needed
6. **Review**: open a pull request; the owner reviews it before it merges
7. Mark it as completed in @context/current-feature.md and add it to History

Check the build before moving to another feature. If the build fails, fix it first.

## Modernisation rules

- During a backend refactor, the API must not change: same URLs, same request fields, same response shape. Frontend and backend work can then merge in any order.
- One feature per pull request. Don't mix an Angular upgrade step, a feature conversion and a bug fix in one PR.
- Before and after a change to a feature, check its pages against `docs/feature-map.md`.

## Commits

- Ask before committing (don't auto-commit)
- Use conventional commit messages (`feat:`, `fix:`, `chore:`, `refactor:`)
- Keep commits focused (one feature or fix per commit)
- Never put "Generated With Claude" or a Claude co-author line in commit messages

## When Stuck

- If something isn't working after 2-3 attempts, stop and explain the issue
- Don't keep trying random fixes
- Ask for clarification if requirements are unclear

## Code Changes

- Make minimal changes to accomplish the task
- Don't refactor unrelated code unless asked
- Don't add "nice to have" features
- Preserve existing patterns in the codebase

## Code Review

Review AI-generated code periodically, especially for:

- Security (auth checks, input validation)
- Performance (unnecessary change detection, repeated HTTP calls)
- Logic errors (edge cases)
- Patterns (matches existing codebase?)

Whoever opens a pull request must be able to explain every line in it, including lines an AI wrote.
