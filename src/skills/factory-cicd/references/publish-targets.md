# Alvos de publicação e limites conhecidos

## Tipos de host

### `docker-registry`
- **Docker Hub**: grátis para repos públicos. Pull autenticado: ~200/6h (suficiente
  para homelab). **Plano grátis permite apenas 1 repo privado** — se o projeto
  exigir imagem privada, usar registry próprio (abaixo) ou pagar.
- **Registry v2 próprio** (`registry:2`): grátis, sem rate limit; exige TLS
  (Let's Encrypt) + htpasswd. O host precisa ser alcançável por todos que puxam.
- **ghcr.io**: grátis em repo **público**; em repo privado compartilha a cota
  de storage do plano (500 MB no GitHub Free) — imagem de Node+prod easily
  passa disso; evitar para privado.

A imagem carrega o código dentro: imagem pública ≈ código público (nível de
exposição igual a abrir o repo — decisão do PO, registrada por projeto).

### `static-http` (ssh + nginx)
- Publicação = `rsync`/`ssh` para `base/path` do host; nginx serve os arquivos.
- Índice `pep503`: gera `index.html` no padrão PEP 503 (`<a href>` dos
  arquivos) — consumível por `pip`/`uv` via `--extra-index-url <public_url>/<path>`.
- Índice `plain`: lista simples de links (desktop/installers).

## Convenção de pastas no destino (`kind: artifact`)

Artefatos não-container vão **por plataforma**, com o padrão `<os>-<arch>`
(mesma nomenclatura das plataformas OCI/Docker, derivável de `platforms:`):

| Plataforma | Pasta | Exemplos de arquivo |
|---|---|---|
| Linux x86-64 | `<project>/linux-amd64/` | `.whl`, `.AppImage`, `.deb` |
| Linux ARM64 | `<project>/linux-arm64/` | `.whl`, `.AppImage` |
| Windows x86-64 | `<project>/windows-amd64/` | `.msi`, `.zip` |
| macOS ARM64 | `<project>/darwin-arm64/` | `.dmg` (exige macOS) |

Use o placeholder `{platform}` no `publish.path`:

```yaml
    publish:
      host: myriad
      path: desktop/{project}/{platform}/{version}/
```

Repositório PEP 503 (índice `pep503`) é a exceção: o `pip`/`uv` espera
`simple/<pacote>/` sem segmento de plataforma — use
`mypy/simple/{project}/`.

**Local canônico de builds**: `~/Dev/Builds` (repo `fcjbispo/builds`, publicado),
organizado por **tipo** de artefato — não por projeto:

| Tipo | Layout observado |
|---|---|
| imagem Docker | `docker/<projeto>/release.json` |
| binário/AppImage linux | `linux/<projeto>/<versão>/<arquivo>` + `release.json` |
| pacote Python (PEP 503) | `mypy/simple/<projeto>/` |
| pacote npm | `npm/` |

Por isso o espelho do manifesto usa `~/Dev/Builds/docker/{project}/` em projetos
cujo único alvo é imagem. Mirrors remotos (`myriad:/var/data/FBNet/Builds`) são
sincronizados por rsync/scp, não por git. Não usar `crafts/` (reservado ao Craft
Anything).



| Formato | Build local (Linux x86_64) | Nota |
|---|---|---|
| `.whl` / `.tar.gz` / `sdist` | ✅ | puro Python trivial; com extensão C, construir por plataforma (manylinux) |
| `.AppImage` (linux amd64) | ✅ | nativo |
| `.msi` | ⚠️ possível | depende do stack do projeto (NSIS/WiX); teste por projeto |
| `.deb`/`.rpm` | ✅ | nativo |
| `.dmg` | ❌ | Apple exige build em macOS; assinatura/notarização idem |

## Multi-arch (docker-image)

- Builder `docker-container` (ex.: `multiarch`) constrói `linux/arm64` no
  host x86 via QEMU: **funciona, é mais lento** (contar 10–20 min por imagem
  arm64 em release). Alternativa quando a lentidão doer: builder nativo remoto
  (`docker buildx create --driver docker-context ssh://<alias>`) — a skill
  não configura isso por padrão; registrar como melhoria por projeto.
- Uma imagem multi-arch = um nome, várias plataformas dentro; cada host puxa
  a sua via `docker pull`.
- Driver `docker-container` **não** suporta `--load` multi-arch: `make build`
  valida sem exportar; a exportação real acontece no `--push` do release.

## Verificação pós-publicação (checklist do executor)

- `docker buildx imagetools inspect <imagem>:vX.Y.Z` → digest + plataformas
- `docker pull` em um host alvo (o próprio Aragorn, se aplicável)
- `curl -sI <public_url>/<path>/<arquivo>` → 200
- `release.json` presente no espelho local com o mesmo digest
