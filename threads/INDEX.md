# Threads

Generated 2027-01-01 00:00 EST. Do not edit; this file is overwritten.

## Waiting on you

| Thread | Next step | Waiting on you | Priority | Updated |
| --- | --- | --- | --- | --- |
| [Build and trial the layer 1 orchestration plugin](orch-plugin/THREAD.md) | Draft a one-page spec of the plan format and state files (acceptance file, progress log, decisions log, chunk brief, verdict words, final report) and the repository layout, for the owner to review before anything is built | Confirm this build should start, name the software project and workstream for the trial, and point to one existing per-project variant to port from | 2 | 4 days ago |
| [One reusable agent orchestration method across projects](orchestration/THREAD.md) | Take decisions 4 to 8 in the options doc (layers 2 and 3, unanswered briefs, second-model reviewer) with the owner, now or once the layer 1 trial in `orch-plugin` has reported | Say whether to decide layers 2 and 3 now or after the layer 1 trial has run | 2 | 4 days ago |
| [Connect Chief to software projects already running in containers](project-links/THREAD.md) | Run the trial brief and one small job on a project on another host, set up with the LAUNCH.md method, once the owner names it | Push Isolinear's main (456f953 plus two earlier commits; the owner approved its session's push, but it has no GitHub credentials); push Scale's weights-alongside from a VS Code terminal or the Windows checkout (no GitHub credentials for its session); try docker restart on isolinear-dev and scale-dev; say whether Isolinear's docs/DESIGN.md should be updated to match; name a project on another host for the trial | 2 | 3 days ago |
| [Building our private software factory](software-factory/THREAD.md) | Test in the Engage container whether a headless session on the subscription login accepts a typed skill command such as /plan-group as its prompt, once the owner allows it; record the result in CONVEYOR-SPEC.md | Read CONVEYOR-SPEC.md; decide how escalations are handled (answer by notification, provisional agent decisions, or longer design), and whether the headless test may run on Engage's next step (/plan-group for p1-g5) | 3 | 3 days ago |

## Active

| Thread | Next step | Waiting on you | Priority | Updated |
| --- | --- | --- | --- | --- |
| [Structured knowledge graph for the fleet](knowledge-graph/THREAD.md) | Survey the options (plain files with typed links, embedded graph store, graph database, MCP memory servers) against the criteria below and write a one-page comparison with a recommendation | Name two or three concrete questions an agent should be able to answer from the graph that it cannot answer from thread files today | 2 | 19 days ago |
| [Work item and backlog tracking for the fleet](work-tracking/THREAD.md) | Survey the options (extend the thread contract, file-based trackers kept in git, GitHub Issues and Projects, a self-hosted tracker) against the criteria below and write a one-page comparison with a recommendation | Say where threads fall short as work items today, for example size, claiming, dependencies, or ordering | 2 | 19 days ago |
| [Chief, a personal chief-of-staff agent](chief-design/THREAD.md) | Run the day-one tests in docs/DAY-ONE-TESTS.md and record the results here | Create the coding-project and infrastructure threads for the pilot | 1 | 4 days ago |

## Parked

| Thread | Next step | Waiting on you | Priority | Updated |
| --- | --- | --- | --- | --- |
| [Rethinking basic human/computer interfaces with AI](ai-interfaces/THREAD.md) | When unparked, ask the owner which interfaces and what outcome they have in mind, then write the research questions | - | 3 | 3 days ago |
| [Recirculating coffee brewer](coffee-brewer/THREAD.md) | When unparked, ask the owner whether the aim is to buy, build or design one, then write the research questions | - | 3 | 3 days ago |

