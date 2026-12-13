---
type: backlog-item
category: performance
status: open
severity: medium
owner: po
created: YYYY-MM-DD
updated: YYYY-MM-DD
metric: ""
related: []
---

# [Performance] Short and descriptive title

> A performance ticket without a measurement is an opinion. The baseline below is measured **before** any change.

## Symptom

> What is slow, for whom, under what load. Latency, throughput, error rate or resource usage — name the metric.

## Baseline

| Metric | Current | Target | Measured how |
|---|---|---|---|
| p95 latency | | | [tool, command] |
| Throughput | | | |
| CPU / memory | | | |

**Environment**: [hardware, dataset size, concurrency]

## Hypothesis

> Why is it slow? N+1 query, missing index, synchronous I/O, allocation in a hot loop, wrong algorithm.

> If you cannot state a hypothesis, the first task is profiling, not optimising.

## Proposed change

| Change | Expected gain | Risk |
|---|---|---|
| | | |

## Benchmark

> Before and after, same environment, same dataset. Include the command so it can be repeated.

| Scenario | Before | After | Delta |
|---|---|---|---|
| | | | |

## Acceptance criteria

- [ ] Target metric met
- [ ] No functional behaviour changed
- [ ] The benchmark is committed and repeatable

## History

| Date | Status | By | Note |
|---|---|---|---|
| YYYY-MM-DD | open | po | Item created |
