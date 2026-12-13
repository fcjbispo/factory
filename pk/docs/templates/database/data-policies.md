---
type: data-policy
status: draft
owner: security-analyst
readers: [all]
updated: YYYY-MM-DD
related:
  - database/schema.md
  - security/policies.md
---

# Data Classification and Retention

> Every field holding personal or sensitive data must be classified here **before** it reaches production.
> LGPD (Brazil) and GDPR (EU) apply whenever the data subject may be in those jurisdictions. When in doubt, classify and treat as personal data.

## Classification levels

| Level | Definition | Examples | Handling |
|---|---|---|---|
| `public` | Disclosable without harm | product catalogue | none |
| `internal` | Business data, not personal | aggregated metrics | access control |
| `confidential` | Personal data (PII) | name, e-mail, address, tax id | encryption at rest, access logging |
| `restricted` | Sensitive personal data or secrets | health, biometrics, credentials, payment | encryption, field-level access, audit trail |

## Field inventory

| Entity | Field | Level | Legal basis | Retention | On expiry |
|---|---|---|---|---|---|
| | | | contract / consent / legal obligation / legitimate interest | [period] | hard delete / soft delete / anonymise |

> **Legal basis** must be one of the LGPD Art. 7 or GDPR Art. 6 bases. "Because we need it" is not a legal basis.

## Retention policy

| Level | Retention | After retention |
|---|---|---|
| `public` | indefinite | — |
| `internal` | [period] | anonymise |
| `confidential` | [period] | hard delete |
| `restricted` | [period] | hard delete + audit record of the deletion |

## Data subject rights

| Right | Where it is served | Owner |
|---|---|---|
| Access and portability | [endpoint or procedure] | |
| Correction | | |
| Deletion | | |
| Revocation of consent | | |

## Third parties

| Provider | Data shared | Level | DPA in place | Region |
|---|---|---|---|---|
| | | | yes / no | |

> Transferring personal data outside Brazil or the EU requires a documented legal mechanism. Register it here before the integration goes live.

## Change history

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | security-analyst |
