# RIPER + Subagents Workflow

This guide explains how to run RIPER using the staged subagent topology in this kit.

## What Is RIPER?

RIPER is the execution lifecycle defined in AGENTS.md: Research -> Plan (with innovate checkpoint) -> Execute -> Review. It is a workflow pattern, not an automatic trigger. The agent follows RIPER when working on non-trivial tasks.

## The Problem with Classic RIPER

Traditional RIPER works well for small-to-medium tasks, but struggles with large, multi-file refactors because:

- The main agent's context gets bloated
- Parallel work is difficult
- Error recovery is slow

## The Solution: RIPER + Subagents

Use role-specific subagents with evidence-first handoffs. The `riper-orchestrator` skill manages the full workflow.

### Recommended Subagent Roles

| Phase | Agent | Parallel? | Notes |
|-------|-------|-----------|-------|
| Research | `research-agent` | Yes | Use multiple researchers for independent discovery slices |
| Innovate checkpoint | `planner-agent` | No | Innovate is embedded in planning for non-trivial work |
| Plan | `planner-agent` | No | Produces execution-ready milestones and validation gates |
| Execute | `executor-agent` | Yes | Parallelize only independent workstreams |
| Review | `reviewer-agent` | No | Final quality gate with severity-ordered findings |

## How to Start a RIPER Workflow

### Option 1: Use the riper-orchestrator skill (recommended)

If the `riper-orchestrator` skill is registered (Models B/C in INSTALL.md), invoke it:

```
Use the riper-orchestrator skill to implement [feature].
```

The orchestrator provides phase-by-phase instructions. The parent agent then invokes research-agent, planner-agent, executor-agent, and reviewer-agent at each step via `delegate_task`.

### Option 2: Manual phase-by-phase execution

Invoke each phase explicitly:

```
# Research phase
delegate_task(
    goal="Use research-agent to investigate [area]",
    context="...",
    toolsets=["file", "search", "web"]
)

# Plan phase (after reviewing research output)
delegate_task(
    goal="Use planner-agent to create execution plan based on research findings",
    context="[research output]",
    toolsets=["file", "search"]
)

# Execute phase (after approving plan)
delegate_task(
    goal="Use executor-agent to implement approved plan",
    context="[approved plan]",
    toolsets=["terminal", "file"]
)

# Review phase
delegate_task(
    goal="Use reviewer-agent to validate changes against plan",
    context="[execution output]",
    toolsets=["terminal", "file"]
)
```

### Option 3: Parallel research and execution

For complex tasks, parallelize independent slices:

```
# Parallel research
delegate_task(
    tasks=[
        {"goal": "Research authentication flow...", "context": "...", "toolsets": ["file", "search"]},
        {"goal": "Research database schema...", "context": "...", "toolsets": ["file", "search"]},
        {"goal": "Research API contracts...", "context": "...", "toolsets": ["file", "search"]}
    ]
)

# Parallel execution (after plan is approved)
delegate_task(
    tasks=[
        {"goal": "Use executor-agent for slice A...", "context": "...", "toolsets": ["terminal", "file"]},
        {"goal": "Use executor-agent for slice B...", "context": "...", "toolsets": ["terminal", "file"]}
    ]
)
```

## Handoff Checklist

At each phase boundary, include:

- `phase` — which RIPER phase completed
- `inputs` — what information was used
- `decision` — what was decided and why
- `evidence` — concrete evidence (file changes, test results, diffs)
- `open_risks` — unresolved concerns for the next phase

## When to Skip Subagents

- Simple tasks (< 20 lines, single file) — just execute directly
- Tight coupling — when changes in one file immediately affect another, sequential execution is safer
- High-stakes security work — sometimes the main agent should stay in full control

## Best Practices

1. Parallelize discovery and execution selectively — favor independence over speed.
2. Keep innovate in planning — use planner checkpoint fields for non-trivial changes.
3. Always end with Review — reviewer output should be severity-first with residual risks.
4. Preserve evidence at every handoff — missing evidence should block closure.
5. Use planning first for larger work — approve approach before implementation slices.

## Skill Prerequisites

The `riper-orchestrator` skill and agent skills must be discoverable by Hermes. See [INSTALL.md](../INSTALL.md) for installation models. If using Model A (per-project), you must reference skills by path.

## Related

- [Using Subagents](using-subagents.md)
- [Using Automation Effectively](using-hooks.md)
- [Installation Guide](../INSTALL.md)
