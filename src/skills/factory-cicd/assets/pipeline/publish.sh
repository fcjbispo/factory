#!/usr/bin/env bash
# `make publish` — constrói e publica os targets (sem guard, sem latest).
# Para release completo (guard + latest + manifest): `make release`.
set -euo pipefail
cd "$(dirname "$0")/../.."
source "$(dirname "$0")/common.sh"

results=()
for t in $(target_names); do
  results+=("$(publish_target "$t" publish)")
done
json=$(printf '%s\n' "${results[@]}" | jq -s '.')
# publicar de rotina também registra o manifesto (versão + sha + digest) no
# espelho local — sem ele o espelho fica desatualizado em relação ao registry
write_manifest "$json"
printf '%s\n' "$json" | jq .
