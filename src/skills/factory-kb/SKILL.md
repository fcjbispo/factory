---
name: factory-kb
description: |
  Generate a single-file Markdown knowledge base describing the business tables and views
  of any database-backed project, aimed at an AI data-analyst agent. Use when the user
  wants to document the data model for analysis, build a "data dictionary for an AI",
  or enable an agent to query business data. Triggers on: "knowledge base", "kb",
  "data dictionary for AI", "document business tables", "analyst guide", "kb for agent",
  "catalog tables for analysis", "factory-kb".
version: "1.0.0"
author: "FBNet"
license: "MIT"
---

# Factory KB

Generate a self-contained `knowledge-base.md` that teaches an **AI data-analyst agent**
the nature and stored data of each **business** table and view, so it can build queries
and processes to answer user questions.

## When to Use

- The project has a database (SQL DDL scripts, ORM models, or migrations) **and**
  Factory docs (`docs/` with `INDEX.md`) — or at least a recognizable `docs/database/`.
- The user says things like: "knowledge base", "kb", "data dictionary for the agent",
  "document business tables for analysis", "analyst guide", "catalog tables for an AI".
- The goal is to enable an agent to **query and analyze** business data — not to
  document the schema for developers (that is `docs/database/schema.md`).

## What this skill is NOT

- Not a full schema doc (ER, every constraint). Use `database/schema.md` for that.
- Not for processing/config tables (auth, tokens, job runs, audit, migrations history).
  This KB covers **business** objects only — the data the analyst actually queries.

## Factory Project Discovery

**Never assume paths.** Detect the Factory project root dynamically (same as
`factory-dashboard`):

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

Once the project root is found, use `<project-root>/` as the base for all reads.

## Workflow

### Step 1: Discover Data Sources

Find where the schema is defined. Run in order, keep whatever exists:

1. **DDL / migration files**
   ```bash
   ls scripts/*.sql db/migrations alembic/versions sql schema 2>/dev/null
   ```
   Prefer scripts named `*.ddl.*.sql` / `*.pgsql.sql` / `schema.sql` for object DDL,
   and `*.dml.*.sql` / `seed.sql` / `data.sql` for catalog seeds. Comments and seed
   JSONB (e.g. a `dominio`-style catalog) are primary sources of **semantics**.
2. **ORM models** — `grep -rl "Base\|DeclarativeBase\|__tablename__" <src>`.
3. **Factory docs** — read `docs/database/schema.md`, `docs/database/INDEX.md`,
   `docs/database/changelog.md`, `docs/database/data-policies.md` if present.
4. **Architecture** — `docs/architecture/overview.md` for stack, schema name, principles.
5. **Code that populates the data** — transforms, domain maps, providers. These reveal
   *which columns each domain uses*, currency, and provenance:
   ```bash
   grep -rn "DOMAIN_MAP\|transform_\|def _transform\|provider" <src> | head -50
   ```

### Step 2: Classify Objects (business vs processing/config)

Use the heuristics in `references/object-discovery.md`. In short:

- **Exclude (processing/config)**: auth/identity (`tokens`, `app_credentials`, `users`,
  `passwords`), job/run control (`pipeline_runs`, `job_runs`, `operations`, `tasks`),
  audit/log, migration history (`alembic_version`), config/settings tables.
- **Include (business)**: facts (domain data), dimensions, catalogs of domain metadata
  (esp. JSONB metadata tables like `dominio`), reference/lookup tables of domain
  entities (e.g. `ativos`), analytical views (materialized or plain), and helper
  functions/procedures used for analysis.

When unsure about a table, classify by its **consumer**: if an analyst would query it
to answer a business question → include; if it exists to run the app/pipelines → exclude.

### Step 3: Extract Per-Object Metadata

For each business table/view/function, collect:

- **Identity**: schema-qualified name, type (table / materialized view / view / function).
- **Columns**: name, type, nullability, PK/UK, and **which domain/partition uses each**
  (critical for multi-domain shared schemas like a single `series` fact).
