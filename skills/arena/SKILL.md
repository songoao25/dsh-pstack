---
name: arena
description: "Spawn N parallel candidates at the same task, pick a base, graft the strongest parts of the losers into it. Use for /arena, 'arena this', 'throw it in the arena', or when one attempt at a non-trivial artifact would lock in the wrong shape."
disable-model-invocation: true
---

# Arena

Open `tools.todo_write` with one entry per phase (Frame, Fan out, Cross-judge, Pick, Graft, Verify) before launching anything.

## Phase A: Frame

Every candidate gets the same prompt, so the prompt is the contract.

1. State the artifact each candidate is producing.
2. Derive the rubric, 3-6 concrete gradeable criteria for what success looks like on *this* task. It is the picker's tool in Phase D. Candidates only see the task.
3. Choose the runners. Start from the `arena runner` row of `~/.dsh/pstack-models.md` (written by `/setup-pstack`), then call `tools.list_subagent_models({})` for the providers and model ids this machine is authorized for. Pick at least two runners from **different providers or model families** when the machine offers them; a diverse panel is the point. Each runner is a `provider` + `model` + `reasoning_effort` triple. `inherit-parent` means omit the three fields and let that candidate run on the session route. If only one route is authorized, run every candidate on it and say that the panel had no diversity. Never invent a provider or model, and never pass a slug a tool rejected.
4. Give each candidate its own output location (a git worktree where possible, otherwise `/tmp/arena-<slug>/candidate-<n>/`), per the **separate-before-serializing-shared-state** principle skill.

## Phase B: Fan out

Start all N candidates in one `run_code` program, one `tools.subagent` call each, with the task, the path to the shared grounding, its own output path, and instructions to produce the artifact and a short rationale naming the alternatives it considered and what it rejected. Each call returns an agent name immediately; the candidates run independently and their completion notices arrive on their own.

If a candidate produces no output or fails, proceed with N-1 and note the dropout.

## Phase C: Cross-judge

After all Phase B candidates complete, start one judge subagent from the `arena judge` row of `~/.dsh/pstack-models.md`, on a provider that is **not** the parent's provider. If the models file is missing, call `tools.list_subagent_models({})` and pick an authorized provider other than the parent's. If every authorized provider is the parent's, skip the judge and say that the vendor check did not run. The judge must not edit files: say so in its brief and check `git status --short` after.

While you read in Phase D, the judge scores each candidate, by path label, on each rubric criterion and recommends a base.

## Phase D: Pick a base

Read every candidate end to end before picking. Score each against the rubric criterion by criterion, not on holistic feel, and compare with the cross-judge when Phase C ran one. Agreement on the base confirms the pick. Disagreement means one of you is biased or the rubric was ambiguous. Read both rationales before deciding.

Pick the base a future maintainer can extend most easily without breaking invariants. When two feel tied, prefer the cleaner boundary or smaller API, per the Laziness Protocol.

## Phase E: Graft

Walk each losing candidate once more for what is worth porting into the base, usually one or two things per candidate, not most of it. Fold each graft in by hand, per the **redesign-from-first-principles** principle skill, so the result stays coherent under one mental model. Don't paste mechanically.

If the candidates converge on one shape, that is strong agreement. Note it and ship the consensus shape. No graft is needed. If they wildly diverge, Phase A was under-specified. Reframe and re-run rather than averaging the divergence.

## Phase F: Verify

Verify the synthesized artifact like any other output, per the **prove-it-works** principle skill. If verification finds a problem the arena missed, either Phase A was wrong (re-frame and re-run) or a candidate caught it and you missed the graft (go back to Phase E). Don't paper over it.

## Outputs

One synthesized artifact, with a short synthesis note alongside naming the base and why, the cross-judge's verdict or that Phase C skipped the judge, each graft with its source candidate, what was rejected and why, any convergence or dropouts, and the verification result.
