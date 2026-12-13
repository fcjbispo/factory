#!/usr/bin/env bash
# =============================================================================
# factory-init.sh
# Gerenciador de projetos Factory.
#
# Código-fonte vive em PROJECTS_DIR/<projeto>/
# Documentação e config vivem em FACTORY_ROOT/<projeto>/
# A ponte entre os dois é /add-dir dentro da sessão Claude Code.
#
# Uso:
#   ./factory-init.sh agents                        instala agentes globalmente
#   ./factory-init.sh new     <nome>                novo projeto do zero
#   ./factory-init.sh adopt   <nome> [--mode=full|coexist]  projeto existente
#   ./factory-init.sh work    <nome>                imprime o comando de sessão
#   ./factory-init.sh list                          lista projetos registrados
#   ./factory-init.sh shell-setup                   gera função shell para .bashrc/.zshrc
#   ./factory-init.sh update [--version=X.Y.Z] [--dry-run]  atualiza arquivos do framework
#   ./factory-init.sh sync   <nome> [--dry-run]  propaga mudanças de templates para projeto
#   ./factory-init.sh help
#
# Execute sempre a partir de FACTORY_ROOT/.
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuração
# ---------------------------------------------------------------------------
FACTORY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Build artifacts hardcode FACTORY_VERSION; a source checkout reads VERSION.
FACTORY_VERSION="dev"
[ -f "$FACTORY_ROOT/VERSION" ] && FACTORY_VERSION="$(tr -d '[:space:]' < "$FACTORY_ROOT/VERSION")"
FACTORY_REPO="${FACTORY_REPO:-fcjbispo/factory}"
# master is the validated line and may lag behind; the release line carries the latest build.
FACTORY_RELEASE_REF="${FACTORY_RELEASE_REF:-v1.4.0}"
PROJECTS_DIR="${FACTORY_PROJECTS_DIR:-$HOME/Dev/Projects}"
TEMPLATES_DIR="$FACTORY_ROOT/docs/templates"
AGENTS_DIR="$FACTORY_ROOT/docs/agents"
GLOBAL_AGENTS_DIR="$HOME/.claude/agents"
# shellcheck disable=SC2034
GLOBAL_COMMANDS_DIR="$HOME/.claude/commands"
# GLOBAL_COMMANDS_DIR: reserved for future global Claude Code commands (unused in v1.3.0)
CONFIG_FILE=".factory"

# factory-body-cut
# ---------------------------------------------------------------------------
# Localization
# Load locale file if present; fall back to English defaults.
# ---------------------------------------------------------------------------
LOCALE_DIR="$FACTORY_ROOT/locales"
FACTORY_LANG="${FACTORY_LANG:-en}"
LOCALE_FILE="$LOCALE_DIR/${FACTORY_LANG}.env"

if [ -f "$LOCALE_FILE" ]; then
  # shellcheck source=/dev/null
  set -a; . "$LOCALE_FILE"; set +a
else
  # English defaults — only where the embedded locale left a value unset.
  : "${i18n_label_info:=info}"
  : "${i18n_label_ok:=ok}"
  : "${i18n_label_warn:=warn}"
  : "${i18n_label_error:=error}"
  : "${i18n_error_not_found:=Templates not found in}"
  : "${i18n_error_config_not_found:=Project not found}"
  : "${i18n_error_src_not_found:=Source code not found}"
  : "${i18n_error_version:=Could not determine version}"
  : "${i18n_error_network:=Failed to fetch from network}"
  : "${i18n_error_github:=Could not read the factory repository}"
fi

# ---------------------------------------------------------------------------
# Utilitários
# ---------------------------------------------------------------------------
info()    { echo "  [$i18n_label_info]    $*"; }
success() { echo "  [$i18n_label_ok]      $*"; }
warn()    { echo "  [$i18n_label_warn]   $*"; }
error()   { echo "  [$i18n_label_error]    $*" >&2; exit 1; }
divider() { printf "\n%s\n\n" "$i18n_divider_char"; }

require_templates() {
  [ -d "$TEMPLATES_DIR" ] || error "$i18n_error_not_found $TEMPLATES_DIR"
}

_version_cmp() {
  local v1="$1" v2="$2"
  local -a a1 a2
  IFS='.' read -ra a1 <<< "$v1"
  IFS='.' read -ra a2 <<< "$v2"
  for i in 0 1 2; do
    local n1="${a1[i]:-0}" n2="${a2[i]:-0}"
    ((n1 > n2)) && return 1
    ((n1 < n2)) && return 2
  done
  return 0
}

