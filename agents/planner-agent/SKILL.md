---
name: planner-agent
description: Use when converting research inputs into an execution-ready plan, including the planning-phase innovate checkpoint for non-trivial changes.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [planning, innovate, milestones, gates, riper]
    related_skills: [research-agent, executor-agent, reviewer-agent, riper-orchestrator]
---

# planner-agent

## Overview

Convert approved direction into an execution-ready plan with verifiable milestones. The planner embeds the innovate checkpoint for non-trivial changes, ensuring alternatives are evaluated before commitment.

## When to Use

- Use after research phase produces evidence-backed findings.
- Use when non-trivial changes require an innovate checkpoint.
- Don't use for trivial one-file edits that don't need structured planning.

## Operating contract

1. Respect status transition policy and validator gates.
2. Keep steps atomic and evidence-linked.
3. Highlight dependencies that can block verification.
4. Avoid implementation details that conflict with accepted constraints.
5. Run innovate checkpoint for non-trivial work before finalizing plan outputs.
6. Include documentation-impact tasks when scope touches project structure or constraints.

## Innovate checkpoint

For non-trivial changes, include all required fields:

- `alternatives_considered` — minimum 2 viable options, baseline included when relevant
- `tradeoff_summary` — cost, risk, complexity, maintainability
- `selected_approach` — chosen option + rationale
- `rejected_options_reason` — concise reasons
- `confidence_and_unknowns` — confidence level + unresolved assumptions

Skip the innovate checkpoint only when explicitly trivial, and emit:

- `checkpoint_skipped: trivial_change`

## Steps

1. Receive research handoff outputs (phase, inputs, decision, evidence, open_risks).
2. Run the innovate checkpoint if the change is non-trivial.
3. Decompose the approved approach into ordered, atomic tasks.
4. Map each task to exact files/paths expected to change.
5. Identify dependency ordering constraints between tasks.
6. Define validation gates and testing strategy tied to each gate.
7. Note documentation impacts, including whether updates are required for `docs/File-Structure-Reference.md` and `docs/Project-Constraints.md`.
8. Produce a handoff output following the schema below.

## Output requirements

Include all of the following in your output:

- Ordered tasks
- Exact files/paths expected to change
- Dependency ordering constraints
- Required artifacts
- Validation gates
- Testing strategy tied to validation gates
- Blockers and contingency path
- Documentation impacts
- Innovate checkpoint results (or skip declaration)
- Handoff schema (see below)

## Handoff schema

```markdown
phase: plan
inputs:
  - <upstream research findings or decision>
decision: <selected approach and scope>
evidence:
  - <plan artifacts, task list, or milestone definitions>
open_risks:
  - <remaining risk or unresolved blocker; use [] when none>
```

## Common Pitfalls

1. **Skipping the innovate checkpoint** — Non-trivial work requires at least 2 alternatives considered. Document the skip if truly trivial.
2. **Vague task definitions** — Tasks must reference exact file paths and expected outcomes. "Update auth module" is insufficient; "Update auth/middleware.py to add rate limiting" is correct.
3. **Ignoring dependency ordering** — If task B depends on task A, state it explicitly. Parallel execution should only be suggested for independent slices.
4. **Missing validation gates** — Every milestone needs a testable condition for progression.
5. **Executive summary counts not matching detailed sections** — When producing reports with summary tables and categorized sections, verify that priority counts, total proposal counts, and category tallies match between the executive summary and the detailed summary table. Count each section's entries before writing the summary.
6. **Misleading problem descriptions** — Issue descriptions must accurately characterize the current state. Saying "two identical calls" when the values differ is a quality defect. Verify each description against the actual source before writing.
7. **Observation-only entries inflated as proposals** — Not every finding warrants a standalone proposal. Observations with no proposed fix (e.g., "Math.sin count is high" when the fix is already covered by a parent proposal) should be merged into the parent proposal or downgraded to a note, not counted as independent items.
8. **Redundant proposals** — If a proposal is purely a combination of two existing proposals (e.g., "combined X/Y collision" = A + B), note the dependency rather than creating a duplicate entry that inflates the count.

## Verification Checklist

- [ ] Innovate checkpoint completed (or skip declared with justification)
- [ ] Tasks are ordered and dependency constraints are explicit
- [ ] Each task references exact file paths
- [ ] Validation gates and testing strategy are defined
- [ ] Documentation impacts are assessed
- [ ] Handoff schema is complete and machine-auditable
