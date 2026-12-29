---
id: project-links
title: Connect Chief to software projects already running in containers
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-29
next_step: Run the trial brief and one small job on a project on another host, set up with the LAUNCH.md method, once the owner names it
waiting_on_owner: Push Isolinear's main (456f953 plus two earlier commits; the owner approved its session's push, but it has no GitHub credentials); push Scale's weights-alongside from a VS Code terminal or the Windows checkout (no GitHub credentials for its session); try docker restart on isolinear-dev and scale-dev; say whether Isolinear's docs/DESIGN.md should be updated to match; name a project on another host for the trial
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
- What each connected project reported: `PROJECTS.md`.
- How each container starts Remote Control, and the recommended standard: `LAUNCH.md`.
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
- 2026-12-28 Claude Code already runs inside every existing project container.
- 2026-12-28 Chief both briefs on these projects and dispatches work into them.
- 2026-12-28 Connected project containers replace the Chief-built worker once
  a connection works. Supersedes the single-worker setup of 2026-11-30 in
  `chief-design`; the worker stays until then.
- 2026-12-28 Day-one test 4 passed (Chief messaged `chief-worker` across
  containers and got a reply). Option 1 is the working choice.
- 2026-12-28 Each project container runs `claude remote-control --name <Project>`
  at startup; Chief uses that standing session.
- 2026-12-28 Naming: agents are assumed to run in containers, one standing
  session per project under the bare project name. A differentiator goes in
  the session name only if two ever need telling apart.
- 2026-12-28 Busy projects: when another session is already working in a
  project, Chief asks the owner each time how to proceed. No standing rule.
  Chief treats a strictly read-only probe as part of a brief.
- 2026-12-28 Engage, Scale and Isolinear each answered the read-only brief and
  a read-only toolchain probe. Details in `PROJECTS.md`.
- 2026-12-28 Restart test (trial step 3) skipped for now by the owner; still open.
- 2026-12-28 Findings: a project without a live session under its name is
  invisible to Chief; each daemon start leaves a new row under the same name
  and old rows stay listed as offline (Isolinear four rows, Engage two), so
  Chief messages the idle one and checks its folder.
- 2026-12-28 Correction to the finding above: a start within about four hours
  of the last stop reuses the old session; only a longer gap leaves a new row.
  The two `chief-worker` rows are two sessions of one server; either works.
- 2026-12-28 Finding: Isolinear and `chief-worker` use the same checkout,
  `C:\work\lcars`. Until the owner decides, Chief treats them as one busy project.
- 2026-12-28 Owner: Isolinear work goes to the Isolinear session only, not to
  `chief-worker`. Supersedes the interim rule above.
- 2026-12-28 Owner: Isolinear and Scale adopt the start method in `LAUNCH.md`.
  Scale's session prepares its change uncommitted; the owner reviews and rebuilds.
- 2026-12-28 Owner: Scale's container keeps running when VS Code closes
  (`shutdownAction: none`), and `claude` updates are enabled by a one-time
  ownership fix in `postCreateCommand`, not in `rc-serve`.
- 2026-12-28 Owner: Scale's container name and hostname become `scale-dev`, so
  the environment is recognizable in the Claude app; Isolinear gets the same
  treatment later. The session names stay `Scale` and `Isolinear`.
- 2026-12-28 Finding: after the owner's first rebuild, Scale started Remote
  Control by itself (one server, in tmux, restart loop running) and updated
  Claude Code to 2.1.358. The `LAUNCH.md` method works in a real devcontainer.
- 2026-12-28 Finding: a rebuild of Scale passed: hostname `scale-dev`, one
  server started by itself, same session row kept, plain `git` works. This
  covers a rebuild; stopping and starting the container was not tried separately.
- 2026-12-28 Owner: Isolinear gets the same change, named `isolinear-dev`.
- 2026-12-28 Frontend and worker logins renewed, to 2027-01-26 and 2027-01-25.
- 2026-12-28 Finding: Isolinear passed after its rebuild: hostname
  `isolinear-dev`, one server started by itself, same session row kept, plain
  `git` works, gateway healthy, other uncommitted work intact. All three
  projects on this host now start Remote Control by themselves.
- 2026-12-29 Finding: Isolinear's own rules forbid agents to push `main`
  (`docs/plans/CONVENTIONS.md`, `docs/OPERATIONS.md`). Chief does not ask for it
  again unless the owner changes that rule there.

## Open questions

- Which project on another host is the second trial?
- Not yet tried: a job that builds or edits, a container restart, and what
  replaces `chief-dispatch` job records once the worker is gone.
- Should Isolinear's gateway and go2rtc services also restart by themselves?
  Left alone; after a PC restart they stay down while the dev container returns.
- Scale's and Isolinear's sessions cannot push to GitHub: started by `rc-serve`, they
  probably miss the credentials VS Code shares with its terminals. Isolinear's agent
  pushes of `deploy` to gitea may be affected too (not tested). Should sessions get
  their own credentials, or does the owner push? Not decided.
- Does the owner accept about one browser login per container each month?
- Is the trial project for `orch-plugin` one of these projects?
