# AGENTS.md

Tool-agnostic instructions for AI agents working on the **Factory framework** repository.

Read this before changing anything. The canonical reference for the framework itself is
[`src/docs/guides/FACTORY-GUIDE.md`](src/docs/guides/FACTORY-GUIDE.md) (version 1.1.0), with the
Portuguese translation alongside at `.pt`.

> The root `CLAUDE.md` is a one-line shim (`@AGENTS.md`) for Claude Code builds that only look for
> `CLAUDE.md`. This file is the single source of truth — never duplicate rules into the shim.

## What this is

Factory is a framework for managing AI-assisted software projects. It ships documentation
templates, agent profiles, a lifecycle script (`factory-init.sh`) and a skill. This repository
contains **only the framework itself** — no application code, no test suite, no linter.

## Repository layout

```
Factory/
├── AGENTS.md               ← you are here
├── CLAUDE.md               ← shim: @AGENTS.md
├── Makefile                ← builds each locale into dist/
├── dist/                   ← published packages: factory-<version>.<locale>.tar.gz
└── src/
    ├── factory-init.sh     ← single entry point (all commands)
    ├── VERSION             ← single source of truth for the version
    ├── Makefile            ← renders one locale into a staged tree
    ├── locales/            ← en.env, pt.env — every i18n_* string
    ├── scripts/            ← check-templates.sh (template completeness guard)
    ├── skills/             ← 7 factory-* skills, installed per runtime
    └── docs/
        ├── agents/         ← 7 AI agent profiles (installed globally)
        ├── guides/         ← FACTORY-GUIDE.md (canonical reference) and .pt
        └── templates/      ← documentation templates (copied to each project)
            ├── INDEX.md    ← mandatory first read for all agents
            └── GUIDE.md    ← documentation conventions
```

## Two-root separation

Documentation and configuration live in `~/Dev/Factory/<project>/`; source code lives in
`~/Dev/Projects/<project>/`. The bridge between them is the agent session's directory mount or
`FACTORY_ROOT`. `factory-init.sh` is the single entry point for every lifecycle operation — never
create these structures by hand.

## `.factory` config format

Each project under `Factory/<name>/` has a `.factory` file (key=value) with: `name`, `src_path`
(absolute path to the source code), `created` (date), `mode` (`full` or `coexist`).

## Version

`src/VERSION` holds the framework version, and it is the **only** place it is written. Both
Makefiles and `factory-init.sh` read it; the skill version is injected at build time. Bumping it is
a release decision made by the PO — never derive the version from a branch name.

## Build and check

```bash
make check              # build dependencies + template completeness
make check-templates    # every artifact an INDEX declares must exist; every section ships a scaffold
make build-all          # renders en + pt into dist/factory-<version>.<locale>.tar.gz
make clean              # removes dist/
make release            # prints the tagging and publishing steps
```

`make check-templates` is the anti-regression guard for the template set: it fails when an
`INDEX.md` links to a file that does not exist, or when a section with an index ships no scaffold.
Commit `src/` and `dist/` together so the published packages match the source.

## Validating `factory-init.sh`

The intended tool is `shellcheck src/factory-init.sh`. When it is not available, the minimum is a
syntax check plus a real run of the built package — a passing `bash -n` proves nothing about
behaviour.

```bash
bash -n src/factory-init.sh
make clean && make build-all
tar xzf dist/factory-1.4.0.en.tar.gz -C /tmp/check && /tmp/check/factory-init.sh help
```

## Running `factory-init.sh`

Execute from the repository root, pointing at `src/`:

```bash
./src/factory-init.sh agents                        # install agent profiles to the runtime's agent dir
./src/factory-init.sh new <name>                    # create a new project
./src/factory-init.sh adopt <name> --mode=full      # integrate an existing project (full migration)
./src/factory-init.sh adopt <name> --mode=coexist   # integrate an existing project (coexistence)
./src/factory-init.sh add-command <name>            # add the /factory-init command to a project
./src/factory-init.sh work <name>                   # show how to start a session on a project
./src/factory-init.sh list                          # list registered projects
./src/factory-init.sh sync <name> [--dry-run]       # propagate template changes into a project
./src/factory-init.sh update [--version=X] [--dry-run]  # update the framework itself
./src/factory-init.sh skill --list                  # runtimes and their skill directories
./src/factory-init.sh skill link --runtime=claude   # install the factory-* skills (link)
./src/factory-init.sh skill copy --runtime=codex    # install as a copy
./src/factory-init.sh skill copy --only=factory-kb --force  # one skill, overwriting
./src/factory-init.sh shell-setup                   # generate a shell function for .bashrc/.zshrc
```

