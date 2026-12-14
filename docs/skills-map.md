# pstack skill map (60 skills + 22 playbooks)

中文: [skills-map.zh-CN.md](skills-map.zh-CN.md) · Back to [README.md](../README.md)

The DSH port ships **60 skills**: 24 principles, 33 focused workflows, and 3 entry/control skills. **22 playbooks** live inside `/poteto-mode` and are selected by task (they are not standalone skills, so they have no slash command of their own).

## Entry and control (3)

- **poteto-mode** — the operating mode: picks a playbook, routes subagents/models/principles, and drives the task to evidence-backed completion.
- **poteto-help** — routes you to the right skill, playbook or principle and hands you a prompt to send.
- **setup-pstack** — detects DSH providers/models/efforts, asks for a reasoning budget, and writes `~/.dsh/pstack-models.md`.

## Understand, communicate, write (12)

- **bro** — restate the last reply in plain language with no jargon.
- **how** — explain how the code works today and where new code should live.
- **why** — explain why the code is shaped this way, where a number came from, and the tradeoffs behind it.
- **teach** — combine `how` and `why` into a plain explanation of a change or subsystem.
- **recall** — rebuild recent working context from chat history and live state into an actionable brief.
- **ketchup** — catch up on what changed in this chat since your last message, with small visuals and every waiting decision listed.
- **ketchup-video** — like `/ketchup`, delivered as a short subtitled slide video with waiting calls as text below.
- **in-your-own-words** — restate the user's goal and problem in your own words before starting.
- **reframe** — find the expert words for what you are building and rewrite the description with them.
- **sharpen** — rewrite a prompt deeper, not longer: add the material, method and outside check an expert would bring.
- **technical-writing** — standards for docs, RFCs, READMEs, PR descriptions and commit messages.
- **unslop** — cut AI tells from any writing.

## Design, architecture and adversarial review (7)

- **architect** — settle types, signatures and module structure before code, and stay aligned while implementation fills in.
- **arena** — run several candidates on the same brief, pick a base, and graft the strongest parts of the others into it.
- **interrogate** — have different models review a diff adversarially and try to break it.
- **swarm** — fan out parallel workers for coverage, slices or races, then return one report.
- **figure-it-out** — design an auditable run for a large or cross-cutting task when no narrower playbook fits.
- **statechart** — check a TLA+ model or Lean 4 proof and draw it as Mermaid, with shortest bug paths or unproven gaps.
- **benchmark-checklist** — vet a performance measurement (limiter, tuning, limits, errors, repeatability) before trusting or reporting it.

## Build, verify and quality (11)

- **tdd** — write the failing test first when explicitly asked or when a cheap local test target exists.
- **create-verification-skill** — generate a project-local skill that drives the real app like a user and leaves evidence.
- **maintain-verification-skill** — keep a verification skill and its feature map honest as the app changes.
- **create-formal-verification-skill** — generate a formal verification skill for costly, hard-to-test properties.
- **maintain-formal-verification-skill** — update a formal verification after code changes and tell drift from a real bug.
- **blast-radius** — find what a change could break outside the diff and prove the one fact that makes it safe.
- **no-comments** — run Comment Sicko as an independent comment reviewer, fix real findings, and encode claimed constraints.
- **no-prose** — audit agent-facing prose, encode enforceable rules as code/types/lints/tests, and prune the rest by blinded ablation.
- **correct** — find mistakes agents keep repeating in this repo and make them structurally impossible.
- **typescript-best-practices** — TypeScript rules for reading or editing `.ts`/`.tsx` work.
- **make-bot-ui** — build a page whose buttons wake a remote agent over an external webhook (keep the sender key in a local file, not chat).

## Retrospective, growth and records (3)

- **automate-me** — turn your working habits and preferences into a personal `-mode` skill.
- **reflect** — mine a finished task or transcript for durable learnings and route them to skill edits.
- **show-me-your-work** — keep a reviewable decision log (what, why, evidence, result) for long or unattended runs.

## The 24 principles (`principle-*`)

Principles are one-rule skills that `/poteto-mode` cites in replies and that you can name mid-task to steer the agent.

