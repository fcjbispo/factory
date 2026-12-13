#!/usr/bin/env bash
# configure.sh — resolve a configuração da skill factory-backlog-sync.
#
# Contrato de saída (usado pelo SKILL.md):
#   sem argumentos  → imprime FACTORY_BACKLOG_URL=<url>
#   --show          → mostra a configuração ativa (nunca o token)
#   --reset         → remove o .env
#   --test          → valida /health E uma chamada autenticada de verdade
#
# O token NUNCA é impresso, nunca entra em argv e nunca é gravado pelo script.
# Ordem de resolução: FACTORY_BACKLOG_TOKEN (env) → ~/.ssh/backlogmanager.token
#                     → ~/.config/skills/factory-backlog-sync/.env → erro
set -euo pipefail

SKILL_NAME="factory-backlog-sync"
CONFIG_DIR="${HOME}/.config/skills/${SKILL_NAME}"
ENV_FILE="${CONFIG_DIR}/.env"
TOKEN_FILE="${FACTORY_BACKLOG_TOKEN_FILE:-${HOME}/.ssh/backlogmanager.token}"
DEFAULT_URL="http://localhost:8833"

load_env_file() {
  if [ -f "$ENV_FILE" ]; then set -a; . "$ENV_FILE"; set +a; return 0; fi
  return 1
}

save_env_file() {
  mkdir -p "$CONFIG_DIR"; chmod 700 "$CONFIG_DIR"
  local key="$1" value="$2"
  if [ -f "$ENV_FILE" ]; then
    grep -v "^${key}=" "$ENV_FILE" > "${ENV_FILE}.tmp" 2>/dev/null || true
    mv "${ENV_FILE}.tmp" "$ENV_FILE" 2>/dev/null || true
  fi
  echo "${key}=${value}" >> "$ENV_FILE"
  chmod 600 "$ENV_FILE"
}

get_config() {
  local var_name="$1" description="$2" default_value="$3"
  local value="${!var_name:-}"
  if [ -n "$value" ]; then echo "$value"; return 0; fi
  load_env_file >/dev/null 2>&1 || true
  value="${!var_name:-}"
  if [ -n "$value" ]; then echo "$value"; return 0; fi
  if [ -t 0 ] && [ -t 1 ]; then
    echo "Configuração da skill '${SKILL_NAME}'" >&2
    echo "${description}" >&2
    if [ -n "$default_value" ]; then read -rp "Valor [${default_value}]: " value
    else read -rp "Valor: " value; fi
    value="${value:-$default_value}"
  else
    value="$default_value"
  fi
  if [ -n "$value" ]; then save_env_file "$var_name" "$value"; fi
  echo "$value"
}

# Resolve o token sem prompt e sem eco. A ordem é a decidida pelo PO em 2026-12-13.
resolve_token() {
  local value="${FACTORY_BACKLOG_TOKEN:-}"
  if [ -z "$value" ] && [ -r "$TOKEN_FILE" ]; then
    value="$(tr -d '[:space:]' < "$TOKEN_FILE")"
  fi
  if [ -z "$value" ]; then
    load_env_file >/dev/null 2>&1 || true
    value="${FACTORY_BACKLOG_TOKEN:-}"
  fi
  printf '%s' "$value"
}

token_source() {
  if [ -n "${FACTORY_BACKLOG_TOKEN:-}" ]; then echo "FACTORY_BACKLOG_TOKEN (env)"; return; fi
  if [ -r "$TOKEN_FILE" ] && [ -n "$(tr -d '[:space:]' < "$TOKEN_FILE")" ]; then echo "$TOKEN_FILE"; return; fi
  if load_env_file >/dev/null 2>&1 && [ -n "${FACTORY_BACKLOG_TOKEN:-}" ]; then echo "$ENV_FILE"; return; fi
  echo "ausente"
}

# Escreve o header num arquivo 600 para o token não aparecer em `ps`/argv.
curl_with_token() {
  local url="$1" token="$2" out="$3" timeout="${4:-10}"
  local hdr status
  hdr="$(mktemp)"; chmod 600 "$hdr"
  printf 'header = "Authorization: Bearer %s"\n' "$token" > "$hdr"
  status=$(curl -sS -o "$out" -w '%{http_code}' --max-time "$timeout" --config "$hdr" "$url" 2>/dev/null || echo "000")
  rm -f "$hdr"
  printf '%s' "$status"
}

test_api() {
  local base="$1" token="$2" timeout="${3:-10}"
  local health body status

  health=$(curl -sS -o /dev/null -w '%{http_code}' --max-time "$timeout" "${base}/health" 2>/dev/null || echo "000")
  case "$health" in
    200) echo "  /health          HTTP 200 (serviço no ar)" ;;
    000) echo "❌ Não foi possível conectar em ${base} (serviço offline?)"; return 1 ;;
    *)   echo "❌ /health respondeu HTTP ${health} — serviço degradado"; return 1 ;;
  esac

  if [ -z "$token" ]; then
    echo "❌ Token ausente. Defina FACTORY_BACKLOG_TOKEN, crie ${TOKEN_FILE} (chmod 600)"
    echo "   ou grave FACTORY_BACKLOG_TOKEN no ${ENV_FILE}."
    echo "   O /health responde sem autenticação — por isso ele sozinho não prova nada."
    return 1
  fi

  body="$(mktemp)"; chmod 600 "$body"
  status=$(curl_with_token "${base}/items?limit=1" "$token" "$body" "$timeout")
  if [ "$status" = "200" ]; then
    local total
    total=$(grep -o '"total":[0-9]*' "$body" | head -1 | cut -d: -f2)
    echo "  GET /items       HTTP 200 (autenticado${total:+, total=${total}})"
    echo "✅ Autenticação válida — token lido de $(token_source)"
    rm -f "$body"
    return 0
  fi
  rm -f "$body"
  case "$status" in
    401|403) echo "  GET /items       HTTP ${status} — token inválido ou expirado"; return 1 ;;
    000)     echo "  GET /items       sem resposta"; return 1 ;;
    *)       echo "  GET /items       HTTP ${status}"; return 1 ;;
  esac
}

show_config() {
  echo "Configurações ativas para skill '${SKILL_NAME}':"
  echo "  Diretório: ${CONFIG_DIR}"
  echo "  Arquivo .env: ${ENV_FILE}"
  echo "  Token: ${TOKEN_FILE}"
  echo ""
  if load_env_file >/dev/null 2>&1; then
    echo "Variáveis salvas:"
    sed -E 's/^(FACTORY_BACKLOG_TOKEN)=.*/\1=<oculto>/' "$ENV_FILE" | sed 's/^/  /'
  else
    echo "  (nenhum arquivo .env encontrado)"
  fi
  echo ""
  echo "Token em uso: $(token_source)"
}

reset_config() {
  if [ -f "$ENV_FILE" ]; then rm -f "$ENV_FILE"; echo "Configurações removidas: ${ENV_FILE}"
  else echo "Nenhuma configuração para remover."; fi
}

if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  case "${1:-}" in
    --show) show_config ;;
    --reset) reset_config ;;
    --test)
      BASE_URL="$(get_config FACTORY_BACKLOG_URL "Endpoint do MyBacklogManager" "$DEFAULT_URL")"
      test_api "$BASE_URL" "$(resolve_token)"
      ;;
    --token-source) token_source ;;
    *) FACTORY_BACKLOG_URL="$(get_config FACTORY_BACKLOG_URL "Endpoint do MyBacklogManager" "$DEFAULT_URL")"; echo "FACTORY_BACKLOG_URL=${FACTORY_BACKLOG_URL}" ;;
  esac
fi
