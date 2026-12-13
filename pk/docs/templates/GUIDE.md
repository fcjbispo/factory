---
type: guide
scope: global
updated: YYYY-MM-DD
---

# Project Documentation Guide

This guide defines how to create, update, maintain, and navigate the documentation of this project. It is intended for both humans and AI agents.

---

## Philosophy

This structure was designed for the paradigm of **AI-assisted development**. This implies different principles from traditional documentation:

**1. Machine readability is as important as human readability.**
Documents have structured frontmatter, explicit status, and declared owners. Agents don't "browse" — they search and read. Make the path obvious.

**2. One document = one responsibility.**
Don't mix architectural decisions with feature specifications. Don't mix runbooks with postmortems. Atomic documents are easier to find, update, and replace.

**3. The INDEX.md of each section is the source of truth about what exists.**
Every agent must read the `INDEX.md` of a section before creating a new document to avoid duplication.

**4. Documents have a lifecycle.**
No document is permanent. Every document has a status. `deprecated` or `replaced-by` documents are not deleted — they are marked and remain as history.

**5. Updates are mandatory.**
An outdated document is worse than no document: it misleads agents and humans. If something changed, update or deprecate it.

---

## Frontmatter structure (mandatory in all documents)

Every document must begin with a YAML block:

```yaml
---
type: adr | api-contract | architecture | design | database | runbook | postmortem | threat-model | test-strategy | decision | policy
status: draft | under-review | active | deprecated | replaced-by: [path/to/new-file.md]
owner: senior-architect | fullstack-developer | db-architect | code-reviewer | qa-tester | devops-sre | security-analyst | po
readers: [list of agents that should read this document]
updated: YYYY-MM-DD
related:
  - relative/path/to/related-doc.md
---
```

**Mandatory fields**: `type`, `status`, `owner`, `updated`
**Recommended fields**: `readers`, `related`

---

## Segment guide

### `adr/` — Architecture Decision Records

**What goes here**: significant, high-impact technical decisions that are difficult or costly to reverse.

**What does NOT go here**: product decisions, reversible implementation choices, style preferences.

**When to create an ADR**:
- Technology choice (database, framework, language)
- Architectural pattern definition (microservices vs monolith, event-driven vs request-response)
- Change affecting multiple modules or teams
- Decision that was debated and had alternatives considered

**Naming format**: `NNNN-short-title-in-kebab-case.md` (ex: `0001-database-choice.md`)

**Numbering**: sequential, zero-padded to 4 digits. Never reuse a number.

**ADR states**: `proposed` → `accepted` → `deprecated` | `replaced-by: [adr/NNNN-new.md]`

**Owner**: senior-architect creates and maintains. PO approves high-impact decisions.

---

### `api/` — API Contracts

**What goes here**: formal API specifications (OpenAPI), GraphQL schemas, event/message contracts, webhooks.

**What does NOT go here**: internal function or class documentation (that is code documentation).

**When to create**:
- Before implementing any endpoint or mutation
- When adding domain events to the system
- When exposing integrations with external systems

**Format**: OpenAPI 3.x in YAML for REST. SDL for GraphQL. Structured Markdown for events.

**Critical rule**: the contract is the source of truth. Implementation follows the contract — never the opposite. Divergences between implementation and contract are bugs.

**Owner**: senior-architect defines. fullstack-developer implements. code-reviewer validates compliance.

---

### `architecture/` — System Architecture

**What goes here**: system overview, component description, context/container/component diagrams, data flows, external integrations.

**Subsection `diagrams/`**: store diagrams as code whenever possible (Mermaid, PlantUML, C4) instead of binary images. Images go in `diagrams/assets/`.

**Expected documents**:
- `overview.md`: high-level overview — mandatory, the first document all agents read
- `components.md`: detailed description of each component/module
- `integrations.md`: external systems and how the system interacts with them
- `data-flow.md`: how data flows through the system (optional, depending on complexity)

**Owner**: senior-architect creates and maintains.

---

### `database/` — Database

**What goes here**: entity-relationship model, table/collection description, indexes, access policies, schema changelog.

**Expected documents**:
- `schema.md`: complete description of the current data model
- `changelog.md`: history of all schema changes (append-only, never edit previous entries)
- `indexes.md`: justification for existing indexes (optional, depending on complexity)
- `data-policies.md`: sensitive data classification, retention, LGPD/GDPR

**Owner**: db-architect creates and maintains. security-analyst reviews `data-policies.md`.

---

### `inception/` — Structured Elicitation

**What goes here**: PO→Architect questionnaires and the inception documents they produce.

**Naming format**: rounds are `YYYY-MM-DD-<topic>-q1.md`, `-q2.md`… and the conclusion is `YYYY-MM-DD-<topic>-inception.md`.

**When to create**: whenever a request arrives with ambiguity that the existing documentation cannot resolve — not only for declared inceptions. One topic per chain of rounds.

**Minimum content**: for the questionnaire, the items with a recommended option and an open line, the round summary and what remains open. For the inception, the PO's decisions quoted verbatim, the shape, the out-of-scope, the hypotheses and the effect on existing tickets.

**Rules**: 10 to 15 items per round; answers live in the same file, under the item; unanswered items repeat in the next round; every round is kept as evidence and the inception cites it instead of copying it.

**Runtime questions** (a decision that blocks work already in progress) go to `context/`, using the same template.

**Owner**: senior-architect opens and closes the rounds; PO answers.

---

### `design/` — Feature Specifications

**What goes here**: design document for each feature or significant change, written before implementation.

**Naming format**: `YYYY-MM-DD-name-of-feature.md`

