# pstack for DeepSeek Harness

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/forks)
[![Last commit](https://img.shields.io/github/last-commit/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/commits)
[![Issues](https://img.shields.io/github/issues/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/issues)

**English** | [简体中文](README.zh-CN.md)

**Make your DSH agent work like a rigorous senior engineer: reproduce first, plan, build, verify on the real thing, get reviewed, and ship with evidence.**

This is a DSH port of [pstack](https://github.com/cursor/plugins/tree/main/pstack) — Lauren Tan's (poteto) agent skill stack. It is not a pile of isolated prompts: it is one coherent workflow system.

- **60 skills**: 24 one-rule principles, 33 focused workflows, and 3 entry/control skills.
- **22 playbooks** inside `/poteto-mode`: bug fix, feature, refactor, investigation, perf, eval, shipping, autopilot, and more.
- **DSH-native**: tool calls, subagents, worktrees, model routing, transcripts, installer and upstream tracking adapted and tested on **DSH 0.3.0-rc.2**; refreshed for **DSH 0.4.0-rc.2** (2026-12-30), where all 60 skills load through DSH's skill provider and the tool mappings were rechecked. Full workflows were not all re-run.
- **Dual-licensed**: upstream pstack remains MIT; this DSH port's changes are MITNC-1.0 (MIT + No Claude), with upstream attribution and a clean, reviewable history.

## Does it actually help?

**Yes — for non-trivial work where “done” needs evidence.** pstack changes how the agent works: it reproduces before fixing, writes a failing test or a verification skill when appropriate, uses parallel candidates and adversarial reviewers, records decisions, and proves behavior on the real artifact. That is exactly where strong models still fail when left unstructured.

It is **not magic** and not for every message. One-line edits, quick questions and typo fixes do not need the ceremony; a pstack run spends extra tokens on subagents and reviews. Its results depend on the model behind DSH and on a clear finish condition. If you give it a vague goal, it will still be vague — though it will ask better questions and push back more honestly.

## Pain points it addresses

| Pain | How pstack responds |
| --- | --- |
| "It says it's done, but nothing was verified." | **Verification first**: repro-first bug fixing, TDD when cheap, real-app verification skills, formal checks for nasty properties, benchmark vetting. |
| "The agent reviews its own work and misses the bug." | **Independent judgment**: `arena` for parallel candidates, `swarm` for parallel coverage, `interrogate` for multi-model adversarial review, `blast-radius` for what the diff breaks elsewhere. |
| "Long tasks drift, forget context, or hide decisions." | `recall` / `reflect`, `show-me-your-work` decision logs, context-window and verifiable-unit principles, session pickup and pause-safely playbooks. |
| "Everything is over-commented, over-engineered, or sounds like AI." | `no-comments`, `no-prose`, `unslop`, laziness / subtract-first / test-behavior principles, technical-writing standards. |
| "Too many skills, I don't know which to use." | `/poteto-mode` picks a playbook and loads the right skills and principles; `/poteto-help` routes you when unsure. |
| "Cursor skills don't work on DSH." | A real DSH port: `run_code`, `subagent`/`subagent_fork`, `enter_worktree`, model discovery, DSH transcripts, `/` menu behavior, installer and uninstaller. |
| "Old skills and old configs drag down newer models." | A focused, clean stack: 60 curated skills, no legacy grab-bag, upstream tracking, and a documented DSH compatibility baseline. |

## Who it is for — and who it is not

**Good fit:** complex coding, debugging, refactoring, migrations, performance work, design decisions, code review, PR babysitting, research-heavy changes, and any task where a human will check the result or leave it running unattended.

**Not a good fit:** one-line fixes, simple factual questions, throwaway experiments where you do not care about verification, or tight-context sessions that cannot afford subagents and reviews.

## Quick start

One command (npm):

```sh
npx @songoao25/dsh-pstack
```

That copies the 60 skills into `$DSH_HOME/skills` (default `~/.dsh/skills`). Use `--link` to symlink instead, `--list` to inspect, `--uninstall` to remove only pstack-managed copies.

Or from a clone:

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # symlink skills into $DSH_HOME/skills (default ~/.dsh/skills)
```

Download without git: the [v1.0.0 release](https://github.com/songoao25/dsh-pstack/releases/tag/v1.0.0) has `pstack-dsh-1.0.0.zip` — unzip, then run `./install.sh`.

Open a new DSH session, then:

```text
/setup-pstack                                  # pick a reasoning budget and model routes
/poteto-mode fix this bug, repro first         # auto-picks the Bug fix playbook
```

More examples:

```text
/poteto-mode design this module, use arena and interrogate
/how how does the cache invalidation work?
/why why does the cache flush every 750ms?
/tdd write the failing test first
/interrogate review this branch and try to break it
```

`./install.sh --copy` copies instead of links; `--list` shows state; `--uninstall` removes only pstack-managed links/copies. Open a new DSH session after installing.

## What's inside

| Group | Count | What it covers |
| --- | ---: | --- |
| Entry & control | 3 | `/poteto-mode`, `/poteto-help`, `/setup-pstack` |
| Understand, communicate, write | 12 | `how`, `why`, `teach`, `recall`, `bro`, `ketchup`, `ketchup-video`, `in-your-own-words`, `reframe`, `sharpen`, `technical-writing`, `unslop` |
| Design, architecture & review | 7 | `architect`, `arena`, `interrogate`, `swarm`, `figure-it-out`, `statechart`, `benchmark-checklist` |
| Build, verify & quality | 11 | `tdd`, `create-verification-skill`, `maintain-verification-skill`, `create-formal-verification-skill`, `maintain-formal-verification-skill`, `blast-radius`, `no-comments`, `no-prose`, `correct`, `typescript-best-practices`, `make-bot-ui` |
| Review, growth & records | 3 | `automate-me`, `reflect`, `show-me-your-work` |
| Principles | 24 | `principle-*` one-rule skills that steer the agent mid-task |
| Playbooks (inside `/poteto-mode`) | 22 | bug fix, feature, refactor, investigation, perf, eval, shipping, autopilot, session pickup, worktree cleanup, and more |

See the full list with one-line descriptions: [docs/skills-map.md](docs/skills-map.md) (English) · [docs/skills-map.zh-CN.md](docs/skills-map.zh-CN.md) (中文).

## Track upstream

pstack is maintained upstream at `cursor/plugins/pstack` and mirrored at `backnotprop/pstack`. [UPSTREAM.md](UPSTREAM.md) records the imported version (`0.15.51`) and commit; `./scripts/check-upstream.sh` fetches the current upstream and mirror versions and tells you when a review/port update is due.

## What is different from Cursor

| Topic | Cursor | DSH |
| --- | --- | --- |
| Tool calls | direct tools | one `run_code` program calling `tools.*` in the PTC preset |
| Subagents | `Task` + agent files | `subagent` / `subagent_fork` with inline roles |
| Models | fixed slugs | `list_subagent_models` + per-call `provider`/`model` and route-specific `reasoning_effort` |
| Mode | custom mode | `/poteto-mode` per task; DSH has its own presets and Plan Mode |
| Distribution | plugin marketplace | `install.sh` into `~/.dsh/skills` |

Details: [docs/harness/dsh.md](docs/harness/dsh.md).

## Layout

```text
skills/       60 skills (DSH-specific names, paths and models rewritten)
agents/       role text for subagents (DSH has no agent definition files)
docs/         guide, skill map, DSH and other harness adapters
scripts/      check-upstream.sh
install.sh    DSH installer
UPSTREAM.md   upstream baseline and tracking notes
```

## Attribution

Upstream pstack by Lauren Tan (poteto) remains under the original MIT license ([LICENSE-MIT](LICENSE-MIT)); standalone mirror by backnotprop and contributors. This repository's DSH port changes are licensed under MITNC-1.0 (see License below). See [NOTICE.md](NOTICE.md) for exact lineage and changes.

## Community contributions

<!-- COMMUNITY-CREDITS:START -->

Thank you to everyone who has helped through code, reports, testing, ideas and thoughtful questions. Useful work can be recognized even when the original PR was not merged; these are not Git commit-author statistics.

No external contribution credits have been verified for this record yet. Useful issues and pull requests are welcome.

[Contribution records & evidence](CONTRIBUTORS.md) · [Contributing guide](CONTRIBUTING.md)

<!-- COMMUNITY-CREDITS:END -->

## License

Licensed under [MITNC-1.0](LICENSE) (MIT + No Claude): MIT-style terms for everyone except Anthropic, PBC and its affiliates. Upstream portions remain under their original MIT license; see [LICENSE-MIT](LICENSE-MIT) and [NOTICE.md](NOTICE.md).
