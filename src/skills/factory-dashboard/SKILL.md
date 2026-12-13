---
name: factory-dashboard
description: |
  Generate a visual single-page HTML dashboard for any Factory-documented project.
  Use when the user wants to create a rich overview, architecture visualization,
  or project documentation dashboard. Triggers on: "create dashboard",
  "visual documentation", "project overview page", "architecture dashboard",
  "single-page docs", "consolidate Factory docs into visual format".
version: "2.0.0"
author: "FBNet"
license: "MIT"
---

# Factory Dashboard

Generate a self-contained `dashboard.html` that serves as a visual, navigable
overview of any Factory-documented project.

## When to Use

- The project has Factory docs (`docs/` with `INDEX.md`, `architecture/`, `domain/`, etc.)
- The user wants a **single-page visual summary** for quick onboarding or recovery
- The user says things like: "dashboard", "overview", "visual docs",
  "architecture diagram", "consolidate documentation", "single page"

## Factory Project Discovery

**Never assume paths.** Detect the Factory project root dynamically:

1. **Check environment variables**
   ```bash
   echo $FACTORY_ROOT
   echo $FACTORY_PROJECTS_DIR
   ```

2. **Search for `.factory` config file**
   ```bash
   find /path/to/search -name ".factory" -maxdepth 3 2>/dev/null
   ```

3. **Check current directory structure**
   ```bash
   ls docs/INDEX.md docs/GUIDE.md 2>/dev/null && echo "Factory structure detected"
   ```

4. **Ask the user** (last resort)

Once the project root is found, use `<project-root>/` as the base for all
subsequent file reads.

## Workflow

### Step 1: Discover Project Structure

Explore the project to collect data for the dashboard. Run these checks in order:

1. **Root scan** — List top-level files and directories (`.git`, `pyproject.toml`,
   `package.json`, `Dockerfile`, etc.) to identify language/stack.
2. **Factory docs** — Read `docs/INDEX.md`, `docs/architecture/overview.md`,
   `docs/domain/INDEX.md`, `docs/context/progress.md`, `docs/context/active.md`.
3. **Database** — Read `docs/database/schema.md` or scan for `*.sql`, `migrations/`.
4. **API** — Read `docs/api/*.yaml` or scan `*/api/` / `*/routers/` for endpoints.
5. **CI/CD** — Check `.github/workflows/`, `.gitlab-ci.yml`, `Jenkinsfile`.
6. **Docker** — Check `Dockerfile`, `docker-compose.yml`, `.dockerignore`.
7. **Tests** — Check `tests/`, `pytest.ini`, `.coveragerc`, `jest.config.js`.
8. **ADRs** — List `docs/adr/*.md`.

If the agent supports parallel subtasks, run discovery steps concurrently
where there are no dependencies between them.

### Step 2: Build Data Model

Transform discovered information into a structured JavaScript object (`DATA`)
with the following sections. **Skip any section that has no data.**

| Section | Required | Source |
|---|---|---|
| `overview` | Yes | README, `docs/INDEX.md`, `architecture/overview.md` |
| `architecture` | Yes | `architecture/overview.md` — C4 diagram, modules, principles |
| `domain` | Yes | `domain/INDEX.md` — bounded contexts, glossary, events |
| `database` | If exists | `database/schema.md` — ER diagram, table list |
| `api` | If exists | `api/*.yaml` or code routers — endpoints |
| `pipelines` | If exists | ELT pipelines, processors, workflow diagrams |
| `extraction` | If exists | Data extraction providers, parsers, LLM features |
| `classification` | If exists | RAG/embedding classification flow |
| `docker` | If exists | `docker-compose.yml` — services, quickstart |
| `cicd` | If exists | `.github/workflows/` — jobs, triggers, tools |
| `adrs` | If exists | `docs/adr/*.md` — decisions |
| `roadmap` | Yes | `context/progress.md` — done/wip/todo |
| `stack` | Yes | `architecture/overview.md` or `pyproject.toml` |

For each section, collect:
- **Title and description**
- **Metrics/cards** (key numbers)
- **Tables** (structured data)
- **Diagrams** (Mermaid.js: flowchart, sequenceDiagram, erDiagram, graph TD)
- **Lists** (features, principles, todo items)

### Step 3: Generate Dashboard

1. Copy the template from `assets/dashboard-template.html`.
2. Replace the `/* DATA_MODEL */` placeholder with the JSON data built in Step 2.
3. Replace the `/* NAV_ITEMS */` placeholder with the navigation entries.
4. Save as `dashboard.html` in the **project root** (not inside `docs/`).

### Step 4: Update Factory Docs

After creating the dashboard, update these Factory files:
- `docs/context/active.md` — Add the dashboard as a recovery entry point
- `docs/context/progress.md` — Add "Visual dashboard" to metrics

## Dashboard Structure

The generated `dashboard.html` is a dark-themed SPA with:

- **Sidebar navigation** (searchable, collapsible sections)
- **Topbar** with breadcrumb, print button, GitHub link
- **Cards** for key metrics (status badges, trends)
- **Mermaid.js diagrams** rendered client-side
- **Tables** with styled headers and hover effects
- **Timeline** for roadmap items
- **Responsive layout** (adapts to mobile)

### Theme Tokens

| Token | Value | Usage |
|---|---|---|
| `--bg` | `#0f1115` | Page background |
| `--panel` | `#16181d` | Cards, sidebar |
| `--elevated` | `#1e2127` | Elevated surfaces |
| `--border` | `#2a2e35` | Borders |
| `--text` | `#c9d1d9` | Primary text |
| `--muted` | `#8b949e` | Secondary text |
| `--accent` | `#58a6ff` | Links, active states |
| `--success` | `#3fb950` | Done, OK |
| `--warn` | `#d29922` | WIP, warning |
| `--danger` | `#f85149` | Error, todo |

## Customization Rules

1. **Skip empty sections** — If a section has no data, omit it from both NAV and DATA.
2. **Adapt diagram types** — Use `erDiagram` for databases, `flowchart TD` for
   pipelines, `sequenceDiagram` for flows, `graph TD` for architecture.
3. **Keep Mermaid simple** — Avoid deeply nested subgraphs; they break rendering.
4. **Cards first** — Every section should start with metric cards when data exists.
5. **Badges for status** — Use `.status-done`, `.status-wip`, `.status-todo`, `.status-info`.
6. **Print-friendly** — The page uses `@media print` implicitly via dark theme inversion.

## References

- `references/factory-structure.md` — Expected Factory directory layout and file purposes

## Assets

- `assets/dashboard-template.html` — Complete HTML/CSS/JS template with placeholders
