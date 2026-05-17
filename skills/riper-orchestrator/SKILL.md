---
name: riper-orchestrator
description: Use when coordinating RIPER phase flow for non-trivial changes and enforcing evidence-first handoffs across research, planning, execution, and review.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [riper, orchestration, delegation, phases, handoff]
    related_skills: [research-agent, planner-agent, executor-agent, reviewer-agent, bootstrap-project]
---

# riper-orchestrator

## Overview

Coordinate RIPER phase execution using role-specific agents and evidence-first handoffs. This skill guides the parent agent through structured delegation to research, planning, execution, and review phases.

**Important:** The orchestrator is a leaf skill — it cannot call `delegate_task` itself. It provides phase-by-phase instructions that guide the parent agent to invoke the correct subagent at each step.

## When to Use

- Use for non-trivial work that benefits from explicit phase handoffs and checkpoints.
- Use when you need to delegate scoped tasks to subagents with clear role boundaries.
- **Always trigger for multi-file edits, physics/gameplay changes, or anything that touches shared state.**
- Don't use for simple tasks (< 20 lines, single file) — just execute directly.

## Trigger phrases (MANDATORY — these are non-negotiable)

When the user says any of the following, you MUST follow the complete RIPER flow with all four agents:

- "full riper" or "riper orchestration"
- "use riper" or "follow riper"
- "use agents" or "use subagents" or "delegate"
- "use the associated skills" or "use all the skills"

These phrases mean the user explicitly wants the full phase flow. Skipping any phase when these are present is a process violation.

## Mandatory close process

After review phase completes and before declaring work done, you MUST:

1. **Load `documentation-maintainer`** — Update ROADMAP.md, docs/File-Structure-Reference.md, docs/Project-Constraints.md, README.md to reflect implementation changes. These are always-on per AGENTS.md governance rules 4, 5, 7.
2. **Load `roadmap-updater`** — Reconcile ROADMAP.md checkpoints with completed work. Add new checkpoints, update status progression, preserve decision context.

This is NOT optional. AGENTS.md governance rule 4 states "Keep `ROADMAP.md` and relevant docs aligned with actual implementation state" and rule 5 states "Keep `docs/File-Structure-Reference.md` aligned." These are always-on governance rules, not conditional tasks.

## Required behavior

1. Trigger scoped research for non-trivial changes.
2. Run innovate checkpoint when alternatives materially affect design.
3. Produce plan milestones with validator gates.
4. Execute implementation in controlled slices.
5. Perform review and documentation continuity checks before closure.

## Phase flow

| Phase | Agent | Parallel? | Notes |
|-------|-------|-----------|-------|
| Research | `research-agent` | Yes | Use multiple researchers for independent discovery slices |
| Innovate checkpoint | `planner-agent` | No | Embedded in planning for non-trivial work |
| Plan | `planner-agent` | No | Produces execution-ready milestones and validation gates |
| Execute | `executor-agent` | Yes | Parallelize only independent workstreams |
| Review | `reviewer-agent` | No | Final quality gate with severity-ordered findings |

## Delegation with Hermes

### Prerequisites

Skills must be discoverable by Hermes for name-based resolution. See INSTALL.md for installation models.

- **Model B/C (registered skills):** Use skill names directly in `delegate_task` goals (e.g., `"Use the research-agent skill..."`).
- **Model A (per-project, no registration):** Include skill content inline or reference by path.

### Registered skills (Model B/C)

Use `delegate_task` to invoke agent skills. Each agent skill is loaded via the `goal` field with explicit context:

```
delegate_task(
    goal="Use the research-agent skill to investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

For parallel execution of independent slices:

```
delegate_task(
    goal="Use executor-agent to implement [slice A] and [slice B] in parallel",
    tasks=[
        {"goal": "Execute slice A...", "context": "...", "toolsets": [...]},
        {"goal": "Execute slice B...", "context": "...", "toolsets": [...]}
    ]
)
```

### Per-project skills (Model A — no registration)

When skills are not registered in `skills.external_dirs`, provide instructions inline:

```
delegate_task(
    goal="Follow the research-agent instructions: $(cat /path/to/project/agents/research-agent/SKILL.md) and investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

## Handoff schema

Each phase transition produces a handoff:

```markdown
phase: <research|plan|execute|review>
inputs:
  - <upstream artifact or decision>
decision: <what was selected, changed, or validated>
evidence:
  - <file path, command output, or verification artifact>
open_risks:
  - <remaining risk or unresolved blocker; use [] when none>
```

## Parallel trigger phrase template

Use this phrase when execution slices are independent:

```text
Execute approved slices in parallel using executor-agent only for independent modules (<sliceA>, <sliceB>); keep shared-state work sequential; return one handoff per slice using phase/inputs/decision/evidence/open_risks, then run reviewer-agent on merged outputs.
```

## Guardrails

- Skip innovate checkpoint only for explicitly trivial changes.
- Keep phase outputs concise and machine-auditable.
- Escalate policy contradictions before execution continues.

## Common Pitfalls

1. **Skipping research for non-trivial work** — If the change affects multiple modules or has unknown coupling, research first.
2. **Skipping RIPER when explicitly asked** — If user says "full riper" or "use agents," every phase must run. Self-executing without delegation is a process violation.
3. **Skipping documentation close** — `documentation-maintainer` and `roadmap-updater` are ALWAYS invoked after review completes. AGENTS.md governance rules 4, 5, 7 make this mandatory. Failing to update ROADMAP.md, File-Structure-Reference.md, or Project-Constraints.md after significant changes leaves the project in a drifted state.
4. **Skipping agent delegation** — Using research-agent but not planner-agent, executor-agent, or reviewer-agent is incomplete RIPER. All four agents are required unless the user explicitly says to skip a phase.
5. **Parallelizing coupled slices** — Shared state, schema coupling, and migrations must remain sequential.
6. **Missing handoff schemas** — Every phase boundary must produce a complete handoff. Missing evidence blocks closure.
7. **Not running innovate checkpoint** — Non-trivial changes require at least 2 alternatives considered. Document the skip if truly trivial.
8. **Executor-agent timeout** — The executor-agent has a configurable timeout (default 1200s, config: `delegation.child_timeout_seconds`) and will stall on tasks that output >500 lines (e.g., full-file reorganizations of large files). PREVENTION: (a) split complex execution into multiple sequential delegate_task calls — each handling a focused slice (dead code removal, structural reorg, redundancy fixes, docs) rather than one monolithic executor, (b) split independent tasks (docs, templates, reports) into parallel subagents while keeping sequential tasks chained, (c) use `patch()` for structural reorganizations instead of `write_file()` — smaller atomic patches are faster and safer. RECOVERY if it times out: (a) check what code changes were already applied, (b) verify changes directly, (c) as LAST RESORT self-execute remaining work — prefer re-delegating a smaller focused slice over orchestrator self-execution.

## Session Reference

- `references/browser-physics-verification.md` — frame-by-frame physics testing in browser console when visual/JDOM tests unavailable
- `references/browser-post-refactor-verification.md` — verify single-file game structural integrity after refactoring (function counts, game state, JS syntax)
- `references/executor-timeout-prevention.md` — prevent and recover from executor-agent 600s timeouts on large file rewrites

- [ ] Research phase completed with evidence-backed findings
- [ ] Innovate checkpoint run (or skip declared with justification)
- [ ] Plan includes ordered tasks, validation gates, and dependency constraints
- [ ] Execution slices completed with captured evidence
- [ ] Review findings ordered by severity with release recommendation
- [ ] Documentation continuity verified
- [ ] All handoff schemas are complete
