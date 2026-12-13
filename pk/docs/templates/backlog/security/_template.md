---
type: backlog-item
category: security
status: open
severity: high
owner: po
created: YYYY-MM-DD
updated: YYYY-MM-DD
deadline: YYYY-MM-DD
related: []
---

# [Security] Short and descriptive title

> ⚠️ **Never write exploit details, live credentials or an unpatched attack path in this repository.**
> Active vulnerabilities are reported to the PO through the private channel. This file is created **after**
> the fix is deployed and records the incident, the patch and the prevention — not the open hole.

## Identification

| Field | Value |
|---|---|
| Type | CWE / CVE / misconfiguration / exposed secret |
| Reference | CVE-XXXX-YYYYY or internal id |
| Source | dependabot / Snyk / Trivy / OWASP / manual audit / report |
| Component affected | |
| Severity | `critical` / `high` / `medium` / `low` |
| Deadline | critical 24h · high 7d · medium 30d · low 90d |

## Exposure

| Field | Value |
|---|---|
| Reachable from | internet / internal network / local only |
| Requires authentication | yes / no |
| Data at risk | [classification level from `database/data-policies.md`] |
| Exploited in practice | yes / no / unknown |

## Resolution

> What was done. Rotation of credentials comes first, then the fix, then history cleanup.

| Step | Done | By | Date |
|---|---|---|---|
| Rotate affected secret | | | |
| Deploy fix | | | |
| Verify exposure is closed | | | |
| Purge from git history (if committed) | | | |

## Prevention

> What stops this class of problem from coming back: a linter rule, a test, a pipeline gate, a policy line.

## Postmortem

> Mandatory for `critical`. Link it here.

## History

| Date | Status | By | Note |
|---|---|---|---|
| YYYY-MM-DD | open | po | Item created |
