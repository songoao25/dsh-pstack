---
name: swarm
description: "Fan out N parallel workers, drain them, and return one report. Use for /swarm, 'swarm this', or parallel coverage, races, gauntlets, and exploration."
disable-model-invocation: true
---

# Swarm

## Start

Open `tools.todo_write` with one entry per phase before launching anything.

1. Frame
2. Fan out
3. Aggregate
4. Report

## Phase A: Frame

1. State the done predicate and the artifact or report the swarm must return.
2. Choose the shape. Partition into slices, race N workers on identical briefs, or mix both. For a race or mixed shape, declare `first pass`, `rank all`, or `best-of` before spawning.
3. Pick the worker route from the `worker` row of `~/.dsh/pstack-models.md` (written by `/setup-pstack`): `provider`, `model`, `reasoning_effort`. For `inherit-parent`, omit all three so the workers run on the session route. If the file or that row is missing, call `tools.list_subagent_models({})` and pick an authorized route; if you cannot, omit the three fields and say so. Never invent a provider or model. For a model race, name each arm's route up front.
4. Give each worker its own writable output when it writes. When workers verify or measure commits, each brief names the exact SHAs. A measurement brief also names the method (sample count, what one sample is, order). The worker records both in its result.

## Phase B: Fan out

Start every worker in one `run_code` program, one `tools.subagent` call per worker:

```ts
await Promise.all(workers.map(w => tools.subagent({ description: w.name, prompt: w.brief, provider, model, reasoning_effort })))
```

Each call returns an agent name immediately; the workers run independently and each completion notice arrives on its own. Do not wait inside the program.

Workers run locally in your checkout; DSH has no cloud environment. When a worker will edit files or commit, its brief tells it to call `enter_worktree` first (omit `name` for a fresh worktree, or give it a unique name), do all work in that checkout, report the branch or path, and use `exit_worktree` to return if needed. A read-only worker gets the repository path. Give every worker that writes its own output path. A worker that must start from a non-default pushed branch runs `git fetch` and checks that branch out in its own worktree.

Every brief stands alone. Include the goal, scope, exact slice or race arm, how to verify, and what to report. Reports use `PASS`, `ISSUES`, or `BLOCKED` with evidence. A worker that can prove a defect reports `ISSUES` and lists every issue it can prove, not only the first.

If a worker fails or never reports, `tools.list_agents({})` and `tools.send_message` once to ask for its status. If it is gone, proceed with N-1 and note it.

## Phase C: Aggregate

Read the terminal results from the completion notices. Drop a result that does not record the SHAs and method its brief names, and respawn that worker once with the same brief. After a second miss, record a gap. A gap does not count as a pass. For coverage, every required slice needs a result. For a race, apply the selection rule declared up front. Use first pass, rank all, or best-of. Do not paste raw worker dumps.

## Phase D: Report

Return one consolidated in-chat report with a result table, issue one-liners, gaps or dropouts, and the race rule when used.
