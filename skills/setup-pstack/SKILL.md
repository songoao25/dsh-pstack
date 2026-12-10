---
name: setup-pstack
description: Configure which models pstack uses per role in DeepSeek Harness (DSH). Enumerates the providers and models this machine can spawn subagents with, asks for a reasoning budget, and writes ~/.dsh/pstack-models.md. Use for /setup-pstack, "configure pstack models", "pstack budget", or changing pstack's model choices.
disable-model-invocation: true
---

# Setup pstack (DSH)

DSH has no Cursor model slugs. A subagent takes `provider`, `model` and `reasoning_effort` on each call (see `docs/harness/dsh.md`). This skill records one choice per role so the other skills can pass the same route every time.

The settings file is **`~/.dsh/pstack-models.md`**. DSH does not load it on its own: read it when a skill needs to pick a model, and skip it silently when it is missing.

## 1. Detect what this machine can use

Inside `run_code`:

```ts
const providers = await tools.list_subagent_models({})
```

Then query each provider, and each model you care about, for the efforts it accepts:

```ts
await tools.list_subagent_models({ provider: "..." })
await tools.list_subagent_models({ provider: "...", model: "..." })
```

Write down only real entries. Never invent a provider, model or effort. The value `inherit-parent` is always valid and means: omit `provider`/`model` and let the child use the session route.

If nothing is listed, say so and stop. Do not fall back to a model family that is not authorized.

## 2. Ask for a budget

Use `ask_user_question` with these labels:

- `large — xhigh reasoning`
- `medium — high reasoning`
- `small — medium reasoning`

If the file already exists, name the current budget in the question. With no file, `large` matches the defaults below.

## 3. Write the file

Roles and defaults:

| role | used by | default effort |
| --- | --- | --- |
| owner | poteto-mode coordinating turns | xhigh |
| worker | code edits, implementation | high |
| reviewer | interrogate, review passes | xhigh |
| researcher | why, how, recall, web research | high |
| arena runner | arena parallel attempts | high |
| arena judge | arena cross-judge | xhigh |
| interrogate reviewer | adversarial review | xhigh |

Apply the budget: `large` keeps effort, `medium` drops one step, `small` drops two, on the ladder `xhigh > high > medium > low`. Never go above `xhigh` or below `low`. If the chosen effort is not accepted by that model, use the same model's highest accepted effort at or below the target and say so.

Pick a concrete `provider` + `model` for each role from step 1. When the user has only one authorized model, every role uses it; write that explicitly instead of leaving roles blank.

Write the whole file, overwriting the previous one:

```md
# pstack models (DSH)

budget: large

| role | provider | model | effort |
| --- | --- | --- | --- |
| owner | <p> | <m> | xhigh |
| worker | <p> | <m> | high |
...
```

Keep the table machine-readable: one role per line, four columns, no prose inside it.

## 4. Confirm

Show the file back to the user with the roles and values, and mention any role that fell back because the chosen effort was unavailable. Do not write anything into `AGENTS.md`: model routing is not a rule, and it changes more often than rules do.
