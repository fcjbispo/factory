#!/usr/bin/env bash
# Pipeline local (skill factory-cicd) — biblioteca compartilhada.
# Não executar diretamente; usar: make ci | build | publish | release
set -euo pipefail

BUILD_FILE="${BUILD_FILE:-build.yml}"
GLOBAL_HOSTS="${HOME}/.config/factory/build-hosts.yml"

log()  { printf '\033[1;34m[pipeline]\033[0m %s\n' "$*" >&2; }  # stdout é capturado pelos callers: NUNCA logar em stdout
fail() { printf '\033[1;31m[ERRO]\033[0m %s\n' "$*" >&2; exit 1; }

bq()  { yq -r "$1" "$BUILD_FILE"; }                       # sem default
bqd() { yq -r "($1) // \"\"" "$BUILD_FILE"; }             # com default ""

# host_field <alias> <campo-yq> — inline do build.yml > global
host_field() {
  local alias=$1 path=$2 v
  v=$(yq -r ".hosts.\"$alias\".$path // \"\"" "$BUILD_FILE")
  if [ -n "$v" ] && [ "$v" != '""' ]; then printf '%s' "$v"; return; fi
  if [ -f "$GLOBAL_HOSTS" ]; then
    v=$(yq -r ".hosts.\"$alias\".$path // \"\"" "$GLOBAL_HOSTS")
  fi
  printf '%s' "$v"
}

version_get() {
  local explicit from
  explicit=$(bqd '.project.version.value')
  if [ -n "$explicit" ] && [ "$explicit" != "null" ]; then printf '%s' "$explicit"; return; fi
  from=$(bqd '.project.version.from')
  case "$from" in
    package.json)   jq -r .version package.json ;;
    pyproject.toml) python3 -c 'import tomllib; print(tomllib.load(open("pyproject.toml","rb"))["project"]["version"])' ;;
    metadata.json)  jq -r .version metadata.json ;;
    "") fail "project.version: informe 'value' ou 'from'" ;;
    *) fail "version.from '$from' não suportado (package.json|pyproject.toml|metadata.json)" ;;
  esac
}

git_short() { git rev-parse --short HEAD; }
git_sha()   { git rev-parse HEAD; }

# subst <string> — resolve {version} {project} {git_short} {git_sha}
subst() {
  local s=$1
  s=${s//\{version\}/$(version_get)}
  s=${s//\{project\}/$(bq '.project.name')}
  s=${s//\{git_short\}/$(git_short)}
  s=${s//\{git_sha\}/$(git_sha)}
  printf '%s' "$s"
}

# expand_tilde <path> — '~/x' e '~' viram $HOME/x (mkdir/cp não expandem ~)
expand_tilde() {
  case "$1" in
    '~')    printf '%s' "$HOME" ;;
    '~/'*)  printf '%s/%s' "$HOME" "${1#\~/}" ;;
    *)      printf '%s' "$1" ;;
  esac
}

target_names()  { yq -r '.targets | keys[]' "$BUILD_FILE"; }
target_field()  { yq -r ".targets.\"$1\".$2" "$BUILD_FILE"; }
target_field_d(){ yq -r ".targets.\"$1\".($2) // \"\"" "$BUILD_FILE"; }

# ── guard de release ────────────────────────────────────────────────
release_guard() {
  local branch tag rev head
  branch=$(bqd '.release.guard'); branch=${branch:-main}
  tag="$(bqd '.release.tag_prefix')$(version_get)"; tag=${tag:-v$(version_get)}
  rev=$(bqd '.release.manifest'); rev=${rev:-release.json}
  git fetch -q "origin/$branch" 2>/dev/null || git fetch -q origin "$branch"
  git merge-base --is-ancestor HEAD "origin/$branch" \
    || fail "guard: HEAD não é ancestral de origin/$branch — não é release (PR primeiro)"
  git rev-parse -q --verify "refs/tags/$tag" >/dev/null \
    || fail "guard: tag '$tag' não existe — crie a tag de release"
  head=$(git rev-parse HEAD)
  [ "$head" = "$(git rev-parse "${tag}^{commit}")" ] \
    || fail "guard: tag '$tag' não aponta para HEAD"
  log "guard OK: $tag em origin/$branch ($head)"
}

# ── docker-image ─────────────────────────────────────────────────────
publish_docker() { # <target> <mode: publish|release>
  local t=$1 mode=$2 alias repo registry ns image plats label_args tag digest first_tag
  alias=$(target_field "$t" 'publish.host')
  registry=$(host_field "$alias" 'registry')
  ns=$(host_field "$alias" 'namespace')
  repo=$(target_field "$t" 'publish.repository')
  [ -n "$registry" ] || fail "host '$alias': registry não resolvido"
  image="$registry/$ns/$repo"
  plats=$(target_field "$t" 'platforms[]' | paste -sd, -)
  label_args=()
  while IFS='=' read -r k v; do [ -n "$k" ] && label_args+=(--label "$k=$v"); done < <(
    yq -r ".targets.\"$t\".labels | to_entries[] | .key + \"=\" + (.value|tostring)" "$BUILD_FILE")
  # tags: lidas do yq linha a linha (newline preservado) — nunca via variável concatenada
  tag_args=(); first_tag=""; has_latest=0
  while read -r tg; do
    tg=$(subst "$tg")
    [ -n "$tg" ] || continue
    tag_args+=(-t "$image:$tg")
    [ "$tg" = "latest" ] && has_latest=1
    [ -z "$first_tag" ] && first_tag="$tg"
  done < <(target_field "$t" 'tags[]')
  # no modo release a tag móvel 'latest' é acrescentada, salvo se já declarada
  if [ "$mode" = release ] && [ "$has_latest" -eq 0 ]; then
    tag_args+=(-t "$image:latest")
  fi
  local builder=$(bqd '.docker_builder')
  local bargs=(); [ -n "$builder" ] && bargs=(--builder "$builder")
  log "docker buildx: $image [${plats}] mode=$mode ${tag_args[*]}"
  # stdout do buildx vai para stderr: o $(publish_target) captura stdout e
  # qualquer coisa a mais quebra o JSON do release.json
  docker buildx build "${bargs[@]}" \
    -f "$(target_field "$t" 'dockerfile')" \
    --platform "$plats" "${tag_args[@]}" "${label_args[@]}" --push . >&2
  digest=$(docker buildx imagetools inspect "$image:$first_tag" --format '{{json .Manifest.Digest}}' | tr -d '"')
  case "$digest" in
    sha256:*) ;;
    *) fail "digest não obtido para $image:$first_tag — publicação falhou? ($digest)" ;;
  esac
  printf '%s' "{\"name\":\"$t\",\"kind\":\"docker-image\",\"image\":\"$image:$first_tag\",\"latest\":\"$image:latest\",\"digest\":\"$digest\",\"platforms\":\"$plats\"}"
}

