---
type: index
scope: adr
updated: YYYY-MM-DD
---

# ADR — Architecture Decision Records

Record of all significant architectural decisions of the project.
An accepted ADR is never edited — it is replaced by a new ADR.

## Registry

| ID | Title | Status | Date | Supersedes |
|---|---|---|---|---|
| 0001 | [Decision title] | `proposed` | YYYY-MM-DD | — |

## How to use

- To propose a decision: copy `_template.md`, name it `NNNN-title.md` and set status to `proposed`
- To accept: change status to `accepted` after approval from PO and Senior Architect
- To supersede: create a new ADR referencing the previous one, update the old one to `superseded-by: NNNN-new.md`
