---
type: questionnaire
status: draft
round: 1
owner: senior-architect
updated: YYYY-MM-DD
topic: "[short topic name]"
answers_from: []
related: []
---

# Questionnaire — [Topic] (round N)

> **Who writes:** senior-architect. **Who answers:** PO.
> **Language:** this template is in English; the *content* is written in the language the PO answers in. An explicit
> request for another language (a stakeholder, a client) overrides both.
> **Round:** 10 to 15 items. If you need more, this is round N and there is a round N+1.

## Why this round exists

> Two or three lines. What was requested, and what in it the architect cannot resolve from the existing documentation?
> Point at the real reference (a doc, a file, a decision) — never at a vague "the project".

- **Request:** [the PO's sentence, quoted]
- **Derived from:** [link to the previous round, or "first round"]
- **Blocking:** [what cannot start until this is answered]

## How to answer

1. Mark `[x]` in **one** option per item.
2. The option tagged **⭐ Recommended** is the architect's default, with the reason in one line — if you agree, just mark it.
3. If none fits, use the `Other answer:` line. That line is never ignored.
4. Items left blank stay open and come back in the next round.
5. The summary table at the end is for consolidation, not a replacement for marking the items.

---

## Item 1 — [Decision in one line]

> One or two lines of context, with the measured facts that make the choice real. If the item depends on a path,
> a version or an existing file, name it.

- [ ] **(a) ⭐ Recommended** — [option] · [why this one, in one line]
- [ ] **(b)** — [option] · [cost of this one]
- [ ] **(c)** — [option] · [cost of this one]

`Other answer:`

---

## Item 2 — [Decision in one line]

> Same shape. Repeat until 10-15 items. Use a table when the alternatives have more than one dimension.

| Option | Cost | Risk |
|---|---|---|
| (a) | | |
| (b) | | |

- [ ] **(a)** — [option]
- [ ] **(b)** — [option]

`Other answer:`

---

## Item N — [Open question, when the answer cannot be enumerated]

> Some questions have no list of options: the architect does not know the domain well enough yet. Ask it open, in prose.
> Do not invent options to look thorough.

**Question:** [the question]

`Answer:`

---

## Summary of the round

| # | Topic | Answer |
|---|---|---|
| 1 | | |
| 2 | | |

---

## Free notes

> Anything the items do not cover — including where you disagree with what the architect concluded.

## Next round

> Filled when this round closes. Only what is still open.

| Item | Status | Why it is still open |
|---|---|---|
| | pending / discarded | |

## Change history

| Date | Round | Change | By |
|---|---|---|---|
| YYYY-MM-DD | 1 | Created | senior-architect |