_is_framework_file() {
  local f="$1"
  case "$f" in
    factory-init.sh|VERSION|AGENTS.md|README.md) return 0 ;;
    docs/*|guides/*|skills/*|scripts/*|locales/*) return 0 ;;
  esac
  return 1
}

_fetch_latest_version() {
  local version=""

  # Public repo: plain curl first, gh as fallback for rate limits.
  version=$(curl -fsSL "https://raw.githubusercontent.com/${FACTORY_REPO}/${FACTORY_RELEASE_REF}/src/VERSION" 2>/dev/null | tr -d '[:space:]') || true
  if [ -z "$version" ] && command -v gh >/dev/null 2>&1; then
    version=$(gh api "repos/${FACTORY_REPO}/contents/src/VERSION?ref=${FACTORY_RELEASE_REF}" --jq '.content' 2>/dev/null \
      | base64 -d 2>/dev/null | tr -d '[:space:]') || true
  fi

  [ -n "$version" ] || error "$i18n_error_version ($i18n_error_network)"
  REMOTE_TAG="v${version}"
  REMOTE_TARBALL_URL="https://raw.githubusercontent.com/${FACTORY_REPO}/${FACTORY_RELEASE_REF}/dist/factory-${version}.${FACTORY_LANG}.tar.gz"
}

_fetch_specific_release() {
  local target_ver="$1"
  REMOTE_TAG="v${target_ver}"
  # Tag ref, because dist/ on master only carries the latest build.
  REMOTE_TARBALL_URL="https://raw.githubusercontent.com/${FACTORY_REPO}/${REMOTE_TAG}/dist/factory-${target_ver}.${FACTORY_LANG}.tar.gz"
  curl -fsSLI "$REMOTE_TARBALL_URL" >/dev/null 2>&1 || \
    error "Release ${REMOTE_TAG} (${FACTORY_LANG}) não encontrado em github.com/${FACTORY_REPO}"
}

config_get() {
  local project_dir="$1" key="$2"
  local config="$project_dir/$CONFIG_FILE"
  [ -f "$config" ] || return 1
  grep "^${key}=" "$config" | cut -d'=' -f2-
}

config_set() {
  local project_dir="$1" key="$2" value="$3"
  local config="$project_dir/$CONFIG_FILE"
  touch "$config"
  if grep -q "^${key}=" "$config" 2>/dev/null; then
    sed -i "s|^${key}=.*|${key}=${value}|" "$config" 2>/dev/null || \
    sed -i '' "s|^${key}=.*|${key}=${value}|" "$config"
  else
    echo "${key}=${value}" >> "$config"
  fi
}

# ---------------------------------------------------------------------------
# Cria o comando /factory-init dentro do projeto
# Permite usar /factory-init dentro do Claude Code para
# carregar os docs da Factory sem precisar lembrar o caminho
# ---------------------------------------------------------------------------
_create_project_command() {
  local project_name="$1"
  local factory_dir="$FACTORY_ROOT/$project_name"
  local src_path="$2"
  local commands_dir="$src_path/.claude/commands"

  mkdir -p "$commands_dir"

  cat > "$commands_dir/factory-init.md" << EOF
Adicione a documentação Factory ao contexto desta sessão executando:

/add-dir $factory_dir/docs

Após o comando ser aceito, leia os seguintes arquivos em sequência:
1. docs/INDEX.md — mapa da documentação e responsabilidades
2. docs/context/active.md — foco atual e próximos passos (se existir)
3. docs/context/progress.md — status do projeto (se existir)
4. docs/architecture/overview.md — visão do sistema

Confirme que os arquivos foram lidos e informe o estado atual do projeto
com base no que encontrou.
EOF

  success "Command /factory-init created in $commands_dir/"
}

# ---------------------------------------------------------------------------
# Instala agentes globalmente
# ---------------------------------------------------------------------------
cmd_agents() {
  info "$i18n_info_installing $GLOBAL_AGENTS_DIR ..."
  mkdir -p "$GLOBAL_AGENTS_DIR"
  local count=0
  for agent in "$AGENTS_DIR"/*.md; do
    local filename
    filename=$(basename "$agent")
    [ "$filename" = "README.md" ] && continue
    [ -f "$GLOBAL_AGENTS_DIR/$filename" ] && warn "$i18n_warn_overwriting: $filename"
    cp "$agent" "$GLOBAL_AGENTS_DIR/$filename"
    success "Instalado: $filename"
    ((count++)) || true
  done
  divider
  success "$count $i18n_success_installed in $GLOBAL_AGENTS_DIR"
  info "Check with: claude agents"
}

# ---------------------------------------------------------------------------
# Monta estrutura Factory/<projeto>/ e cria AGENTS.md e comando em src
# ---------------------------------------------------------------------------
_setup_factory_project() {
  local project_name="$1" src_path="$2" today="$3"
  local factory_dir="$FACTORY_ROOT/$project_name"

  mkdir -p "$factory_dir/docs"
  cp -r "$TEMPLATES_DIR/." "$factory_dir/docs/"
  success "docs/ structure created in Factory/$project_name/"

  sed -i "s/\[NOME DO PROJETO\]/$project_name/g" "$factory_dir/docs/INDEX.md" 2>/dev/null || \
    sed -i '' "s/\[NOME DO PROJETO\]/$project_name/g" "$factory_dir/docs/INDEX.md"
  sed -i "s/YYYY-MM-DD/$today/g" "$factory_dir/docs/INDEX.md" 2>/dev/null || \
    sed -i '' "s/YYYY-MM-DD/$today/g" "$factory_dir/docs/INDEX.md"

  config_set "$factory_dir" "name"     "$project_name"
  config_set "$factory_dir" "src_path" "$src_path"
  config_set "$factory_dir" "created"  "$today"
  success "Config salva em Factory/$project_name/.factory"

  cat > "$src_path/AGENTS.md" << EOF
# $project_name

## Documentação
A documentação deste projeto é gerenciada pelo framework Factory.
Localização: $factory_dir/docs/

## Como carregar o contexto Factory nesta sessão
Execute o comando do framework no seu agente:
  /factory-init

Ou adicione manualmente ao contexto:
  $factory_dir/docs

Após carregar, leia docs/INDEX.md e docs/context/active.md.

## Padrões deste projeto
- Documentos: Markdown com frontmatter YAML
- Commits: Conventional Commits
- Branches: feat/, fix/, chore/, docs/
EOF
  success "AGENTS.md criado em $src_path/"

  # Shim para agentes que ainda procuram CLAUDE.md (Claude Code < 2.1.277).
  echo '@AGENTS.md' > "$src_path/CLAUDE.md"
  success "CLAUDE.md criado como shim de AGENTS.md"

  _create_project_command "$project_name" "$src_path"
}

# ---------------------------------------------------------------------------
# Novo projeto do zero
# ---------------------------------------------------------------------------
cmd_new() {
  local project_name="${1:-}"
  [ -n "$project_name" ] || error "Usage: factory-init.sh new <name>"

  local factory_dir="$FACTORY_ROOT/$project_name"
  local src_path="$PROJECTS_DIR/$project_name"
  local today
  today=$(date +%Y-%m-%d)

  [ -d "$factory_dir" ] && error "Already exists in Factory: $factory_dir"
  [ -d "$src_path"    ] && error "Already exists in Projects: $src_path"

  require_templates

  info "Criando projeto: $project_name"
  info "  Factory : $factory_dir"
  info "  Código  : $src_path"

  mkdir -p "$src_path"
  _setup_factory_project "$project_name" "$src_path" "$today"

  divider
  success "Projeto '$project_name' criado."
  _print_next_steps "$project_name" "$src_path" "$factory_dir" "new"
}

# ---------------------------------------------------------------------------
# Integra projeto existente
# ---------------------------------------------------------------------------
cmd_adopt() {
  local project_name="${1:-}"
  local mode="full"

  for arg in "$@"; do
    case $arg in
      --mode=full)    mode="full"    ;;
      --mode=coexist) mode="coexist" ;;
    esac
  done

  [ -n "$project_name" ] || error "Usage: factory-init.sh adopt <name> [--mode=full|coexist]"

  local factory_dir="$FACTORY_ROOT/$project_name"
  local src_path="$PROJECTS_DIR/$project_name"
  local today
  today=$(date +%Y-%m-%d)

  [ -d "$src_path" ] || error "$i18n_error_src_not_found: $src_path"
  require_templates

  info "Integrando: $project_name  |  modo: $mode"

  mkdir -p "$factory_dir"

  case $mode in
    full)
      if [ -d "$src_path/docs" ]; then
        cp -r "$src_path/docs" "$factory_dir/docs-legado"
        warn "docs/ existente copiado para Factory/$project_name/docs-legado/"
      fi

      _setup_factory_project "$project_name" "$src_path" "$today"

      cat >> "$src_path/AGENTS.md" << EOF

## Documentação legada
Arquivada em: $factory_dir/docs-legado/
Consulte para contexto histórico. Toda nova documentação vai em docs/ (via /factory-init).
EOF
      config_set "$factory_dir" "mode" "full"
      divider
      success "Projeto '$project_name' adotado (migração completa)."
      _print_next_steps "$project_name" "$src_path" "$factory_dir" "full"
      ;;

    coexist)
      _setup_factory_project "$project_name" "$src_path" "$today"
      config_set "$factory_dir" "mode" "coexist"

      cat >> "$src_path/AGENTS.md" << EOF

## Modo convivência
- Documentação nova   → docs/ (via /factory-init)
- Documentação legada → $src_path/docs/ (somente leitura para contexto)

Em caso de conflito, Factory docs/ prevalece.
Para encerrar convivência: factory-init.sh adopt $project_name --mode=full
EOF
      divider
      success "Projeto '$project_name' adotado (convivência)."
      _print_next_steps "$project_name" "$src_path" "$factory_dir" "coexist"
      ;;
  esac
}

# ---------------------------------------------------------------------------
# Adiciona o comando /factory-init a um projeto já existente
# sem precisar recriar toda a estrutura
# ---------------------------------------------------------------------------
cmd_add_command() {
  local project_name="${1:-}"
  [ -n "$project_name" ] || error "Usage: factory-init.sh add-command <name>"

  local factory_dir="$FACTORY_ROOT/$project_name"
  local src_path
  src_path=$(config_get "$factory_dir" "src_path") || \
    error "Project not found. Run 'factory-init.sh list'."

  [ -d "$src_path" ] || error "$i18n_error_src_not_found: $src_path"

  _create_project_command "$project_name" "$src_path"
  divider
  success "Comando /factory-init adicionado a '$project_name'."
  echo "  Use dentro do Claude Code: /factory-init"
  echo ""
}

# ---------------------------------------------------------------------------
# Imprime o comando de sessão
# ---------------------------------------------------------------------------
cmd_work() {
  local project_name="${1:-}"
  [ -n "$project_name" ] || error "Usage: factory-init.sh work <name>"

  local factory_dir="$FACTORY_ROOT/$project_name"
  local src_path
  src_path=$(config_get "$factory_dir" "src_path") || \
    error "Project not found. Run 'factory-init.sh list'."

  [ -d "$src_path" ] || error "$i18n_error_src_not_found: $src_path"

  echo ""
  echo "  Inicie a sessão na pasta do projeto:"
  echo ""
  echo "  cd $src_path"
  echo "  claude   (ou o comando do seu provedor)"
  echo ""
  echo "  Dentro do Claude Code, execute:"
  echo "  /factory-init"
  echo ""
}

# ---------------------------------------------------------------------------
# Lista projetos registrados
# ---------------------------------------------------------------------------
cmd_list() {
  echo ""
  printf "  %-25s %-10s %-12s %s\n" "PROJETO" "MODO" "CRIADO" "CÓDIGO"
  printf "  %-25s %-10s %-12s %s\n" "-------" "----" "------" "------"

  local found=0
  for factory_dir in "$FACTORY_ROOT"/*/; do
    [ -f "$factory_dir/$CONFIG_FILE" ] || continue
    local name mode created src_path
    name=$(    config_get "$factory_dir" "name"     2>/dev/null || echo "—")
    mode=$(    config_get "$factory_dir" "mode"     2>/dev/null || echo "full")
    created=$( config_get "$factory_dir" "created"  2>/dev/null || echo "—")
    src_path=$(config_get "$factory_dir" "src_path" 2>/dev/null || echo "—")
    printf "  %-25s %-10s %-12s %s\n" "$name" "$mode" "$created" "$src_path"
    ((found++)) || true
  done

  [ $found -eq 0 ] && echo "  Nenhum projeto registrado ainda."
  echo ""
}

