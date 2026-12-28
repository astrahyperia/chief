---
id: project-links
title: Connect Chief to software projects already running in containers
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Write the two rules option 1 still lacks into OPTIONS.md, as a short proposal for the owner: how each project session gets one unambiguous name, and how a Chief-sent job shares a working tree with a running orchestration
waiting_on_owner: Choose the session naming rule and the shared working tree rule (asked 2026-12-28); renew the frontend and worker logins before 2026-12-30
---

## Goal

Chief can reach software projects that already run in their own Linux
containers, without rebuilding them as Chief workers: see where each stands
and hand work to an agent that runs inside the project's own container with
its own toolchain.

Draft by Chief from one sentence of the owner's; correct it.

## Non-goals

- Replacing or rebuilding the projects' containers.
- Giving an agent container the Docker socket.
- Local-only projects (nothing in this repository may be local-only).

## Where things are

- Today's setup: one worker, built from the devcontainer of the project at
  `PROJECT_DIR` (currently `/mnt/c/work/lcars/`), reached by cross-session
  message to `chief-worker` or by `chief-dispatch`. See `../../docs/OPERATIONS.md`
  and `../../docker-compose.yml`.
- Option comparison and trial plan from the worker: `OPTIONS.md` (recommends
  option 1, a named Remote Control session per container).
- Pilot design and its open tests: `../chief-design/THREAD.md`.

## Options compared

Full comparison in `OPTIONS.md` (2026-12-28). It recommends option 1, provided
messages pass between containers. The owner has not decided yet.

1. **Session in each project container.** Install Claude Code there, run a
   named Remote Control session, Chief messages it by name. Needs no new
   mounts on Chief. Open: how the session sees its thread file (mount `/chief`
   or a `CLAUDE.md` import), login per container, updates.
2. **SSH from Chief into the project container.** Extend `chief-dispatch` to
   run headless jobs over SSH. Needs an SSH server and a key in each project
   container, and a network path between them.
3. **Mount more project folders into the one worker.** Simple, but the agent
   runs in the worker's image, not the project's running container, so it
   does not use the project's toolchain or services.
4. **`docker exec` through the supervisor.** A new supervisor verb that runs
   a job in a named container. Keeps the socket away from agents but widens
   what the supervisor accepts.

## Constraints

- No new mounts, ports or privileges without asking the owner first.
- Only the frontend commits; other containers write thread files through a
  shared folder or not at all.
- Thread state stays in plain files in this repository.

## Decisions

- 2026-12-28 Must cover containers started as devcontainers, compose stacks
  and plain `docker run`, on this host and on other hosts, including projects
  that do not exist yet.
- 2026-12-28 Claude Code already runs inside every existing project container;
  the design may assume it.
- 2026-12-28 Chief both briefs on these projects and dispatches work into them.
- 2026-12-28 Connected project containers replace the Chief-built worker.
  Work starts now, not after the day-one tests. Supersedes the single-worker
  setup of 2026-11-30 in `chief-design` once a connection works; the worker
  stays until then.

- 2026-12-28 Day-one test 4 passed: Chief listed `chief-worker` and got a
  reply from it across containers. Option 1 is viable and is the working choice.
- 2026-12-28 First trial project is Engage.
- 2026-12-28 The Engage container already runs `claude remote-control --name Engage`
  at startup; Chief uses that session, no dedicated `proj-engage`.
- 2026-12-28 Brief half of the Engage trial passed: one session named Engage
  (hostname `Engage`, `/workspaces/engage`, no earlier turns) reported branch
  `p1-g2-clock-replay`, last commit 44249d9, clean tree, task t8 in review.
- 2026-12-28 Job half of the Engage trial passed: the session reported its
  toolchain (rustc and cargo 1.100.0, node v26.15.1, Playwright 1.66.1) and ran
  `cargo fmt --all --check`, exit 0, tree left clean. Trial step 2 is complete.
  Only a format check ran, to stay clear of a gate run in the same tree; a
  job that builds or edits has not been tried.
- 2026-12-28 Restart test (trial step 3) skipped for now by the owner; still open.
- 2026-12-28 The two sessions named Engage are on different machines: one in
  the Linux container (hostname `Engage`, `/workspaces/engage`), one on the
  Windows host CT-1409 (`C:\work\git\engage`). Same branch and commit. A bare
  name does not say which machine answers.

## Open questions

- Two agents in one working tree: a Chief-sent job and a running
  orchestration share the checkout and cargo's locks. Needs a rule (a
  separate worktree, or wait for idle) before Chief dispatches real work.

- Engage's `CLAUDE.md` still says "Design stage... no code yet"; the session
  flagged it as out of date. For the owner or an Engage session to fix, not Chief.
- Which list ref ([6dc3c3] or [bd8b65]) is the container and which is Windows
  is not known; replies come back under a different id than the list shows.

- Session names are not unique: two live sessions are both listed as
  `chief-worker`, and both answered. Chief needs one unambiguous name per
  project; why the worker has two is not yet known.

- Which project is the first trial, and which other host is involved?
- Does the owner accept option 1, with thread updates carried in messages and
  written by Chief, and about one browser login per container each month?
- Is the trial project for `orch-plugin` one of these projects?
