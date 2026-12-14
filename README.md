# pstack for DeepSeek Harness

A port of [pstack](https://github.com/cursor/plugins/tree/main/pstack) — Lauren Tan's (poteto) agent skill stack — to **DeepSeek Harness (DSH)**.

pstack is a folder of plain Agent Skills (`skills/<name>/SKILL.md`). This port keeps the workflows and rewrites Cursor-only tool names, paths, model routing and host assumptions for DSH. Tested on **DSH 0.3.0-rc.2**. Read [docs/harness/dsh.md](docs/harness/dsh.md) once per session for the DSH mappings.

**Status: v1.0.** All 60 upstream skills are imported. As upstream, 59 skills are user-invoked only (`disable-model-invocation: true`) and `/setup-pstack` can load from natural language. Upstream tracking lives in [UPSTREAM.md](UPSTREAM.md); run `./scripts/check-upstream.sh` to check whether cursor/plugins or the mirror has moved.

## Install

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # symlink skills into ~/.dsh/skills
./install.sh --copy     # copy instead of symlink
./install.sh --list     # show what would be installed
./install.sh --uninstall
```

`DSH_HOME` is honored for the default destination (`$DSH_HOME/skills`; default `~/.dsh/skills`). Open a new DSH session after installing. Skills appear as `/name`; most are user-invoked only, which is by design.

## Use

Start with `/setup-pstack` (pick a reasoning budget), then `/poteto-mode` for a non-trivial task, or call one skill directly:

```
/poteto-mode fix this bug, repro first
/why why does the cache flush every 750ms
/tdd write the failing test first
```

## Track upstream

pstack is maintained upstream at `cursor/plugins/pstack` and mirrored at `backnotprop/pstack`. [UPSTREAM.md](UPSTREAM.md) records the imported version and commit; `./scripts/check-upstream.sh` fetches the current upstream and mirror versions and tells you when a review/port update is due. When you port a new upstream version, update `skills/`, `agents/`, `docs/`, `UPSTREAM.md` and [NOTICE.md](NOTICE.md), then rerun the local checks.

## What is different from Cursor

| Topic | Cursor | DSH |
| --- | --- | --- |
| Tool calls | direct tools | one `run_code` program calling `tools.*` in the PTC preset |
| Subagents | `Task` + agent files | `subagent` / `subagent_fork` with inline prompts |
| Models | fixed slugs | `list_subagent_models` + per-call `provider/model` and a route-specific `reasoning_effort` |
| Mode | custom mode | `/poteto-mode` per task; DSH has its own presets and Plan Mode |
| Distribution | plugin marketplace | `install.sh` into `~/.dsh/skills` |

## Layout

```
skills/       60 skills, DSH-specific names/paths/models rewritten
agents/       role text for subagents (DSH has no agent definition files)
docs/         upstream guide + DSH and other harness adapters
scripts/      check-upstream.sh
install.sh    DSH installer
UPSTREAM.md   upstream baseline and tracking notes
```

## Attribution

MIT. Upstream pstack by Lauren Tan; standalone mirror by backnotprop and contributors. See [NOTICE.md](NOTICE.md) for exact lineage and changes.
