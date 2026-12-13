---
name: factory-backlog-sync
description: |
  Sync backlog items between Factory documentation (.md files) and MyBacklogManager
  (REST API). Use when the user asks to: (1) sync/update the backlog, (2) register
  session achievements, (3) create backlog items in Manager from Factory .md files,
  (4) update status of existing items, (5) list/dashboard the current backlog state,
  (6) reverse items from Manager to Factory .md, (7) "project backlog", (8) "how is
  the backlog". Factory is the source of truth — changes flow Factory → Manager,
  except when the PO explicitly requests the reverse.
version: "2.1.0"
author: "FBNet"
license: "MIT"
---

# Factory Backlog Sync

Synchronizes backlog items between Factory documentation and MyBacklogManager via
REST API. **Factory is the source of truth** — items originate in `.md` files
and are propagated to the Manager.

## Configuration

### Required: URL and token

The API requires **HTTPBearer auth**. `/health` answers without credentials, so it
alone proves nothing — always validate with an authenticated call.

```bash
export FACTORY_BACKLOG_URL="http://yggdrasil.local:8833"
export FACTORY_BACKLOG_TOKEN="..."   # optional if the token file exists
```

If the URL is not set, the skill cannot operate. Ask the user to set it before
proceeding.

### Token resolution (never printed, never in argv)

| Source | Priority | Persistence |
|---|---|---|
| `FACTORY_BACKLOG_TOKEN` (env) | 1st | Session only |
| `~/.ssh/backlogmanager.token` (or `FACTORY_BACKLOG_TOKEN_FILE`) | 2nd | Survives reboot |
| `FACTORY_BACKLOG_TOKEN` in the skill `.env` | 3rd | Persistent, `chmod 600` |
| — | — | Clear error, no prompt |

The scripts never echo the token: `configure.sh` writes it to a `600` temp file and
`curl --config` reads from there, so it does not appear in `ps`, shell history or logs.

### Optional: Persistent Config File

```bash
./scripts/configure.sh
# Saves to ~/.config/skills/factory-backlog-sync/.env

./scripts/configure.sh --show          # View config (token masked)
./scripts/configure.sh --reset         # Clear config
./scripts/configure.sh --test          # /health + authenticated GET /items
./scripts/configure.sh --token-source  # Which source the token came from
```

### Configuration Sources (priority order)

| Source | Priority | Persistence |
|--------|----------|-------------|
| Environment variable (`FACTORY_BACKLOG_URL`) | 1st | Session only |
| `~/.config/skills/factory-backlog-sync/.env` | 2nd | Persistent |
| Interactive prompt | 3rd | Saved to `.env` |
| Default (`http://localhost:8833`) | 4th | - |

## API Base URL

```
BASE_URL: resolved via hybrid config (see above)
```

**Health check** — proves the service is up, and that authentication actually works:

```bash
./scripts/configure.sh --test
#   /health          HTTP 200 (serviço no ar)
#   GET /items       HTTP 200 (autenticado, total=329)
# ✅ Autenticação válida — token lido de /home/<user>/.ssh/backlogmanager.token
```

Exit code `1` when the token is missing or invalid, even though `/health` returned 200.

## Quick Reference

- **Status values**: copied directly from Factory frontmatter; Manager and Factory share the same canonical codes.
- **API endpoints**: Swagger documentation at `${BASE_URL}/docs`

## Factory Project Discovery

**Never assume paths.** Detect the Factory project root dynamically:

1. **Check environment variables**
   ```bash
   echo $FACTORY_ROOT
   echo $FACTORY_PROJECTS_DIR
   ```

2. **Search for `.factory` config file**
   ```bash
   find /path/to/search -name ".factory" -maxdepth 3 2>/dev/null
   ```

3. **Check current directory structure**
   ```bash
   ls docs/INDEX.md docs/GUIDE.md 2>/dev/null && echo "Factory structure detected"
   ```

4. **Ask the user** (last resort)

