---
name: factory-cicd
description: Implements and runs a LOCAL build/publish pipeline for any Factory project, driven by a per-project `build.yml` (no GitHub-hosted builds, no fixed hosts). Use when the user asks to set up or run "build local", "pipeline local", "esteira local", "make release", "publicar imagem/pacote localmente", to create/adapt a project's `build.yml`, to build Docker images / .whl / AppImage / .tar.gz / installers on the build host and publish to Docker Hub, a private registry, or franciscobispo.net/builds-style static hosts. Same Factory process (assessment, report, PO approval gate, idempotent execution, verification) with the build running on the local host and release quality enforced by a release guard. Remote CI/CD providers (GitHub Actions, AWS, Azure) are NOT implemented here — tracked in a separate ticket.
version: "1.1.0"
author: "FBNet"
license: "MIT"
---

# Factory CI/CD — pipeline de build local dirigido por `build.yml`

Esta versão cobre **apenas a esteira local** (host de build próprio, ex.: yggdrasil):
mesmo processo Factory (assessment → relatório → gate de aprovação do PO →
execução idempotente → verificação) com a qualidade do release garantida por um
release guard, não por branch protection. Suporte a provedores remotos (GitHub
Actions, AWS CodeBuild, Azure Pipelines) **não está implementado** e é tratado em
ticket separado.

Pipeline local dirigido por parâmetros
do `build.yml` do projeto. Nenhum host, conta ou caminho é fixado na skill.

## Regras de ouro

1. **Nada hardcoded**: hosts, contas, registries e camados vêm do `build.yml`
   (inline) e/ou de `~/.config/factory/build-hosts.yml` (apelidos globais).
   Nunca escrever `franciscobispo.net`, `docker.io` ou nomes de conta nos
   artefatos gerados.
2. **Zero segredos no `build.yml`**: autenticação vem do ambiente do host de
   build (`docker login` existente, aliases de `~/.ssh/config`, env vars).
3. **Read-only até aprovação**: assessment e proposta de `build.yml` não mutam o
   repo. O PO aprova o `build.yml` antes do scaffold (o `build.yml` É o plano).
4. **Release guard substitui branch protection**: só publica commit ancestral
   de `main` (ou o branch configurado) com tag de release apontando para ele.
5. **Idempotente**: `make ci/build/publish/release` podem rodar de novo sem
   corromper estado; publicação sobrescreve a mesma tag, nunca inventa sufixo.
6. **Reportar com honestidade**: o que rodou, o que pulou, o que falhou.
7. **Versão é marco, não contador de build** (ver §Política de versão): nunca
   incrementar a versão do projeto para publicar um build de rotina.

## Fluxo (fases)

1. **Assessment (read-only)**: stack (marcadores), manifesto de versão
   (`package.json`/`pyproject.toml`/…), alvos de build existentes
   (Dockerfile/Makefile/scripts), hosts já configurados em
   `~/.config/factory/build-hosts.yml`.
2. **Relatório + `build.yml` proposto**: salvar em
   `<FACTORY_ROOT>/<project>/docs/reports/YYYY-MM-DD-local-cicd-<tema>.md`
   (frontmatter Factory) e **apresentar o `build.yml` ao PO**.
3. **Gate de aprovação**: não prosseguir sem "aprovado". Ajuste = novo ciclo.
4. **Scaffold idempotente** no projeto (commits no fluxo Factory de branches):
   - `build.yml` (raiz do projeto)
   - `scripts/pipeline/{ci,build,publish,release,common}.sh` + `validate_build.py`
     (copiar de `assets/pipeline/` — projeto autocontido)
   - `Makefile` (ou mesclar alvos no existente): `ci | build | publish | release | validate`
   - se `github_bridge: true`: workflow mínimo chamando `make ci` no PR/push
     (rede de segurança; job id estável `lint-test`)
   - se o repo já tem workflow de build/release no GitHub: o relatório propõe
     enxugar (nunca deletar silenciosamente)
5. **Execução e verificação real**: `make ci` → `make release` na tag;
   verificar publicação (manifest/digest, arquivos no host) e o `release.json`.
6. **Documentação Factory**: ADR quando a decisão for estrutural (pipeline
   local substitui CI/CD do GitHub → novo ADR substituindo o anterior),
   runbook com os comandos reais, context files, backlog se houver pendência.

## Configuração em 2 camadas

| Camada | Onde | Conteúdo |
|---|---|---|
| Global | `~/.config/factory/build-hosts.yml` | `hosts:` por apelido (registry/static-http), fora dos repos |
| Projeto | `build.yml` na raiz | alvos de build + `hosts:` inline (sobrescrevem global por apelido) |

Resolução: apelido no `build.yml` → inline > global; ausente = erro do
`validate_build.py`. Nunca inventar host.

## Tipos de alvo suportados (`targets`)

| `kind` | Uso | Publica em |
|---|---|---|
| `docker-image` | imagem multi-arch via buildx | host `docker-registry` (Docker Hub, registry próprio) |
| `artifact` | .whl / .tar.gz / .AppImage / .msi — roda o comando de build do próprio projeto e exporta os arquivos de `dist` | host `static-http` (ssh + nginx), com índice `pep503` ou simples |

Formatos com limites (`.dmg` exige macOS; msi via projeto) — ver
[references/publish-targets.md](references/publish-targets.md).
Parâmetros completos: [references/build-schema.md](references/build-schema.md).

## Política de versão (não negociável sem o PO)

A versão do projeto é um **marco de negócio** (ex.: publicação na loja, entrega ao
cliente), **não** um contador de build. Consequências:

| Situação | O que fazer | O que NÃO fazer |
|---|---|---|
| Build de rotina (cada implementação) | `make publish` → tags `sha-<short>` (+ tag móvel, ex. `latest`/`dev`) | **não** bumpar `version` |
| Bugfix/correção de build | `make publish` (reusa a mesma versão) | não criar versão nova para "marcar" o fix |
| Marco aprovado pelo PO | bump de versão decidido pelo PO → `make release` na tag | não decidir a versão por conta própria |
| Rebuild do mesmo marco | `make publish` (mesma versão) ou `make release` na tag já existente | não criar sufixo (`v1.0.1-hotfix2`) |

Pergunte ao PO **só quando** a versão muda — e nunca a infira. Se um projeto
nunca publicou, a versão inicial permanece até o primeiro marco real.

## Comandos gerados (contrato do Makefile)

| Alvo | O que faz | Publica? |
|---|---|---|
| `make ci` | roda `ci.steps` (lint/teste/build do projeto) | não |
| `make build` | constrói os `targets` (docker sem push) | não |
| `make publish` | constrói+publica os `targets` | sim |
| `make release` | guard + publish + `latest` + `release.json` + espelho local | sim |
| `make validate` | valida o `build.yml` | — |

`make release` só publica se: commit é ancestral de `release.guard` (default
`main`) **e** a tag `release.tag_prefix + versão` existe apontando para o HEAD.

## Validação e teste da skill

Antes de empacotar, testar `scripts/validate_build.py` contra os exemplos de
`assets/` (docker-only, artifact python, artifact desktop) e um `build.yml`
real com host inexistente (deve falhar). Pipeline real: testar no projeto
piloto com `make ci` + `make release` e verificar no destino.

## Referências

- [references/build-schema.md](references/build-schema.md) — todos os campos do `build.yml`, por tipo de alvo
- [references/publish-targets.md](references/publish-targets.md) — tipos de host, limites conhecidos (dmg, Docker Hub privado, rate limits, ghcr)
- `assets/` — `build.yml.example`, `Makefile.template`, `pipeline/` (scripts genéricos)
