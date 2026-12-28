---
id: orch-plugin
title: Build and trial the layer 1 orchestration plugin
kind: project              # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: waiting-on-owner   # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-28
next_step: Draft a one-page spec of the plan format and state files (acceptance file, progress log, decisions log, chunk brief, verdict words, final report) and the repository layout, for the owner to review before anything is built
waiting_on_owner: Confirm this build should start, name the software project and workstream for the trial, and point to one existing per-project variant to port from
---

## Goal

One git repository that holds the owner's single-workstream orchestration
method, installed as a personal Claude Code plugin, and one real trial of it:
a software workstream of 10 to 20 tasks, compared with the project's current
variant on tokens used and rework found afterwards.

## Non-goals

- Layers 2 and 3 (outer loop and watchdog, roadmap, decision queue); those
  are still being decided in `orchestration`.
- Wiring in agents other than Claude. Keep the core in plain markdown so it
  stays possible, and stop there.
- Adopting or wrapping an outside framework.
- Rolling the plugin out to every project before the trial has reported.

## Where things are

- Created 2026-12-28 by Chief when layer 1 was decided in `orchestration`.
  The owner has not yet confirmed the build should start. Nothing is built.
- Background, evidence and the delivery comparison are in the options doc:
  https://claude.ai/artifact/WUyyzSQzYuKFEq3tHC4mHE
- Contents expected in the repository: plan format and status protocol in
  plain markdown; executor and reviewer subagent definitions; skills for
  shaping a workstream, planning a stage, running a stage and reporting.
- Ideas to borrow, listed in the options doc: a brief file per chunk, fixed
  verdict words, a capped fix loop that parks open findings, a report that
  shows each check as pass, fail or unknown, a learnings folder.

## Decisions

Carried over from `orchestration`, all dated 2026-12-28:

- 2026-12-28 Own content, not an adopted framework.
- 2026-12-28 Delivered as a personal plugin by default; a submodule only in
  a project that needs a pinned version or an in-repo path for other agents.
- 2026-12-28 Intent, acceptance checks and gates are fixed up front; an
  agent details each stage's tasks when that stage starts.
- 2026-12-28 Flat orchestrator, no sub-orchestrators under about 30 tasks.
- 2026-12-28 Each executor gets a coherent chunk with the full spec.
- 2026-12-28 Deterministic checks on every chunk; independent review at the
  end of a stage and on risky work.
- 2026-12-28 The orchestrator is a session per stage that reads the state
  files; a saved workflow is used only for parallel fan-out.
- 2026-12-28 The first trial runs on a software project.

## Open questions

- Where does the repository live, and is its marketplace private?
- Which project and workstream host the trial?
- How are plugin-shipped agents affected by ignoring `permissionMode`,
  `hooks` and `mcpServers`, and does the reviewer need any of them?
- Unverified from the docs: whether cloud sessions fetch submodules, and
  whether executor worktrees get them populated.
- What is measured in the trial, and what result would count as worse than
  the current variant?
