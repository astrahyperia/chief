---
id: project-links
title: Connect Chief to software projects already running in containers
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Write a one-page comparison of the four connection options below against the constraints, with a recommendation and the smallest trial on one named project
waiting_on_owner: Name the projects and their containers (how each is started, and whether Claude Code already runs inside), and say whether Chief should only brief on them or also dispatch work into them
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
- Pilot design and its open tests: `../chief-design/THREAD.md`.

## Options to compare (not yet investigated)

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

## Open questions

- Which projects, how many, and on which host do their containers run?
- Does this replace the single-worker pilot setup (decision of 2026-11-30 in
  `chief-design`) or sit beside it?
- Option 1 rests on cross-container messaging, a day-one test in
  `chief-design` whose result is not recorded. Has it been seen to work?
- Is the trial project for `orch-plugin` one of these projects?
