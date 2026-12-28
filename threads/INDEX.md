# Threads

Generated 2026-12-28 12:16 EST. Do not edit; this file is overwritten.

## Waiting on you

| Thread | Next step | Waiting on you | Priority | Updated |
| --- | --- | --- | --- | --- |
| [Build and trial the layer 1 orchestration plugin](orch-plugin/THREAD.md) | Draft a one-page spec of the plan format and state files (acceptance file, progress log, decisions log, chunk brief, verdict words, final report) and the repository layout, for the owner to review before anything is built | Confirm this build should start, name the software project and workstream for the trial, and point to one existing per-project variant to port from | 2 | today |
| [One reusable agent orchestration method across projects](orchestration/THREAD.md) | Take decisions 4 to 8 in the options doc (layers 2 and 3, unanswered briefs, second-model reviewer) with the owner, now or once the layer 1 trial in `orch-plugin` has reported | Say whether to decide layers 2 and 3 now or after the layer 1 trial has run | 2 | today |
| [Connect Chief to software projects already running in containers](project-links/THREAD.md) | Once a session named proj-engage is listed, Chief sends it one brief request (where the project stands) and one small job that needs Engage's own toolchain, and writes both replies into this thread (trial step 2 in OPTIONS.md) | In the Engage container, start `claude remote-control --name proj-engage` in the project folder inside tmux, or say which existing Engage session Chief should use; renew the frontend and worker logins before 2026-12-30 | 2 | today |

## Active

| Thread | Next step | Waiting on you | Priority | Updated |
| --- | --- | --- | --- | --- |
| [Structured knowledge graph for the fleet](knowledge-graph/THREAD.md) | Survey the options (plain files with typed links, embedded graph store, graph database, MCP memory servers) against the criteria below and write a one-page comparison with a recommendation | Name two or three concrete questions an agent should be able to answer from the graph that it cannot answer from thread files today | 2 | 15 days ago |
| [Work item and backlog tracking for the fleet](work-tracking/THREAD.md) | Survey the options (extend the thread contract, file-based trackers kept in git, GitHub Issues and Projects, a self-hosted tracker) against the criteria below and write a one-page comparison with a recommendation | Say where threads fall short as work items today, for example size, claiming, dependencies, or ordering | 2 | 15 days ago |
| [Chief, a personal chief-of-staff agent](chief-design/THREAD.md) | Run the day-one tests in docs/DAY-ONE-TESTS.md and record the results here | Create the coding-project and infrastructure threads for the pilot | 1 | today |

