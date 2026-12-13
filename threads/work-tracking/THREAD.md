---
id: work-tracking
title: Work item and backlog tracking for the fleet
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: active             # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-13
next_step: Survey the options (extend the thread contract, file-based trackers kept in git, GitHub Issues and Projects, a self-hosted tracker) against the criteria below and write a one-page comparison with a recommendation
waiting_on_owner: Say where threads fall short as work items today, for example size, claiming, dependencies, or ordering
---

## Goal

Decide how the fleet should track work items and a backlog below the thread
level: units of work an agent can claim, do and close, with ordering,
dependencies and status, so several agents can coordinate without colliding
or duplicating effort. The output is a recommendation, not a build.

## Non-goals

- Building or deploying anything; this thread ends at a recommendation.
- Replacing the thread contract. A thread stays the unit the owner sees;
  this is about what sits beneath or beside it.
- A knowledge store; that is the `knowledge-graph` thread.
- Time tracking, estimates, sprints or reporting for humans.

## Where things are

- Created 2026-12-13 by Chief. No research done yet.
- Threads already carry `status`, `priority`, `next_step` and
  `waiting_on_owner`, and `INDEX.md` is a generated backlog view of them.
  Any proposal has to say what it adds to that.
- Related: `knowledge-graph` (decide the boundary early), `chief-design`.

## Evaluation criteria (draft, owner to confirm)

- Fits the 2026-11-30 `chief-design` decision that state lives in plain files
  the owner owns, or makes an explicit case for an exception.
- An agent can claim an item atomically; two agents never take the same one.
- Items express dependencies and order, and link back to a thread.
- Readable and writable with ordinary tools, across containers.
- The owner can see the backlog from the phone.
- Operating cost: services to run, backups, upkeep.

## Decisions

## Open questions

- Is a second tracker needed at all, or do a few extra fields or a task list
  inside `THREAD.md` cover it?
- What is "the fleet" in scope: the pilot's frontend and worker, or more
  machines and agents later?
- One store shared with the knowledge graph, or two?
- Who creates and orders items: the owner, Chief, or any agent?
