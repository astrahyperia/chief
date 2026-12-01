# Day-one tests

`./chief test` covers what can be checked from the workstation. These tests
need you and your phone. Record each result in
`threads/chief-design/THREAD.md` under Decisions or Open questions; that is
also the first real use of the thread contract.

## 1. Remote Control from a container

1. On your phone, open the Claude app and go to Code.
2. Find the session named **chief** with a green dot.
3. Send "Brief me."

- **Pass:** Chief answers from the thread files.
- **Fail, session missing:** `./chief logs frontend`, then
  `./chief attach frontend`. A first-run question may still be open.
- **If it cannot work in a container at all:** run `claude remote-control`
  directly in WSL2 from `threads/` as a fallback, and note it in the thread.

## 2. The state file loads by itself

1. In a fresh Chief session, ask: "Without reading any file, how do you
   capture a new idea?"
2. Then: "Read chief-design/LOG.md. Now, without opening THREAD.md, what is
   that thread's next step?"

- **Pass on 1:** it describes copying `_template/` into a new folder. The root
  `threads/CLAUDE.md` loaded.
- **Pass on 2:** it gives the next step. Reading a file in the thread folder
  loaded that folder's `CLAUDE.md`, which imports `THREAD.md`.
- **Fail on either:** `CLAUDE.md` does not load that way in Remote Control
  sessions. Tell Chief to read `threads/CLAUDE.md` and the thread's
  `THREAD.md` at the start of each session, and note the result.

## 3. Hooks run

1. In the Chief session, send any message and wait for the answer.
2. On the workstation: `ls -l run/status/activity-frontend`

- **Pass:** the file's time is within the last minute.
- **Fail:** hooks from the settings file do not run in Remote Control
  sessions. The nightly restart then treats the container as always idle;
  set `QUIET_HOUR` to an hour you never work, and rely on the procedure for
  log lines.

Then end a session that worked in `chief-design` and check that
`threads/chief-design/LOG.md` gained a line with its session ID.

## 4. Messages between containers (worker only)

1. In the Chief session: "List my other sessions."
2. "Send chief-worker this message: reply with the name of the project you
   are in."

- **Pass:** `chief-worker` appears in the list and its reply arrives.
- **Fail:** use `chief-dispatch` for all worker hand-offs and note the result.

## 5. A dispatched job (worker only)

1. In the Chief session: "Dispatch a job to the worker for the chief-design
   thread: list the top-level files of the project and report back."
2. Later: "What was the result of that job?"

- **Pass:** Chief reports the job id, then the result, and the thread's
  `LOG.md` has a line from the worker session.
- **Fail:** `./chief shell frontend`, then `chief-dispatch list` to see the
  error.

## 6. Auto mode

1. Ask Chief to create a new thread for a throwaway idea.
2. Watch whether your phone asks you to approve file edits or commands.

- **Pass:** no prompts for ordinary edits.
- **Prompts for everything:** auto mode is not active. `./chief status` shows
  the mode the container asked for. Set `PERMISSION_MODE=acceptEdits` in
  `.env` and run `./chief up` to apply it.

## 7. Restart and rebuild from inside

1. Ask Chief: "Run chief-request restart frontend."
2. The session drops and returns within a minute or two. Reopen it.
3. Ask Chief: "Run chief-request rebuild frontend."
4. When it returns, ask it to read `README.md` from `/chief`.

- **Pass on restart:** the same session is listed again and still answers.
- **Pass on rebuild:** the container comes back and `/chief` has its files.
- **Fail on rebuild, `/chief` empty:** the engine-side path did not survive.
  Run `./chief rebuild` from WSL2 and note that supervisor rebuilds do not
  work on this Docker Desktop.

## 8. Survives a workstation restart

1. Restart Windows and sign in. Wait for Docker Desktop.
2. `./chief status`

- **Pass:** all containers are up, still logged in, and the chief session is
  back in the app.
- Note how the login expiry date on the dashboard changes over the first week.

## 9. The resume test, at the end of week one

Leave one thread alone for several days. Then open the dashboard, pick it, and
start a session on it from your phone.

- **Pass:** you were working within a minute and explained nothing.
