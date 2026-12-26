# pstack in DeepSeek Harness (DSH)

pstack was written for Cursor. Read this file once per session, then map each Cursor name in a skill with the tables below. `<pstack>` means the folder that holds `skills/` and `docs/`.

Behavior baseline: **DSH 0.3.0-rc.2**; local skill listing was smoke-rechecked on **DSH 0.3.0-rc.5** (2026-12-26), not every workflow below. If a Cursor field has no row here, drop it and say so. Never pass a field or value the DSH tool schema rejects.

## How DSH executes tools

In the **PTC preset** (the default for this desktop profile), DSH exposes exactly one tool the model may call directly: `run_code`. Every other tool — `bash`, `read`, `write`, `edit`, `grep`, `glob`, `subagent`, `todo_write`, `web_search`, `web_fetch`, `ask_user_question`, `enter_worktree`, `exit_worktree`, the MCP servers — is called **inside** a `run_code` program:

```ts
const r = await tools.bash({ description: "Run tests", command: "pnpm test" })
inspect(r.stdout.text)
```

In a native/standard preset, the same tools are exposed directly and do not need the `run_code` wrapper; use the schemas you actually see.

When a skill says "run X" or "read Y", write the small program, run it, and read what it returns. Do not ask the user to run the command themselves.

## Tools

| Cursor | DSH |
| --- | --- |
| `Read` | `read` inside `run_code`, or the direct `read` tool in native presets. |
| `Write` / `Edit` | `write` / `edit` inside `run_code`. Read before overwriting; prefer `edit` for targeted changes. |
| Shell / terminal | `bash` with `description` and `command`. Use `workdir` instead of `cd`. |
| `Grep` / `Glob` | `grep` / `glob` tools (not shell `grep`/`find`). |
| `Task` (subagents) | `subagent` (fresh context) or `subagent_fork` (inherits the conversation). |
| `AskQuestion` | `ask_user_question`. |
| Todo list | `todo_write` — send the complete list each time. |
| Worktree | `enter_worktree({ name?, from? })` creates or enters a worktree and moves the session there; `exit_worktree()` returns to the original checkout. Subagents start in the caller's workspace directory, so call `enter_worktree` before spawning when the child needs its own checkout. `create_worktree` no longer exists in DSH. |
| `WebFetch` / `WebSearch` | `web_fetch` / `web_search`. |
| `/loop` | No Cursor `/loop`. Use `schedule_create` only when the operator explicitly asks for a scheduled/recurring task; otherwise keep iterating with a timed `run_code` loop inside the turn. |
| `bugbot` | No equivalent. Use `interrogate` + `tdd` + the project's own CI. |
| Run another pstack skill (`/name`) | The user types `/name`. The model can load a model-invocable skill with the `skill` tool; for a user-only skill, read its `SKILL.md` from the skill folder and follow it. |
| Browser / desktop automation | Use the driver available in this session: DSH **Computer use** (built-in plugin; the `cua` tool / PTC API; older DSH versions named it `cua_run_code`), or a browser MCP / browser skill already configured in the profile. If none is configured, use the project's own harness or ask the user; do not add a new browser dependency without approval. |

## Skills

