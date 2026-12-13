---
type: architecture
status: draft
owner: senior-architect
readers: [all]
updated: YYYY-MM-DD
related:
  - architecture/overview.md
  - adr/INDEX.md
---

# Components

> Detail of the module boundaries summarized in [overview.md](overview.md). One section per component.
> If a component cannot be described without naming another component's internals, the boundary is wrong.

## Component map

```mermaid
graph LR
    A[Component A] -->|sync HTTP| B[Component B]
    A -->|event| Q[(Queue)]
    Q --> C[Component C]
```

## Catalogue

| Component | Responsibility | Owns data | Depends on | Owner |
|---|---|---|---|---|
| | | [tables / none] | | |

## [Component Name]

> **Responsibility**: [one sentence — what it does, not how]
> **Contract**: [link to `api/…`]

| Aspect | Detail |
|---|---|
| Runtime | process / container / serverless |
| Data owned | |
| Public interface | |
| Consumed interfaces | |
| Failure behaviour | [what happens when a dependency is down] |

**Invariants**: [what must always hold inside this component]

## Cross-cutting concerns

| Concern | Where it is handled | Note |
|---|---|---|
| Authentication | | |
| Logging | | |
| Configuration | | |
| Error handling | | |

## Change history

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | senior-architect |