# ---------------------------------------------------------------------------
# Gera bloco de função shell para .bashrc / .zshrc
# ---------------------------------------------------------------------------
cmd_shell_setup() {
  cat << SHELL_BLOCK

# ── Factory shell integration ─────────────────────────────────────────────
# Cole este bloco no seu ~/.bashrc ou ~/.zshrc e recarregue:
#   source ~/.bashrc   (ou ~/.zshrc)

export FACTORY_ROOT="$FACTORY_ROOT"
export FACTORY_PROJECTS_DIR="$PROJECTS_DIR"

factory() {
  local cmd="\${1:-help}"
  case "\$cmd" in
    work)
      local project="\${2:-}"
      [ -n "\$project" ] || { echo "Uso: factory work <projeto>"; return 1; }
      local factory_dir="\$FACTORY_ROOT/\$project"
      local config="\$factory_dir/.factory"
      [ -f "\$config" ] || { echo "Projeto '\$project' não encontrado."; return 1; }
      local src_path
      src_path=\$(grep "^src_path=" "\$config" | cut -d'=' -f2-)
      [ -d "\$src_path" ] || { echo "Código não encontrado: \$src_path"; return 1; }
      echo ""
      echo "  projeto : \$project"
      echo "  código  : \$src_path"
      echo ""
      echo "  Dentro do Claude Code execute: /factory-init"
      echo ""
      cd "\$src_path"
      ;;
    *)
      "\$FACTORY_ROOT/factory-init.sh" "\$@"
      ;;
  esac
}
# ─────────────────────────────────────────────────────────────────────────
SHELL_BLOCK
}

