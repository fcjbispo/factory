---
type: index
scope: inception
updated: YYYY-MM-DD
---

# Inception — Structured Elicitation

> Before an architect can design, the PO has to answer. This section holds the two artifacts that make that exchange traceable: the **questionnaire** (what was asked) and the **inception** (what was decided).

## Documents

| Scaffold | Produces | When |
|---|---|---|
| [`_template-questionnaire.md`](_template-questionnaire.md) | `YYYY-MM-DD-<topic>-q1.md`, `-q2.md`… | Whenever a request arrives with ambiguity the architect cannot resolve from existing documentation |
| [`_template-inception.md`](_template-inception.md) | `YYYY-MM-DD-<topic>-inception.md` | After the questionnaire rounds are answered and the topic is ready to be shaped |

## Two places, one template

The same questionnaire template serves two moments. Only the destination changes:

| Moment | Destination | Why |
|---|---|---|
| Before design — the inception phase | `inception/` | The topic does not exist yet; this is the record that creates it |
| During execution — a decision blocks the work | `context/` | The project is already running; the question belongs next to `active.md` |

## How the rounds work

```
request → q1 → answered → q2 (only what is still open) → answered → inception
                │                                              │
                └── unanswered items repeat in the next round ──┘
```

- **One topic per chain.** `q1`, `q2`, `q3` of the same topic share the prefix: `2026-12-13-billing-model-q1.md`.
- **10 to 15 items per round.** More than that and the quality of the answers drops; split into another round.
- **Answers live in the same file**, under the item they answer. Question and answer are never separated.
- **Unanswered items repeat** in the next round, marked as pending, until answered or explicitly discarded.
- **Every round is kept.** After the inception is written, move the rounds to `_arquivo/`; they are the evidence of how the decision was reached.
- **The inception cites the rounds** it consumed. The questionnaire is not rewritten into the inception — it is referenced.

## Rules that come from practice

| Rule | Why |
|---|---|
| Every item offers a **recommended option** with a one-line reason | The PO corrects instead of composing. It also documents what the architect already concluded |
| Every item keeps an `Outra resposta:` line | Closed options accelerate; the free line is what stops the questionnaire from forcing a false choice |
| Open-ended questions stay open | Checkboxes are for choosing among researched alternatives, never for eliciting knowledge the architect does not have yet |
| The questionnaire never blocks silently | An item left unanswered is data. It is repeated, not guessed |
| Language: template in English, content in the language the PO answers in | An explicit request for another language (a stakeholder, a client) overrides both |

## Owner

**senior-architect** opens and closes the rounds. **PO** answers. Any agent that reads the resulting inception may reopen a round if a genuine gap surfaces — it goes to `context/`, not to `inception/`.