Once the project root is found, backlog items live in:
```
<project-root>/docs/backlog/
├── issues/
├── improvements/
├── tech-debt/
├── documentation/
├── security/
├── performance/
├── dependencies/
└── data/
```

## Core Workflows

### Workflow 1: Forward Sync — Factory → Manager

Use when the user asks to sync, update, or register the backlog.

**Step 1 — Scan Factory items**
List all `.md` files in `<project-root>/docs/backlog/` recursively across
subdirectories: `issues/`, `improvements/`, `tech-debt/`, `documentation/`,
`security/`, `performance/`, `dependencies/`, `data/`.

**Step 2 — Parse each item**
For each `.md`, extract from YAML frontmatter and body:
- `titulo`: text from H1 (`# Title`)
- `status`: value of `status` field in frontmatter
- `componente`: name of the subdirectory where the file lives, or first item
  from `tags` in frontmatter
- `detalhamento`: copy the `## Descrição` section without adding a status prefix
- `projeto`: Factory project name
- `item`: sequential number (preserve existing if already mapped, or auto-increment)
- `priority`: from frontmatter (P1-P4), include in detalhamento as `[Priority: P1]`

**Step 3 — Check existence in Manager**
Use `GET /items?projeto=<name>` to get all registered items.
For each Factory item, find a match in the Manager by `titulo`
(case-insensitive, trimmed).

**Step 4 — Create or update via REST API**
- **New item** (no match): `POST /items` with JSON body
- **Existing item with different status**: `PATCH /items/{item_id}` with JSON
  body containing only changed fields
- **Existing item with same status**: Skip (already synced)

**Step 5 — Report**
List what was created, updated, or kept: `X created, Y updated, Z unchanged`.

### Workflow 2: Session Achievements

Use when the user asks to register session achievements/conquests.

**Step 1 — Identify achievements**
Ask the user which items were worked on or completed. If the user does not
specify, review the conversation history to identify completed items or
implemented features.

**Step 2 — Locate corresponding items**
For each achievement, find the corresponding `.md` in Factory or the item in
Manager via `GET /items?projeto=<name>`.

**Step 3 — Update status**
- If found in Factory: update frontmatter `status` and `updated` in the `.md`,
  then follow Workflow 1
- If found only in Manager: use `PATCH /items/{item_id}` with the new status
- If not found: offer to create a new item via Workflow 1

**Step 4 — Summary**
Report: "This session: X items completed, Y in progress, Z new items identified."

### Workflow 3: Status Dashboard

Use when the user asks about the current backlog state.

**Step 1 — Collect data via REST API**
- `GET /items/dashboard/stats` for aggregated statistics
- `GET /items?projeto=<name>` for detailed list

**Step 2 — Present**
Show a structured summary with status table and count. Highlight critical
items (P1) not resolved.

### Workflow 4: Reverse Flow — Manager → Factory

Use ONLY when the PO explicitly requests it.

**Step 1 — Identify unsynced items**
List items in Manager (`GET /items`) and compare with existing `.md` files.
Items only in Manager are candidates.

**Step 2 — Generate .md in Factory**
For each candidate item, create a `.md` following the `_template.md`:
- Name: `YYYY-MM-DD-short-title.md`
- Subdirectory: per `componente`
- Fill frontmatter with the unchanged canonical `status` value
- Fill sections from Manager fields

**Step 3 — Refine content**
Expand the description, add initial acceptance criteria, suggest tasks.
Warn the user that content was enriched and request review.

