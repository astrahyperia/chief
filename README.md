# Chief pilot: bootstrap package

Chief is one agent you can talk to from your phone that knows every thread you
have in flight. This package runs the two-week pilot on your workstation in
Docker: three containers, started from this folder, which is also the git
repository that holds your threads.

| Container | What it does | Holds |
| --- | --- | --- |
| `chief-frontend` | Runs Claude Code's Remote Control server at `threads/`. This is the session named **chief** in the Claude app. Also commits and pushes this repository and serves the dashboard. | Your plan login, the git deploy key |
| `chief-worker` (optional) | Your coding project's devcontainer with Claude Code added. A standing session named **chief-worker**, plus headless jobs Chief starts over SSH. | Its own plan login |
| `chief-supervisor` | Restarts and rebuilds the other two on request, and restarts them nightly when idle so updates land. Runs no model. | The Docker socket |

**Status: untested on real hardware.** The scripts were syntax-checked and
exercised against stand-in `claude` and `docker` commands, and the compose
file validates. Nothing here has run against Docker Desktop or a real Claude
login. Treat the first run as the test, and work through
`docs/DAY-ONE-TESTS.md`.

## Before you start

- Windows with Docker Desktop on the WSL2 backend, and WSL integration turned
  on for your distro (Docker Desktop > Settings > Resources > WSL integration).
- `git` inside WSL2. `curl` is optional and used by `./chief test`.
- A Claude plan (Pro or Max) and the Claude app on your phone.
- Two **empty private** repositories, one on your Gitea and one on GitHub. You
  can add them later.
- Optional: the coding project, checked out inside WSL2, with a devcontainer
  Dockerfile.

## Setup

1. **Unpack into your WSL2 home**, not under `/mnt/c`. If you downloaded the
   archive in Windows, it is under `/mnt/c/Users/<you>/Downloads/`.

   ```bash
   tar -xzf /mnt/c/Users/<you>/Downloads/chief-bootstrap.tar.gz -C ~
   cd ~/chief
   ```

2. **Run setup.** It asks a few questions, writes `.env`, makes this folder a
   git repository, builds the images and starts the containers. The first
   build downloads Claude Code and takes several minutes.

   ```bash
   ./chief setup
   ```

3. **Log each Claude container in.** A link appears; open it in any browser,
   sign in to your plan, and paste the code back. Remote Control needs this
   full login; the long-lived token from `claude setup-token` does not work.

   ```bash
   ./chief login frontend
   ./chief login worker      # only if you enabled the worker
   ```

4. **Answer the one-time questions.** Each container asks to trust its folder
   and to enable Remote Control. Attach, answer `y`, then press `Ctrl-b` and
   `d` to leave without stopping Claude.

   ```bash
   ./chief attach frontend
   ./chief attach worker
   ```

5. **Add the deploy key.** Paste the printed public key into both repositories
   as a deploy key **with write access**, then push.

   ```bash
   ./chief keys
   ./chief sync
   ```

6. **Run the checks.**

   ```bash
   ./chief test
   ```

7. **Open the Claude app** on your phone, go to Code, and pick the session
   named **chief**. Try "Brief me." Then tell it about your coding project and
   your infrastructure change so it opens those two threads.

8. **Open the dashboard** at `http://<workstation address>:8787`, user
   `chief`, with the password from setup. If your phone cannot reach it,
   allow inbound TCP 8787 for private networks in Windows Firewall.

9. **Make it start with Windows.** In Docker Desktop, turn on "Start Docker
   Desktop when you sign in". The containers restart with it.

## Talking to Chief

- "Brief me." / "What needs me?" / "Where does the Chief design stand?"
- "New idea: ..." Chief files it in the right thread or opens a new one.
- "Have the worker fix the flaky test and report back." Chief dispatches it
  and logs the job in the thread.
- For deep thinking, open the **chief-worker** session, or start a new session
  in the app. Each one reads the thread's state file first.