- **principle-attack-the-premise** — when several fixes sharing one premise fail the same gate, write the premise down and test it directly.
- **principle-boundary-discipline** — concentrate validation at system boundaries; trust already-validated internals.
- **principle-build-the-lever** — build the tool, script or proof that does or proves the work instead of grinding by hand.
- **principle-encode-lessons-in-structure** — when you write the same instruction twice, encode it as a lint, type, test or structure.
- **principle-exhaust-the-design-space** — build 2–3 prototypes and compare before committing to a novel interaction or architecture.
- **principle-experience-first** — choose user delight over implementation convenience; fewer polished features beat more rough ones.
- **principle-explain-the-number** — explain where a number came from and whether it is comparable before trusting or reporting it.
- **principle-fix-root-causes** — trace a symptom to the first place the system went wrong and fix it there.
- **principle-foundational-thinking** — settle core types, data structures and concurrent sharing before writing logic.
- **principle-guard-the-context-window** — route bulk work to subagents and keep summaries, not raw dumps, in the main thread.
- **principle-laziness-protocol** — bias toward deletion and the smallest change; avoid unnecessary abstractions, layers and signal threading.
- **principle-make-operations-idempotent** — make commands, lifecycle steps and loops converge to the same state after crashes, restarts and retries.
- **principle-migrate-callers-then-delete-legacy-apis** — migrate callers and delete old internal APIs in the same wave; no compatibility layers by default.
- **principle-minimize-reader-load** — reduce layers between question and answer and hidden state in the reader's head; collapse single-caller shapes.
- **principle-model-the-domain** — model the domain before writing stateful or branch-heavy logic.
- **principle-never-block-on-the-human** — do not ask “should I do X?” on reversible work.
- **principle-outcome-oriented-execution** — in planned rewrites and migrations, converge on the target architecture rather than preserving smooth intermediate states.
- **principle-prove-it-works** — before declaring done, verify on the real artifact (run it, read the real value, inspect the diff), not a proxy.
- **principle-redesign-from-first-principles** — redesign from first principles when integrating a new requirement into an existing design.
- **principle-separate-before-serializing-shared-state** — eliminate shared state before serializing concurrent access.
- **principle-sequence-verifiable-units** — break multi-step work, commits and PRs into small units that each end in a verifiable result.
- **principle-subtract-before-you-add** — remove dead code, redundant validators and stub references before adding or rewriting.
- **principle-test-behavior-not-implementation** — assert what users can observe so tests fail on behavior breaks and survive refactors.
- **principle-type-system-discipline** — make illegal states unrepresentable with types, brands and exhaustive checks.

## The 22 playbooks (inside `/poteto-mode`)

Describe the task and `/poteto-mode` picks one; you can also name a playbook directly.

- **authoring-a-skill** — create or modify a skill
- **autonomous-run** — run one task autonomously against a checkable finish condition
- **autopilot-full** — drive a queue fully: open PRs, verify, babysit, merge
- **autopilot-stack** — drive a queue but stop before merging
- **babysit** — drive a PR to merge-ready and stop there
- **bug-fix** — reproduce, fix, verify
- **eval** — evaluate a skill or approach with controlled/blinded runs
- **feature** — build a new feature
- **hillclimb** — hill-climb a metric or performance number
- **investigation** — read-only investigation
- **multi-phase-plan** — write a plan for multi-phase or stacked PR work
- **opening-a-pr** — open a focused PR
- **pause-safely** — pause cleanly with a resume note
- **perf-issue** — diagnose a performance issue
- **prototype** — prove a design with a prototype
- **refactoring** — refactor
- **runtime-forensics** — runtime forensics
- **session-pickup** — take over a prior session or branch
- **shipping** — land and merge a stack
- **trace-forensics** — trace forensics
- **visual-parity** — visual parity
- **worktree-cleanup** — prune git worktrees

## Notes

- 59 of the 60 skills keep upstream's user-invoked setting (`disable-model-invocation: true`); `/setup-pstack` is model-invocable and can load from natural language.
- DSH mappings: [docs/harness/dsh.md](harness/dsh.md). Attribution: [NOTICE.md](../NOTICE.md). Upstream baseline: [UPSTREAM.md](../UPSTREAM.md).
