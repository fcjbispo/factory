---
type: changelog
status: active
owner: db-architect
updated: YYYY-MM-DD
related:
  - database/schema.md
---

# Schema Change Log

> **Append-only.** Never edit or delete a previous entry — a correction is a new entry.
> One entry per migration that reaches an environment. Newest last.

## How to write an entry

- **Migration** — file name in the source repository, exactly as committed.
- **Impact** — what breaks in code or consumers. `none` is a valid answer; silence is not.
- **Reversible** — if `no`, the rollback plan goes in `Notes`.
- **Environment** — `dev` / `staging` / `production`.

## Entries

### YYYY-MM-DD — [short description]

| Field | Value |
|---|---|
| Migration | `YYYYMMDDHHMM_description.sql` |
| Author | [agent] |
| Environment | dev / staging / production |
| Impact | [what breaks, or none] |
| Reversible | yes / no |
| Downtime | none / [duration] |

**Notes**: [rollback plan, data backfill, what to monitor after applying]
