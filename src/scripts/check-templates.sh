#!/usr/bin/env bash
# =============================================================================
# check-templates.sh
# Verifica que todo artefato declarado por um INDEX.md existe de fato, e que
# toda seção entrega um scaffold. Guarda contra o buraco relatado no #27.
#
# Uso: make check-templates   (ou: bash src/scripts/check-templates.sh [dir])
#      [dir] permite apontar para os docs de um projeto:
#      bash scripts/check-templates.sh ~/Dev/Factory/<projeto>/docs
# =============================================================================

set -euo pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/docs/templates}"
[ -d "$ROOT" ] || { echo "templates dir not found: $ROOT" >&2; exit 1; }
ROOT="$(cd "$ROOT" && pwd)"

fail=0

err() { echo "  FALHA   $*"; fail=1; }

# Regra 1 — todo link relativo em um INDEX.md precisa existir.
while IFS= read -r idx; do
  dir=$(dirname "$idx")
  while IFS= read -r target; do
    [ -n "$target" ] || continue
    case "$target" in
      http://*|https://*|mailto:*|\#*) continue ;;
    esac
    target=${target%%#*}
    [ -f "$dir/$target" ] || err "${idx#"$ROOT"/} -> $target"
  done < <(grep -oE '\]\([^)]+\)' "$idx" | sed 's/^](//; s/)$//')
done < <(find "$ROOT" -name INDEX.md | sort)

# Regra 2 — toda seção com INDEX.md precisa entregar algum scaffold.
# A raiz (docs/templates/) é o índice do pacote, não uma seção: fica de fora.
while IFS= read -r dir; do
  [ "$dir" = "$ROOT" ] && continue
  n=$(find "$dir" -maxdepth 1 -type f ! -name 'INDEX.md' | wc -l)
  t=$(find "$dir" -maxdepth 1 -name '_template*' | wc -l)
  if [ "$n" -eq 0 ]; then
    err "${dir#"$ROOT"/}/INDEX.md declara artefatos, mas nenhum scaffold na seção"
  elif [ "$t" -eq 0 ]; then
    echo "  AVISO   ${dir#"$ROOT"/} usa scaffold in-place (sem _template*)"
  fi
done < <(find "$ROOT" -name INDEX.md -printf '%h\n' | sort -u)

echo ""
# Regra 3 — questionário com item em aberto não pode estar `active`.
# Decisão do PO em 2026-12-13 (Questionário 3, item 10). Vale para os
# questionários reais de um projeto; os scaffolds `_template*` ficam de fora.
while IFS= read -r q; do
  case "$(basename "$q")" in _template*) continue ;; esac
  grep -qE '^type: *questionnaire' "$q" || continue
  grep -qE '^status: *(active|ativo)' "$q" || continue
  if grep -qE '^- \[ \]' "$q"; then
    err "${q#"$ROOT"/} está active com item(ns) em aberto"
  fi
done < <(find "$ROOT" -type f -name '*.md')

echo ""
if [ "$fail" -ne 0 ]; then
  echo "check-templates: FALHOU"
  exit 1
fi
echo "check-templates: OK"
