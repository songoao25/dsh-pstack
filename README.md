# pstack for DeepSeek Harness

A port of [pstack](https://github.com/cursor/plugins/tree/main/pstack) — Lauren Tan's (poteto) agent skill stack — to **DeepSeek Harness (DSH)**.

pstack is a folder of plain Agent Skills (`skills/<name>/SKILL.md`). This port keeps the skills, drops the Cursor-only plumbing, and adds a DSH adapter so the workflows run in DSH's tool model.

**Status: v1.** All 60 upstream skills are imported, and every skill that named Cursor tools, subagent fields, model slugs or paths has been rewritten for DSH. [docs/harness/dsh.md](docs/harness/dsh.md) maps the host-specific names that remain.

## Install

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # symlink skills into ~/.dsh/skills
./install.sh --copy     # copy instead of symlink
./install.sh --list     # show what would be installed
./install.sh --uninstall
```

Open a new DSH session after installing. Skills appear as `/name`; most are user-invoked only (`disable-model-invocation: true`), which is by design.

## Use

Start with `/poteto-mode` for a non-trivial task, or call one skill directly:

```
/poteto-mode fix this bug, repro first
/why why does the cache flush every 750ms
/tdd write the failing test first
```

Read [docs/harness/dsh.md](docs/harness/dsh.md) once per session — it maps every Cursor tool, subagent field, model slug and path that appears inside the skills.

## What is different from Cursor

| Topic | Cursor | DSH |
| --- | --- | --- |
| Tool calls | direct tools | one `run_code` program calling `tools.*` |
| Subagents | `Task` + agent files | `subagent` / `subagent_fork` with inline prompts |
| Models | fixed slugs | `list_subagent_models` + per-call `provider/model` |
| Mode | custom mode | `/poteto-mode` per task |
| Distribution | plugin marketplace | `install.sh` into `~/.dsh/skills` |

## Layout

```
skills/       60 skills, rewritten for DSH wherever a Cursor name appeared
agents/       role text for subagents (no DSH agent files)
docs/         guide + harness adapters
install.sh    DSH installer
```

## Attribution

MIT. Upstream pstack by Lauren Tan. See [NOTICE.md](NOTICE.md).
