---
id: orchestration
title: One reusable agent orchestration method across projects
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: active             # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-27
next_step: Fill the options doc from the four research passes (native Claude Code features, frameworks, long-horizon practice, tracking and portability), then discuss it with the owner
waiting_on_owner:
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

- Created 2026-12-27 by Chief at the owner's request. Interview done the same
  day; research in progress.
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

## Open questions

- Is the pre-drafted plan folder still the right shape, or do current
  harness features (native subagents, workflows, agent teams, task lists)
  cover most of it?
- Where should the one method live so every project picks it up: a plugin,
  user-level skills and agents, or a shared repository?
- Does the answer here also settle `work-tracking`, or do they stay separate?
