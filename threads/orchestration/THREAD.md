---
id: orchestration
title: One reusable agent orchestration method across projects
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Get the owner's answers on the remaining layer 1 decisions (plugin or adopt, form of the orchestrator, trial project) and record them under Decisions
waiting_on_owner: Decide layer 1: thin personal plugin or adopt a framework, the form of the orchestrator, and which project hosts the first trial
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

- Created 2026-12-27 by Chief at the owner's request. Interview and research
  done the same day; the options doc is complete and awaits discussion.
- Options doc: https://claude.ai/artifact/WUyyzSQzYuKFEq3tHC4mHE
- The owner's current pattern, repeated with variations per project:
  - a top-level orchestrator agent for one workstream inside a larger project;
  - work split into tasks, one executing subagent per task, and dedicated
    reviewer agents after completion;
  - where it fits, tasks grouped under a sub-orchestrator;
  - every task, group and gate drafted in advance and stored in one plan
    folder, with a fresh orchestration session pointed at that folder.
- Related: `work-tracking` (overlaps on task state, claiming and
  dependencies; decide the boundary early), `chief-design` (plain files the
  owner owns; no per-token API spend).

## Research result in brief (2026-12-27, detail in the options doc)

- Recommended: make a thin layer, in three layers decided separately.
  Layer 1 a private Claude Code plugin with the owner's plan format; layer 2
  a scripted outer loop that starts a fresh session per stage and acts as
  watchdog; layer 3 a roadmap and decision briefs as markdown in git.
- Evidence supports four method changes: acceptance checks up front with
  tasks detailed per stage, a flat orchestrator, coarser chunks per
  executor, review at stage end instead of every task (this one contested).
- Closest things to adopt whole: Superpowers (software only), Archon (a
  local engine), Backlog.md 2.x (tracker with a question inbox).
- Risk: docs say `--bare`, which ignores the subscription login, will become
  the default for `claude -p`.
- The research was done by four subagents; Chief did not open the sources.

## Requirements from the interview

Interview of 2026-12-27, five rounds. Full table is in the options doc.

- The single-workstream pattern works; keep plan-as-files, separate
  reviewers and a fresh session per run unless research shows better.
- Biggest gap is above one session: one workstream over many sessions,
  chained workstreams, a watchdog that restarts stalled runs, and status
  with alerts across projects.
- Scope is limited by the owner's time on coarse decisions (requirements,
  what is next, open questions) and by trust in the result, not by
  fine-grained task planning.
- Trust comes from acceptance checks written in the plan, evidence in the
  final report, and a track record at growing scope.
- Decisions should reach the owner as batched briefs with options and a
  recommendation, or as a live interview when shaping a workstream.
- Agents keep the roadmap and propose the next workstream; the owner
  approves. The roadmap lives in mixed places today.
- Runs are almost always unattended, usually under 30 tasks, one workstream
  at a time, on the owner's machines or CI. Cloud sessions are possible.
- Claude Code only today; other agents later in any role.
- Covers software, research and writing, infrastructure, and data work.
- Subscription only. The state store is open (files, local tool, local
  service or hosted service).
- A plan review before the run only if it earns its cost.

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

## Open questions

- Seven of the eight decisions in the options doc are still open; the
  method changes (item 2) were accepted on 2026-12-28.
- Should the outer loop and watchdog live inside Chief or stand alone?
  Chief's day-one tests have not run.
- Does the layer 3 choice also settle `work-tracking`?
