# Attribution

This repository is a port of **pstack** to DeepSeek Harness (DSH).

- Upstream: cursor/plugins, `pstack/` — https://github.com/cursor/plugins/tree/main/pstack
- Author: Lauren Tan (poteto) — MIT License
- Imported upstream version: `0.15.51` (mirror sync log records commit `aa9d1df`); tracked in [UPSTREAM.md](UPSTREAM.md).
- Standalone mirror used as the import base: https://github.com/backnotprop/pstack

The mirror carries harness-neutral edits, community fixes (including the `no-comments` keep behavior and `watch-pr` fork/control-character fixes), Codex `agents/openai.yaml` metadata, the `no-comments/references/comment-sicko.md` copy, and `docs/harness/antigravity.md`; those are retained here.

DSH-specific or local changes in this repository:

- `docs/harness/dsh.md`, `docs/guide/` DSH notes, `docs/guide/01-setup.md` (DSH setup rewrite), `docs/skills-map.md` / `docs/skills-map.zh-CN.md`, and `docs/harness/claude-code.md` / `antigravity.md` role-file corrections.
- `install.sh` — DSH installer (`$DSH_HOME/skills` or `~/.dsh/skills`), safe link/copy management and uninstall.
- `scripts/check-upstream.sh`, `UPSTREAM.md` — upstream baseline and update check.
- `README.md`, `README.zh-CN.md`, `NOTICE.md`, `plugin.json` — port metadata.
- Selected skill files, playbooks, references and `worktree-audit.sh`, plus `agents/poteto-agent.md` — rewritten for DSH tool calls, transcripts, model discovery, worktree tools and browser-driver assumptions; `setup-pstack` adapted to `list_subagent_models`; `make-bot-ui` adapted to external webhooks; `ketchup` and other skills de-Cursored.

Omitted upstream items: `.cursor-plugin/` and `automations/benny/` (Cursor-only), plus `assets/`, `mirror-assets/`, `MIRROR.md`, `SYNC-LOG.md` (branding, mirror tooling and mirror sync log).

Licenses:

- Upstream and mirror portions of pstack remain under the MIT License. The original MIT text and copyright notice are in [LICENSE-MIT](LICENSE-MIT).
- DSH-specific or local changes listed above are licensed under MITNC-1.0; see [LICENSE](LICENSE).

Everything not listed above keeps its upstream/mirror text and license. If you redistribute, keep this file, [LICENSE-MIT](LICENSE-MIT), and [LICENSE](LICENSE).
