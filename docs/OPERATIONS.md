# Operations

For the owner and for Chief. Paths are as seen inside the containers, where
this repository is mounted at `/chief`.

## Handing work to the worker

There are two ways, and they suit different work.

**Message the standing session.** The worker runs a Remote Control session
named `chief-worker`. From the Chief session, ask Claude to list your sessions
and send a message to `chief-worker`. The message starts a new turn there, and
the worker can reply. It is asynchronous: nothing comes back unless the worker
sends it. Use this for conversation-sized requests and follow-ups.

Whether messages pass between two containers is a day-one test. The docs say a
container and its host cannot message each other directly; each container
here has its own Remote Control connection, which should make them separate
machines.

**Start a headless job.** Use this for a self-contained task.

```bash
chief-dispatch run <thread-id> "<instruction>"
chief-dispatch status <job>
chief-dispatch result <job>
chief-dispatch list
```

The job runs `claude -p` in the project folder with the thread's state file
and the standing procedure named in its instructions. Nobody can answer
prompts during the run, so anything that would prompt is denied, and the job
is told to write its question into `waiting_on_owner` and stop. Results are in
`run/dispatch/<job>/`.

## Handing work to a project session

Provisional, from the `project-links` thread. Tried on one project (Engage)
on this host on 2026-12-28; not yet tried on another host or across a
container restart.

A project that runs in its own container keeps a standing session there,
started with `claude remote-control --name <Project>`. Chief reaches it the
same way as the worker's standing session:

1. List sessions and find the one with the project's name. Agents are assumed
   to run in containers, one standing session per project. If two rows share
   the name, ask each for its hostname before sending work.
2. Send a read-only brief request first: hostname, folder, branch, last
   commit, uncommitted changes, and whether another session is working there.
3. If the project is busy, ask the owner how to proceed (separate worktree,
   wait, or brief only). There is no standing rule.
4. Send the job in the message itself: goal, next step and constraints from
   the thread. The project session cannot read `/chief`.
5. Write the reply into the thread's `THREAD.md` and `LOG.md`. Only the
   frontend commits.

Nothing reports back unless the project session replies, so silence is not a
result. Both ends need a current claude.ai login.

## Asking the supervisor to act

```bash
chief-request restart frontend     # or worker
chief-request rebuild worker       # or frontend
chief-request status
```

The answer appears in `run/requests/done/` within about ten seconds, and every
action is logged in `run/supervisor.log`. The supervisor accepts nothing else.
A container cannot rebuild the supervisor; do that with `./chief rebuild`.

## Where to look

| What | Where |
| --- | --- |
| What each container reports | `run/status/*.txt`, also on the dashboard |
| Claude's terminal output | `run/logs/claude-<service>.log` |
| Supervisor actions | `run/supervisor.log` |
| Dispatch jobs | `run/dispatch/<job>/` |
| Sync result | `run/status/sync.txt` |

## Commits and pushes

The frontend commits when a session ends and every five minutes if something
changed, then pushes to every configured remote. Before pushing it fetches and
rebases onto remote edits, so you can edit thread files in the Gitea web page.
On a conflict it stops, reports it in `run/status/sync.txt`, and leaves the
resolution to you.

Only the frontend commits. The worker writes thread files through the shared
folder and has no git credentials for this repository.

## Changing settings

`config/claude/settings.json` is copied into each Claude container at every
start; the permission mode comes from `.env`. Edit the tracked file, never the
copy in the state volume, then restart the service.

## Threads

- A new thread is a copy of `threads/_template/` in a folder named with a
  short lowercase id. Fill in the top block of `THREAD.md`.
- Every thread here is `cloud-ok`. Local-only material does not belong in this
  repository: Remote Control stores transcripts on Anthropic's servers, and
  the repository is mirrored to GitHub.
- To have a code repository load its thread automatically, add one line to
  that repository's `CLAUDE.md`: `@/chief/threads/<thread-id>/THREAD.md`.
  Claude Code asks once to approve an import from outside the project.

## The worker's base image

`./chief build` builds `chief-worker-base:latest` from the project's
devcontainer Dockerfile, then adds Claude Code, tmux and an SSH server.

Plain `docker build` ignores `features` and lifecycle commands in
`devcontainer.json`. If the project needs them:

```bash
npm install -g @devcontainers/cli
devcontainer build --workspace-folder /path/to/project --image-name chief-worker-base:latest
```

Then set `WORKER_BASE_PREBUILT=1` in `.env` and run `./chief rebuild worker`.
With that set, the supervisor cannot rebuild the base either; it reuses the
image you built.

The overlay supports Debian and Ubuntu based images. It runs Claude Code as
the image's user with your numeric user ID (usually `vscode` or `node`), or
creates one named `chief`.

## Updates

Each Claude container runs `claude update` when it starts. Background
auto-update is switched off so versions change only at a restart. The
supervisor restarts each container once a night at the quiet hour, but only
after 30 minutes with no activity, and gives up after three hours of trying.