- Global: `$DSH_HOME/skills/<name>/SKILL.md` (default `~/.dsh/skills`; this repo's `install.sh` links them there).
- Project: `<projectRoot>/.dsh/skills/<name>/SKILL.md`. DSH also scans `.agents/skills` (project rank 200, user rank 500); project skills outrank user skills. The project root is the nearest ancestor containing `.git`.
- Discovery is one level deep: only `<root>/<name>/SKILL.md` or `<root>/<name>.md` load. Nested category folders such as `<root>/<handle>/<handle>-mode/SKILL.md` are ignored.
- Name: kebab-case, matching the folder and frontmatter `name`; users invoke it as `/name`.
- Frontmatter: `name` and `description` are required; `whenToUse`, `metadata`, `disable-model-invocation` and `user-invocable` are optional.
- `disable-model-invocation: true` keeps the skill out of the model-visible catalog. DSH still serves it through `skills/list` to the `/` menu, marked user-only. The user can type `/name`; the model cannot auto-load it. Use only `disable-model-invocation` (or `user-invocable`); `modelInvocable` is not valid frontmatter and makes DSH drop the skill.
- Most pstack skills keep `disable-model-invocation: true` on purpose. `/setup-pstack` is model-invocable so "configure pstack models" can load it from the user's words. To make any skill auto-loadable, remove that line and make its `description` say when to use it.
- Scripts have extra runtime needs: Node (DSH ships one), `zstd` + `rg` + `jq` + `gh` for `worktree-audit.sh`, and `bun` for `watch-pr`. Check before relying on them.

## Subagents

| Cursor | DSH |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent({ description, prompt })` |
| `readonly: true` | Put "do not edit files" in the prompt; check `git status` after it returns. |
| `run_in_background: true` | Omit; subagents run independently and notify on completion. |
| `resume` | `send_message` to the same agent, or start a new one with the earlier result pasted in. |
| `file_attachments` | List absolute paths in the prompt. |
| `poteto-agent`, `comment-sicko` | DSH has no agent definition files: copy the role text from `agents/<name>.md` into the subagent prompt. |
| `environment: "cloud"` | No cloud environment. Call `enter_worktree` first if the child should work in an isolated checkout, then spawn the subagent there. |

Give each subagent one self-contained task. It does not see this conversation unless you use `subagent_fork`, and it returns its final answer, not its steps. `list_agents` reports capacity and active members.

## Models

| Cursor | DSH |
| --- | --- |
| `claude-*`, `gpt-*`, `gemini-*` slugs | Query `list_subagent_models` for the providers and model ids this machine is authorized for, then pass `provider`, `model` and `reasoning_effort` to `subagent`. |
| `inherit-parent` | Use `inherit-parent`: omit `provider`/`model`/`reasoning_effort`; the child uses the parent's route. (Cursor's `auto` alias means the same; write `inherit-parent` in DSH.) |
| `pstack-models.mdc` | No rule-file equivalent. Write your choices into `~/.dsh/pstack-models.md` and read it before spawning, or inline them per call. |
| Model per role (owner, worker, reviewer) | Same idea: pick the role's model with `list_subagent_models` once per session and pass it explicitly. |

Effort names vary by route. Discover the accepted `reasoning_effort` values with `list_subagent_models({ provider, model })`; never assume `xhigh`/`high`/`medium`/`low` are all valid. If a model is not authorized on this machine, say so and fall back to the session route. Do not silently substitute a different family.

## Paths

| Cursor | DSH |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `.dsh/skills/` (project) and `~/.dsh/skills/` (user); `.agents/skills/` is also scanned. |
| `~/.cursor/projects/<slug>/agent-transcripts/` | `$DSH_HOME/sessions/<project-key>/<session-id>/session.v4.jsonl.zstd`, read with `zstd -dc`. `<project-key>` is `--` + the workspace path (leading `/` dropped; `/`, `\` and `:` collapse to `-`; leading `-` runs dropped; other unsafe chars → `~XXXX` uppercase hex; capped at 251 chars; empty → `root`) + `--`; `/Users/you/proj` becomes `--Users-you-proj--`. `<session-id>` is the session UUID; older dirs may start with `session-`. |
| `~/.cursor/rules/pstack-models.mdc` | `~/.dsh/pstack-models.md` (read by skills; DSH does not load it automatically). |
| `~/.cursor/rules/` | `$DSH_HOME/AGENTS.md` (default `~/.dsh/AGENTS.md`), `~/.agents/AGENTS.md` if present, and the project `AGENTS.md` / `CLAUDE.md` chain. |
| `~/.cursor/plugins/` | No direct plugin directory. DSH uses profile bundles and the plugin manager; this repo installs pstack as skills through `install.sh`. |

## Known gaps

- **No Cursor-style custom mode.** DSH has selectable/custom agent presets and its own Plan Mode, but `/poteto-mode` is not attached as a persistent mode: type it at the start of a task, or make it model-visible if you accept its description cost on every turn.
- **No pstack marketplace listing.** This repo + `install.sh` is the distribution path; DSH also has its own plugin manager/bundles, which this port does not use.
- **Skill catalog descriptions count.** DSH carries model-visible names and descriptions in context; bodies load on demand. Keep `disable-model-invocation: true` unless a skill really needs to fire on its own.
- **Browser/desktop drivers are host-specific.** Use the driver available in the session (DSH Computer use, a configured browser MCP/skill, or the project's own harness) and say which one you used.
- **No cloud subagents.** Every subagent runs on this machine; use `enter_worktree`/`exit_worktree` for isolation.
- **`make-bot-ui` needs an external webhook.** DSH automation/bot features depend on which plugins are enabled; this port's skill assumes no Cursor-style routines, bot runtime or secret-request card and uses an external endpoint. The sender key must stay on disk and out of chat; see the skill's security note.
- **DSH moves quickly.** After upgrading DSH, check its upgrade guide for renamed tools and re-run the checks in this repo.