# ---------------------------------------------------------------------------
# Atualiza arquivos do framework a partir de GitHub Release
# ---------------------------------------------------------------------------
cmd_update() {
  local target_version="" dry_run=false

  for arg in "$@"; do
    case $arg in
      --version=*) target_version="${arg#--version=}" ;;
      --dry-run)    dry_run=true ;;
    esac
  done

  command -v curl >/dev/null 2>&1 || error "curl is required for update"
  command -v tar  >/dev/null 2>&1 || error "tar is required for update"

  info "Versão instalada: $FACTORY_VERSION"

  if [ -n "$target_version" ]; then
    _fetch_specific_release "$target_version"
  else
    _fetch_latest_version
  fi

  local remote_ver="${REMOTE_TAG#v}"

  if _version_cmp "$FACTORY_VERSION" "$remote_ver"; then
    success "Factory v$FACTORY_VERSION já está atualizado."
    exit 0
  fi

  local is_downgrade=false
  if _version_cmp "$FACTORY_VERSION" "$remote_ver"; then :; else
    local cmp_result=$?
    [ "$cmp_result" -eq 1 ] && is_downgrade=true
  fi

  if $is_downgrade; then
    warn "Versão solicitada ($remote_ver) é anterior à instalada ($FACTORY_VERSION)"
    echo -n "  Continuar com downgrade? (s/N) "; read -r answer
    [ "$answer" = "s" ] || [ "$answer" = "S" ] || { info "Downgrade cancelado."; exit 0; }
  fi

  info "Baixando Factory v$remote_ver..."
  tmp_dir=$(mktemp -d)
  trap 'rm -rf "${tmp_dir:-}"' EXIT

  local tarball_name="factory-${remote_ver}.${FACTORY_LANG}.tar.gz"
  curl -fsSL "$REMOTE_TARBALL_URL" -o "$tmp_dir/$tarball_name" || \
    error "Failed to download $REMOTE_TARBALL_URL"

  tar xzf "$tmp_dir/$tarball_name" -C "$tmp_dir" --no-same-owner --no-same-permissions || \
    error "Failed to extract tarball"

  # The package has no top-level directory: factory-init.sh, docs/, guides/, skill/ at the root.
  local extract_dir="$tmp_dir"
  [ -f "$extract_dir/factory-init.sh" ] || error "Unexpected tarball structure"

  local root_real
  root_real=$(realpath -m "$extract_dir")
  while IFS= read -r fpath; do
    local real_path
    real_path=$(realpath -m "$extract_dir/$fpath")
    [[ "$real_path" == "$root_real/"* ]] || \
      { rm -rf "$tmp_dir"; error "Path traversal detected in tarball — aborting."; }
  done < <(cd "$extract_dir" && find . -type l -o -type f)

  info "Comparando arquivos..."
  local modified=0 new_files=0 unchanged=0

  while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue
    _is_framework_file "$relpath" || continue

    if [ -f "$FACTORY_ROOT/$relpath" ]; then
      if diff -q "$FACTORY_ROOT/$relpath" "$extract_dir/$relpath" >/dev/null 2>&1; then
        echo "  INALTERADO  $relpath"
        ((unchanged++)) || true
      else
        echo "  MODIFICADO  $relpath"
        ((modified++)) || true
      fi
    else
      echo "  NOVO        $relpath"
      ((new_files++)) || true
    fi
  done < <(cd "$extract_dir" && find . -type f | sed 's|^\./||' | sort)

  echo ""
  info "$modified modificados, $new_files novos, $unchanged inalterados"

  if $dry_run; then
    info "Modo dry-run — nenhuma alteração aplicada."
    exit 0
  fi

  echo ""
  echo -n "  Aplicar atualização v$FACTORY_VERSION → v$remote_ver? (s/N) "; read -r answer
  [ "$answer" = "s" ] || [ "$answer" = "S" ] || { info "Atualização cancelada."; exit 0; }

  local applied=0 failed=0
  while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue
    _is_framework_file "$relpath" || continue

    if [ -f "$FACTORY_ROOT/$relpath" ]; then
      if ! diff -q "$FACTORY_ROOT/$relpath" "$extract_dir/$relpath" >/dev/null 2>&1; then
        if cp "$extract_dir/$relpath" "$FACTORY_ROOT/$relpath"; then
          success "Atualizado: $relpath"
          ((applied++)) || true
        else
          warn "Falha ao atualizar: $relpath"
          ((failed++)) || true
        fi
      fi
    else
      mkdir -p "$(dirname "$FACTORY_ROOT/$relpath")"
      if cp "$extract_dir/$relpath" "$FACTORY_ROOT/$relpath"; then
        success "Novo: $relpath"
        ((applied++)) || true
      else
        warn "Falha ao criar: $relpath"
        ((failed++)) || true
      fi
    fi
  done < <(cd "$extract_dir" && find . -type f | sed 's|^\./||' | sort)

  echo ""
  success "$applied arquivos atualizados para v$remote_ver."
  [ "$failed" -gt 0 ] && warn "$failed arquivos falharam — execute novamente."

  if [ "$modified" -gt 0 ] || [ "$new_files" -gt 0 ]; then
    info "factory-init.sh foi atualizado. Execute novamente para usar a versão $remote_ver."
  fi
}

