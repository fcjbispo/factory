# Build & Publish Matrix

Per-language build and publish commands. Detect the stack first (see SKILL.md)
and use the matching section. All build commands run from the project root or
its virtual environment.

## Builds directory (`FACTORY_BUILDS_DIR`)

Published artifacts are copied to `$FACTORY_BUILDS_DIR/<target>/`:

| Env var | Purpose | Default |
|---|---|---|
| `FACTORY_BUILDS_DIR` | Base directory for published artifacts | `/home/fcjbispo/Dev/Builds` |
| `FACTORY_BUILDS_TARGET` | Override the `<target>` subdirectory | per-language default below |

Default `<target>` mapping (FBNet convention, override with `FACTORY_BUILDS_TARGET`):

| Language | `<target>` |
|---|---|
| Python | `mypy` |
| Node.js | `npm` |

## Python (uv — canonical)

From the project root / virtualenv:

```bash
uv lock && uv sync && rm -f dist/*.whl && uv build --wheel
```

Copy the produced wheel matching the target release version:

```bash
cp dist/<package>-<version>-*.whl "$FACTORY_BUILDS_DIR/mypy/"
```

Then generate API docs (FBPyUtils projects):

```bash
fbpyutils-pydocs
```

If the project uses `poetry` instead of `uv`:

```bash
poetry lock && poetry install && poetry build -f wheel
```

## Node.js (npm — canonical)

From the project root:

```bash
npm ci && npm run build && npm pack
```

Copy the produced tarball:

```bash
cp <package>-<version>.tgz "$FACTORY_BUILDS_DIR/npm/"
```

Swap `npm` for `pnpm`, `yarn`, or `bun` when the lockfile indicates it
(`pnpm-lock.yaml`, `yarn.lock`, `bun.lockb`).

## Rust

```bash
cargo build --release
cp target/release/<binary> "$FACTORY_BUILDS_DIR/<target>/"
```

## Go

```bash
go build -o dist/ ./...
cp dist/<binary> "$FACTORY_BUILDS_DIR/<target>/"
```

## .NET

```bash
dotnet publish -c Release -o dist/
```

## Doc tooling per language

| Language | Docstrings/README skill | API doc generator |
|---|---|---|
| Python | `python-docs` | `fbpyutils-pydocs` (FBPyUtils) or `mkdocs build` |
| Node.js | JSDoc / TypeDoc | `typedoc` |
| Rust | `cargo doc` (rustdoc) | `cargo doc` |
| Go | `godoc` / `go doc` | `go doc` |
| .NET | XML doc comments | `docfx` |
