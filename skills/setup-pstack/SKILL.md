---
name: setup-pstack
description: Configure which models pstack uses per role in DeepSeek Harness (DSH). Enumerates the providers and models this machine can spawn subagents with, asks for a reasoning budget, and writes ~/.dsh/pstack-models.md. Use for /setup-pstack, "configure pstack models", "pstack budget", or changing pstack's model choices.
---

# Setup pstack (DSH)

DSH has no Cursor model slugs. A subagent takes `provider`, `model` and `reasoning_effort` on each call (see `docs/harness/dsh.md`). This skill records one choice per role so the other skills can pass the same route every time.

The settings file is **`~/.dsh/pstack-models.md`**. DSH does not load it on its own: read it when a skill needs to pick a model. If the file or a role row is missing, a skill falls back to `tools.list_subagent_models({})` and picks an authorized route, or omits the route fields to inherit the session route.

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

Write down only real entries: provider, model, and the model's actual accepted effort names. Never invent a provider, model or effort. Effort names differ by route (for example a route may accept `low`, `high`, `max`; do not assume `xhigh`/`medium` exist). The value `inherit-parent` is always valid and means: omit `provider`, `model` and `reasoning_effort` and let the child use the session route.

If nothing is listed, say so and stop. Do not fall back to a model family that is not authorized.

## 2. Ask for a budget

Use `ask_user_question` with these labels:

- `large — highest available reasoning`
- `medium — one step below highest`
- `small — two steps below highest`

If the file already exists, name the current budget in the question. With no file, `large` matches the defaults below.

## 3. Write the file

Roles and defaults:

| role | used by | default effort |
| --- | --- | --- |
| owner | coordinating turns and autopilot owners | highest available |
| worker | code edits, implementation, verification | one step below highest |
| reviewer | review passes (no-comments) | highest available |
| researcher | why, how, recall, automate-me, maintain-verification-skill | one step below highest |
| arena runner | arena parallel attempts | one step below highest |
| arena judge | arena cross-judge | highest available |
| interrogate reviewer | adversarial review | highest available |

Apply the budget against each chosen model's actual accepted effort list, ordered from lowest to highest: `large` keeps the default, `medium` lowers the target one step on that model's list, and `small` lowers it two steps. Never go below the lowest or above the highest accepted effort. If a model accepts only one effort, use that effort for every role. If the target is not accepted, use the model's highest accepted effort at or below the target and say so. A role set to `inherit-parent` keeps that value.

Pick a concrete `provider` + `model` for each non-inherited role from step 1. When the user has only one authorized model, every role uses it; write that explicitly instead of leaving roles blank.

Write the whole file, overwriting the previous one:

```md
# pstack models (DSH)

budget: large

| role | provider | model | reasoning_effort |
| --- | --- | --- | --- |
| owner | <provider> | <model> | <highest accepted> |
| worker | <provider> | <model> | <second highest accepted> |
| reviewer | <provider> | <model> | <highest accepted> |
| researcher | <provider> | <model> | <second highest accepted> |
| arena runner | <provider> | <model> | <second highest accepted> |
| arena judge | <provider> | <model> | <highest accepted> |
| interrogate reviewer | <provider> | <model> | <highest accepted> |
```

For a role that inherits the session route, write `inherit-parent` in the provider column and `—` in the model and effort columns. Keep the table machine-readable: one role per line, four columns, no prose inside it.

## 4. Confirm

Show the file back to the user with the roles and values, and mention any role that fell back because the chosen effort was unavailable. Do not write anything into `AGENTS.md`: model routing is not a rule, and it changes more often than rules do.
