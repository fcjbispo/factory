#!/usr/bin/env bash
# `make ci` — roda ci.steps (lint/testes/build do projeto). Não publica.
set -euo pipefail
cd "$(dirname "$0")/../.."
# shellcheck source=common.sh
source "$(dirname "$0")/common.sh"

python3 "$(dirname "$0")/validate_build.py" "$BUILD_FILE" \
  || fail "build.yml inválido — corrija antes de continuar"

mapfile -t steps < <(yq -r '.ci.steps[]' "$BUILD_FILE")
[ "${#steps[@]}" -gt 0 ] || fail "ci.steps vazio no $BUILD_FILE"
for cmd in "${steps[@]}"; do
  log "ci: $cmd"
  eval "$cmd"
done
log "ci OK (${#steps[@]} passos)"
