# Knowledge Base Template

Section-by-section skeleton for `knowledge-base.md`. Replace `<...>` placeholders
with project-specific content. **Skip** any section that genuinely does not apply
(e.g. no multi-domain fact). Keep the agent-reader tone and concrete SQL.

---

````markdown
---
type: database
status: ativo
owner: <owner-role>
readers: [data-analyst, ai-agent]
updated: <YYYY-MM-DD>
related:
  - database/schema.md
  - architecture/overview.md
source:
  - <path/to/ddl-or-migrations>
  - <path/to/orm-models-or-transforms>
---

# Knowledge Base — Tabelas e Views de Negócio do <Project>

> Documento de referência para **agentes de IA analistas de dados**. Descreve a natureza
> e os dados armazenados em cada tabela e view de negócio, para que o agente consiga
> elaborar consultas e processos adequados às solicitações do usuário.

## Escopo

**Inclui** (objetos de negócio):
- Tabelas: <list business tables>
- Views: <list business views>
- Funções de apoio: <list helper functions>

**Exclui** (processamento/configuração, fora deste documento): <list excluded tables
and why>. Essas tabelas são documentadas em `database/schema.md`.

## Convenções essenciais

| Item | Valor |
|---|---|
| SGBD | <engine + extensions, e.g. PostgreSQL + Citus columnar> |
| Schema | <schema name — qualifique sempre: schema.obj> |
| <Engine quirk> | <e.g. colunar append-only; sem CHECK; só BTREE/HASH> |
| Discriminador de domínio | <column, if a shared multi-domain fact exists> |
| Eixo temporal universal | <column, NOT NULL> |
| Refresh de análise | <routine to refresh snapshots after loads, if any> |

## Visão geral do modelo

```mermaid
<small diagram: fact + dimensions + catalog + reference, with the discriminator>
```

<narrative: what is the central fact, what are the dimensions, what the catalog holds,
what the reference table is for, and that views are the recommended analytical layer>

---

## 1. Tabela `<schema>.<fact>` (fato)

<one-line nature: append-only / columnar / shared by domains>

### Colunas

| Coluna | Tipo | Nulo? | Domínios que usam | Descrição |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |

### Derivação do eixo temporal por domínio

| Domínio | `<temporal_col>` = |
|---|---|
| ... | ... |

### Índices existentes

- `<idx>` — <UNIQUE?> em `(<cols>)`

### Regras e caveats

- <append-only: nunca UPDATE/DELETE>
- <sem CHECK: validações na aplicação — onde?>
- <duplicatas: como são tratadas; preferir views para análise>
- <consultas diretas vs views>

---

## 2. Tabela `<schema>.<dimension>` (dimensão <nature>)

<how it is populated — generated? loaded? by what?>

### Colunas

| Coluna | Tipo | Descrição |
|---|---|---|

### Uso analítico

- <join key, which period codes, useful filters>

---

## 3. Tabela `<schema>.<catalog>` (catálogo de metadados)

<one-line: catalog of <what>, holds JSONB metadata>

### Colunas

| Coluna | Tipo | Descrição |
|---|---|---|

### Estrutura do JSONB `<coluna>`

```json
{
  "campos": { "<coluna>": { "descricao": "...", "semantica": "...", "tipo_dado": "...",
    "restricoes": ["..."], "obrigatorio": true, "valores_permitidos": ["..."] | null } },
  "dominio": { "...": "..." },
  ...
}
```

> Para inspecionar metadados de um domínio ao montar uma consulta:
> `SELECT <jsonb_col> FROM <schema>.<catalog> WHERE <key> = '<value>';`

---

## 4. Tabela `<schema>.<reference>` (universo de <entity>)

<one-line: reference/lookup of domain entities>

### Colunas / Chave primária / Uso analítico

---

## 5. View materializada `<schema>.<mv>`

**Camada analítica principal.** <what it pre-computes: continuous time axis, forward-fill
method, derivations, filters>.

### Colunas expostas

`<comma-separated columns>`

### Índice / Refresh

```sql
<refresh routine, including any prerequisite function>
```

> **Atenção:** `<mv>` é um snapshot. Para dados ao-vivo, consulte a tabela base.

---

## 6..N. Views `<schema>.<view>`

<for each view: one-line purpose, columns, when to use, base table/domain filtered>

---

## Função `<schema>.<function>()`

```sql
<signature>
```

- <behavior, idempotency, return value, when to run>

---

## Domínios

<only if a shared multi-domain fact exists. For each domain, a summary table:>

### <DOMAIN_NAME>

| Atributo | Valor |
|---|---|
| Grupo / Categoria | ... |
| Moeda | ... |
| Provider | ... |
| Eixo temporal | `<col> = <derivation>` |
| Campos usados | ... |
| Validações | ... |
| Índices recomendados | ... |

<distinctions between similar domains, e.g. "paid vs declared">

---

## Padrões de consulta para o agente

### <most common analyst ask>

```sql
<runnable example>
```

### <aggregation by period using the dimension>

```sql
<runnable example joining fact + dimension>
```

### <inspect catalog metadata>

```sql
<runnable example>
```

### <refresh routine after a load>

```sql
<runnable example>
```

---

## Checklist de decisões do agente antes de consultar

1. **<continuous vs raw?>** → use `<mv>`/views for continuous series; base table for raw.
2. **<currency?>** → <per-domain currency; where it lives — column vs metadata>.
3. **<domain ambiguity?>** → <e.g. paid vs declared — which object for which>.
4. **<snapshot freshness?>** → <mv is snapshot; suggest refresh if recent data missing>.
5. **<aggregation?>** → join with `<dimension>` (<period codes>).
6. **<never UPDATE/DELETE on append-only facts>** → analysis is read-only.
````

---

## Notes for the agent writing the KB

- The skeleton assumes a **multi-domain shared fact** (sections 1, "Derivação do eixo
  temporal", and "Domínios"). If the project has one fact per domain instead, drop the
  discriminator framing and give each fact its own table section.
- A catalog of JSONB metadata (like InfoBR's `dominio`) is the single richest source of
  per-field semantics — always check for one before falling back to code/transforms.
- Keep Mermaid diagrams small (one fact + its dims); deeply nested diagrams break
  rendering.
- Every "caveat" should translate into an instruction an agent can obey ("never UPDATE",
  "refresh before trusting", "prefer view for continuous series").