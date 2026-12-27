---
id: orchestration
title: One reusable agent orchestration method across projects
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: active             # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-27
next_step: Finish the owner interview (preferences, pain points, constraints), then record the answers under "Requirements from the interview"
waiting_on_owner: Answer the interview rounds Chief is asking in the 2026-12-27 session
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

- Created 2026-12-27 by Chief at the owner's request. Interview in progress,
  no research done yet.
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

## Decisions

## Open questions

- Is the pre-drafted plan folder still the right shape, or do current
  harness features (native subagents, workflows, agent teams, task lists)
  cover most of it?
- Where should the one method live so every project picks it up: a plugin,
  user-level skills and agents, or a shared repository?
- Does the answer here also settle `work-tracking`, or do they stay separate?
