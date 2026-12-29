# How each container starts Remote Control, and one way to standardize

2026-12-28, Chief. **Update, same day:** the owner adopted this. Scale and Isolinear were
rebuilt with it and checked; Engage already used it. The table and problems below describe
the state before that. A plain `docker restart` has not been tried in either.

**[seen]** = read in a file, log or process list (project containers: as reported
by their own session). **[docs]** = Claude Code docs today. **[inferred]** = neither.

**Recommendation: use Engage's method everywhere.** The container's own main
command runs a small script that keeps `claude remote-control` alive in tmux.
Isolinear and Scale need changes; Engage needs none.

## Comparison

| | Engage | Isolinear | Scale | chief-worker |
| --- | --- | --- | --- | --- |
| Started by | Image `CMD ["engage-supervisor"]`, `overrideCommand: false` | `postStartCommand` script, but that process died; the live one was started from a VS Code terminal | Nothing automatic; VS Code terminal | Image entrypoint, then `run-claude.sh` |
| Flags after `--name <X>` | `--spawn same-dir --permission-mode auto` | Live: same as Engage. Script: none | Same as Engage | Same, plus `--capacity 8` |
| tmux / restarted on exit | Yes / yes, two loops | No / no | No / no | Yes / yes |
| After a container restart | Starts by itself [inferred] | Script reruns only if VS Code starts the container; it failed last time | Start by hand | Starts by itself (32 starts logged) |
| Docker restart policy, init | `unless-stopped`, yes | None, none | None found, no | `unless-stopped`, yes |
| Runs as / folder owner | vscode / root (`.git` vscode) | node / root | vscode / root | node / node |
| Login kept in | Volume, `CLAUDE_CONFIG_DIR` set | Volume, but `.claude.json` is outside it | Volume, `CLAUDE_CONFIG_DIR` set | Volume, `CLAUDE_CONFIG_DIR` set |
| Login ends (UTC) | 2027-01-25 | 2027-01-26 | 2027-01-25 | **2026-12-30 19:14** |
| Claude Code | 2.1.358 | 2.1.358 | 2.1.327 | 2.1.358 |
| Launch file uncommitted | No | Yes: adds `--name "Isolinear"` | No launch file | No |

The frontend uses the worker's method. Its login ends 2026-12-30 13:58 UTC.

## Problems, and the symptoms they explain

1. **Isolinear and chief-worker are the same checkout** (`C:\work\lcars`) [seen: same
   commit, same uncommitted files, same file time]. Work sent to both can collide. The owner decided
   on 2026-12-28 that Isolinear work goes only to the Isolinear session.
2. **Isolinear's automatic start does not work.** The script ran at 17:39 UTC and left
   an empty log and no process. Cause not known. The live one was started about 17:55.
   *Explains the slow appearance:* there was no server to list until then. Scale's also
   dates from about 17:55. Any further listing delay is unmeasured.
3. **Isolinear and Scale depend on a VS Code terminal.** If it closes, the session
   probably goes too [inferred], and nothing restarts it.
4. **Old rows come from long gaps, not from every start.** This corrects our earlier
   finding. A server started again within about four hours takes its sessions back [docs];
   later it makes a new one. The worker's 32 starts used two sessions, switching once, on
   2026-12-10, after a gap I estimate at 5 to 6 hours.
   - *Two `chief-worker` rows:* the sessions from before and after that gap. One server
     now runs both, so either works. What revived the older one today is not known.
   - *Isolinear's four rows:* fits hand starts far apart [inferred]. Losing
     `.claude.json`, which holds its Remote Control machine ID, on a rebuild may add more.
   - *Engage's offline row:* most likely the Windows session closed earlier today (`LOG.md`).
5. **"Dubious ownership":** Scale's and Isolinear's folders are mounted as root while
   Claude runs as another user. The worker's mount sets uid 1000, so git works there.
   Engage has the same mix; plain git was not checked there.
6. **Logins last about a month and use does not extend them** [docs]. No launch method
   fixes this; each container needs a browser sign-in.
7. **Chief's terminal logs are about 1 GB each** after four weeks, because
   `run-claude.sh` records every screen redraw. Do not copy that part.

## The standard

One script per image, `/usr/local/bin/rc-serve`. It needs `tmux`. I tested its restart
behaviour with a stand-in for `claude`, not in a real container.

