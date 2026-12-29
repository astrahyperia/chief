# Engage: the routine from design to done, as of 2026-12-29

Source: reply from the standing Engage session (host Engage,
/workspaces/engage, main at 4ed7750, clean) to Chief's read-only question.
It changed nothing. "DP" is Engage's docs/08-dev-process.md. Chief has not
opened Engage's files; this is the session's account.

## Position
Phase 1 running; groups g1 to g4 of 9 passed; next step "/plan-group for p1-g5".

## Units
Roadmap > phase (p1) > group (p1-g2; one deliverable with its own gate, 3 to
7 tasks) > task (one builder, one review).

## What the owner does by hand
- Phase start: open a session, type /plan-phase, answer an interview, approve.
- Each group: open a session, type /plan-group, answer questions; open another,
  type /run-group, answer escalations.
- Phase end: /run-phase-gate, try the demo, record the review.
- plan/ledger.md's first line always names the next command. One session at
  a time in the repository.
- All four skills have disable-model-invocation: true, so they run only as a
  typed user prompt. Whether a headless run accepts them is untested.

## Already automated inside a session
- Group plan and task specs with numbered acceptance criteria, exact gate
  commands, model and effort; a spec-checker agent reads them cold. Specs are
  written one group ahead only.
- /run-group: orchestrator dispatches task-builder and reviewer in turn;
  build > gate > review > gate; at most two fix rounds (second with a fresh,
  stronger builder), then it stops for the owner.
- State in plan/ledger.md and the group's status.md, committed at every
  change and pushed after each task. Evidence in review files.
- Merge (--no-ff), push to main and branch deletion, with no owner approval.
- Resume after a dead session: type /run-group again; at most one task
  attempt is lost.

## Checks
`bash tools/gate.sh` (fmt, clippy, guards, test, wasm, replay, windows,
browser); pass is exit 0 and last line `gate: PASSED`. No CI; all gates run
in the container.

## Credentials
`git push` very likely works: gh is signed in with repo scope, stored in a
Docker volume, refresh token valid to 2027-06-29. main is not protected.

## Gaps
- Escalations: 7 in 4 groups (6 decisions, 1 retry limit). Each halts its
  group until the owner answers in that session.
- Usage limits: not covered by the process; nothing restarts a session.
- No deploy step. The hub is p1-g8 and its page p1-g9; nothing to deploy yet.
- No design-session skill and no acceptance document from design; executable
  criteria first appear at group planning.
- Not tidied: old stashes and finished sessions left open.
- Running unattended changes the process, so DP and the files under .claude/
  need the owner's approval. DP plans a process review at the phase 1 gate.

## The session's judgement
Scriptable today: reading the ledger and starting the matching session,
precondition checks, detecting a dead session and restarting, notifying the
owner of an escalation. Needs a model: planning, specs, building, reviewing,
wording an escalation. Needs the owner today: phase plan approval, escalation
answers, trying the demo, scope or contract changes.
