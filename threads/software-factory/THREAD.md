---
id: software-factory
title: Building our private software factory
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 3                # 1 high to 3 low, set by the owner
updated: 2026-12-29
next_step: Walk one recent real project through the seven stations below with the owner and mark, per station, what was manual and how long it took; write the result as a one-page friction map
waiting_on_owner: Name one recent project to walk through, and say which station cost you the most manual effort on it
---

## Goal

A private, self-hosted setup in which the owner spends time only on what to
build and why, and on architecture and design, and agents do everything
else: environments, planning, building, verifying, merging, deploying and
reporting, across several projects at once and for new projects from
nothing. For the owner's use only; code stays private; local models may be
part of the mix but are not required. Expect iteration, not a first-try
design.

Wording by Chief from the owner's answers on 2026-12-29. Confirm it.

## Non-goals

- A product for other people.
- Putting the owner on the critical path for reading code or hands-on
  acceptance. Both stay possible on request; feedback normally comes after
  merge or deployment, where that is safe.

## Where things are

- Unparked 2026-12-29. Brainstorm started; no research done.
- This thread is the umbrella for `orchestration`, `orch-plugin` and
  `work-tracking`. Their decisions are input: keep what is good, replace
  what can be better. Those threads have not been folded or closed yet.
- Working picture, seven stations: 1 intake (conversation to spec,
  acceptance checks and decision records); 2 project and environment
  set-up; 3 planning; 4 build; 5 verification; 6 merge, deploy and
  rollback; 7 report and feedback. Plus a decision queue that parks coarse
  questions for the owner without blocking other work, and a scheduler
  that shares the subscription across projects.
- Chief's view of the hard parts: verification strong enough to merge
  without the owner reading code; safe undo so feedback can come after
  merge; environment set-up; the subscription's rate limit as the real
  cap on parallel work. Orchestration itself is the best understood part.

## Decisions

- 2026-12-29 Recorded for later, not started (owner).
- 2026-12-29 Unparked. The factory is the end goal that `orchestration`,
  `orch-plugin` and `work-tracking` build towards; everything in them is
  open for inclusion or replacement (owner). Supersedes the line above.
- 2026-12-29 Private means: owner's use only, self-hosted machinery,
  private code. Local models optional (owner).
- 2026-12-29 Owner's loops are what to build and why, and architecture and
  design. Code reading and hands-on acceptance are off the critical path
  except when the owner asks (owner).
- 2026-12-29 Aims: several projects at once, and new projects from
  nothing (owner).

## Open questions

- Input and output boundary: idea, spec or backlog in; merged code or
  running software out? Owner is not sure yet.
- When are `orchestration`, `orch-plugin` and `work-tracking` folded into
  this thread, and does the layer 1 plugin trial still run first?
- What makes a post-merge feedback loop safe: preview environments,
  rollback, which kinds of project are excluded?
- How many projects can one subscription run at once?