# ---------------------------------------------------------------------------
# Propaga mudanças de templates canônicos para projeto específico
# ---------------------------------------------------------------------------
cmd_sync() {
  local project_name="" dry_run=false

  for arg in "$@"; do
    case $arg in
      --dry-run) dry_run=true ;;
      *)         [ -z "$project_name" ] && project_name="$arg" ;;
    esac
  done

  [ -n "$project_name" ] || error "Usage: factory-init.sh sync <name> [--dry-run]"

  local factory_dir="$FACTORY_ROOT/$project_name"
  local project_docs="$factory_dir/docs"

  [ -f "$factory_dir/$CONFIG_FILE" ] || \
    error "Project not found. Run 'factory-init.sh list'."
  [ -d "$project_docs" ] || \
    error "Projeto '$project_name' não tem diretório docs/."

  local project_name_real project_created
  project_name_real=$(config_get "$factory_dir" "name" 2>/dev/null || echo "$project_name")
  project_created=$(config_get "$factory_dir" "created" 2>/dev/null || date +%Y-%m-%d)

  require_templates

  info "Comparando templates com Factory/$project_name/docs/..."

  local modified=0 new_files=0 unchanged=0 project_specific=0

  # List template files
  while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue

    if [ -f "$project_docs/$relpath" ]; then
      if diff -q "$TEMPLATES_DIR/$relpath" "$project_docs/$relpath" >/dev/null 2>&1; then
        echo "  INALTERADO  $relpath"
        ((unchanged++)) || true
      else
        echo "  MODIFICADO  $relpath"
        ((modified++)) || true
      fi
    else
      echo "  NOVO        $relpath"
      ((new_files++)) || true
    fi
  done < <(cd "$TEMPLATES_DIR" && find . -type f | sed 's|^\./||' | sort)

  # List project-specific files (not in templates)
  while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue
    if [ ! -f "$TEMPLATES_DIR/$relpath" ]; then
      echo "  ESPECÍFICO  $relpath  (não será tocado)"
      ((project_specific++)) || true
    fi
  done < <(cd "$project_docs" && find . -type f | sed 's|^\./||' | sort)

  echo ""
  info "$modified modificados, $new_files novos, $unchanged inalterados, $project_specific específicos do projeto"

  if $dry_run; then
    info "Modo dry-run — nenhuma alteração aplicada."
    exit 0
  fi

  echo ""
  echo -n "  Aplicar alterações ao projeto '$project_name'? (s/N) "; read -r answer
  [ "$answer" = "s" ] || [ "$answer" = "S" ] || { info "Sincronização cancelada."; exit 0; }

  local applied=0

  while IFS= read -r relpath; do
    [ -z "$relpath" ] && continue

    if [ -f "$project_docs/$relpath" ]; then
      if ! diff -q "$TEMPLATES_DIR/$relpath" "$project_docs/$relpath" >/dev/null 2>&1; then
        cp "$TEMPLATES_DIR/$relpath" "$project_docs/$relpath"
        # Re-apply project-specific substitutions on INDEX.md
        if [ "$(basename "$relpath")" = "INDEX.md" ]; then
          local escaped_name escaped_date
          escaped_name=$(printf '%s\n' "$project_name_real" | sed 's/[&/\]/\\&/g')
          escaped_date=$(printf '%s\n' "$project_created" | sed 's/[&/\]/\\&/g')
          sed -i "s/\[NOME DO PROJETO\]/$escaped_name/g" "$project_docs/$relpath" 2>/dev/null || \
            sed -i '' "s/\[NOME DO PROJETO\]/$escaped_name/g" "$project_docs/$relpath"
          sed -i "s/YYYY-MM-DD/$escaped_date/g" "$project_docs/$relpath" 2>/dev/null || \
            sed -i '' "s/YYYY-MM-DD/$escaped_date/g" "$project_docs/$relpath"
        fi
        success "Atualizado: $relpath"
        ((applied++)) || true
      fi
    else
      mkdir -p "$(dirname "$project_docs/$relpath")"
      cp "$TEMPLATES_DIR/$relpath" "$project_docs/$relpath"
      success "Novo: $relpath"
      ((applied++)) || true
    fi
  done < <(cd "$TEMPLATES_DIR" && find . -type f | sed 's|^\./||' | sort)

  echo ""
  success "Sincronização concluída: $applied arquivos atualizados no projeto '$project_name'."
  [ "$new_files" -gt 0 ] && info "Novos templates podem requerer atualização em docs/INDEX.md do projeto."
}

