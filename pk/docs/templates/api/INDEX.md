---
type: index
scope: api
updated: YYYY-MM-DD
---

# API — Interface Contracts

Every API must have a defined contract **before** implementation.
The contract is the source of truth — implementation follows the contract, never the opposite.

## Active Contracts

| File | Type | Version | Status | Owner |
|---|---|---|---|---|
| — | REST / GraphQL / Events | — | — | — |

## How to use

- REST: copy `_template-rest.yaml` to `<name>-api.yaml` (OpenAPI 3.1)
- GraphQL: copy `_template-graphql.graphql` to `<name>-api.graphql` (complete SDL)
- Events/Messages: copy `events/_template-event.yaml` to `events/<name>-event.yaml` (payload, producer, consumers)
- Name files in `kebab-case` with type suffix: `users-api.yaml`, `order-events.md`
- When creating a new contract, add the entry in the table above and communicate to @fullstack-developer
