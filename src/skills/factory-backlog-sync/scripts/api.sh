#!/usr/bin/env bash
# api.sh — chamada autenticada ao MyBacklogManager sem expor o token.
#
# Uso:
#   scripts/api.sh <path> [METHOD] [JSON_BODY]
#
# Exemplos:
#   scripts/api.sh "/items?projeto=Factory"
#   scripts/api.sh "/items/334"
#   scripts/api.sh "/items" POST '{"item":1,"projeto":"X","componente":"core","titulo":"Y","status":"aberto"}'
#   scripts/api.sh "/items/334" PATCH '{"status":"resolvido"}'
#
# O token é resolvido pela mesma ordem do configure.sh e escrito num arquivo 600
# temporário (via `curl --config`), então nunca aparece em argv, em `ps` ou no stdout.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=./configure.sh
. "${SCRIPT_DIR}/configure.sh"

PATH_="$1"
METHOD="${2:-GET}"
BODY="${3:-}"

BASE_URL="$(get_config FACTORY_BACKLOG_URL "Endpoint do MyBacklogManager" "$DEFAULT_URL")"
TOKEN="$(resolve_token)"
if [ -z "$TOKEN" ]; then
  echo "Token ausente: defina FACTORY_BACKLOG_TOKEN, ${TOKEN_FILE} (chmod 600) ou o ${ENV_FILE}." >&2
  exit 1
fi

hdr="$(mktemp)"; body_out="$(mktemp)"
chmod 600 "$hdr" "$body_out"
trap 'rm -f "$hdr" "$body_out"' EXIT
printf 'header = "Authorization: Bearer %s"\n' "$TOKEN" > "$hdr"

if [ -n "$BODY" ]; then
  code=$(curl -sS -o "$body_out" -w '%{http_code}' --max-time 30 --config "$hdr" \
    -X "$METHOD" -H 'Content-Type: application/json' -d "$BODY" "${BASE_URL}${PATH_}" || echo "000")
else
  code=$(curl -sS -o "$body_out" -w '%{http_code}' --max-time 30 --config "$hdr" \
    -X "$METHOD" "${BASE_URL}${PATH_}" || echo "000")
fi

cat "$body_out"
if [ "$code" -ge 400 ] || [ "$code" = "000" ]; then
  echo "" >&2
  echo "HTTP ${code} em ${METHOD} ${PATH_}" >&2
  exit 1
fi
