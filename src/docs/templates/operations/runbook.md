---
type: runbook
status: draft
owner: devops-sre
readers: [all]
updated: YYYY-MM-DD
related:
  - architecture/overview.md
  - operations/postmortems/
---

# Runbook — Critical Procedures

> Living document with **real, executable commands**. A procedure that has never been run is a guess, not a runbook.
> Updated by @devops-sre after every incident or infrastructure change.

## Service inventory

| Service | Where it runs | Health check | Owner |
|---|---|---|---|
| | | `curl -fsS https://…/health` | |

## Deploy

```bash
# [the actual commands, in order]
```

| Step | Command | Expected output | Rollback |
|---|---|---|---|
| 1 | | | |

## Rollback

> The rollback must be executable by someone who was not involved in the deploy.

```bash
# [commands]
```

| Trigger | Action | Time to recover |
|---|---|---|
| | | |

## Restart and recovery

| Situation | Command | Verify with |
|---|---|---|
| Process hung | | |
| Node lost | | |

## Backups

| What | Where | Frequency | Retention | Restore command |
|---|---|---|---|---|
| | | | | |

> **Untested backup is not a backup.** Record the date of the last successful restore test.

| Last restore test | Result | By |
|---|---|---|
| YYYY-MM-DD | | |

## Monitoring and alerts

| Signal | Threshold | Where it fires | First response |
|---|---|---|---|
| | | | |

## Access and credentials

| Access | Who needs it | How it is granted | Rotation |
|---|---|---|---|
| | | | |

> Never write a password, token or key in this file. Record **where** the secret lives and **who** can read it.

## Known failure modes

| Symptom | Likely cause | Mitigation | Reference |
|---|---|---|---|
| | | | [postmortem link] |

## Change history

| Date | Change | By |
|---|---|---|
| YYYY-MM-DD | Initial version | devops-sre |
