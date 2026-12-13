---
type: backlog-item
category: data
status: open
owner: po
created: YYYY-MM-DD
updated: YYYY-MM-DD
risk: medium
environment: staging
related:
  - database/schema.md
  - database/changelog.md
---

# [Data] Short and descriptive title

> Covers migrations, backfills, backups and retention. **Data loss is a P1 incident**, always.
> A migration without a tested rollback is not ready, whatever the deadline says.

## Operation

| Field | Value |
|---|---|
| Type | migration / backfill / backup / restore / retention / partition |
| Environment | dev / staging / production |
| Table(s) | |
| Estimated rows affected | |
| Estimated duration | |
| Downtime | none / [duration] |

## Risk

| Risk | Probability | Consequence | Mitigation |
|---|---|---|---|
| Data loss | | | |
| Lock contention | | | |
| Irreversible change | | | |
| PII exposure | | | |

## Plan

1. Backup: [command, destination, verification]
2. Apply: [command]
3. Validate: [query that proves the result]
4. Cleanup: [what to remove afterwards]

## Rollback

> Exact commands. If the rollback is "restore the backup", say how long the restore takes.

```sql
-- [rollback]
```

## Validation

```sql
-- [query that must return 0 rows / the expected count]
```

## Retention impact

> Does this touch data classified as `confidential` or `restricted`? See `database/data-policies.md`.

## History

| Date | Status | By | Note |
|---|---|---|---|
| YYYY-MM-DD | open | po | Item created |
