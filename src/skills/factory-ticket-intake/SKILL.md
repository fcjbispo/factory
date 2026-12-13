---
name: factory-ticket-intake
description: |
  Turn loose PO text ("ticket Project: text") into a well-formed backlog item
  in MyBacklogManager: researches the real context (Factory, code,
  cross-session memory), infers classification/component/title, avoids
  duplicates and adds the row to the project INDEX — without executing the
  fix (opening the ticket IS the action). Use when the PO writes
  "ticket ...", asks to "open a ticket" or to "register this in project X's
  backlog". Trigger on: "ticket", "abrir ticket", "registrar no backlog",
  "backlog do projeto", "MyBacklogManager".
version: "1.1.0"
author: "FBNet"
license: "MIT"
---

# Ticket Intake from Chat

Turns loose PO text (`ticket <ProjectName>: <text>`) into **one well-formed
backlog item** for that project, with researched context — not a copy of the
text into the title.

## When to Use

- The PO writes `ticket <ProjectName>: <text>` in chat (accept variations
  with/without the colon).
- Any request to "open a ticket" or "register this in project X's backlog".
- **APPLIES TO EVERYTHING — including production bugs/incidents** — with the
  golden rule: **opening the ticket IS the action**. NEVER fix, mitigate,
  restart, "work around" or act on your own on the subject of the text.
  Execution happens only if the PO EXPLICITLY asks (PO decision, 2026-10-14).
  When in doubt: just the ticket, and ask.

## Flow (7 steps)

1. **Parse** — split `<ProjectName>` from the text. If the format is
   ambiguous, confirm before proceeding.
