---
id: orchestration
title: One reusable agent orchestration method across projects
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Take decisions 4 to 8 in the options doc (layers 2 and 3, unanswered briefs, second-model reviewer) with the owner, now or once the layer 1 trial in `orch-plugin` has reported
waiting_on_owner: Say whether to decide layers 2 and 3 now or after the layer 1 trial has run
---

## Goal

Decide on one agent orchestration and work-management method the owner can
reuse across all projects, in place of the per-project variants that now live
in each project's agent instructions. Make-or-buy is open, and so is changing
the method itself if current practice has moved on. The output is a
recommendation with options, not a build.

## Non-goals

- Building or rolling anything out; this thread ends at a recommendation.
- Tracking the fleet's backlog below the thread level; that is the
  `work-tracking` thread. This thread is about how one workstream is planned,
  split, executed and reviewed by agents.
- A knowledge store; that is the `knowledge-graph` thread.

## Where things are

- Created 2026-12-27 by Chief. Interview and research done that day; the
  owner is now working through the decisions.
- Options doc (requirements table, evidence, options, eight decisions):
  https://claude.ai/artifact/WUyyzSQzYuKFEq3tHC4mHE
- The owner's pattern before this work: an orchestrator per workstream, one
  executor subagent per task, reviewer agents, optional sub-orchestrators,
  the whole plan pre-drafted in one folder, a fresh session per run.
- Recommendation: make a thin layer, decided in three layers. Layer 1 the
  owner's plan format, role agents and skills; layer 2 a scripted outer
  loop that starts a fresh session per stage and acts as watchdog; layer 3
  a roadmap and decision briefs as markdown in git.
- What drives the design: the owner's limit is time on coarse decisions and
  trust in results, not task planning; runs are unattended, under about 30
  tasks, one workstream at a time, subscription only; other agents later.
- Risk: docs say `--bare`, which ignores the subscription login, will become
  the default for `claude -p`.
- The research came from four subagents; Chief did not open the sources.
- Related: `work-tracking` (overlaps on task state and dependencies),
  `chief-design` (no per-token API spend).

## Decisions

- 2026-12-27 Research the whole stack, decide in layers: the reusable
  single-workstream method first, then the long-horizon layer, then roadmap,
  decisions and status.
- 2026-12-27 Subscription-only applies here; the plain-files rule from
  `chief-design` does not bind this thread.
- 2026-12-27 Output is an options doc, then a discussion.
- 2026-12-28 All four method changes accepted: acceptance checks and gates
  fixed up front with tasks detailed per stage; a flat orchestrator with no
  sub-orchestrators under about 30 tasks; coarser chunks per executor with
  the full spec; deterministic checks on every chunk with independent
  review at stage end and on risky work.
- 2026-12-28 Inside a stage the orchestrator is a session that reads the
  state files; a saved workflow is used only for parallel fan-out.
- 2026-12-28 The first trial of layer 1 runs on a software project.
- 2026-12-28 Adopting Superpowers or Archon for layer 1 is not being
  pursued; the owner narrowed delivery to own content as a personal plugin
  or as a git submodule in each project.
- 2026-12-28 Layer 1 delivery: one git repository as the single source,
  delivered as a personal plugin by default, and as a submodule only in a
  project that needs a pinned version or an in-repo path for other agents.
- 2026-12-28 Layer 1 is decided. Building and trialling it is the
  `orch-plugin` thread, since this thread ends at a recommendation.

## Open questions

- Decisions 4 to 8 in the options doc (layers 2 and 3, unanswered briefs,
  second-model reviewer) are still open.
- Should the outer loop and watchdog live inside Chief or stand alone?
  Chief's day-one tests have not run.
- Does the layer 3 choice also settle `work-tracking`?
