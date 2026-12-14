# Set up pstack on DSH

This page covers installing pstack, choosing models, and running a first task on **DeepSeek Harness (DSH)**. For the tool, subagent, model and path mappings, read [docs/harness/dsh.md](../harness/dsh.md).

## Install

Clone this repository and run the installer:

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # symlink skills into $DSH_HOME/skills (default ~/.dsh/skills)
./install.sh --copy     # copy instead of symlink
./install.sh --list     # inspect what would be installed
./install.sh --uninstall
```

Open a new DSH session after installing. Skills appear as `/name`. Most pstack skills are user-invoked only; `/setup-pstack` can also load from natural language.

The installer only manages pstack's own skills. It leaves other skills in the directory alone, and `--uninstall` removes only pstack-managed links or copies.

## Pick your models

Run:

```text
/setup-pstack
```

[`/setup-pstack`](../../skills/setup-pstack/SKILL.md) queries the DSH providers, models and reasoning efforts this machine can spawn subagents with, asks for a reasoning budget (`large`, `medium` or `small`), and writes `~/.dsh/pstack-models.md`.

DSH does not load that file automatically. Skills read it when they need to pick a model; if the file or a role row is missing, they call `list_subagent_models` and pick an authorized route, or inherit the session route. A role set to `inherit-parent` runs on the parent chat's model.

The available effort names depend on your route. `large` keeps each role's default (highest accepted effort for judgment/review roles, one step lower for implementation/research roles), `medium` lowers it one step, and `small` lowers it two steps on the model's actual accepted effort list. Only effort values the route accepts are written.

## Optional verification skills

You can run [`/create-verification-skill`](../../skills/create-verification-skill/SKILL.md) to generate a project-local skill that drives the real app and proves behavior, and [`/create-formal-verification-skill`](../../skills/create-formal-verification-skill/SKILL.md) to verify a key property with a model checker or proof tool. The DSH port's `/setup-pstack` does not offer these automatically; run them yourself when useful. [Verify and ship](./06-verify-and-ship.md#create-a-project-verification-skill) covers both.

## Keep the cost in check

pstack spends extra tokens on subagents and review panels. To spend fewer: rerun `/setup-pstack` and pick a smaller budget or cheaper routes; set a role to `inherit-parent` so it uses the chat's model; keep review and arena panels small; and save `/poteto-mode` for work that needs rigor.

## Run your first task

Pick something real but small and describe it the way you would to a colleague:

```text
/poteto-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

Watch the todo list: its first items are the matched playbook's steps. The Feature playbook fits this prompt.

DSH has no Cursor-style persistent Custom Mode, so `/poteto-mode` applies to the message it is sent with; start each new task with `/poteto-mode`. DSH has its own agent presets and Plan Mode, and pstack's multi-phase plan playbook is still available when you want a written plan.

Next: [Route work through `/poteto-mode`](./02-poteto-mode.md).
