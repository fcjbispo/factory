# Factory Documentation Structure

Reference guide for the expected directory layout and file purposes in a Factory-documented project.

## Root Files

| File | Purpose |
|---|---|
| `dashboard.html` | **Generated** — Visual SPA dashboard (output of the factory-dashboard skill) |
| `.factory` | Optional project config — can contain `name=MyProject`, `src_path=/path/to/code` |

## docs/ Directory

```
docs/
├── INDEX.md              # Master index — project status, scope, map
├── GUIDE.md              # How to use this documentation structure
│
├── architecture/
│   ├── overview.md       # System vision, C4 diagrams, stack, principles
│   ├── components.md     # Component-level details
│   └── ...
│
├── domain/
│   ├── INDEX.md          # Bounded contexts, glossary, domain map
│   ├── context-map.md    # Context dependencies and relationships
│   └── [context]-language.md  # Ubiquitous language per context
│
├── database/
│   ├── INDEX.md
│   ├── schema.md         # DDLs, ER diagrams, conventions
│   └── ...
│
├── api/
│   ├── INDEX.md          # API contract registry
│   └── *.yaml / *.graphql / *.md  # OpenAPI, GraphQL, or event specs
│
├── adr/
│   ├── INDEX.md          # ADR registry
│   ├── _template.md      # ADR template
│   └── NNNN-*.md         # Individual ADRs
│
├── context/
│   ├── active.md         # Current focus, blockers, decisions
│   └── progress.md       # Project status, deliverables, metrics
│
├── design/
│   └── INDEX.md          # Feature specifications
│
├── operations/
│   ├── runbook.md
│   └── deploy.md
│
├── security/
│   ├── INDEX.md
│   └── policies.md
│
├── testing/
│   ├── test-strategy.md
│   └── coverage.md
│
└── decisions/
    └── INDEX.md           # Product/business decisions
```

## Key Conventions

### Frontmatter (all docs)
```yaml
---
type: [document-type]
status: [draft | in-review | active | deprecated]
owner: [role-name]
updated: YYYY-MM-DD
related:
  - path/to/related.md
---
```

### Status Values
- `draft` — Not reviewed
- `in-review` — Under review
- `active` — Approved, current
- `deprecated` — Outdated, replaced

### Document Types
| Type | Description |
|---|---|
| `index` | Registry / directory listing |
| `architecture` | System architecture |
| `domain-index` | Domain overview |
| `adr` | Architecture decision record |
| `api-spec` | API contract |
| `database-schema` | Database documentation |
| `context` | Active context/progress |
| `testing` | Test strategy/plan |

### Naming
- Files: `kebab-case.md`
- Dates in filenames: `YYYY-MM-DD-description.md` for chronological docs
- ADRs: `NNNN-kebab-case.md`

---

*Factory Dashboard — Documentation Structure Reference — v2.0.0*