# ---------------------------------------------------------------------------
# Próximos passos (helper interno)
# ---------------------------------------------------------------------------
_print_next_steps() {
  local project_name="$1" src_path="$2" factory_dir="$3" mode="$4"
  echo "  Próximos passos:"
  echo ""
  echo "  1. Adicione a função factory ao shell (uma vez por máquina):"
  echo "     ./factory-init.sh shell-setup >> ~/.zshrc && source ~/.zshrc"
  echo ""
  echo "  2. Instale os agentes globalmente (uma vez por máquina):"
  echo "     ./factory-init.sh agents"
  echo ""
  echo "  3. Inicie a sessão:"
  echo "     cd $src_path"
  echo "     claude   (ou o comando do seu provedor)"
  echo ""
  echo "  4. Dentro do Claude Code, execute:"
  echo "     /factory-init"
  echo ""

  case $mode in
    new)
      echo "  5. Em seguida:"
      echo "     @senior-architect Leia docs/INDEX.md e docs/GUIDE.md."
      echo "     Crie docs/architecture/overview.md e o primeiro ADR."
      ;;
    full)
      echo "  5. Em seguida:"
      echo "     execute prompt factory-adoption"
      echo "     (ou cole o prompt de inicialização manualmente)"
      ;;
    coexist)
      echo "  5. Em seguida:"
      echo "     execute prompt factory-adoption"
      echo "     (ou cole o prompt de inicialização manualmente)"
      ;;
  esac
  echo ""
}

