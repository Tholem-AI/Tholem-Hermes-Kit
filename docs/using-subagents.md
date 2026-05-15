# Using Subagents

Subagents let you delegate scoped work to role-focused agents while keeping the main thread concise and reviewable.

## What Are Subagents in This Kit?

In the Tholem Hermes Kit, "subagents" are SKILL.md files that define role contracts for specific tasks. They live under `agents/` and are invoked by the main agent via `delegate_task` calls.

**Key point:** Subagent skills do NOT auto-trigger. They must be explicitly invoked. The main agent decides when to delegate based on the task at hand, or you can request them directly in your prompts.

## Kit-Shipped Agent Skills

| Skill | Path | Role |
|-------|------|------|
| `research-agent` | `agents/research-agent/SKILL.md` | Read-only discovery and evidence capture |
| `planner-agent` | `agents/planner-agent/SKILL.md` | Execution-ready plan with innovate checkpoint |
| `executor-agent` | `agents/executor-agent/SKILL.md` | Implementation slices with validator-gated progression |
| `reviewer-agent` | `agents/reviewer-agent/SKILL.md` | Final quality/risk/readiness review |

## How Subagents Are Invoked

### Method 1: Direct invocation by the main agent

When you describe a task, the main agent (guided by AGENTS.md governance) can decide to delegate to a subagent:

```
delegate_task(
    goal="Use the research-agent skill to investigate [scoped question]",
    context="[file paths, error messages, project structure]",
    toolsets=["terminal", "file", "search", "web"]
)
```

### Method 2: Explicit request in your prompt

Tell the agent directly which subagent to use:

```
Use the research-agent to investigate the authentication flow in the src/auth/ directory.
```

### Method 3: Via orchestrator skills

The `riper-orchestrator` skill manages the full RIPER lifecycle. The parent agent invokes it and follows its phase-by-phase instructions, calling research-agent, planner-agent, executor-agent, and reviewer-agent at each step via `delegate_task`:

```
Use the riper-orchestrator skill to implement the notification system.
```

## Skill Loading Prerequisites

Subagent SKILL.md files must be discoverable by Hermes. How they become discoverable depends on your installation model (see INSTALL.md):

- **Model A (Per-Project):** Skills are not auto-indexed. You must reference their full path in prompts or delegate_task calls.
- **Model B (Global):** Skills are registered in `skills.external_dirs` and auto-discovered.
- **Model C (Profile):** Skills are registered in the profile's `skills.external_dirs`.

For Models B and C, once registered, the agent can resolve skills by name in `delegate_task` calls. For Model A, include the skill content inline:

```
delegate_task(
    goal="Follow these instructions:\n\n$(cat /path/to/project/agents/research-agent/SKILL.md)",
    context="...",
    toolsets=["terminal", "file", "search", "web"]
)
```

## Parallel Subagents

Hermes supports running up to 3 subagents in parallel (configurable via `delegation.max_concurrent_children`):

```
delegate_task(
    goal="Execute independent slices in parallel",
    tasks=[
        {"goal": "Use executor-agent to implement slice A...", "context": "...", "toolsets": ["terminal", "file"]},
        {"goal": "Use executor-agent to implement slice B...", "context": "...", "toolsets": ["terminal", "file"]}
    ]
)
```

Parallel tasks run in isolated contexts. Each subagent gets its own session, terminal, and file cache.

## Custom Subagents

Subagents are SKILL.md files with YAML frontmatter. To create a custom one:

```markdown
---
name: security-auditor
description: Use when reviewing code for security vulnerabilities before release.
version: 1.0.0
---

Purpose: perform evidence-backed security review.
```

Place it in `agents/<name>/SKILL.md` and follow the same invocation patterns.

## Subagent Limitations

- Subagents cannot use `delegate_task` (no recursive delegation)
- Subagents cannot use `clarify`, `memory`, `send_message`, or `execute_code`
- Subagents have no access to the parent conversation history
- Subagents get a fresh session with only the goal, context, and skill instructions

## Best Practices

1. Keep descriptions specific so routing remains predictable.
2. Preserve evidence-first outputs for every handoff.
3. Use read-only toolsets for pure research/audit roles.
4. Pair subagents with RIPER checkpoints instead of ad-hoc delegation.
5. Only parallelize truly independent workstreams.

## Related

- [RIPER + Subagents Workflow](riper-with-subagents.md)
- [Using Automation Effectively](using-hooks.md)
- [Installation Guide](../INSTALL.md)
