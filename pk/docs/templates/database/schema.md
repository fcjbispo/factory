---
type: schema
status: draft
owner: db-architect
readers: [fullstack-developer, senior-architect, security-analyst]
updated: YYYY-MM-DD
related:
  - database/changelog.md
  - database/data-policies.md
---

# Data Model — Current State

> Snapshot of the **current** data model. Updated by @db-architect with each migration.
> History lives in [changelog.md](changelog.md) — this file is the state, that file is the log. Never narrate past changes here.

## Entity relationship diagram

```mermaid
erDiagram
    ENTITY_A ||--o{ ENTITY_B : has
    ENTITY_A {
        uuid id PK
        string name
    }
    ENTITY_B {
        uuid id PK
        uuid entity_a_id FK
    }
```

## Entities

### [Entity Name]

> **Purpose**: [what this entity represents, in one sentence]
> **Writer**: [which module or bounded context creates and mutates it]

| Column | Type | Nullable | Default | Constraint | Notes |
|---|---|---|---|---|---|
| id | uuid | no | gen_random_uuid() | PK | |
| created_at | timestamptz | no | now() | | UTC |

## Relationships

| From | To | Cardinality | On delete |
|---|---|---|---|
| | | 1:1 / 1:N / N:N | CASCADE / RESTRICT / SET NULL |

## Indexes

| Table | Index | Type | Justification |
|---|---|---|---|
| | | btree / gin / gist / partial | [the query it serves] |

> An index without a named query is dead weight — delete it.

## Migrations

> Migrations live in the source repository. Reference them here so model and code stay traceable.

| Migration | Applied | Description |
|---|---|---|
| | YYYY-MM-DD | |

## Conventions

- Primary keys: [uuid v7 / bigserial / …]
- Timestamps: `created_at` and `updated_at`, `timestamptz`, UTC
- Soft delete: yes / no — [justification]
- Naming: `snake_case`, plural table names

## Change history

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | db-architect |
