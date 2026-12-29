# Conveyor, slice one: draft spec

Draft by Chief, 2026-12-29, from the owner's decisions in THREAD.md and
ENGAGE-ROUTINE.md. Not approved. Nothing is built.

## What it is
A small outer loop that lives in the factory's own repository and runs
beside a project, not inside its method. For Engage it replaces the owner
typing one command per session and watching the result. Engage's skills,
agents, gates and merge rules stay as they are.

## Contract
- In: an approved phase plan (Engage's /plan-phase interview and approval is
  the "ship it" moment for now).
- Out: every group of the phase planned, run, gated, merged and pushed; a
  note per group and a "try this" note at the phase gate.
- The owner is reached only for design questions and for checks still
  failing after the fix rounds.

## Parts
1. Driver. Reads plan/ledger.md's next step, checks preconditions (clean,
   on main, level with the remote, no other session), and starts a fresh
   headless session with that command. Repeats until the ledger names a
   step that belongs to the owner.
2. Watchdog. Notices a session that ended without the ledger moving, or a
   usage-limit stop, waits if needed, and starts the same command again.
   Gives up and notifies after a fixed number of restarts.
3. Question relay. Finds a new file in plan/escalations/, notifies the
   owner with the question, takes the answer through Chief, writes it where
   the method expects it, and restarts the run.
4. Notes. One notification per merged group, parked question and phase gate.

## To find out first
- Does a headless session in the Engage container, on the subscription
  login, accept `/run-group` as its prompt and run to a merge?
- Can an escalation be answered by writing a file and restarting, or does
  the method only accept an answer typed in the session?

## Open for the owner
- Escalations: 6 of 7 so far were decisions, and each stops the only group
  that can run. Options: answer them as today but by notification; let the
  agent take a provisional decision, record it and carry on, for review at
  the gate; or lengthen design so fewer arise.
- May the conveyor change Engage's process files now, or only after the
  process review at the phase 1 gate?
- Deploy: Engage has none until the hub exists (p1-g8).