# ── artifact ────────────────────────────────────────────────────────
publish_artifact() { # <target> <mode>
  local t=$1 mode=$2 alias base path index dist cmd files url
  cmd=$(target_field "$t" 'build')
  dist=$(target_field "$t" 'dist')
  alias=$(target_field "$t" 'publish.host')
  path=$(subst "$(target_field "$t" 'publish.path')")
  # {platform} vem do campo `platform` do target (ex.: linux-amd64, darwin-arm64);
  # um target por plataforma. Sem o campo, o placeholder não é resolvido.
  local plat
  plat=$(target_field_d "$t" 'platform')
  if [ -n "$plat" ]; then
    path=${path//\{platform\}/$plat}
  elif [[ "$path" == *"{platform}"* ]]; then
    fail "target $t: publish.path usa {platform} mas o campo 'platform' não foi definido"
  fi
  index=$(target_field_d "$t" 'publish.index')
  base=$(host_field "$alias" 'base')
  ssh_alias=$(host_field "$alias" 'ssh_alias')
  url=$(host_field "$alias" 'public_url')
  [ -n "$base" ] || fail "host '$alias': base não resolvido"
  [ -n "$ssh_alias" ] || fail "host '$alias': ssh_alias não resolvido"
  log "artifact $t: build ($cmd)"
  eval "$cmd" >&2   # stdout do build não pode poluir o JSON capturado
  [ -d "$dist" ] || fail "dist '$dist' não existe após o build"
  log "artifact $t: publicando em $ssh_alias:$base/$path"
  ssh "$ssh_alias" "mkdir -p '$base/$path'"
  rsync -a --info=name1 "$dist/" "$ssh_alias:$base/$path/" >&2
  if [ "$index" = "pep503" ] || [ "$index" = "plain" ]; then
    python3 - "$dist" "$ssh_alias" "$base/$path" "$index" <<'PY'
import html, sys
dist, alias, path, kind = sys.argv[1:5]
try:
    files = sorted(f for f in __import__("os").listdir(dist) if not f.startswith("."))
except FileNotFoundError:
    sys.exit(1)
body = "\n".join(f'<a href="{html.escape(f)}">{html.escape(f)}</a><br/>' for f in files)
doc = f"<!DOCTYPE html><html><body>\n{body}\n</body></html>\n"
import subprocess
subprocess.run(["ssh", alias, f"cat > '{path}/index.html'"], input=doc.encode(), check=True)
PY
    log "índice $index gerado em $path/index.html"
  fi
  files=$(find "$dist" -maxdepth 1 -type f -printf '%f\n' | sort | paste -sd, -)
  printf '%s' "{\"name\":\"$t\",\"kind\":\"artifact\",\"files\":\"$files\",\"url\":\"${url:+$url/$path}\"}"
}

publish_target() { # <target> <mode>
  local t=$1 mode=$2 kind
  kind=$(target_field "$t" 'kind')
  case "$kind" in
    docker-image) publish_docker "$t" "$mode" ;;
    artifact)     publish_artifact "$t" "$mode" ;;
    *) fail "kind '$kind' não suportado em $t" ;;
  esac
}

# ── release.json + espelho local ─────────────────────────────────────
write_manifest() { # <json-array-de-targets>
  local targets_json=$1 manifest mirror
  manifest=$(bqd '.release.manifest'); manifest=${manifest:-release.json}
  jq -n \
    --arg project "$(bq '.project.name')" \
    --arg version "$(version_get)" \
    --arg git_sha "$(git_sha)" \
    --arg date "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --argjson targets "$targets_json" \
    '{project:$project, version:$version, git_sha:$git_sha, date:$date, targets:$targets}' \
    > "$manifest"
  log "manifesto: $manifest"
  mirror=$(subst "$(bqd '.release.local_mirror')")
  [ -n "$mirror" ] && mirror=$(expand_tilde "$mirror")
  if [ -n "$mirror" ]; then
    mkdir -p "$mirror"
    cp "$manifest" "$mirror/"
    log "espelho local: $mirror/$manifest"
  fi
}
