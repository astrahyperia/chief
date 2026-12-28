---
id: chief-design
title: Chief, a personal chief-of-staff agent
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: active             # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 1                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Run the day-one tests in docs/DAY-ONE-TESTS.md and record the results here
waiting_on_owner: Create the coding-project and infrastructure threads for the pilot
---

## Goal

One agent I can talk to from anywhere. It knows every thread I have in flight,
shows where each stands, what it waits on and a suggested next step, and can
pick any of them up or hand it to another agent with full context.

## Non-goals

Messaging-app channels, voice, always-on local thinking, idle lending of
machines, per-action approvals, a credential proxy, a custom distributed core.
All parked until the thread contract works in a two-week pilot.

## Where things are

- Design doc: the Chief doc (tabs: Goals and first slice, Thread contract,
  Pilot setup, Concept, Tool survey, Deep dives)
- This repository: container setup under `containers/`, threads under `threads/`
- Operations notes: `docs/OPERATIONS.md`; tests: `docs/DAY-ONE-TESTS.md`

## Decisions

- 2026-11-30 State lives in plain files I own; the agent on top is replaceable.
- 2026-11-30 Anthropic is the primary subscription; no per-token API spend.
- 2026-11-30 First slice: thread contract, dashboard, frontend agent; two-week pilot.
- 2026-11-30 Pilot runs on the workstation in Docker: frontend, one worker, supervisor.
- 2026-11-30 Image and compose changes apply without a gate during the pilot only.
- 2026-11-30 Make-or-buy on OpenClaw is parked.
- 2026-12-28 Existing project containers are to replace the Chief-built worker once a
  connection works; the how is worked out in the `project-links` thread.
- 2026-12-28 Day-one test 4 passed: cross-session messages pass between the frontend
  and worker containers. Two sessions are listed as `chief-worker`; both replied.

## Open questions

- Does Remote Control work from a Docker Desktop container, and do `CLAUDE.md`
  imports and hooks load in its sessions?
- How long does the plan login last unattended?
- How do local-only threads get a frontend?

## Pilot measures

- Resume a thread after a week away in under a minute, with no re-explaining.
- Most sessions leave the state file correct without being told.
- Owner time spent fixing thread files is close to none.
- Capturing a new idea from the phone takes under 30 seconds.
- The dashboard is opened several times a week.