## API Reference (REST)

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/items` | List items (query params: `projeto`, `componente`, `status`, `skip`, `limit`) |
| GET | `/items/{item_id}` | Get specific item |
| POST | `/items` | Create new item |
| PUT | `/items/{item_id}` | Full update |
| PATCH | `/items/{item_id}` | Partial update (preferred) |
| DELETE | `/items/{item_id}` | Remove item |
| GET | `/items/meta/projects` | List projects |
| GET | `/items/meta/components` | List components |
| GET | `/items/meta/statuses` | List valid statuses |
| GET | `/items/dashboard/stats` | Aggregated dashboard |
| GET | `/items/export/csv` | Export CSV |
| POST | `/items/import/csv` | Import CSV |
| DELETE | `/items/admin/clear-all` | Clear all (⚠️ admin) |

### JSON Schemas

**ItemCreate / ItemPartialUpdate:**
```json
{
  "item": 123,
  "projeto": "ProjectName",
  "componente": "issues",
  "titulo": "Item title",
  "detalhamento": "Detailed description...",
  "status": "aberto"
}
```

**ItemResponse:**
```json
{
  "id": 1,
  "item": 123,
  "projeto": "ProjectName",
  "componente": "issues",
  "titulo": "Item title",
  "detalhamento": "Detailed description...",
  "status": "aberto"
}
```

**DashboardStats:**
```json
{
  "total": 57,
  "em_andamento": 3,
  "concluidos": 28,
  "projetos": ["FBNet", "MyGDriveSync", ...],
  "por_status": [
    {"status": "aberto", "count": 24},
    {"status": "em-progresso", "count": 3},
    {"status": "resolvido", "count": 28}
  ]
}
```

### Valid Manager Statuses
- `aberto`
- `em-analise`
- `priorizado`
- `em-progresso`
- `resolvido`
- `rejeitado`
- `suspenso`

### Example calls

Use `scripts/api.sh` — it resolves the token internally and keeps it out of the
command line. Do not call `curl` with the token inline.

```bash
# List items for a project
./scripts/api.sh "/items?projeto=FBNet"

# One item
./scripts/api.sh "/items/334"

# Create item
./scripts/api.sh "/items" POST \
  '{"item":1,"projeto":"FBNet","componente":"issues","titulo":"New bug","status":"aberto"}'

# Update status
./scripts/api.sh "/items/42" PATCH '{"status":"resolvido"}'

# Dashboard
./scripts/api.sh "/items/dashboard/stats"
```

`api.sh` prints the response body and exits `1` on HTTP >= 400, with the status on
stderr. Use `jq` to filter.

> **Note**: there is no `limit` support server-side — `?limit=1` returns the whole
> project list. Filter with `jq` when you need a slice.

## Field Mapping

| Factory .md | Manager field | Notes |
|---|---|---|
| `# Title` (H1) | `titulo` | Truncate if too long |
| Parent folder name | `componente` | issues, improvements, tech-debt, etc. |
| Project name | `projeto` | Extracted from path |
| Frontmatter `status` | `status` | Same canonical Factory code; no mapping |
| `## Descrição` | `detalhamento` | Copied without status prefixes |
| Auto-increment / existing | `item` | Preserve number if already mapped |
| Frontmatter `priority` | detalhamento | `[Priority: P1]` prefix |

## Rules

1. **Never delete Factory items.** If removed from Manager, the .md remains as history.
2. **Preserve item number.** When a Factory item already has `item` in Manager, keep it.
3. **Prefer PATCH over PUT.** Use `PATCH /items/{id}` for partial status changes.
4. **Status is direct.** Copy the canonical Factory status code unchanged.
5. **Conflicts: Factory wins.** Divergent status = Factory prevails.
6. **API must be accessible.** If configured endpoint fails, warn: "MyBacklogManager API offline. Check service connectivity."
7. **REST via `scripts/api.sh`.** All operations go through `scripts/api.sh`, which resolves and carries the bearer token. No local package dependencies. The MCP `backlogmanager` server is an acceptable fallback when no token is available — it is already authenticated.
8. **PO is authority for direct Manager creation.** Items created directly in Manager (via webapp/frontend) are NOT automatically synced to Factory.
9. **Reverse flow only by PO request.** Manager → Factory sync only occurs when PO explicitly requests it.
10. **URL and token required.** `FACTORY_BACKLOG_URL` must be set, and the token must resolve (env → `~/.ssh/backlogmanager.token` → `.env`). No hardcoded URLs or tokens in production. Never print, log or paste the token — `/health` answering 200 is not proof that auth works; `configure.sh --test` is.
