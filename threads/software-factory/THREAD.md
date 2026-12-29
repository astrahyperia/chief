---
id: software-factory
title: Building our private software factory
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 3                # 1 high to 3 low, set by the owner
updated: 2026-12-29
next_step: Get a read-only inventory from the first customer project's session of every step between the end of a design session and a deployed feature (who starts what, which checks, how merge, push, deploy and clean-up happen), then draft a one-page conveyor spec from it
waiting_on_owner: Confirm Engage is the first customer (Chief's reading of "Isolinear or possibly Engage"), and allow a read-only inventory question to its session while it is busy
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
- First slice, the conveyor: the owner ends a design session with a
  hand-off, and plan, orchestration, monitoring, checks, merge, push,
  deploy and workspace clean-up run unattended, ending in a "try this"
  note. The project's current build method is used unchanged inside it.
- The owner's friction, in his words: after a successful design session
  the result is reliable, so everything from writing the plan to deploy
  and clean-up is pure friction. Upstream he is also slowed by choosing
  the next feature from a backlog on paper and in his head, and by
  writing the first brief.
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
- 2026-12-29 Hitting the subscription limit with good results counts as
  success, not a problem. The conveyor must pause and resume across limit
  resets on its own (owner; the resume requirement is Chief's inference).
- 2026-12-29 The factory is itself a software product, and building
  itself is a goal. Commercial use by the owner is a north star, not a
  requirement; low-risk personal projects are what allow fast iteration
  (owner).
- 2026-12-29 Boundary: a concluded design session goes in; a deployed
  feature, a clean workspace and a "try this" note come out. The owner's
  loops are prioritisation, idea and design, and trying the result with
  occasional tweaks (owner).
- 2026-12-29 The conveyor may merge, push and deploy unattended. Start
  with one credential per project container, scoped to that project's
  repository; per-session just-in-time agent credentials are to be
  considered later (owner). Nothing has been granted yet.
- 2026-12-29 Skip the layer 1 plugin trial. Build the conveyor around the
  current per-project method; extract a reusable plugin when a second
  project needs it (owner). Supersedes the 2026-12-28 trial plan in
  `orch-plugin`.
- 2026-12-29 First customer is Engage or the factory itself, ahead of
  Isolinear, because that is where the owner's tokens and attention are
  now (owner; which of the two is not settled).

## Open questions

- What exactly is the hand-off artefact at the end of a design session,
  and who writes the acceptance checks in it?
- Backlog capture and brief drafting upstream of design: second slice?
- Credentials beyond one per container: per session, just in time.
- When are `orchestration`, `orch-plugin` and `work-tracking` folded into
  this thread, and does the layer 1 plugin trial still run first?
- What makes a post-merge feedback loop safe: preview environments,
  rollback, which kinds of project are excluded?
