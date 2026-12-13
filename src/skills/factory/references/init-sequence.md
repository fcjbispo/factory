# Factory Init Sequence

> Reference for the `factory` skill — how to initialize a Factory project session.

## Step-by-Step Initialization

### Step 1: Receive User Request

The user says something like:

```
"Initialize the MyBacklogManager project"
"Start work on MyCodebase"
"Load Factory context for MyGDriveSync"
```

### Step 2: Discover Factory Root

**Never assume paths.** Follow detection order:

1. **Check environment variables**
   ```bash
   echo $FACTORY_ROOT
   echo $FACTORY_PROJECTS_DIR
   ```

2. **Search for .factory config file**
   ```bash
   # From current directory, walk up until found
   find /path/to/search -name ".factory" -maxdepth 3 2>/dev/null
   ```

3. **Check current directory structure**
   ```bash
   # Look for Factory signatures
   ls docs/INDEX.md docs/GUIDE.md 2>/dev/null && echo "Factory structure detected"
   ```

4. **Ask the user** (last resort)
   ```
   "I need the absolute path to the Factory documentation root
   (the directory containing docs/INDEX.md)."
   ```

### Step 3: Load Documentation (Mandatory Sequence)

Read in this exact order:

| Order | File | Why |
|---|---|---|
| 1 | `docs/INDEX.md` | Master entry point — maps what exists and who reads what |
| 2 | `docs/GUIDE.md` | Documentation conventions and rules |
| 3 | `docs/context/active.md` | Current focus, decisions, blockers (if exists) |
| 4 | `docs/context/progress.md` | Completion status (if exists) |

### Step 4: Identify Role

From the 7 Factory roles, determine which applies:

| You are tasked with... | Your Role |
|---|---|
| Architecture, ADRs, API contracts, DDD | Senior Architect |
| Feature implementation, bug fixes, commits | Full-Stack Developer |
| Data modeling, migrations, query optimization | DB Architect |
| PR review, quality, standards | Code Reviewer |
| Test strategy, automation, release criteria | QA Tester |
| CI/CD, infrastructure, observability | DevOps/SRE |
| Threat modeling, vulnerabilities, compliance | Security Analyst |

### Step 5: Load Role-Specific Docs

Per `docs/INDEX.md` guidance, read the docs assigned to your role.

Example for **Senior Architect**:
- `domain/INDEX.md`
- `domain/context-map.md`
- `architecture/overview.md`
- `adr/INDEX.md`

Example for **Full-Stack Developer**:
- `domain/INDEX.md`
- `architecture/overview.md`
- `api/INDEX.md`
- `design/INDEX.md`

### Step 6: Report Initialization

Confirm to the user:

```
"Project <name> initialized.
Role: <role>
Factory root: <path>
Documentation loaded: INDEX.md, GUIDE.md, [active.md], [progress.md]
Role-specific docs: <list>
Ready to work."
```

## Flowchart

```
┌─────────────────┐
│ User Request    │
└────────┬────────┘
         ▼
┌─────────────────┐
│ Detect Project  │ ← env vars → .factory file → structure → ask
└────────┬────────┘
         ▼
┌─────────────────┐
│ Load INDEX.md   │
│ Load GUIDE.md   │
└────────┬────────┘
         ▼
┌─────────────────┐
│ Load context/   │ ← active.md, progress.md
└────────┬────────┘
         ▼
┌─────────────────┐
│ Identify Role   │
└────────┬────────┘
         ▼
┌─────────────────┐
│ Load Role Docs  │
└────────┬────────┘
         ▼
┌─────────────────┐
│ Confirm Ready   │
└─────────────────┘
```

## Notes

- This sequence is **reentrant** — can be called multiple times per session
- If docs change mid-session, re-run Step 3 to refresh
- The Factory root detection is **idempotent** — same result on repeated calls
- No dependency on any specific agent runtime or model

---

*Factory Init Sequence — v2.0.0*
