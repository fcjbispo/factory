---
type: security-policies
status: draft
owner: security-analyst
readers: [all]
updated: YYYY-MM-DD
related:
  - security/threat-models/
  - database/data-policies.md
---

# Security Policies

> Mandatory reading for all agents. Reviewed by @security-analyst every 6 months or after any incident.
> **Active vulnerabilities are never recorded in this repository** — they go to the private channel and to the PO.

## Scope

> Which systems, environments and data this policy covers. Name what is out of scope too.

## Authentication and authorization

| Item | Rule | Enforcement |
|---|---|---|
| Password storage | [algorithm and parameters] | |
| Session lifetime | | |
| MFA | required for [which roles] | |
| Authorization model | RBAC / ABAC / ownership | |
| Privilege escalation | reviewed by @security-analyst | |

## Secrets

| Rule | Detail |
|---|---|
| Where secrets live | [secret manager / CI variables] — never in the repository |
| Rotation | [period] |
| Access | least privilege, named humans, auditable |
| Leak response | rotate first, then clean history, then postmortem |

> Committing a secret is an incident, not a mistake to fix quietly. Rotate before anything else.

## Dependencies

| Rule | Detail |
|---|---|
| Source of truth | [lockfile committed] |
| Vulnerability scanning | [tool and frequency] |
| Update cadence | |
| Unmaintained dependency | replaced or isolated within [period] |

## Logging and monitoring

| What is logged | Retention | Never logged |
|---|---|---|
| authentication events, authorization failures | [period] | passwords, tokens, full PII, card numbers |

## Input handling

- All external input is untrusted: validate at the boundary, escape at the output.
- Parameterised queries only. String-built SQL is forbidden.
- File uploads: validate type by content, limit size, store outside the web root.

## Incident response

| Phase | Action | Owner |
|---|---|---|
| Detection | | |
| Containment | | |
| Eradication | | |
| Recovery | | |
| Postmortem | mandatory for S1 | devops-sre |

## Reviews

| Date | Reviewer | Scope | Outcome |
|---|---|---|---|
| YYYY-MM-DD | security-analyst | initial version | |

## Change history

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | security-analyst |
