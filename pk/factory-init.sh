#!/usr/bin/env bash
# =============================================================================
# factory-init.sh
# Factory project manager — localized build (en)
# =============================================================================

set -euo pipefail

# ─── Embedded Localization (en) ───
# Factory Localization — English (base/source language)
# This file is the source of truth for all localized strings.
# Other locales MUST define the same set of variables.

# ─── Script Labels ───
i18n_label_info="info"
i18n_label_ok="ok"
i18n_label_warn="warn"
i18n_label_error="error"

# ─── Messages: info / success / warn / error ───
i18n_info_installing="Installing agents in"
i18n_info_working="Working in"
i18n_info_updating="Updating framework files"
i18n_info_comparing="Comparing local and remote versions"
i18n_info_fetching="Fetching latest version"
i18n_info_checking="Checking for updates"
i18n_info_no_changes="No changes to sync"
i18n_info_no_items="No items were propagated"
i18n_info_dry_run="Dry-run mode — nothing was changed"
i18n_info_latest="Already at latest version"

i18n_success_installed="agents installed"
i18n_success_created="created"
i18n_success_synced="synced"
i18n_success_updated="updated to version"
i18n_success_config_saved="Config saved to"
i18n_success_command_created="Command /factory-init created in"

i18n_warn_overwriting="Overwriting"
i18n_warn_dubious="Detected dubious ownership in repository"
i18n_warn_no_remote="No remote version found"
i18n_warn_ahead="Local version is ahead of remote"
i18n_warn_no_backlog="No items in backlog to propagate"

i18n_error_not_found="Templates not found in"
i18n_error_config_not_found="Project not found"
i18n_error_src_not_found="Source code not found"
i18n_error_version="Could not determine version"
i18n_error_network="Failed to fetch from network"
i18n_error_github="GitHub token or gh CLI required for private repositories"
i18n_error_release_not_found="Release not found at"
i18n_error_already_exists="Already exists in"
i18n_error_unexpected_tarball="Unexpected tarball structure"
i18n_error_path_traversal="Path traversal detected in tarball — aborting"
i18n_error_curl_required="curl is required for update"
i18n_error_tar_required="tar is required for update"
i18n_error_download_failed="Failed to download"
i18n_error_extract_failed="Failed to extract tarball"

# ─── Usage / Syntax ───
i18n_usage_new="Usage: factory-init.sh new <name>"
i18n_usage_adopt="Usage: factory-init.sh adopt <name> [--mode=full|coexist]"
i18n_usage_add_command="Usage: factory-init.sh add-command <name>"
i18n_usage_work="Usage: factory-init.sh work <name>"
i18n_usage_sync="Usage: factory-init.sh sync <name> [--dry-run]"

# ─── Help / CLI ───
i18n_help_title="factory-init.sh — Factory project manager"
i18n_help_commands="Commands"
i18n_help_env_vars="Environment variables"
i18n_cmd_agents="Install agents to ~/.claude/agents/"
i18n_cmd_new="Create new project (code + docs)"
i18n_cmd_adopt_full="Integrate existing project (migration)"
i18n_cmd_adopt_coexist="Integrate existing project (coexistence)"
i18n_cmd_add_command="Add /factory-init to existing project"
i18n_cmd_work="Show how to start session on project"
i18n_cmd_list="List registered projects"
i18n_cmd_shell_setup="Generate shell function block"
i18n_cmd_update="Update framework files"
i18n_cmd_sync="Propagate template changes to project"
i18n_cmd_help="This message"

i18n_env_factory_root="Factory root (default: script directory)"
i18n_env_projects_dir="Where projects live (default: ~/Dev/Projects)"
i18n_env_github_token="GitHub API token (avoids rate limit)"

# ─── Workflow / Next Steps ───
i18n_next_steps="Next steps"
i18n_step_shell_setup="Add factory function to shell (once per machine)"
i18n_step_agents="Install agents globally (once per machine)"
i18n_step_start_session="Start session"
i18n_step_run_factory_init="Within Claude Code, run: /factory-init"
i18n_step_architect="@senior-architect Read docs/INDEX.md and docs/GUIDE.md. Create docs/architecture/overview.md and the first ADR."
i18n_step_adoption="Run prompt factory-adoption (or paste the initialization prompt manually)"

