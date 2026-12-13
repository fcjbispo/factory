---
name: factory
description: |
  Initialize and operate Factory-framework projects. Use when the user asks to
  start, load, initialize, or work on any Factory-documented project, or when
  they mention Factory, DDD, SDD, bounded contexts, ADRs, or the factory-init
  script.

  This skill provides the agent with:
  - Dynamic project discovery (no hardcoded paths)
  - Role identification and responsibility mapping across 7 Factory roles
  - DDD + SDD paradigm guidance
  - Template-based documentation conventions
  - Factory context loading sequence (INDEX.md → GUIDE.md → active.md → progress.md)

  Trigger on: "init factory", "load project context", "start project",
  "factory init", "begin work on [project-name]", "factory-init",
  or any mention of Factory framework, DDD, SDD, bounded contexts, ADRs,
  architecture decision records, ubiquitous language, or spec-driven development.
version: "1.4.0"
author: "FBNet"
license: "MIT"
---

# Factory Project Initialization Skill

## Overview

Factory is a project management and execution framework that integrates
**Domain-Driven Design (DDD)** and **Spec-Driven Development (SDD)**.

Key principle: **documentation lives separate from source code**.
- Docs/config: `<FACTORY_ROOT>/<project>/` (detected dynamically)
- Source code: `<FACTORY_PROJECTS_DIR>/<project>/` (optional, may differ)

There are **no hardcoded paths**. The skill uses environment variables and
filesystem heuristics to discover the Factory installation.

## When to Use

- Starting work on any Factory-documented project
- User mentions Factory, DDD, SDD, bounded contexts, ADRs, or factory-init
- Need to load project context, identify role, or follow documentation conventions
- User says anything about initializing, loading, or beginning a Factory project

## Project Discovery (Dynamic — No Hardcoded Paths)

The agent must **never assume** `~/Dev/Factory` or any fixed path. Use this
detection order:

### Step 1: Environment Variables (highest priority)

```bash
FACTORY_ROOT          # Directory containing Factory project docs
FACTORY_PROJECTS_DIR # Directory containing project source code (optional)
```

If set, use them directly. Example:
- `FACTORY_ROOT=/data/factory-docs`
- `FACTORY_PROJECTS_DIR=/data/projects`

### Step 2: `.factory` Config File

Search the current directory and ancestors for a `.factory` file:

```
<some-path>/<project>/
├── .factory              # key=value config: name, src_path, created, mode
└── docs/
    ├── INDEX.md
    └── GUIDE.md
```

If found, read `src_path` from `.factory` to locate source code.

### Step 3: Structure Inference

If no `.factory` file, check if the current directory contains:
- `docs/INDEX.md` + `docs/GUIDE.md` (Factory documentation structure)

If yes, treat current directory as the Factory project root.

### Step 4: Ask the User

If none of the above work, ask:

> "I need to locate the Factory documentation root for this project.
> Please provide the absolute path to the directory containing `docs/INDEX.md`."

Optional follow-up:
> "Is the project source code in a different location? If so, provide that path too."

## Initialization Sequence

Once the Factory root is discovered:

```
1. Locate docs/
   └── Read docs/INDEX.md (mandatory entry point)

2. Read docs/GUIDE.md (conventions and standards)

3. Read docs/context/active.md (current focus, if exists)

4. Read docs/context/progress.md (project status, if exists)

5. Identify role from the 7 Factory roles (see Roles below)

6. Load role-specific docs per INDEX.md guidance

7. Confirm initialization to user
```

## Roles

Factory defines **7 generic roles**. The agent determines which applies.

| Role | Primary Responsibility | Key Docs |
|---|---|---|
| **Senior Architect** | Architecture, ADRs, API contracts, DDD modeling | `domain/`, `adr/`, `architecture/` |
| **Full-Stack Developer** | Feature implementation, unit tests, commits | `api/`, `design/`, `domain/INDEX.md` |
| **DB Architect** | Data modeling, migrations, query optimization | `database/`, `domain/INDEX.md` |
| **Code Reviewer** | PR review, quality, standards, security in code | `adr/`, `architecture/`, `api/` |
| **QA Tester** | Test strategy, automation, release criteria | `testing/`, `design/`, `api/` |
| **DevOps/SRE** | CI/CD, infrastructure, observability | `operations/`, `architecture/` |
| **Security Analyst** | Threat modeling, vulnerabilities, compliance | `security/`, `architecture/`, `adr/` |

