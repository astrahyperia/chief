---
id: project-links
title: Connect Chief to software projects already running in containers
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Once a standing session for a second project (scale or Isolinear) is listed as idle under the project's name, send it the read-only brief request, then a small toolchain job, and record both replies here
waiting_on_owner: Start a standing session named for the project in the scale container (`claude remote-control --name Scale`, as Engage does) and tell Chief; renew the frontend and worker logins before 2026-12-30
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

## Options

Four were compared in `OPTIONS.md`. Working choice: option 1, a standing
Remote Control session in each project container, addressed by name.
Fallback on this host: SSH from Chief (option 2).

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
- 2026-12-28 Naming: agents and workspaces are assumed to run in containers, one
  standing session per project under the bare project name. The Windows
  session named Engage was a stray and the owner closed it. If two ever need
  telling apart, the differentiator goes in the session name.
- 2026-12-28 Busy projects: when another session is already working in a
  project, Chief asks the owner each time how to proceed (separate worktree,
  wait, or brief only). No standing rule.
- 2026-12-28 Second project to connect is Isolinear. It runs on the same
  workstation, so the other-host trial stays open.
- 2026-12-28 Isolinear set aside by the owner: its three sessions stayed
  offline. Next project to try is "scale".
- 2026-12-28 Finding: Chief can only find a project by a live session that
  carries the project's name. No session is named "scale"; six offline
  sessions have scale-related topic titles, which do not identify a project
  or a container. A project without a named standing session is invisible.

## Open questions

- Which project on another host is the second trial?
- Not yet tried: a job that builds or edits, a container restart (does Chief
  find the session again by name), and what replaces `chief-dispatch` job
  records once the worker is gone.
- Does the owner accept about one browser login per container each month?
- Engage's `CLAUDE.md` still says "Design stage... no code yet"; the session
  flagged it as out of date. For the owner or an Engage session to fix, not Chief.
- Two live sessions are both listed as `chief-worker`, same container; both
  answered. Cause not known. Moot once the worker is retired.
- Is the trial project for `orch-plugin` one of these projects?