# ---------------------------------------------------------------------------
# Ajuda
# ---------------------------------------------------------------------------
cmd_help() {
  echo ""
  echo "  factory-init.sh v$FACTORY_VERSION — gerenciador de projetos Factory"
  echo ""
  echo "  Comandos:"
  echo "    agents                         Instala agentes em ~/.claude/agents/"
  echo "    new     <nome>                 Cria projeto novo (código + docs)"
  echo "    adopt   <nome> --mode=full     Integra projeto existente (migração)"
  echo "    adopt   <nome> --mode=coexist  Integra projeto existente (convivência)"
  echo "    add-command <nome>             Adiciona /factory-init a projeto existente"
  echo "    work    <nome>                 Mostra como iniciar sessão no projeto"
  echo "    list                           Lista projetos registrados"
  echo "    shell-setup                    Gera bloco de função shell"
  echo "    update [--version=X.Y.Z] [--dry-run]  Atualiza arquivos do framework"
  echo "    sync   <nome> [--dry-run]     Propaga mudanças de templates para projeto"
  echo "    skill  [link|copy] [--runtime=R] [--only=N] [--force]  Instala as skills no agente"
  echo "    help                           Esta mensagem"
  echo ""
  echo "  Variáveis de ambiente:"
  echo "    FACTORY_ROOT          Raiz da Factory (padrão: diretório do script)"
  echo "    FACTORY_PROJECTS_DIR  Onde ficam os projetos (padrão: ~/Dev/Projects)"
  echo "    GITHUB_TOKEN          Token para API do GitHub (evita rate limit)"
  echo ""
}

# ---------------------------------------------------------------------------
# Skill installation — adaptadores de runtime
# Caminhos verificados no disco em 2026-12-13. `dsh` não tem diretório de skills.
# ---------------------------------------------------------------------------
_skill_runtime_dir() {
  case "$1" in
    claude)   echo "$HOME/.claude/skills" ;;
    codex)    echo "$HOME/.codex/skills" ;;
    copilot)  echo "$HOME/.copilot/skills" ;;
    opencode) echo "$HOME/.agents/skills" ;;
    openclaw) echo "$HOME/.openclaw/skills" ;;
    bionic)   echo "$HOME/.lmstudio/skills" ;;
    dsh)      echo "" ;;
    *)        error "Runtime desconhecido: $1. Use --list." ;;
  esac
}