# ─── List / Status ───
i18n_list_header="Registered projects"
i18n_list_none="No projects registered yet."
i18n_list_name="name"
i18n_list_mode="mode"
i18n_list_created="created"
i18n_list_source="source"

# ─── Sync / Update Labels ───
i18n_sync_unchanged="UNCHANGED"
i18n_sync_modified="MODIFIED"
i18n_sync_new="NEW"
i18n_sync_specific="SPECIFIC (will not be touched)"

# ─── Prompt / factory-init Command ───
i18n_prompt_factory_init="Use within Claude Code: /factory-init"
i18n_prompt_add_dir="Add Factory documentation to context by running:"
i18n_prompt_read_sequence="After accepted, read these files in sequence:"
i18n_prompt_confirm_read="Confirm files were read and report current project state."

# ─── Shell function texts ───
i18n_shell_project_not_found="Project not found. Run 'factory-init.sh list'"
i18n_shell_code_not_found="Source code not found"
i18n_shell_use="Use"
i18n_shell_within_claude="Within Claude Code execute"

# ─── Interactive prompts ───
i18n_prompt_continue_downgrade="Continue with downgrade?"
i18n_prompt_apply_update="Apply update"
i18n_prompt_apply_changes="Apply changes to project"

# ─── Legacy / Migration ───
i18n_legacy_full_mode="Full migration mode — docs will be moved to docs-legacy/"
i18n_legacy_coexist_mode="Coexistence mode — docs will be merged"

# ─── Templates: INDEX.md ───
i18n_index_title="Documentation Master Index"
i18n_index_mandatory_entrypoint="Mandatory entry point for all agents."
i18n_index_read_first="Read this file before any other. It defines what exists, where it is, and who should read what."
i18n_index_project_status="Project Status Overview"
i18n_index_field="Field"
i18n_index_value="Value"
i18n_index_project="Project"
i18n_index_status="Status"
i18n_index_stack="Main Stack"
i18n_index_last_updated="Last Updated"
i18n_index_po="PO Responsible"
i18n_index_agent_map="Documentation Map by Agent"
i18n_index_agent_map_desc="Use this table to know exactly what to read when starting a task."
i18n_index_you_are="You are"
i18n_index_must_read="Must read"
i18n_index_consult_as_needed="Consult as needed"
i18n_agent_architect="Senior Architect"
i18n_agent_developer="Full-Stack Developer"
i18n_agent_db="DB Architect"
i18n_agent_reviewer="Code Reviewer"
i18n_agent_qa="QA Tester"
i18n_agent_devops="DevOps/SRE"
i18n_agent_security="Security Analyst"
i18n_index_doc_sections="Documentation Sections"
i18n_index_doc_sections_desc="Each section below has an INDEX.md as its entry point."
i18n_index_section="Section"
i18n_index_purpose="Purpose"
i18n_index_owner="Owner"
i18n_purpose_domain="DDD: bounded contexts, ubiquitous language, aggregates, domain events"
i18n_purpose_adr="Architecture Decision Records — irreversible technical decisions"
i18n_purpose_api="Formal API contracts: OpenAPI, GraphQL, AsyncAPI"
i18n_purpose_architecture="System overview: components, diagrams, integrations, data flow"
i18n_purpose_database="Data model, schema changelog, data policies, LGPD/GDPR"
i18n_purpose_design="Feature specs written before implementation"
i18n_purpose_operations="Operational procedures: runbooks, postmortems"
i18n_purpose_security="Security policies, threat models, vulnerability management"
i18n_purpose_testing="Testing strategy: paradigm, tools, thresholds, release criteria"
i18n_purpose_decisions="Product and business decisions by PO"
i18n_purpose_backlog="Continuous production management: bugs, improvements, tech-debt"
i18n_purpose_context="Persistent session context between work sessions"
i18n_purpose_inception="Structured elicitation: PO→Architect questionnaires and inception documents"
i18n_index_quick_start="Quick Start"
i18n_qs_read_guide="Read docs/GUIDE.md for conventions"
i18n_qs_read_domain="Read docs/domain/INDEX.md and context-map.md"
i18n_qs_read_architecture="Read docs/architecture/overview.md"
i18n_qs_read_relevant="Read the INDEX.md of sections relevant to your role"
i18n_index_conventions="Conventions"
i18n_conv_frontmatter="Every document has mandatory frontmatter YAML (type, status, owner, updated)"
i18n_conv_index="Every section has an INDEX.md listing its documents and status"
i18n_conv_template="Every document is created from a _template.md — never from scratch"
i18n_conv_lifecycle="Documents have lifecycle: draft → review → active → deprecated"

