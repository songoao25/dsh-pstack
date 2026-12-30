# Upstream tracking

pstack is maintained upstream at `cursor/plugins/pstack` and mirrored at `backnotprop/pstack`.

- Upstream: https://github.com/cursor/plugins/tree/main/pstack
- Author: Lauren Tan (poteto) — MIT
- Standalone mirror used as import base: https://github.com/backnotprop/pstack

## Current baseline

- Upstream version: 0.15.51
- Upstream commit recorded by the mirror sync log: `aa9d1df` (2026-12-03)
- Imported into this port: 2026-12-10 (mirror main at `c1a4e9f`; only `SYNC-LOG.md` changed after that)
- DSH port refreshed against DSH 0.3.0-rc.2: 2026-12-14
- DSH compatibility rechecked against DSH 0.4.0-rc.2: 2026-12-30 (all 60 skills loaded through DSH's skill provider; tool mappings refreshed; full workflows not re-run)

## Check for updates

Run:

```sh
./scripts/check-upstream.sh
```

It clones the current `cursor/plugins/pstack` and `backnotprop/pstack` into a temporary directory, reads their plugin versions, and compares them with the baseline above. It exits non-zero when the upstream version changed so a sync is not missed.

When upstream changes: review its diff, port the relevant changes into `skills/`, `agents/` and `docs/`, update the DSH mapping in `docs/harness/dsh.md`, update [NOTICE.md](NOTICE.md) and this file, then rerun the local checks. If the mirror lags or forks, compare against `cursor/plugins/pstack` directly.