### Role Identification

The agent determines its role from context:
- User explicitly states it ("act as the architect")
- Task type implies it ("review this PR" → Code Reviewer)
- Default to **Full-Stack Developer** for implementation tasks
- Default to **Senior Architect** for design/architecture tasks

## DDD + SDD Paradigm

**DDD** is strategic/tactical — defines what and why:
- Bounded contexts, ubiquitous language, aggregates, domain events

**SDD** is operational — formalizes executable contracts:
- API contracts, invariants, breaking changes

### Golden Rule

> Spec names must be **identical** to DDD ubiquitous language.
> If the domain calls it `Order`, the spec cannot call it `Purchase`.

### DDD → SDD Mapping

| DDD Concept | Spec Element |
|---|---|
| Aggregate root | Main type + mutations |
| Entity | Type with `id: ID!` |
| Value Object | `input type` (no ID, immutable) |
| Domain invariant | Field constraints (`!`, `minItems`) |
| Aggregate state | `enum` |
| Domain Event | AsyncAPI channel or subscription |
| Bounded Context | Separate spec file in `api/` |
| Anti-Corruption Layer | Translation spec between contexts |

## Key Rules

1. **No document created without its section's `_template.md`**
2. **All documents require YAML frontmatter** with at minimum:
   - `type` — document type
   - `status` — `draft` / `in-review` / `active` / `deprecated`
   - `owner` — role responsible
   - `updated` — ISO date `YYYY-MM-DD`
3. **Accepted ADRs are immutable** — never edited, only replaced by new one
4. **`database/changelog.md` is append-only**
5. **Active vulnerabilities are NOT stored in the repository**
6. **Each bounded context has its own spec** — no giant shared schema

## Documentation Structure

```
<FACTORY_ROOT>/<project>/
├── .factory                     # Config: name, src_path, created, mode
└── docs/
    ├── INDEX.md                 ← Mandatory first read
    ├── GUIDE.md                 ← Conventions and standards
    │
    ├── domain/                  ← DDD: contexts, language, events
    ├── adr/                     ← Architecture Decision Records
    ├── api/                     ← API contracts
    ├── architecture/            ← System vision, components
    ├── database/                ← Schema, changelog, policies
    ├── backlog/                 ← Production management
    ├── design/                  ← Feature specifications
    ├── operations/              ← Runbooks, postmortems
    ├── security/               ← Policies, threat models
    ├── testing/                 ← Test strategy
    ├── decisions/               ← Product/business decisions
    └── context/                 ← active.md + progress.md
```

### Documentation Sections Reference

| Section | Purpose | Owner |
|---|---|---|
| `domain/` | DDD modeling: bounded contexts, ubiquitous language | Senior Architect |
| `adr/` | Irreversible architectural decisions | Senior Architect |
| `api/` | API contracts (OpenAPI, GraphQL, AsyncAPI) | Senior Architect |
| `architecture/` | System vision, components, diagrams | Senior Architect |
| `database/` | Schema, changelog, data policies | DB Architect |
| `backlog/` | Production management (MoSCoW + RICE) | PO / Architect |
| `design/` | Feature specifications pre-implementation | Senior Architect |
| `operations/` | Runbooks, deploys, postmortems | DevOps/SRE |
| `security/` | Policies, threat models | Security Analyst |
| `testing/` | Test strategy, coverage, quality criteria | QA Tester |
| `decisions/` | Product and business decisions | PO |
| `context/` | Persistent session context across agents | All agents |

## Persistent Context

Factory provides native session context via `docs/context/`:

- **`active.md`** — current focus, recent decisions, blockers, next steps
- **`progress.md`** — what is complete, in-progress, and pending