2. **Does the project exist?** Check the three places:
   - `~/Dev/Projects/<Project>/` (code; the agent's `~/Dev` points to the
     host's real projects directory)
   - `~/Dev/Factory/<Project>/` (Factory docs)
   - `mcp__backlogmanager__backlog_list_projects` (projects that already
     have items)
   If it exists in none of them: **warn and do not create**; ask whether it
   is a new project.
3. **Research context** (what separates this skill from copying text):
   - `~/Dev/Factory/<Project>/docs/` -> `INDEX.md`, `domain/`,
     `architecture/`, `adr/`, `database/`, `context/active.md` +
     `progress.md`, `backlog/INDEX.md`
   - code: `search_files` in `~/Dev/Projects/<Project>/` for terms from the
     text (files, modules, tables, commands mentioned)
   - cross-session memory: `mcp__zikkaron__recall` / `assess_coverage` with
     the terms
   - previous conversations: `session_search` if the text references
     something already discussed
4. **Does something with the same intent already exist?**
   `backlog_list_items(projeto=<Project>)` (and `status=aberto`),
   semantically compared with the text; also check `docs/backlog/INDEX.md`.
   On a duplicate: **warn the PO and ask** before creating (never open
   duplicates on your own).
5. **Infer** (with step 3's context in hand):
   - **classification**: `bug` | `melhoria` | `inception` — or whatever the
     PO explicitly mentions. `inception` = idea/conception that asks for an
     inception document
     (`~/Dev/Contexts/Inceptions/<Project>-<Topic>-Inception.md`); if the
     file does not exist, say so in the details. MyBacklogManager has **no
     type field**: the classification goes on the **first line of the
     details**, in the PO's pattern (e.g. `[Classificação: bug]
     [Prioridade: P1]` — priority only if the PO informed it).
   - **title**: pt-BR, imperative, specific, up to 80 chars, describing the
     ACTION. Observed conventions: `Bug: <description>` for bugs,
     `Refatoração: ...`, `v<version>: ...`, `F1 — <front>` for design phases.
   - **component**: use an existing one from `backlog_list_components`
     (filtered by project). The PO's family is **lowercase English**:
     modular (`webapp`, `cli`, `database`, `api`, `core`, `services`,
     `devops`) or classificatory (`bugfix`, `issues`, `improvements`,
     `tech-debt`, `security`, `data`, `dependencies`, `testing`). No fitting
     component: pick the closest one of that family and say so.
   - **details** (markdown, in the format of the PO's items):
     ```
     [Classificação: bug] [Prioridade: Pn]      <- 1st line: bracket tags

     ## Contexto
     <the problem, with real references: files, ADRs, tables, commits, issues>
     ## Objetivo
     <expected outcome, when it makes sense>
     ## O que fazer
     <concrete steps, naming the modules/files to touch>
     ## Critérios de Aceitação
     <how to validate it is done — the PO's exact nomenclature>
     ```
     Add `## Dependências` when the change touches open items (ids + what
     each one references), and `## Inventário verificado` when the research
     mapped exact files and lines — that is what separates the ticket from a
     copy of the text.
   - **status**: `aberto` (the PO prioritizes later: `aberto -> em-analise ->
     priorizado -> ...`)
   - **item**: the project's next free number (highest existing `item` + 1)
6. **Create** it in MyBacklogManager (it is the PO's live system — do not
   create it in a document only):
   ```json
   tool_call calls=[{
     "name": "mcp__backlogmanager__backlog_create_item",
     "arguments": {"params": {"item": 6, "projeto": "MyMailBoard",
       "componente": "Web", "titulo": "...", "detalhamento": "...",
       "status": "aberto"}}
   }]
   ```
   The response carries `Item created successfully! ID: <n> Item #: <n> ...
   Status: aberto` -> confirm to the PO with **ID, item, component, title**
   (and what was researched).
7. **Traceability** (when the project has Factory docs): add the row to the
   items table of `docs/backlog/INDEX.md` (MCP ID <-> component <-> title),
   as done for MyMailBoard items 171-175.

## When to ask the PO (do not infer in the dark)

- Text too vague to produce a title/acceptance criterion (one objective
  question is enough).
- Project nonexistent in all three places.
- Possible exact or very close duplicate of an open item.
- Text describing several distinct subjects -> propose splitting into N
  items.

## "Confirm the understanding of the title"

When the PO asks for confirmation of understanding instead of ordering the
item opened:

- Do the **research/recon first** and answer with **concrete evidence**
  (`file:line`, path measured by a command, real output) — not a paraphrase
  of the request.
- Say where your reading **diverges** from what he assumed (path quoted from
  memory, variable name, architecture premise) and bring the measured data,
  no beating around the bush.
- **Do not create the ticket in that round.** He confirms first; if his
  answer comes with decisions ("there will be two variables X and Y", "you
  may use only the new model"), then: create it with the final title and the
  decisions recorded.
- When creating after confirmation, keep the request's text **verbatim** in
  `## Contexto` and register his decisions as PO decisions, with what was
  decided and what remains open.

## Iterative refinement (the PO returns to the same request)

The PO's text matures across several messages. When he refines or corrects
something already registered:

- **Update the SAME item** (`backlog_patch_item`, `item_id` = the item ID).
  Never open a second ticket for the same subject, and never leave the item
  with the old/wrong version: it is from it that whoever executes next will
  start.
- Rewrite the affected section **in place** (model, names, precedence)
  instead of appending a correction at the end. While the item is open, the
  details are a living document.
- If the refinement **solves** a point the first line flagged as pending
  (e.g. `[Depende de decisão de arquitetura: sim]`), update the marker and
  move the decision to the PO decisions section. A ticket flagged as
  blocked that is no longer blocked stalls the queue of whoever executes it.
- Record the decision with **his sentence in quotes** in `## Contexto` — it
  is what survives reinterpretations — and rewrite the impacts (precedence,
  acceptance criteria) accordingly.
- `backlog_get_item` after every change (same care as create) and update
  the `docs/backlog/INDEX.md` row when the summary changes.

## Pitfalls (learned in practice)

- **The MCP tool_call requires `name` AND `arguments`** — without `name`
  the call fails with `calls[0] requires a 'name'`. The payload is always
  `{"params": {...}}`.
- **The identifier is `item_id`, not `id`** (`backlog_get_item` and
  `backlog_patch_item`): `id` is rejected by `additionalProperties` —
  "Additional properties are not allowed ('id' was unexpected)".
- **There is no dependency or type field** on the item. Dependencies between
  tickets go in a `## Dependências` section of the details (`#<item>` +
  what that item references that will be affected) and, when the project has
  Factory docs, also in the corresponding row of `docs/backlog/INDEX.md`.
- **A document already `aceito` in Factory (ADR/decision) is not edited** to
  reflect the requested change: record in the details that the revision
  happens in the ticket execution by **supersession** (new document
  referencing the old one, old one marked `substituído-por`), and turn that
  into a step + acceptance criterion. Revising accepted text breaks
  Factory's immutable-ADR rule.
- **The MCP is the live system**: a ticket that exists only in a markdown
  file does not exist for the PO.
- **Do not invent project/component**: confirm with the listing tools
  before creating.
- **Do not duplicate**: compare semantically with open items (the same
  request may use other words).
- **Title x pasted text**: the title summarizes the ACTION to be done; the
  PO's text goes to `## Contexto` as details, not to the title.
- **Context is mandatory**: if there is no reference (file, ADR, table),
  the details must say so explicitly ("no direct reference in code") instead
  of inventing files.
- **NEVER execute the fix on your own** — the skill delivers the ticket;
  execution only with the PO's explicit request, for any classification
  (including production bugs). Do not restart services, do not edit files,
  do not "fix it while at it".
- **Classification**: the MCP has no type field — it goes on the 1st line
  of the details in brackets, in the PO's pattern (`[Classificação: bug]`,
  `[Prioridade: P2]`, `[Débito Técnico]`, `[Origem: ...]`).
- **Components**: follow the project's existing ones; the PO's family is
  lowercase English (`webapp`, `cli`, `database`, `security`, `bugfix`,
  `issues`, `improvements`, `tech-debt`). Avoid inventing new components
  without need.
- **Inception**: when the classification is `inception`, reference
  `~/Dev/Contexts/Inceptions/<Project>-<Topic>-Inception.md` (or record
  that it is missing).
- **Frontmatter YAML** (when editing skills): `description` needs quotes
  when it contains `:`.

## Verification before answering

- [ ] Item actually created (`Item created successfully` + ID in the MCP
      response)
- [ ] After creating **or changing**, re-read with `backlog_get_item`:
      confirms the fields (especially a long `detalhamento`) actually
      persisted, instead of trusting the "successfully" of the write itself
- [ ] `projeto`/`componente`/`titulo` match what was requested
- [ ] No duplicate item opened by mistake
- [ ] If applicable, the project's `docs/backlog/INDEX.md` updated
