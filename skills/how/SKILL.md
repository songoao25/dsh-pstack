---
name: how
description: "Use for \"how does X work\", code walkthroughs before changing something, and placement / ownership / layering questions (\"where should this live\", \"which package owns this\", \"is this the right layer\"). Explains subsystem architecture, runtime flow, onboarding mental models. Use why for motivation."
disable-model-invocation: true
---

# How

Explore the codebase to answer "how does X work?" questions.

If the scope is ambiguous, state your interpretation and explore. The user can redirect.

## 1. Explain

Spawn one researcher subagent that explores and explains in one pass. Start it from `run_code`:

```ts
const brief = [
  "You are writing an architectural explanation for a senior engineer.",
  "Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model.",
  "They should understand the architecture well enough to start working in it confidently.",
  "Do not edit any file. You have read-only access to the codebase.",
  "",
  "Question: " + question,
].join("\n")

await tools.subagent({
  description: "Explain " + area,
  prompt: brief,
  provider, model, reasoning_effort, // the researcher route
})
```

Take `provider`, `model` and `reasoning_effort` from the `researcher` row of `~/.dsh/pstack-models.md` (written by `/setup-pstack`). If the file or that row is missing, call `tools.list_subagent_models({})` and pick a route this machine is authorized for; if you cannot, omit the three fields so the child inherits the session route. Never invent a provider or model.

DSH subagents have no read-only mode. The brief forbids edits; check `git status --short` when it returns, and discard or report any edit it made.

## 2. Present

Present the subagent's output. Light edits for clarity or context from the conversation are fine. Do not substantially rewrite it.