```bash
#!/usr/bin/env bash
# rc-serve <Name> <folder>: keep one Remote Control server running.
if [ "$1" = --loop ]; then
  while :; do
    timeout 120 claude update || true
    claude auth status >/dev/null 2>&1 || claude auth login --claudeai
    claude auth status >/dev/null 2>&1 &&
      claude remote-control --name "$2" --spawn same-dir --permission-mode auto
    sleep 15
  done
fi
while :; do
  tmux -L rc has-session -t rc 2>/dev/null ||
    tmux -L rc -u new-session -d -s rc -c "$2" "$0" --loop "$1"
  sleep 10
done
```

tmux supplies the terminal that the first-run trust and sign-in questions need. Answer
them once with `docker exec -it -u <user> <container> tmux -L rc attach`.

| Container kind | Where the startup command goes |
| --- | --- |
| Devcontainer (Dockerfile) | Dockerfile: `CMD ["rc-serve", "<Name>", "/workspaces/<folder>"]`. devcontainer.json: `"overrideCommand": false`, `"init": true`, `"runArgs": ["--restart=unless-stopped"]` |
| Compose service | `command: ["rc-serve", "<Name>", "/workspace"]`, `init: true`, `restart: unless-stopped` |
| Plain `docker run` | `docker run -d --init --restart unless-stopped <usual options> <image> rc-serve <Name> <folder>` |

All three also need: the main process running as the normal user, not root;
`CLAUDE_CONFIG_DIR` set to a folder on a named volume, one per project; and in the
Dockerfile `RUN git config --system --add safe.directory <folder>`. A container whose main
command is already an app needs `rc-serve` started beside it. No new mounts, ports or
privileges are needed for the projects below.

**Why not `postStartCommand`:** only devcontainer tools run it, so `docker restart`,
compose and plain `docker run` skip it, and nothing restarts what it started.

**Added after Scale prepared its change (2026-12-28, reported by its session). Rebuilt
the same day: Remote Control started by itself and Claude Code updated to 2.1.358:**

- VS Code stops a devcontainer when its window closes, by default, and `unless-stopped`
  does not bring it back. Remote Control then stays down unless devcontainer.json has
  `"shutdownAction": "none"`. Whether Engage sets this was not checked.
- Where a devcontainer feature installs `claude` through npm as root, `claude update` is
  expected to fail for the normal user, quietly. Scale is such a case.
- Keep `rc-serve` on LF line endings, and check any second devcontainer.json that shares
  the Dockerfile: its build context must contain `rc-serve`.

- For a readable environment name, set `--name` and `--hostname` to `<project>-dev`. A leftover container with the
  same name blocks a rebuild.

- For a compose-based devcontainer, `runArgs` does not apply: put the name, hostname,
  `init` and `restart` on the compose service.

- If only a devcontainer feature installs `claude`, a plain compose build has none. Isolinear's
  Dockerfile therefore installs it as the normal user, which also lets it update.
- When `CLAUDE_CONFIG_DIR` is newly set, copy the old `.claude.json` into that folder before
  the rebuild, or the trust and first-run questions come back.

- **Side effect:** sessions started this way could not push to GitHub in Scale or Isolinear.
  VS Code shares its git sign-in with its own terminals, and `rc-serve` runs outside them
  [inferred]. A session that must push needs its own credentials.

## What the owner would change

- **Engage:** nothing.
- **Isolinear:** install tmux and add `rc-serve` in the Dockerfile, plus the git line. In
  compose, replace `sleep infinity` with the command above; add `init`, `restart` and
  `CLAUDE_CONFIG_DIR=/home/node/.claude`. Remove the `nohup claude remote-control` line
  from `remote-control-init.sh`, or two servers will run. Rebuild, then answer the
  first-run questions once. The owner's uncommitted edit is to that same line.
- **Scale:** the same Dockerfile additions, `USER vscode` and the `CMD`; add the three
  devcontainer.json settings. Rebuild the dev container. It never touches the Pi or panel.
- **chief-worker:** nothing; it is due to be retired. Renew its login if it is still wanted.

Afterwards, stop hand-starting servers, and archive the old offline rows in claude.ai.
A container that is off for more than about four hours will still leave one new row.

## Not known

Why Isolinear's scripted start died; whether a restart or rebuild works as described in the
three projects (not tried); how long a new session takes to reach Chief's list.

Sources: [Remote Control](https://code.claude.com/docs/en/remote-control) ·
[Authentication](https://code.claude.com/docs/en/authentication) ·
[Dev containers](https://code.claude.com/docs/en/devcontainer)