- **Semantics**: prefer `COMMENT ON` statements and seed JSONB catalogs; fall back to
  code transforms and docs.
- **Indexes**: names and columns (note engine limits, e.g. columnar = BTREE/HASH only).
- **Caveats**: append-only, no CHECK constraints, no UPDATE/DELETE, snapshot refresh
  semantics for materialized views, idempotency of functions.
- **For views**: what they pre-compute (forward-fill, derivations, filters), and when
  to prefer them over the base table.
- **For catalog/metadata tables holding JSONB**: document the JSON schema and show how
  to inspect it (`SELECT descricao FROM <catalog> WHERE nome = ...`).
- **For multi-domain facts**: list each domain with provider, currency, eixo temporal
  derivation, fields used, integrity rules, recommended indexes.

### Step 4: Compose the Knowledge Base

Use the skeleton in `references/kb-template.md`. Mandatory sections:

1. Frontmatter (Factory convention: `type: database`, `readers: [data-analyst, ai-agent]`).
2. Purpose — one paragraph: this is for an AI data-analyst agent.
3. Scope — explicit include/exclude list.
4. Conventions — schema name, engine quirks (columnar/append-only/no-CHECK), the
   domain discriminator, the universal temporal axis, refresh routine.
5. Model overview — a small Mermaid diagram (fact + dimensions + catalog + reference).
6. One section per business table (columns table, domain usage, indexes, caveats).
7. One section per view (what it pre-computes, columns, when to use).
8. Helper functions (signature, behavior, idempotency, when to run).
9. Domains summary (if a shared fact exists) — per-domain tables with provider,
   currency, temporal axis, fields, validations, recommended indexes.
10. **Query patterns** — concrete, copy-paste SQL for the most common analyst asks.
11. **Decision checklist** — questions the agent should answer before querying
    (continuous vs raw series, currency, paid vs declared, snapshot freshness,
    period aggregation, never UPDATE/DELETE on append-only facts).

Skip a section only if it genuinely does not apply (e.g. no multi-domain fact → skip 9).

### Step 5: Save and Register

1. Save as `docs/database/knowledge-base.md` (Factory convention). If the project has
   no Factory `docs/` tree, save at project root as `knowledge-base.md` and tell the user.
2. If `docs/database/INDEX.md` exists, add a one-line entry pointing to the new file
   (follow the existing list style). Do **not** rewrite the index.
3. Optionally note in `docs/context/active.md` that a KB was generated (only if the
   user wants context tracking — ask if unsure).

## Tone and Rules

- **Agent-reader, not developer-reader.** Write so an AI can decide which object to
  query and how. Prefer "when to use X", "X pre-computes Y", "never UPDATE X" over
  developer framing.
- **Concrete SQL.** Every claim about queryability should come with a runnable example.
- **Truth from artifacts.** Column types and nullability come from DDL/ORM, not memory.
  Semantics come from `COMMENT ON` and seed JSONB catalogs first. Verify before writing.
- **Single file.** The whole KB is one Markdown file. No split outputs.
- **No fabrication.** If a metadata source is missing, say "infer from code" and mark
  it; do not invent domains, providers, or constraints.
- **Match Factory frontmatter** and Markdown style of existing `docs/database/*`.

## References

- `references/kb-template.md` — section-by-section skeleton with placeholders
- `references/object-discovery.md` — heuristics for business vs processing/config
  classification and where to extract semantics

## Example Output

See a complete real-world output at:
`~/Dev/Factory/InfoBR/docs/database/knowledge-base.md` (InfoBR project —
fact `series` + dimensions `calendario`/`dominio`/`ativos` + views `series_mv`,
`dividendo_v`, `cambio_v`, `acao_v` + function `infobr_gera_calendario_f`). Use it as a
reference for depth and tone, but **do not copy InfoBR-specific content** to other
projects.