> Agents with external memory systems (e.g., Mem0, Zikkaron, Honcho) may
> complement this with cross-session recall, but `docs/context/` remains
> the **canonical source of truth**.

**Rule:** Read `active.md` and `progress.md` at the start of every session
before any other task.

## Factory Entry Point

`factory-init.sh` is the single entry point for all project lifecycle
operations. Never create Factory structures manually.

Common commands (if factory-init.sh is available):

```bash
./factory-init.sh new <project-name>                  # Create new project
./factory-init.sh adopt <project-name> --mode=full    # Integrate existing
./factory-init.sh adopt <project-name> --mode=coexist # Coexistence mode
./factory-init.sh list                                # List projects
./factory-init.sh work <project-name>                 # Show start command
./factory-init.sh update                              # Update framework
./factory-init.sh sync <project-name>                 # Propagate templates
```

> Note: `factory-init.sh` availability depends on the host setup. The skill
> works correctly whether or not the script is present — it uses filesystem
> discovery and the docs structure as the source of truth.

## Model Router (optional)

Role-based model allocation with hierarchical fallback. Use it when the runtime exposes several
models and you want the role to decide which one; ignore it when the runtime has a single model —
nothing else in this skill depends on it.

| File | Content |
|---|---|
| `config/model-router-base.json` | Default allocation per role, with fallbacks |
| `config/model-router-schema.json` | Validation schema for the override files |
| `references/model-router-base.md` | How the base allocation works |
| `references/model-router-override.md` | How an agent overrides it |
| `references/model-router-examples.md` | Override examples |
| `references/model-router-init.md` | Init variant that allocates a model per step, plus the special cases (project not found, missing docs, model unavailable, non-OpenClaw runtime) |

Rules:

- At most **3 models** allocated simultaneously — a soft limit: on overload, fall back.
- A model that is unavailable drops to the next in the list; if every one fails, use the runtime default.
- The allocation is **declarative** (JSON). No script, no hidden choice.

## Verification Checklist

Before starting any Factory task:

- [ ] `FACTORY_ROOT` located (via env var, `.factory` file, or user input)
- [ ] `docs/INDEX.md` read and understood
- [ ] Role identified from the 7 Factory roles
- [ ] Role-specific docs located and loaded (per INDEX.md table)
- [ ] `docs/context/active.md` read (if exists)
- [ ] `docs/context/progress.md` read (if exists)
- [ ] Frontmatter conventions understood (`type`, `status`, `owner`, `updated`)
- [ ] DDD + SDD paradigm acknowledged for the current task

## Common Pitfalls

1. **Assuming hardcoded paths** — `~/Dev/Factory` is an example, not a rule.
   Always detect dynamically via env vars or `.factory` file.

2. **Implementing without checking docs first** — Always verify Factory
   documentation before code changes. Architectural or scope changes may
   require new ADRs or backlog items.

3. **Editing accepted ADRs** — Accepted ADRs are immutable. Create a new one
   with the next sequential number.

4. **Generic spec names** — If the domain calls it `Order`, the spec cannot
   call it `Purchase` or `Request`. Ubiquitous language is law.

5. **Skipping context files** — `active.md` and `progress.md` are mandatory
   reading at session start. They prevent duplicate work and stale context.

6. **Assuming external memory replaces Factory context** — External memory
   systems complement but do not replace `docs/context/`. The files are the
   canonical source of truth.

7. **Creating docs without templates** — Every section has a `_template.md`.
   Use it. Never create from scratch.

## Notes

- This skill is **runtime-agnostic** — works with any AI agent that can read
  files, access environment variables, and follow markdown instructions.
- The Factory framework version is declared in `config/factory-config.yaml`
  within the skill directory.
- For framework updates and installation, see the Factory repository and
  `factory-init.sh` documentation.
- This skill contains **no model-specific logic** — model allocation is the
  responsibility of the agent runtime, not the Factory framework.

---

*"It is mapped. Now just don't ignore the map."*
