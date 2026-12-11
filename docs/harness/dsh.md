# pstack in DeepSeek Harness (DSH)

pstack skills were written for Cursor. Read this file once per session, then map each Cursor name in a skill with the tables below. `<pstack>` means the folder that holds `skills/` and `docs/`.

If a Cursor field has no row here, drop it and say so. Never pass a field or value the DSH tool schema rejects.

## How DSH executes tools

DSH has exactly one tool the model may call directly: `run_code`. Every other tool — `bash`, `read`, `write`, `edit`, `grep`, `glob`, `subagent`, `todo_write`, `web_search`, `web_fetch`, `ask_user_question`, `create_worktree`, the MCP servers — is called **inside** a `run_code` program:

```ts
const r = await tools.bash({ description: "Run tests", command: "pnpm test" })
console.log(r.stdout.text)
```

When a skill says "run X" or "read Y", it means: write the small program, run it, and read what it returns. Do not ask the user to run the command themselves.

## Tools

| Cursor | DSH |
| --- | --- |
| `Read` | `read` inside `run_code`, or the `read` tool when the harness exposes it. |
| `Write` / `Edit` | `write` / `edit` inside `run_code`. Read before overwriting; prefer `edit` for targeted changes. |
| Shell / terminal | `bash` with `description` and `command`. Use `workdir` instead of `cd`. |
| `Grep` / `Glob` | `grep` / `glob` tools (not shell `grep`/`find`). |
| `Task` (subagents) | `subagent` (fresh context) or `subagent_fork` (inherits the conversation). |
| `AskQuestion` | `ask_user_question`. |
| Todo list | `todo_write` — send the complete list each time. |
| Worktree | `create_worktree` — creates the branch + checkout and moves the session there. |
| `WebFetch` / `WebSearch` | `web_fetch` / `web_search`. |
| `/loop` | `schedule_create` (a persistent scheduled task), or keep iterating in the same turn. |
| `bugbot` | No equivalent. Use `interrogate` + `tdd` + the project's own CI. |
| Run another pstack skill (`/name`) | The user types `/name`. The model can load it with the `skill` tool only when the skill is model-visible; otherwise it reads that skill's `SKILL.md` from the skill folder and follows it. |
| Browser automation | `cua-driver` MCP (`get_browser_state`, `browser_click`, ...) or the `ego-browser` skill when installed. Never start Playwright yourself. |

## Skills

- Global: `~/.dsh/skills/<name>/SKILL.md` (this repo's `install.sh` links them there).
- Project: `<projectRoot>/.dsh/skills/<name>/SKILL.md`. DSH ranks project skills above global ones; use this for a repo's own verification skill.
- Name: kebab-case, matching the folder and frontmatter `name`; users invoke it as `/name`.
- Frontmatter: `name` and `description` are required; `whenToUse`, `metadata`, `disable-model-invocation` and `user-invocable` are optional.
- `disable-model-invocation: true` (or `modelInvocable: false`) keeps the skill out of the model-visible catalog. DSH still serves it through `skills/list` to the `/` menu, marked user-only. The user can type `/name`; the model cannot auto-load it. Most pstack skills keep this flag on purpose.
- To make a skill auto-loadable, remove that line and make the `description` say when to use it.
- Skills that ship `scripts/` need node (DSH ships one); `bun` is not guaranteed.

## Subagents

| Cursor | DSH |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent({ description, prompt })` |
| `readonly: true` | Put "do not edit files" in the prompt; check `git status` after it returns. |
| `run_in_background: true` | Omit; subagents run independently and notify on completion. |
| `resume` | `send_message` to the same agent, or start a new one with the earlier result pasted in. |
| `file_attachments` | List absolute paths in the prompt. |
| `poteto-agent`, `comment-sicko` | DSH has no agent definition files: copy the role text from `agents/<name>.md` into the subagent prompt. |
| `environment: "cloud"` | `create_worktree` first, then spawn the subagent there. |

Give each subagent one self-contained task. It does not see this conversation unless you use `subagent_fork`, and it returns its final answer, not its steps.

## Models

| Cursor | DSH |
| --- | --- |
| `claude-*`, `gpt-*`, `gemini-*` slugs | Query `list_subagent_models` for the providers and model ids this machine is authorized for, then pass `provider`, `model` and `reasoning_effort` to `subagent`. |
| `auto` / `inherit-parent` | Omit `provider`/`model`; the child uses the parent's route. |
| `pstack-models.mdc` | No rule-file equivalent. Write your choices into `~/.dsh/pstack-models.md` and read it before spawning, or inline them per call. |
| Model per role (owner, worker, reviewer) | Same idea: pick the role's model with `list_subagent_models` once per session and pass it explicitly. |

If a model is not authorized on this machine, say so and fall back to the session model. Do not silently substitute a different family.

## Paths

| Cursor | DSH |
| --- | --- |
| `.cursor/skills/`, `~/.cursor/skills/` | `.dsh/skills/` (project) and `~/.dsh/skills/` (global). |
| `~/.cursor/projects/<slug>/agent-transcripts/` | `~/.dsh/sessions/<slug>/session-<uuid>/session.v4.jsonl.zstd`, read with `zstd -dc`. |
| `~/.cursor/rules/pstack-models.mdc` | `~/.dsh/pstack-models.md` (read by skills; DSH does not load it automatically). |
| `~/.cursor/rules/` | `~/.dsh/AGENTS.md` (user-global instructions) and per-project `AGENTS.md`. |
| `~/.cursor/plugins/` | No plugin directory. Install skills only. |

## Known gaps

- **No custom mode.** `/poteto-mode` cannot stay attached to the conversation the way a Cursor custom mode does. Type it at the start of a task, or make it model-visible if you are willing to pay its description on every turn.
- **No built-in marketplace.** This repo + `install.sh` is the distribution path.
- **Skill body size counts.** Every model-visible skill description is carried in context; keep the flag on unless a skill really needs to fire on its own.
- **Verification tools are host-specific.** Where a skill assumes Chrome DevTools Protocol or Cursor's browser, use `cua-driver` or `ego-browser` and say which one you used.
- **No cloud subagents.** Every subagent runs on this machine. Isolate one with `create_worktree` instead of a cloud environment.
- **`make-bot-ui` needs an external webhook.** DSH has no routines or secret-request cards, so the skill builds the page and the local relay only, and the user supplies the webhook endpoint.
