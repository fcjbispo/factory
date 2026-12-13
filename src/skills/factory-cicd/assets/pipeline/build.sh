#!/usr/bin/env bash
# `make build` — constrói os targets SEM publicar (validação local).
set -euo pipefail
cd "$(dirname "$0")/../.."
source "$(dirname "$0")/common.sh"

for t in $(target_names); do
  kind=$(target_field "$t" 'kind')
  case "$kind" in
    docker-image)
      plats=$(target_field "$t" 'platforms[]' | paste -sd, -)
      builder=$(bqd '.docker_builder'); bargs=(); [ -n "$builder" ] && bargs=(--builder "$builder")
      tag_args=()
      while read -r tg; do tag_args+=(-t "$(subst "$tg")"); done < <(target_field "$t" 'tags[]')
      if [[ "$plats" == *","* ]]; then
        # multi-arch: driver docker-container não exporta com --load — valida e descarta
        log "build (sem push, multi-arch): $t [$plats]"
        docker buildx build "${bargs[@]}" \
          -f "$(target_field "$t" 'dockerfile')" --platform "$plats" "${tag_args[@]}" .
      else
        log "build (sem push): $t [$plats]"
        docker buildx build "${bargs[@]}" \
          -f "$(target_field "$t" 'dockerfile')" --platform "$plats" "${tag_args[@]}" --load .
      fi
      ;;
    artifact)
      log "build (sem publish): $t"
      eval "$(target_field "$t" 'build')"
      ;;
    *) fail "kind '$kind' não suportado em $t" ;;
  esac
done
log "build OK"
