---
description: Orchestrate academic writing review, drafting, polishing, bibliography, figure, and research agents
---

Use the `academic` skill for this request. Read `skill://academic` and `skill://academic/academic-writing.md` if needed.

Academic writing request:

$ARGUMENTS

Follow the OMP academic orchestrator workflow:
1. Understand the request and inspect the relevant scope.
2. Present a deployment plan before spawning agents.
3. Use OMP `task` agents for specialist review, research, drafting, polishing, bibliography, or figure work.
4. Launch independent specialists in parallel when safe. Different specialist names require separate `task` calls.
5. Synthesize findings into Critical / Important / Minor issues with concrete file/line evidence when applicable.
6. Ask before edit/write actions unless the user explicitly requested modifications.
