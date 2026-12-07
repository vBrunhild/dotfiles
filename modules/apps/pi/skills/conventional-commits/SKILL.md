---
name: conventional-commits
description: "Write commit messages, squash-merge PR titles and changelog-ready subjects in the Conventional Commits format (type(scope)!: description). Use whenever you create a commit with git or jj, describe or reword a change, split work into commits, or suggest a commit message or PR title."
---

# Conventional Commits

Spec: https://www.conventionalcommits.org/v1.0.0/.

## Workflow

1. Check for repo conventions first. They override this file.
   - Read `CONTRIBUTING.md`, `commitlint.config.*`, `.commitlintrc*`, `.czrc`, `cliff.toml` and `.git/hooks/commit-msg` if they exist.
   - Run `git log --no-merges --format=%s -30` to see the types and scopes in use.
2. Read the full change before you write: `git diff --staged` (git) or `jj diff` (jj). Never write a message from the file list alone.
3. Make one logical change per commit. If the diff mixes a fix, a refactor and a formatting pass, split it, or ask the user before you commit it as one.
4. Pick the type with the decision list below. Pick the scope from the scopes already in history.
5. Write the subject, then a body if the "why" is not obvious from the subject.
6. Commit with a method that keeps newlines intact (see "Committing").
7. Check the subject against the regex in "Self-check".

If the repo uses jj (a `.jj` directory exists), use `jj describe` or `jj commit`, not `git commit`.

## Format

```
<type>(<optional scope>)<optional !>: <description>

<optional body>

<optional footer(s)>
```

Separate the subject, body and footer with one empty line.

## Types

Choose the first type that matches, top to bottom:

1. Breaks callers, users or config consumers → the matching type below, plus `!` and a `BREAKING CHANGE:` footer.
2. Adds, changes or removes behavior that users or API callers see → `feat`.
3. Corrects wrong behavior → `fix`.
4. Improves performance without changing behavior → `perf`.
5. Restructures code without changing behavior → `refactor`.
6. Changes only formatting, whitespace or lint style → `style`.
7. Adds or corrects tests only → `test`.
8. Changes only documentation, including doc comments and READMEs → `docs`.
9. Changes build tooling, dependencies, lockfiles or the project version → `build`.
10. Changes CI/CD pipelines, deployment, infrastructure as code or monitoring → `ops`. Use `ci` instead if the repo history or commitlint config uses `ci`.
11. Anything else, such as `.gitignore` or repo maintenance → `chore`.

Rules:
- `fix` is for any bug, not only bugs from a recent `feat`.
- A commit that touches tests together with the code it tests takes the type of the code change, not `test`.
- Do not invent new types. Use only the list above, or the types the repo already uses.

## Scope

- The scope is optional. It names the area that changed: a module, package, app or component, in lowercase.
- Reuse a scope from `git log` when one fits. Do not invent a near-synonym of an existing scope.
- Omit the scope if the change spans many areas. Do not list several scopes.
- Do not use issue IDs as scopes. Put them in the footer.

## Description (subject line)

- Mandatory. Imperative, present tense: "add", not "added" or "adds". Test: "This commit will <description>".
- Start with a lowercase letter. Do not end with a period.
- Keep the whole subject line at 72 characters or less. Aim for 50.
- Say what changes for the reader, not which files changed: `fix(auth): reject expired refresh tokens`, not `fix: update auth.ts`.
- Use exact identifiers in backticks only if the repo history does so.

## Body

- Optional. Add it when the reason, the previous behavior or a tradeoff is not obvious from the subject.
- Explain why the change is needed and how behavior differs from before. The diff already shows how the code changed.
- Use imperative or plain present tense. Wrap lines at 72 characters.
- Use `-` bullets for several independent points.
- Do not add tool, session or AI attribution unless the user or repo asks for it.

## Footer

- Each footer is `Token: value` or `Token #value`. Tokens use `-` instead of spaces, for example `Reviewed-by: Name`, `Refs: #123`.
- Reference issues only with IDs you know: `Closes #123`, `Fixes JIRA-456`, `Refs: #123`. Never invent an ID.
- A breaking change needs `BREAKING CHANGE: <what breaks and how to migrate>`. Write `BREAKING CHANGE` in uppercase. `BREAKING-CHANGE` is a valid synonym.
- If the subject has `!` and fully describes the break, the footer is optional. Add it anyway when callers need migration steps.

## Breaking changes

A change is breaking if existing callers, users, config or stored data stop working without changes on their side. Examples: removed or renamed public API, changed CLI flags, changed config keys, changed defaults that alter behavior, incompatible data formats.

Mark it with `!` before the colon: `feat(api)!: remove status endpoint`.

## Special commits

- Initial commit: `chore: init`.
- Merge commit: keep git's default, `Merge branch '<branch name>'`.
- Revert commit: keep git's default, `Revert "<reverted subject>"`, and keep the `This reverts commit <sha>.` body line.
- Squash-merge PR title: use the same format as a commit subject, because it becomes the commit subject.

## Versioning

For the next release, compared with the last one:
- Any breaking change → bump major.
- Else any `feat` → bump minor.
- Else → bump patch.

Before 1.0.0, many projects bump minor for breaking changes. Follow the repo's release tooling.

## Committing

`-m` with embedded newlines breaks easily in some shells. Pass each paragraph as its own `-m`, or use a heredoc:

```bash
git commit -m "fix(api): reject empty request bodies" -m "Empty bodies passed validation and caused a 500 in the handler."

git commit -F - <<'EOF'
feat(cart)!: drop guest checkout

Guest orders had no owner, so refunds needed manual work.

BREAKING CHANGE: `POST /orders` now requires an authenticated user.
EOF
```

With jj: `jj describe -m "<message>"` sets the current change's message, and `jj commit -m "<message>"` also starts a new empty change.

To reword: `git commit --amend` for the last unpushed commit, or `jj describe -r <rev>`. Ask before you rewrite a commit that is already pushed.

## Self-check

The subject line must match:

```
^(feat|fix|perf|refactor|style|test|docs|build|ops|ci|chore)(\([a-z0-9._/-]+\))?!?: [^A-Z].{0,70}[^.]$
```

Merge and revert subjects are exempt. Also check:
- The type matches the decision list, and a breaking change has `!` or a `BREAKING CHANGE:` footer.
- The body explains why, not what the diff already shows.
- No invented issue IDs, scopes or types.

## Examples

```
feat: add email notifications on new direct messages
```

```
feat(cart): add the checkout button
```

```
feat!: remove ticket list endpoint

Refs: JIRA-1337

BREAKING CHANGE: ticket endpoints no longer support listing all entities.
Use `GET /tickets?page=` instead.
```

```
fix(cart): prevent ordering an empty cart
```

```
fix(api): correct the request body checksum

The checksum covered the body before compression, so the server
rejected every gzip request.
```

```
perf: use HyperLogLog to count unique visitors
```

```
build: update dependencies
```

```
build(release): bump version to 1.0.0
```

```
refactor: compute fibonacci numbers iteratively
```

```
style: remove empty line
```

Bad → good:
- `fixed bug` → `fix(parser): handle empty input`
- `feat: Added new endpoint.` → `feat(api): add user search endpoint`
- `chore: update stuff` → `build: update serde to 1.0.210`
- `feat(#123): add login` → `feat(auth): add login` with footer `Closes #123`
