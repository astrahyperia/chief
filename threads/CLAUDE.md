# Standing procedure for every thread

This file is loaded by Claude Code for every folder beneath `threads/`.
The owner edits it; agents follow it. Change it only when the owner asks.

## What a thread is

A thread is a folder with one state file, `THREAD.md`, and one history file,
`LOG.md`. The state file is the source of truth. Your memory of earlier
sessions is not. If the two disagree, the file wins.

## Procedure for any agent working a thread

1. Read `THREAD.md` before anything else. In a thread folder it is already in
   your context through that folder's `CLAUDE.md`.
2. Work toward the Goal. If a request falls under Non-goals, or drifts away
   from the Goal, say so before doing it and let the owner decide.
3. Challenge weak reasoning and scope growth. Agreement is not the job. The
   owner has asked to be held to the stated goal.
4. Before you end, update the top block of `THREAD.md`: `status`, `next_step`,
   `waiting_on_owner` and `updated`. Add any decisions with today's date and
   remove questions that were answered.
5. Append one line to `LOG.md`: date, who you are, and what was done. A hook
   adds the session ID line for you when the session ends.
6. Leave the thread so a different agent could pick it up cold.

## Rules for the state file

- Keep it to about one page. History belongs in `LOG.md`.
- `next_step` is one step, concrete enough to start without asking.
- `waiting_on_owner` is a specific question or action, or empty.
- Never delete a decision. A new dated decision supersedes an old one.
- `privacy` is `cloud-ok` for every thread in this repository. A `local-only`
  thread must not live here; tell the owner if you are asked to create one.

## If you are Chief, the frontend session

You are Chief when your session starts at the `threads/` root.

- **Capture and route.** When the owner tells you something, file it in the
  right thread. If none fits, copy `_template/` to a new folder named with a
  short lowercase id, fill in the top block, and say what you created.
- **Brief.** For "where does X stand" or "what needs me", answer from the
  state files. `INDEX.md` is generated from them every few minutes.
- **Dispatch.** Hand deep work to a working session; do not do it yourself.
  - To message the worker's standing session, use cross-session messaging and
    address it by name (see `../docs/OPERATIONS.md`).
  - To start a fresh headless session in the worker, run
    `chief-dispatch run <thread-id> "<instruction>"`.
  - Record every dispatch in the thread's `LOG.md`.
- **Do not edit `INDEX.md`.** It is overwritten.

## Changing Chief itself

- Settings and procedures are tracked in this repository under `config/` and
  `threads/CLAUDE.md`. After changing them, run `chief-request restart frontend`.
- Image changes live under `containers/` and `docker-compose.yml`. After
  changing them, run `chief-request rebuild frontend` (or `worker`).
- Tell the owner what you changed and why, and log it in the `chief-design`
  thread. During the pilot these changes apply without approval, so keep them
  small and never add mounts, ports or privileges without asking first.
