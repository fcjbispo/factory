# Referência do `build.yml`

Schema completo, por seção. O validador (`validate_build.py`) checa o essencial;
esta referência é a fonte de verdade dos campos.

## `project`

| Campo | Tipo | Obrig. | Descrição |
|---|---|---|---|
| `name` | string | ✅ | Nome do projeto (usado em tags, caminhos, espelho) |
| `version.from` | string | — | Manifesto de onde ler a versão: `package.json`, `pyproject.toml`, `metadata.json` |
| `version.value` | string | — | Versão explícita (sobrescreve `from`) |
| `stack` | string | — | Informativo: `node`, `python`, `desktop`, `docker` |
| `source` | path | — | Raiz do código (default `.`) |

Versão = `value` se existir; senão `from`. Exatamente uma das duas deve existir.

> A versão é um **marco de negócio** — ver §Política de versão no SKILL.md. O
> pipeline **não** deve bumpá-la: publicar build de rotina usa `make publish`
> (tag `sha-<short>`), não uma versão nova.

## `ci`

| Campo | Descrição |
|---|---|
| `steps` | lista de comandos shell rodados na raiz do projeto, na ordem (lint, testes, build) — é o que `make ci` executa |

## `build_host` / `docker_builder`

- `build_host` — informativo: onde os builds rodam (ex.: `yggdrasil`).
- `docker_builder` — nome do buildx builder para multi-arch (ex.: `multiarch`,
  driver `docker-container`). Se ausente, usa o builder padrão.

## `targets` (map nome → spec)

Cada target tem `kind`. O nome é livre (aparece no `release.json`).

### `kind: docker-image`

| Campo | Tipo | Obrig. | Descrição |
|---|---|---|---|
| `dockerfile` | path | ✅ | Dockerfile relativo à raiz |
| `context` | path | — | Contexto do build (default `.`) |
| `platforms` | lista | ✅ | Ex.: `[linux/amd64, linux/arm64]` |
| `tags` | lista | ✅ | Placeholders: `{version}`, `{git_short}`, `{git_sha}` |
| `labels` | map | — | Labels OCI (`org.opencontainers.image.*` recomendado) |
| `build_args` | map | — | ARGs do build |
| `publish.host` | apelido | ✅ | Host `kind: docker-registry` |
| `publish.repository` | string | ✅ | Nome do repo no registry (ex.: `myreaderx`) |

Release adiciona automaticamente `<repo>:latest`. `sha-{git_short}` é a tag de
rastreio; `v{version}` é a tag de release. Digest fica no `release.json`
(via `docker buildx imagetools inspect`).

### `kind: artifact`

| Campo | Tipo | Obrig. | Descrição |
|---|---|---|---|
| `platform` | string | — | Plataforma do alvo no padrão `<os>-<arch>` (`linux-amd64`, `windows-amd64`, `darwin-arm64`). Obrigatório se `publish.path` usa `{platform}`; **um target por plataforma** |
| `build` | string | ✅ | Comando que produz os artefatos (roda na raiz) |
| `dist` | path | ✅ | Pasta com os arquivos a publicar (ex.: `dist/`) |
| `formats` | lista | — | Informativo: `[whl, tar.gz]`, `[appimage]`, `[msi]` |
| `publish.host` | apelido | ✅ | Host `kind: static-http` |
| `publish.path` | string | ✅ | Caminho relativo à `base` do host; placeholders `{project}`, `{version}`, `{platform}` (padrão de pastas: `<os>-<arch>`, ver publish-targets.md). **Use estilo de bloco**, não flow: em `{ ... }` o `{` do placeholder quebra o YAML |
| `publish.index` | enum | — | `pep503` (gera `index.html` PEP 503) ou `plain` (lista simples) |

### `release`

| Campo | Default | Descrição |
|---|---|---|
| `guard` | `main` | Branch ancestral exigido para publicar |
| `tag_prefix` | `v` | Tag de release = prefixo + versão |
| `manifest` | `release.json` | Arquivo de manifesto (versão, sha, digest, data, targets) |
| `local_mirror` | — | Espelho local do manifesto/artefatos no local canônico. Layout por **tipo**: `~/Dev/Builds/docker/{project}/`, `~/Dev/Builds/linux/{project}/{version}/`, `~/Dev/Builds/mypy/…` |

### `github_bridge`

`true` = manter no repo um workflow mínimo que chama `make ci` em push/PR
(job id estável `lint-test`). `false` = GitHub só guarda código.

## `hosts` (inline; sobrescrevem o global por apelido)

### `kind: docker-registry`

| Campo | Descrição |
|---|---|
| `registry` | endereço (ex.: `docker.io`, `registry.exemplo.net`) |
| `namespace` | conta/namespace no registry |
| `auth` | como autenticar: `docker-login` (credencial já existente no host de build) |

### `kind: static-http`

| Campo | Descrição |
|---|---|
| `transport` | `ssh` |
| `ssh_alias` | alias do `~/.ssh/config` do host de build |
| `base` | camado-base no destino (ex.: `/var/data/FBNet/Builds`) |
| `public_url` | URL pública servida (informativo; vai no `release.json`) |

## Ordem de resolução de apelidos

1. `hosts:` inline do `build.yml`
2. `~/.config/factory/build-hosts.yml` (`hosts:`)
3. Ausente → erro do validador (nunca inventar host)

## Exemplos

Ver `assets/build.yml.example` (comentado, com os três perfis:
docker-only, pacote Python, desktop).