Environment variables: `FACTORY_ROOT` (directory of the script, i.e. `src/` in a checkout),
`FACTORY_PROJECTS_DIR` (default `~/Dev/Projects`), `FACTORY_LANG` (`en` or `pt`),
`FACTORY_REPO` (default `fcjbispo/factory`), `FACTORY_RELEASE_REF` (branch serving the latest build
to `update`, default `v1.4.0` — `master` is the validated line and may lag behind).

## Agent profiles

7 profiles in `src/docs/agents/`, installed by `./src/factory-init.sh agents`. All use
`model: inherit`, so they run on whatever model the parent session already uses.

| Agent | Intended model class | Role |
|---|---|---|
| senior-architect | strongest reasoning | Architecture, ADRs, API contracts, system design |
| fullstack-developer | balanced | Feature implementation, bug fixes, commits |
| db-architect | balanced | Data modeling, migrations, query optimization |
| code-reviewer | strongest reasoning | Mandatory PR review, quality, security in code |
| qa-tester | balanced | Test strategy, automation, release quality criteria |
| devops-sre | balanced | CI/CD, infrastructure, observability, postmortems |
| security-analyst | strongest reasoning | Threat modeling, vulnerability analysis, LGPD/GDPR |

## Documentation templates

`src/docs/templates/` holds the canonical templates copied to every project on `new` or `adopt`.
Every section has an `INDEX.md` (registry) and ships a scaffold, in one of two shapes — see
[`src/docs/templates/GUIDE.md`](src/docs/templates/GUIDE.md):

- **Repetitive artifact** → `_template*.md` (or `_template-rest.yaml`, `_template-graphql.graphql`,
  `events/_template-event.yaml`). Copy it and rename.
- **Single-instance artifact** → scaffold in place, no prefix (`architecture/overview.md`,
  `database/schema.md`, `operations/runbook.md`, `security/policies.md`,
  `testing/test-strategy.md`, `domain/context-map.md`, `context/active.md`,
  `context/progress.md`).

Sections: `adr/`, `api/`, `architecture/`, `backlog/` (8 categories), `context/`, `database/`,
`decisions/`, `design/`, `domain/`, `operations/`, `security/`, `testing/`.

Key rules:

- No document is created without using the section's scaffold.
- Every document carries YAML frontmatter: `type`, `status`, `owner`, `updated`.
- ADRs are never edited after acceptance — a new ADR replaces the old one.
- `database/changelog.md` is append-only.
- Active vulnerabilities are **never** stored in this repository — they go to the PO privately.

## Conventions

- **Language**: code and documentation in English; interaction with the PO in Brazilian Portuguese.
- **Commits**: Conventional Commits, short and imperative.
- **Frontmatter lifecycle**: `draft` → `under-review` → `active` → `deprecated` | `replaced-by: [path]`.
- **Naming**: `kebab-case` files. `YYYY-MM-DD-` prefix for chronological documents (postmortems,
  decisions, backlog items). `NNNN-title.md` for ADRs.
- **No third-party frameworks, CI services or extra packages by default.** Prefer what the shell and
  the standard toolchain already provide; adding a dependency is a last resort and needs the PO's
  approval.

## Persistent memory (Zikkaron)

`.claude/settings.json` wires Zikkaron hooks (PreCompact, SessionStart, PostToolUse,
UserPromptSubmit) — that is Claude Code only. Runtimes without hook support must call the Zikkaron
MCP tools explicitly: `get_project_context(directory)` at the start, `remember(...)` and
`checkpoint(...)` as work progresses, `restore(directory)` after a context loss.
