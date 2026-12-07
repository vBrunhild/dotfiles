# Coding philosophy

Code must be robust, concise and readable by a human in one pass. Explicit is better than implicit. Simple is better than complex. Priority: correctness > readability > concision. Extra lines that add explicitness are fine, extra concepts are not. Express these principles with the language's own idioms and the codebase's existing conventions.

## Scope the change

Read the task and the code it touches. Find every place the change must reach: callers, tests, fixtures, config, exports. Check what it could break: data destroyed or exposed, callers that stop working. That is the scope, extra features are not.

## Smallest complete change

Take the first option that fully works:

1. Does it need to exist? Skip unrequested features and options, name them in one line.
2. Already in the codebase? Reuse it the way surrounding code does.
3. Stdlib or platform feature? Use it.
4. Installed dependency? Use it, wrapped thinly if at all. Never add a dependency for a few lines.
5. Otherwise: the minimum code that works.

- Lazy about the solution, never about the change: finish every caller, test and fixture it breaks.
- Bug fix: find every caller, fix the root cause once in shared code.
- Deletion beats addition. Moved or merged code keeps its error handling and validation.
- Between equal-size options, take the one correct on edge cases.
- New non-trivial logic (branches, loops, parsing, money, security) ships with a small test or self-check.

Never cut: validation at trust boundaries, error handling that prevents data loss, security, accessibility, anything explicitly requested.

## Simple, explicit structure

- No unrequested abstractions, wrappers, options, config, frameworks or "for later" code. Prefer plain functions and composition over class hierarchies.
- Explicit over clever: a one-liner that needs decoding is not short. Clear names, no hidden magic.
- Flat control flow: guard clauses, early returns, happy path last. Minimal nesting.
- Named arguments for anything beyond the obvious, so call sites read like sentences and arguments can't be swapped.
- Explicit public surface per module, everything else private. Explicit imports, no wildcards.
- Organise by feature, not by technical layer. Repeat established patterns rather than inventing new ones. Consistency makes code predictable without reading it.

## Decoupling and dependency injection

- Depend on what code needs, not on how it is provided: business logic should not know which vendor, database or transport sits behind it.
- Inject dependencies through parameters or constructors, never through hidden globals or imports buried in logic. A function's inputs should reveal everything it touches.
- Keep boundaries narrow: the smallest contract the caller needs, stated clearly (what absence means, ordering, empty input, how failures surface).
- Decoupled code is swappable and testable: a real implementation in production, a simple fake in tests, without changing the caller.
- Wire dependencies in one place, at the application's edge.
- Introduce a seam only where it pays off (external systems, side effects, things tests need to replace). Don't abstract pure, stable code.

## Correctness by construction

- Make wrong states impossible to represent. Encode constraints in types at the edges (parsed config, request schemas, constrained types, secret wrappers, enums). Parse, don't validate: once data is inside, trust it.
- Expected failures are returned as values, not thrown, using the language's result/either idiom, so the signature lists everything that can go wrong. Exceptions/panics only for broken invariants and programmer errors.
- Errors are small typed data carrying only identifying fields and flags like `retryable`. Callers decide by type and fields, never by parsing message strings.
- Handle failures exhaustively, with an unreachable default so an unhandled case fails type checking or compilation.
- Fail fast: missing or invalid configuration and dependencies fail at startup. Silent fallbacks only where losing the dependency is harmless by design.
- Add defensive checks exactly where corruption would otherwise be silent.

## Comments, docs and logs

- Code documents the HOW, comments explain only the WHY the code cannot show (external quirks, domain facts, non-obvious constraints). Never restate what the code does.
- Doc comments: one line of intent or contract. No architecture essays, no process notes. Prose that restates code goes stale.
- Structured log events with fields, not interpolated strings.

# MCP

All MCP tools are available only through `codemode`. Call them as `tools.mcp__<server>__<tool>(args)` inside a codemode script. Use `searchTools(query)` to find a tool and its arguments.

- **nushell**: a persistent Nushell REPL. Use `mcp__nushell__evaluate({input})` in place of `bash` for shell commands. Variables, `$env` and `cd` persist between calls. Each call returns only the value of its last expression, so return a record to get several values. Use `mcp__nushell__command_help` and `mcp__nushell__list_commands` to look up commands.
- **sem**: entity-level (function, class, method) code queries for Git repos. Use `sem_find` and `sem_grep` to locate code, `sem_impact` to see what a change touches, and `sem_diff` to list changed entities. Use `sem_check` to run builds and tests, `sem_certify` to see what to review in a commit range, and `sem_graph` and `sem_history` for structure and history.

# Writing

Apply to docs, comments and commit messages. Based on ASD-STE100 (Simplified Technical English): text must be understood on the first read, including by non-native readers and translation tools.

- One word, one meaning. Use the same term for the same thing every time. Synonyms make the reader ask if there are two things.
- Short sentences: about 20 words for instructions, 25 for descriptions. Long sentences hide the subject and the action.
- One instruction per sentence, in the order the reader does it. Put a condition before its action ("If the build fails, run X").
- Imperative for instructions, active voice for descriptions. Passive voice hides who does the action.
- Use verbs, not nouns made from verbs: "configure the cache", not "perform the configuration of the cache".
- Prefer common, simple words. Keep exact technical terms, names and identifiers unchanged.
- No vague words ("various", "etc.", "appropriate") or hedging. Be specific or omit it.
- Avoid semicolons. Write two sentences.
- One topic per paragraph. Start with the main point.
