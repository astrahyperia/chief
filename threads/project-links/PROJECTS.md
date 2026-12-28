# Connected projects

What each project's standing session reported on first contact. A snapshot
from the date shown, not live status; ask the session for current state.

## Engage (2026-12-28)

- Session name `Engage`; container hostname `Engage`; folder `/workspaces/engage`.
- Branch `p1-g2-clock-replay`, last commit 44249d9, clean; phase 1 group g2,
  task t8 in review.
- Toolchain: rustc and cargo 1.100.0, node v26.15.1, Playwright 1.66.1.
- Probe: `cargo fmt --all --check`, exit 0.
- Notes: its `CLAUDE.md` still says "Design stage... no code yet". An
  orchestration run was active in the same tree.

## Scale (2026-12-28)

- Session name `Scale`; VS Code dev container, hostname `02bc80bd5a0f`;
  folder `/workspaces/scale`.
- Branch `weights-alongside`, last commit 5ca7cd1 of 2026-12-25, clean, 10
  ahead of master, not pushed. Next step waits on the owner's Pi checks.
- Toolchain: Python 3.12.11, uv 0.9.30, ruff 0.17.4, pytest 9.2.0, node v26.13.1.
- Probe: `ruff check`, `ruff format --check`, `pytest --collect-only` (5862
  tests collected, none run), all exit 0, no cache written.
- Notes: the panel is in daily use; nothing that deploys to or restarts the
  Pi or LXC without the owner. Plain `git` fails with "dubious ownership".

## Isolinear (2026-12-28)

- Session name `Isolinear`; Docker container, hostname `a97f877cfa44`; folder
  `/workspace`; served by
  `claude remote-control --name Isolinear --spawn same-dir --permission-mode auto`.
- Branch main at 8dd6854 of 2026-12-14, with uncommitted owner work
  (`.devcontainer/remote-control-init.sh`, `eslint.config.js`, two untracked
  docs folders) and a deploy worktree at `/workspace/.deploy`.
- No single next step; `docs/ROADMAP.md` puts render review first; two design
  rounds wait on the owner.
- Toolchain probe: sent, reply not yet recorded.
- Notes: plain `git` fails with "dubious ownership".
