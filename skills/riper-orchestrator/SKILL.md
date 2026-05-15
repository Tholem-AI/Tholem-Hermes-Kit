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
- Don't use for simple tasks (< 20 lines, single file) — just execute directly.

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
2. **Parallelizing coupled slices** — Shared state, schema coupling, and migrations must remain sequential.
3. **Missing handoff schemas** — Every phase boundary must produce a complete handoff. Missing evidence blocks closure.
4. **Not running innovate checkpoint** — Non-trivial changes require at least 2 alternatives considered. Document the skip if truly trivial.

## Verification Checklist

- [ ] Research phase completed with evidence-backed findings
- [ ] Innovate checkpoint run (or skip declared with justification)
- [ ] Plan includes ordered tasks, validation gates, and dependency constraints
- [ ] Execution slices completed with captured evidence
- [ ] Review findings ordered by severity with release recommendation
- [ ] Documentation continuity verified
- [ ] All handoff schemas are complete
