# Object Discovery & Classification

How to find database objects and decide which belong in the knowledge base
(business) vs which to exclude (processing/config). Plus where to extract
semantics for each.

## 1. Where to find objects

| Source | Location (try in order) | What it gives |
|---|---|---|
| DDL scripts | `scripts/*.sql`, `db/*.sql`, `sql/`, `schema/`, `migrations/*.sql` | Exact DDL, types, constraints, indexes, `COMMENT ON` |
| Seed/catalog scripts | `scripts/*.dml.*.sql`, `seed*.sql`, `data*.sql` | JSONB metadata catalogs, lookup seeds |
| ORM models | grep `__tablename__`, `DeclarativeBase`, `Base =` in `src` | Columns, types, relationships |
| Migrations | `alembic/versions/`, `db/migrations/`, `prisma/migrations/` | Schema evolution, what is business vs framework |
| Factory docs | `docs/database/schema.md`, `docs/database/INDEX.md`, `docs/database/changelog.md` | Curated schema, ER, conventions, data policies |
| Architecture | `docs/architecture/overview.md` | Schema name, engine, principles, what the system IS |
| Populating code | grep `DOMAIN_MAP`, `def _transform`, `transform_`, `provider`, `def get_data` | Which columns each domain uses, currency, provenance |

Prefer DDL/ORM for **structure** (types, nullability, keys). Prefer `COMMENT ON`,
seed JSONB, and transforms for **semantics** (what a column means, which domain uses
it). Always verify against artifacts — never write a column type from memory.

## 2. Business vs processing/config — classification heuristics

### Exclude (processing / configuration)

Objects that exist to **run the app or its pipelines**, not to be analyzed:

- **Identity / auth**: `users`, `accounts`, `app_credentials`, `tokens`, `passwords`,
  `sessions`, `api_keys`, `roles`, `permissions`.
- **Job / run control**: `pipeline_runs`, `job_runs`, `tasks`, `operations`,
  `runs`, `executions`, `queue_*`.
- **Audit / logs**: `audit_log*`, `event_log*`, `access_log*`, `*_history` (unless the
  history IS the business data — e.g. a price history fact).
- **Migration framework**: `alembic_version`, `schema_migrations`, `flyway_*`.
- **Config / settings**: `settings`, `config`, `preferences`, `feature_flags`.
- **Framework bookkeeping**: Django `django_*`, Rails `ar_internal_metadata`,
  `active_record_*`, `django_migrations`.

### Include (business)

Objects an **analyst queries to answer business questions**:

- **Facts**: the core domain data (transactions, series, events, positions, orders).
- **Dimensions**: `calendario`, `date_dim`, `product_dim`, `customer_dim` — entities
  used to slice facts.
- **Catalogs of domain metadata**: tables whose rows describe domain entities and
  hold **JSONB metadata** (e.g. InfoBR `dominio` → per-field semantics, restrictions,
  recommended indexes). These are gold for an AI agent — always include and document
  the JSON schema.
- **Reference / lookup** of domain entities: `ativos`, `assets`, `tickers`,
  `symbols`, `instruments` — the universe of things the fact is about.
- **Analytical views** (materialized or plain): `*_mv`, `*_v`, rollups, forward-fill
  proxies. These are usually the **recommended read layer** for the agent.
- **Helper functions/procedures** used for analysis: calendar generators,
  refresh routines, period aggregators.

### Tie-breaker: "who consumes it?"

If an analyst would `SELECT` from it to answer "how much / when / which / trend of …"
→ **include**. If it exists so the app or a pipeline can function (auth, scheduling,
bookkeeping) → **exclude**. When genuinely ambiguous, include it but label its role
clearly and note the ambiguity.

## 3. Extracting semantics per object

### Column meaning
1. `COMMENT ON COLUMN <t>.<c> IS '...'` — most reliable, written by humans.
2. JSONB catalog entry for the field (e.g. `dominio.descricao -> campos -> <c>`).
3. Docstring / doc on the ORM model or transform function.
4. The transform that populates it (`df.get("Source_Name")` → maps source field to
   column, revealing meaning).

### Multi-domain shared fact
When one physical table holds several domains (discriminated by a column like
`dominio_nome`, `type`, `kind`):
- Identify the **discriminator column**.
- Enumerate domains from a `DOMAIN_MAP` constant, a catalog table (`dominio`), or
  distinct values of the discriminator.
- For each domain, list **which columns it actually populates** (from transforms —
  a column unused by a domain should be marked nullable/unused for that domain).
- Derive the **temporal axis** per domain (e.g. `data_evento = data_pagamento |
  data_cambio | data_acao | COALESCE(...)`).
- Infer **currency** per domain (from the domain name suffix, a `currency` param, or
  metadata) and **provider** (from the extraction code that feeds it).

### Views
- State what the view **pre-computes** (forward-fill, derivations, filters, joins).
- Say **when to prefer it** over the base table (continuous series, dedup,
  convenience).
- For materialized views: **snapshot semantics** — it is stale until refreshed;
  document the refresh routine and any prerequisite (e.g. regenerate a dimension
  first).

### Engine-specific caveats (must surface to the agent)
- **Columnar / append-only** (Citus, cstore, ClickHouse MergeTree in some modes): no
  `UPDATE`/`DELETE`; no `CHECK`; limited index types; `ON CONFLICT` restrictions.
- **No CHECK constraints**: validation lives in the application — queries must not
  assume the DB enforces business rules.
- **Snapshot/MV freshness**: the MV is a point-in-time copy.
- **Idempotent functions**: `ON CONFLICT DO NOTHING` — safe to re-run.
- **Schema qualification**: always qualify with the schema name in examples.

## 4. Common pitfalls

- **Don't classify by name alone.** `operations` is processing in InfoBR but could be a
  business table (trades) in a trading system. Verify by reading the table's columns
  and its consumers.
- **Don't invent domains/providers.** If a catalog or `DOMAIN_MAP` exists, use it
  verbatim. If not, derive domains from `SELECT DISTINCT <discriminator>` and say so.
- **Don't copy another project's KB.** Use InfoBR's `knowledge-base.md` only as a
  depth/tone reference; every field, domain, and caveat must come from the target
  project's artifacts.
- **Don't skip the catalog JSONB.** If a metadata catalog exists, it is the single
  best source of per-field semantics — the agent should be taught to query it
  (`SELECT descricao FROM catalog WHERE nome = ?`) before building a query.