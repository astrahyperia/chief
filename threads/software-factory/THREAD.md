---
id: software-factory
title: Building our private software factory
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 3                # 1 high to 3 low, set by the owner
updated: 2026-12-29
next_step: Test in the Engage container whether a headless session on the subscription login accepts a typed skill command such as /plan-group as its prompt, once the owner allows it; record the result in CONVEYOR-SPEC.md
waiting_on_owner: Read CONVEYOR-SPEC.md; decide how escalations are handled (answer by notification, provisional agent decisions, or longer design), and whether the headless test may run on Engage's next step (/plan-group for p1-g5)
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
- Engage's routine today is in `ENGAGE-ROUTINE.md` (its session's reply,
  2026-12-29). Short version: inside a session almost everything is
  already automated, including merge and push; the owner's manual work is
  typing one command per session and answering escalations, 7 in 4
  groups. There is no deploy step yet.
- Draft spec for slice one: `CONVEYOR-SPEC.md`. Not approved.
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
- 2026-12-29 Engage is the freight and the factory is the machine: the
  owner's Engage features ride the conveyor while factory features are
  built by hand until the conveyor can carry them. Do not message Engage
  while its current agent is working (owner; the freight and machine
  split is Chief's proposal, not objected to).
- 2026-12-29 Hand-off: on "ship it" the design agent writes the spec,
  decisions and acceptance checks, and the owner approves the checks in
  plain language before it is submitted (owner).
- 2026-12-29 The conveyor interrupts the owner only for design questions
  and for checks still failing after a fixed number of fix attempts; the
  feature parks and other work continues (owner).
- 2026-12-29 To start, a notification for everything: parked questions
  and deployed features. A full monitoring and dashboard service, with
  desktop and mobile companion apps, goes on the roadmap for later
  (owner).
- 2026-12-29 Tweaks after trying: a short note goes straight to build; a
  design session only when the owner or an agent judges it is needed. No
  hard rule (owner).

## Open questions

- The hand-off package's exact files and format; how many fix attempts
  before a stuck check parks.
- Monitoring has two audiences, scripts or agents watching runs and the
  owner observing. What is the smallest version of each for slice one?
- Where does the factory's own repository live?
- Backlog capture and brief drafting upstream of design: second slice?
- Credentials beyond one per container: per session, just in time.
- When are `orchestration`, `orch-plugin` and `work-tracking` folded into
  this thread, and does the layer 1 plugin trial still run first?
- What makes a post-merge feedback loop safe: preview environments,
  rollback, which kinds of project are excluded?