How threads, the state file and the procedure work is in `threads/CLAUDE.md`.
Day-to-day operations are in `docs/OPERATIONS.md`.

## How Chief updates itself

| Change | Where | How it takes effect |
| --- | --- | --- |
| Procedure | `threads/CLAUDE.md` | Next session |
| Claude settings, hooks, permission rules | `config/claude/settings.json` | `chief-request restart <service>` from inside, or `./chief restart` |
| Scripts | `containers/`, `dashboard/` | Restart; they run from this folder |
| Image contents, compose file | `containers/*/Dockerfile`, `docker-compose.yml` | `chief-request rebuild <service>` from inside, or `./chief rebuild` |
| Claude Code itself | - | Checked at every container start, and nightly when idle |

## What is stored where

| What | Where | In git |
| --- | --- | --- |
| Threads, procedures, settings, container setup | This folder | Yes |
| Dashboard password, paths | `.env` | No |
| Logs, requests, job results, status, the web page | `run/` | No |
| Plan login, Claude state and transcripts, keys | Docker volumes `chief_frontend-state`, `chief_worker-state` | No |

Back up the two volumes if you want to keep transcripts. Losing them costs you
a new login and new deploy keys, not your threads.

## Limits and risks you accepted for the pilot

- **No gate on image changes.** Chief can edit the Dockerfile and compose file
  that the supervisor builds from, and the supervisor holds the Docker socket,
  which is root-equivalent on the Docker engine. Review commits under
  `containers/` and `docker-compose.yml`.
- **Open network access** from the containers.
- **Keys inside agent containers:** the git deploy key and the SSH key to the
  worker. Both are scoped: the deploy key to this one repository, the SSH key
  to four dispatch verbs.
- **The dashboard is plain HTTP.** The password crosses your home network
  unencrypted. Do not expose port 8787 to the internet.
- **Remote Control stores session transcripts on Anthropic's servers** while
  connected. Keep local-only material out of this repository.
- **Plan terms** do not address scheduler-driven use of a personal plan.

## Things most likely to need fixing

- **Supervisor rebuilds on Docker Desktop.** The supervisor asks the engine
  where this folder is mounted and reuses that path. Whether Docker Desktop
  keeps that path valid is untested. If a rebuilt container comes up with an
  empty `/chief`, use `./chief rebuild` from WSL2, which always works.
- **Devcontainer features.** The worker base is built with plain
  `docker build`, which ignores `features` and lifecycle commands in
  `devcontainer.json`. If your project relies on them, build the base with the
  devcontainer CLI and set `WORKER_BASE_PREBUILT=1` (see `docs/OPERATIONS.md`).
- **Auto mode.** If the server refuses it at startup, the container falls back
  to edits-allowed and says so on the dashboard. If auto mode is silently
  unavailable, sessions start in manual mode and prompt on your phone.
- **Login expiry.** The dashboard shows when each login expires. When it does,
  run `./chief login <service>` again.

## Troubleshooting

| Symptom | Try |
| --- | --- |
| "LOGIN NEEDED" on the dashboard or in `./chief status` | `./chief login <service>` |
| "WAITING FOR YOU" | `./chief attach <service>` and answer the question |
| The session is missing from the Claude app | `./chief logs <service>`, then `./chief attach <service>` |
| "sync: PROBLEM ... push failed" | The deploy key is missing or lacks write access: `./chief keys` |
| "sync: PROBLEM ... conflict" | `./chief shell frontend`, then resolve with git in `/chief` |
| Dispatch fails right after first start | Wait a minute; the worker installs the frontend's key once a minute |
| A container keeps restarting | `docker logs chief-<service>` |

## Removing it

```bash
./chief down                      # stop and remove the containers
docker volume rm chief_frontend-state chief_worker-state   # also delete logins and keys
```

Your threads stay in this folder and on your remotes.
