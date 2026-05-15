# Using Subagents

Subagents let you delegate scoped work to role-focused agents while keeping the main thread concise and reviewable.

## What Are Subagents?

A subagent is an agent profile defined by a SKILL.md file with frontmatter. In this kit, those definitions live under `agents/` and are invoked via `delegate_task` in Hermes.

Each subagent should:

- Own a clear responsibility boundary
- Return evidence-backed output for the next phase
- Avoid overlapping policy with AGENTS.md rules

## Kit-Shipped Subagents (Source of Truth)

The kit currently ships these agent files:

- `research-agent` (`agents/research-agent/SKILL.md`)
- `planner-agent` (`agents/planner-agent/SKILL.md`)
- `executor-agent` (`agents/executor-agent/SKILL.md`)
- `reviewer-agent` (`agents/reviewer-agent/SKILL.md`)

Role intent at a glance:

- **Research**: read-only discovery and evidence capture
- **Planner**: execution-ready plan plus innovate checkpoint for non-trivial work
- **Executor**: implementation slices with validator-gated progression
- **Reviewer**: final quality/risk/readiness review

## Hermes Subagents vs Cursor Subagents

Hermes uses `delegate_task` for subagent invocation instead of Cursor's file-based agent binding. The semantics are similar but the mechanism differs:

- Cursor: agents defined as `.cursor/agents/*.md` files, invoked by name in chat
- Hermes: agents defined as `agents/*/SKILL.md` files, invoked via `delegate_task` with explicit `goal`, `context`, and `toolsets`

## Invoke Subagents in Hermes

Skills are loaded from `~/.hermes/skills/` and from directories registered in `skills.external_dirs` (see INSTALL.md). Once indexed, they are available for delegation.

### Single subagent

```
delegate_task(
    goal="Use the research-agent skill to investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

The `goal` field references the skill by name. Hermes resolves the skill from the loaded index and injects its instructions.

### Parallel subagents

```
delegate_task(
    goal="Execute independent slices in parallel",
    tasks=[
        {"goal": "Use executor-agent to implement slice A...", "context": "...", "toolsets": ["terminal", "file"]},
        {"goal": "Use executor-agent to implement slice B...", "context": "...", "toolsets": ["terminal", "file"]}
    ]
)
```

Parallel tasks run in isolated contexts. Each subagent gets its own session with the referenced skill loaded.

## Customize Subagents Safely

Subagents are SKILL.md files with YAML frontmatter:

```markdown
---
name: security-auditor
description: Use when reviewing code for security vulnerabilities before release.
version: 1.0.0
author: Your Name
license: MIT
metadata:
  hermes:
    tags: [security, review, audit]
    related_skills: [reviewer-agent]
---

Purpose: perform evidence-backed security review.
```

Recommended workflow:

1. Copy the kit into your project.
2. Duplicate an existing agent profile as your baseline.
3. Keep role boundaries tight (research/planning/execution/review).
4. Validate prompt behavior on a small scoped task before broad use.
5. Roll back to kit baseline if behavior drifts.

## Best Practices

1. Keep descriptions specific so routing remains predictable.
2. Preserve evidence-first outputs for every handoff.
3. Use read-only mode for pure research/audit roles when appropriate.
4. Pair subagents with RIPER checkpoints instead of ad-hoc delegation.
5. Use automation hooks only when deterministic lifecycle control is required.

## Related

- [RIPER + Subagents Workflow](riper-with-subagents.md)
- [Using Automation Effectively](using-hooks.md)
