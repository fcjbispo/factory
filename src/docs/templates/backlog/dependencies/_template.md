---
type: backlog-item
category: dependency
status: open
owner: po
created: YYYY-MM-DD
updated: YYYY-MM-DD
current_version: ""
target_version: ""
eol_date: ""
related: []
---

# [Dependency] Short and descriptive title

> Reviewed monthly. EOL dates are tracked with at least 18 months of advance notice.
> A breaking upgrade that changes architecture is an ADR, not a dependency ticket.

## The dependency

| Field | Value |
|---|---|
| Name | |
| Current version | |
| Target version | |
| Used by | [modules] |
| Why it is there | |
| Maintained | yes / no / unknown (last release: YYYY-MM) |

## Why now

- [ ] Security advisory
- [ ] End of life (date: )
- [ ] Needed feature
- [ ] Blocking another upgrade
- [ ] Housekeeping

## Breaking changes

> Read the changelog and the migration guide. List every breaking change that touches this codebase.

| Change | Affects | Mitigation |
|---|---|---|
| | | |

## Migration plan

1.
2.

**Rollback**: [how to go back to the current version, and what data can be affected]

## Test strategy

> What proves the upgrade is safe. A green build is not enough — name the behaviour you will exercise.

- [ ] Existing suite passes
- [ ] [specific flow] exercised manually or by a test

## History

| Date | Status | By | Note |
|---|---|---|---|
| YYYY-MM-DD | open | po | Item created |
