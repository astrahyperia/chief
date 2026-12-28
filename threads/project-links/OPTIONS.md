# Connecting Chief to project containers: four options compared

2026-12-28, worker session. Investigation only; nothing was changed or tried.
**[docs]** = read in Claude Code docs today, **[seen]** = observed in this setup,
**[unverified]** = neither.

**Recommendation: option 1, a named Remote Control session in each project
container.** It is the only option that covers other hosts with no new port. It
depends on one untested thing, messages passing between two containers, so test that first.

| | 1. Session in each container | 2. SSH from Chief | 3. More mounts on the worker | 4. `docker exec` via supervisor |
| --- | --- | --- | --- | --- |
| Meets the 2026-12-28 decisions | Yes, if messaging works | Partly: other hosts need a reachable port | No: keeps the worker, skips the project's toolchain | Partly: this host only |
| Mounts | None | None | One per project, on the worker | None |
| Ports | None; outbound HTTPS only [docs] | SSH port per container, or a shared Docker network on this host | None | None here; another host needs its own supervisor or a remote Docker API |
| Privileges | None | SSH server and forced-command key in each container | Worker can write to every project | Supervisor may run jobs in named containers |
| Logins | claude.ai login per container | Login per container, or a one-year `setup-token` | Worker's only | As option 2 |
| Thread file, other host | Carried in messages | Carried over SSH | Not possible | Not possible without a supervisor there |
| Replaces `chief-dispatch` | A message to the standing session | `chief-dispatch` with a host argument | Nothing; the worker stays | A new supervisor `run` verb |

Devcontainer, compose and plain `docker run` differ only in how the session (1)
or SSH server (2) gets started. Option 4 treats all three alike.

## Option 1 in practice

- **Thread files.** Chief puts the goal, next step and constraints in the message.
  The project session replies with status, next step, questions and a log line, and
  Chief writes them to the thread. This works the same on every host and keeps the
  frontend as the only committer. The session also saves its report in its own
  workspace, because a reply can be lost if Chief's session has ended.
- **Do not mount all of `/chief`.** It holds `.env`, the scripts the frontend runs
  and the supervisor's request folder. On this host, mounting only
  `threads/<id>/` is a possible later addition, with the owner's approval.
- **Jobs.** The standing session does the work, or starts `claude -p` inside its
  container for a long task. Job IDs, exit codes and `result.json` are lost unless
  a small script is added there. Permission prompts can be answered from the phone.
- **Keeping it running.** The session ends with its container, and the server exits
  after about 10 minutes without network [docs]. Each container needs a restart
  loop like `run-claude.sh`. Chief cannot restart it.

## Limits that matter

- **Container messaging is unproven.** The docs say a container and its host cannot
  reach each other. They do not mention two containers, or say whether Remote
  Control changes this. Day-one test 4 has no recorded result.
- **Both ends must be connected to Remote Control**, with a claude.ai login. API keys
  and `setup-token` do not work for it [docs]. Messages pass through Anthropic's
  servers as plain text and cannot approve a permission prompt [docs].
- **Logins look monthly.** Using Claude Code does not extend a login [docs]. The
  worker and frontend logins, about a month old, **both end on 2026-12-30** [seen].
  Expect one browser login per container each month. Whether containers can share a
  login is [unverified].
- **Permission modes must match.** If a project session bypasses permissions and
  Chief does not, Chief's messages are held for approval, and by default dropped
  after five minutes. That project then needs `crossSessionInbound` set to `accept` [docs].
- **Names may not match.** From inside the worker, its Remote Control sessions are
  listed as `workspace-26` and `workspace-ee`, not `chief-worker` [seen]. How Chief
  sees them is [unverified].
- **Also [unverified]:** size limits and delivery guarantees for messages between
  machines, the default of `isolatePeerMachines`, and `claude -p` with a
  `setup-token` (implied by the docs, not stated).
- Self-hosted environments, a possible fifth route, need a Team or Enterprise plan
  [docs]. This account is Max [seen].

## Smallest trial

0. **No project involved.** Renew both logins, then run day-one test 4: Chief lists its
   sessions, messages the worker and gets a reply. If this fails, stop. Option 2 is
   the fallback on this host; other hosts would then need a port decision.
1. **One project on this host.** In its running container, the owner checks for
   Claude Code 2.1.225 or later and a claude.ai login, then runs
   `claude remote-control --name proj-<id>` in the project folder, inside tmux. No
   mounts, ports or image changes.
2. **One brief, one small job.** Chief asks where the project stands, then hands over
   one task that needs the project's own toolchain, and writes both replies to the thread.
3. **One restart.** Restart the container, start the session again, and check that
   Chief can still find it by name.

**Pass:** both replies arrive without the owner relaying anything, and the thread
file is correct. Repeat on one other host before retiring the worker.

## Sources

[Remote Control](https://code.claude.com/docs/en/remote-control) ·
[Cross-session messaging](https://code.claude.com/docs/en/cross-session-messaging) ·
[Authentication](https://code.claude.com/docs/en/authentication) ·
[Self-hosted environments](https://code.claude.com/docs/en/self-hosted-environments) ·
[Headless](https://code.claude.com/docs/en/headless)
