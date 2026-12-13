---
name: factory-publish
description: |
  Orchestrate the pre-publication / release checklist for any Factory-documented
  project: security scan (hard gate), docstrings + README, Factory documentation,
  dashboard, knowledge graph, backlog sync, and build/publish. Language- and
  framework-agnostic — detects the project's actual stack (Python/uv, Node/npm,
  Rust/cargo, Go, .NET) and uses the matching build and doc tooling instead of
  assuming Python. Use when the user asks to publish, release, ship, prepare a
  release, run the pre-publication checklist, or build the package/image of a
  Factory project. Triggers: "publish", "release", "ship", "pre-publication",
  "pre-release checklist", "build package", "factory publish".
version: "1.0.0"
author: "FBNet"
license: "MIT"
---

# Factory Publish

Orchestrates the **pre-publication / release checklist** for any
Factory-documented project: security scan, documentation, dashboard, knowledge
graph, backlog sync, and build/publish. The skill is **runtime-agnostic** (works
with any agent that can read files and run shell commands) and
**language-agnostic** (detects the project's real stack instead of assuming
Python).

## When to Use

- The user asks to publish, release, ship, or deliver a Factory-documented project
- Running the pre-publication checklist before tagging a version
- Building the distribution artifact (wheel, tarball, npm package, image, …)
- "factory publish", "release checklist", "prepare for release", "build the package"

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

Once the root is found, use `<project-root>/` as the base for all reads and
builds, and run every build command from inside the project's working
directory (or its virtual environment, for Python).

## Language & Framework Detection

**Never assume Python.** The source checklist is written for a Python/uv
project, but a Factory project may be in any language. Before building or
documenting, detect the stack from the project root:

| Marker file | Language | Build/doc tooling |
|---|---|---|
| `pyproject.toml` | Python | `uv` (if `[tool.uv]`), `poetry` (if `[tool.poetry]`), else `pip` |
| `package.json` | Node.js | `npm` / `pnpm` / `yarn` / `bun` (per lockfile) |
| `Cargo.toml` | Rust | `cargo` |
| `go.mod` | Go | `go` |
| `*.csproj` / `*.sln` | .NET | `dotnet` |

If none match, ask the user which language and package manager the project
uses. Use the matching build and doc commands from
`references/build-matrix.md` — never substitute Python tooling for a non-Python
project.

## Pre-Publication Checklist

Run the steps **in order**. The security scan is a hard gate: a CRITICAL
finding aborts the whole run.

### 0. Security scan (hard gate)

Run the `project-security-scan` skill over the project.

> **ABORT the publishing immediately** if any CRITICAL security trigger is
> detected. Report it to the user and do not proceed to later steps.

### 1. Docstrings & README

Generate/update docstrings and the README using the project's doc skill:

- **Python**: `python-docs` (Google-style docstrings, Zikkaron-style README, MkDocs).
- **Other languages**: use the language's equivalent conventions
  (JSDoc/TypeDoc for Node, `rustdoc` for Rust, `godoc` for Go, XML docs for .NET).

### 2. Factory documentation

Generate/update Factory docs with the `factory` skill — never create Factory
structures by hand; use templates and frontmatter conventions.

### 3. Factory dashboard

Generate/update the project dashboard with the `factory-dashboard` skill.

### 4. Knowledge graph

Update the code knowledge graph:

```bash
graphify update .
```

(If `graphify` is unavailable, skip and note it — do not fake the output.)

### 5. Backlog sync

Sync BacklogManager tickets with the release deliverables and roadmap (when
they exist) using the `factory-backlog-sync` skill.

### 6. Build & publish

Build the distribution artifact and publish it to the builds directory, using
the tooling detected above. See `references/build-matrix.md` for the
per-language commands.

## Rules

1. **Security first.** A CRITICAL security finding aborts publishing. No exceptions.
2. **Detect the stack.** Never assume Python/uv — read the marker files first.
3. **No hardcoded paths.** Use `FACTORY_ROOT`, `FACTORY_PROJECTS_DIR`, and
   `FACTORY_BUILDS_DIR`; documented defaults are fallbacks only.
4. **Run builds from the project directory** (or its virtualenv), not from the
   skill directory.
5. **Run the checklist in order.** Skip a step only when it has nothing to do,
   and say so explicitly.
6. **Report honestly.** State what ran, what was skipped, and any failure.
7. **Runtime-agnostic.** No model-specific logic; the agent's runtime owns model
   allocation.

## References

- `references/build-matrix.md` — per-language build, doc, and publish commands
  (Python/uv canonical path, Node, Rust, Go, .NET) plus the `FACTORY_BUILDS_DIR`
  convention.