_skill_detect_runtime() {
  local r d found=""
  for r in claude codex copilot opencode openclaw bionic; do
    d="$(_skill_runtime_dir "$r")"
    [ -n "$d" ] && [ -d "$(dirname "$d")" ] && found="$found $r"
  done
  found="${found# }"
  if [ -z "$found" ]; then
    error "Nenhum runtime reconhecido. Use --runtime=<nome> (veja --list) ou FACTORY_SKILLS_DIR."
  fi
  if [ "$(echo "$found" | wc -w)" -gt 1 ]; then
    echo "[error]   Vários runtimes detectados:$found" >&2
    echo "          Escolha um com --runtime=<nome>. Veja: factory-init.sh skill --list" >&2
    exit 1
  fi
  echo "$found"
}

cmd_skill() {
  local mode="link" runtime="" only="" force=false

  for arg in "$@"; do
    case "$arg" in
      link|copy)     mode="$arg" ;;
      --runtime=*)   runtime="${arg#--runtime=}" ;;
      --only=*)      only="${arg#--only=}" ;;
      --force)       force=true ;;
      --list)        _skill_list_runtimes; return 0 ;;
      "")            ;;
      *)             error "Uso: factory-init.sh skill [link|copy] [--runtime=<nome>] [--only=<skill>] [--force] [--list]" ;;
    esac
  done

  local skills_src="$FACTORY_ROOT/skills"
  [ -d "$skills_src" ] || error "$i18n_skill_not_found $skills_src"

  # Destino: FACTORY_SKILLS_DIR explícito > adaptador do runtime
  local dest_root=""
  if [ -n "${FACTORY_SKILLS_DIR:-}" ]; then
    dest_root="$FACTORY_SKILLS_DIR"
    info "Destino explícito via FACTORY_SKILLS_DIR"
  else
    [ -n "$runtime" ] || runtime="$(_skill_detect_runtime)"
    dest_root="$(_skill_runtime_dir "$runtime")"
  fi

  [ -n "$dest_root" ] || {
    if [ "${runtime:-}" = "dsh" ]; then
      error "O DSH não tem diretório de skills. Use FACTORY_SKILLS_DIR para escolher um destino."
    fi
    error "Não foi possível resolver o diretório de destino. Use --runtime=<nome> ou FACTORY_SKILLS_DIR."
  }
  mkdir -p "$dest_root"
  info "Runtime: ${runtime:-<FACTORY_SKILLS_DIR>} · destino: $dest_root · modo: $mode"

  local installed=0 skipped=0 name src dst
  for src in "$skills_src"/*/; do
    [ -f "$src/SKILL.md" ] || continue
    name="$(basename "$src")"
    if [ -n "$only" ] && [ "$only" != "$name" ]; then continue; fi

    dst="$dest_root/$name"

    if [ -e "$dst" ] || [ -L "$dst" ]; then
      if ! $force; then
        warn "$name já existe em $dst — use --force para sobrescrever"
        ((skipped++)) || true
        continue
      fi
      if [ -L "$dst" ]; then rm "$dst"; else rm -rf "$dst"; fi
      info "Destino anterior de $name removido"
    fi

    if [ "$mode" = "link" ]; then
      ln -s "${src%/}" "$dst"
    else
      cp -r "${src%/}" "$dst"
    fi
    success "$name → $dst"
    ((installed++)) || true
  done

  [ "$installed" -gt 0 ] || [ "$skipped" -gt 0 ] || error "Nenhuma skill encontrada em $skills_src"
  divider
  success "$installed instalada(s), $skipped preservada(s)"
  info "Reabra a sessão do agente para ele carregar as skills."
}

_skill_list_runtimes() {
  local r d state
  echo "  Runtimes e diretórios de skills:"
  for r in claude codex copilot opencode openclaw bionic dsh; do
    d="$(_skill_runtime_dir "$r")"
    if [ -z "$d" ]; then
      printf '    %-9s %s\n' "$r" "sem diretório de skills (não suportado)"
    elif [ -d "$(dirname "$d")" ]; then
      printf '    %-9s %-40s detectado\n' "$r" "$d"
    else
      printf '    %-9s %s\n' "$r" "$d"
    fi
  done
  echo ""
  echo "  Use: factory-init.sh skill copy --runtime=<nome> [--only=<skill>] [--force]"
}

# ---------------------------------------------------------------------------
# Dispatcher
# ---------------------------------------------------------------------------
case "${1:-help}" in
  agents)      cmd_agents ;;
  new)         cmd_new "${2:-}" ;;
  adopt)       cmd_adopt "${2:-}" "${@:3}" ;;
  add-command) cmd_add_command "${2:-}" ;;
  work)        cmd_work "${2:-}" ;;
  list)        cmd_list ;;
  shell-setup) cmd_shell_setup ;;
  update)      cmd_update "${@:2}" ;;
  sync)        cmd_sync "${2:-}" "${@:3}" ;;
  skill)       cmd_skill "${@:2}" ;;
  help|*)      cmd_help ;;
esac
