#!/usr/bin/env bash
# `make release` — guard de release + publish (com :latest) + release.json + espelho.
set -euo pipefail
cd "$(dirname "$0")/../.."
source "$(dirname "$0")/common.sh"

release_guard

results=()
for t in $(target_names); do
  results+=("$(publish_target "$t" release)")
done
json=$(printf '%s\n' "${results[@]}" | jq -s '.')
write_manifest "$json"
printf '%s\n' "$json" | jq .
log "release $(version_get) concluído"