**When to create**: for any feature involving more than one agent or non-trivial design decisions. Simple features (straightforward CRUD) can be implemented directly based on acceptance criteria.

**Minimum content**: context and problem, proposed solution, alternatives considered, impact on existing components, acceptance criteria, testing approach.

**Owner**: senior-architect creates. PO approves. All involved agents read before starting.

---

### `operations/` — Operations

**What goes here**: runbooks, deploy procedures, rollback procedures, incident postmortems.

**`runbook.md`**: living document with all critical operational procedures. Must be executable — real commands, not vague descriptions.

**Subsection `postmortems/`**: one file per incident. Format: `YYYY-MM-DD-name-of-incident.md`. Postmortems are blameless — the focus is on systems, processes, and prevention, never on people.

**Owner**: devops-sre creates and maintains. Postmortems involve all affected agents.

---

### `security/` — Security

**What goes here**: security policies, threat models, record of treated vulnerabilities.

**`policies.md`**: document with all project security policies (authentication, authorization, sensitive data handling, secrets management, etc.). All agents must read.

**Subsection `threat-models/`**: one file per analyzed feature or component. Format: `YYYY-MM-DD-name-of-component.md`.

**Critical rule**: active vulnerabilities do not live in this repository — they are managed in a private channel and reported to the PO. This repository only records already treated vulnerabilities, as history.

**Owner**: security-analyst creates and maintains.

---

### `testing/` — Testing and Quality

**What goes here**: testing strategy, project test pyramid, coverage thresholds, test environments, test data.

**`test-strategy.md`**: central document with the complete strategy. Includes what is tested at each level (unit, integration, e2e), tools used, coverage thresholds, and quality criteria for release.

**Owner**: qa-tester creates and maintains. senior-architect and devops-sre contribute.

---

### `decisions/` — Product and Business Decisions

**What goes here**: decisions made by the PO that impact the product — prioritizations, scope changes, business trade-offs, persona definitions, non-functional requirements.

**What does NOT go here**: technical decisions (go in `adr/`).

**Naming format**: `YYYY-MM-DD-title-of-decision.md`

**Owner**: PO creates and maintains. Agents consult to understand business context.

---

## Scaffold convention

A section ships documentation in one of two shapes. Knowing which one applies is what makes "use the section's template" unambiguous.

**Repetitive artifact → `_template*.md`**
The section has many documents of the same kind, so the scaffold is separate from the artifacts.
Copy it and rename: `_template.md` → `YYYY-MM-DD-short-title.md`.

| Section | Scaffold | Target name |
|---|---|---|
| `adr/` | `_template.md` | `NNNN-short-title.md` |
| `decisions/` | `_template.md` | `YYYY-MM-DD-short-title.md` |
| `design/` | `_template.md` | `YYYY-MM-DD-short-title.md` |
| `backlog/` and every category under it | `_template.md` | `YYYY-MM-DD-short-title.md` |
| `operations/postmortems/` | `_template.md` | `YYYY-MM-DD-short-title.md` |
| `security/threat-models/` | `_template.md` | `YYYY-MM-DD-short-title.md` |
| `domain/` | `_template-bounded-context.md`, `_template-ubiquitous-language.md` | `<context>.md`, `<context>-language.md` |
| `api/` | `_template-rest.yaml`, `_template-graphql.graphql`, `events/_template-event.yaml` | `<name>-api.yaml`, `<name>-api.graphql`, `events/<name>-event.yaml` |
| `inception/` | `_template-questionnaire.md`, `_template-inception.md` | `YYYY-MM-DD-<topic>-q<N>.md`, `YYYY-MM-DD-<topic>-inception.md` |

**Single-instance artifact → scaffold in place, no prefix**
The section has exactly one document of that kind. The scaffold **is** the artifact: fill it where it lives, never rename it.

| File | Why it is single |
|---|---|
| `architecture/overview.md` | one system per project |
| `architecture/components.md` | one component catalogue per project |
| `database/schema.md` | one current data model |
| `database/changelog.md` | one append-only schema log |
| `database/data-policies.md` | one classification and retention policy |
| `operations/runbook.md` | one operational procedure set |
| `security/policies.md` | one security policy |
| `testing/test-strategy.md` | one testing strategy |
| `domain/context-map.md` | one map of bounded contexts |
| `context/active.md`, `context/progress.md` | one current focus, one project log |

`make check-templates` fails when an `INDEX.md` links to a file that does not exist, and when a section with an index ships no scaffold. Run it before opening a PR.

---

## Maintenance rules

**When creating a document**:
1. Use the `_template.md` of the section
2. Fill the frontmatter completely
3. Add the entry in the `INDEX.md` of the section
4. If the document replaces another, update the old one's status to `replaced-by: [new-file.md]`

**When updating a document**:
1. Update the `updated` field in the frontmatter
2. Record what changed in the `## Change history` section
3. If the change is significant, notify the `readers` declared in the frontmatter

**When deprecating a document**:
1. Change `status` to `deprecated` or `replaced-by: [path]`
2. Add a note at the top of the document explaining why it was deprecated
3. DO NOT delete the file

**Review periodicity**:
- `architecture/overview.md`: review every major release
- `adr/`: never edit an accepted ADR — create a new one that replaces it
- `operations/runbook.md`: review after each incident
- `security/policies.md`: review every 6 months or after security incident
- `testing/test-strategy.md`: review when testing strategy changes

---

## Change history of this guide

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | senior-architect |
| 2026-12-13 | Scaffold convention documented; `_template*` vs scaffold in place | senior-architect |
