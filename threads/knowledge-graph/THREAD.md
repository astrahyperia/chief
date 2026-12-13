---
id: knowledge-graph
title: Structured knowledge graph for the fleet
kind: investigation        # idea | investigation | project | task
privacy: cloud-ok          # cloud-ok only in this repository
status: active             # active | waiting-on-owner | waiting-on-agent | parked | done
priority: 2                # 1 high to 3 low, set by the owner
updated: 2026-12-13
next_step: Survey the options (plain files with typed links, embedded graph store, graph database, MCP memory servers) against the criteria below and write a one-page comparison with a recommendation
waiting_on_owner: Name two or three concrete questions an agent should be able to answer from the graph that it cannot answer from thread files today
---

## Goal

Decide whether, and in what form, the fleet should share a structured
knowledge graph: entities (people, projects, machines, repositories,
decisions, threads) and typed relations between them, readable and writable
by any agent, so coordinated agentic work starts from shared facts instead
of re-discovery. The output is a recommendation, not a build.

## Non-goals

- Building or deploying anything; this thread ends at a recommendation.
- A general document search or RAG system.
- Work item tracking; that is the `work-tracking` thread.
- Replacing `THREAD.md` as the source of truth for thread state.

## Where things are

- Created 2026-12-13 by Chief. No research done yet.
- Related: `work-tracking` (items could be nodes in the graph, or the two
  could share one store; decide the boundary early), `chief-design`.

## Evaluation criteria (draft, owner to confirm)

- Fits the 2026-11-30 `chief-design` decision that state lives in plain files
  the owner owns, or makes an explicit case for an exception.
- Agents can read and write it with ordinary tools, across containers.
- Safe under concurrent writes from several agents.
- Stays correct: who updates it, and how stale facts are found and removed.
- Works on the Anthropic subscription with no per-token API spend.
- Operating cost: services to run, backups, schema upkeep.

## Decisions

## Open questions

- What problem does this solve that thread files plus grep do not? Without
  concrete queries, the simplest answer is "nothing yet".
- What is "the fleet" in scope: the pilot's frontend and worker, or more
  machines and agents later?
- One store shared with work tracking, or two?
- Who is allowed to write facts, and is there any review of agent-written facts?