# ─── Misc ───
i18n_divider_char="──────────────────────────────────────────────"

# ─── Skill Messages ───
i18n_skill_installed="Factory skill installed"
i18n_skill_link_created="Symbolic link created"
i18n_skill_copy_done="Skill copied"
i18n_skill_not_found="Skill not found in"

# ─── Environment Variables ───
i18n_env_factory_root="Factory root directory"
i18n_env_projects_dir="Projects source code directory"
i18n_env_skills_dir="Directory for agent skills"
i18n_env_overrides_dir="Agent override configurations"
i18n_env_runtime_config="Runtime configuration file"
i18n_env_available_models="Comma-separated list of available models"
i18n_env_lang="Default locale (en, pt, etc.)"

# ─── Configuration ───
FACTORY_VERSION="1.4.0"
FACTORY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FACTORY_REPO="${FACTORY_REPO:-fcjbispo/factory}"
FACTORY_RELEASE_REF="${FACTORY_RELEASE_REF:-v1.4.0}"
PROJECTS_DIR="${FACTORY_PROJECTS_DIR:-$HOME/Dev/Projects}"
TEMPLATES_DIR="$FACTORY_ROOT/docs/templates"
AGENTS_DIR="$FACTORY_ROOT/docs/agents"
GLOBAL_AGENTS_DIR="$HOME/.claude/agents"
CONFIG_FILE=".factory"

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
    docs/*|guides/*|skill/*|scripts/*|locales/*) return 0 ;;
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
  echo "    skill   [link|copy]            Instala a skill no OpenClaw"
  echo "    help                           Esta mensagem"
  echo ""
  echo "  Variáveis de ambiente:"
  echo "    FACTORY_ROOT          Raiz da Factory (padrão: diretório do script)"
  echo "    FACTORY_PROJECTS_DIR  Onde ficam os projetos (padrão: ~/Dev/Projects)"
  echo "    GITHUB_TOKEN          Token para API do GitHub (evita rate limit)"
  echo ""
}

# ---------------------------------------------------------------------------
# Skill installation
# ---------------------------------------------------------------------------
cmd_skill() {
  local mode="${1:-link}"
  local skill_src="$FACTORY_ROOT/skill"
  local skill_dst="${FACTORY_SKILLS_DIR:-$HOME/.openclaw/skills}/factory"

  require_templates

  if [ ! -d "$skill_src" ]; then
    error "$i18n_skill_not_found $skill_src"
  fi

  case "$mode" in
    link)
      if [ -L "$skill_dst" ]; then
        info "Removing existing symlink $skill_dst"
        rm "$skill_dst"
      elif [ -d "$skill_dst" ]; then
        info "Removing existing directory $skill_dst"
        rm -rf "$skill_dst"
      fi
      ln -s "$skill_src" "$skill_dst"
      success "$i18n_skill_link_created: $skill_dst -> $skill_src"
      ;;
    copy)
      if [ -L "$skill_dst" ]; then
        rm "$skill_dst"
      elif [ -d "$skill_dst" ]; then
        rm -rf "$skill_dst"
      fi
      cp -r "$skill_src" "$skill_dst"
      success "$i18n_skill_copy_done: $skill_dst"
      ;;
    *)
      error "Usage: factory-init.sh skill [link|copy]"
      ;;
  esac

  success "$i18n_skill_installed"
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
  skill)       cmd_skill "${2:-link}" ;;
  help|*)      cmd_help ;;
esac
