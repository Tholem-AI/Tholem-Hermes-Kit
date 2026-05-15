---
name: executor-agent
description: Use when executing approved implementation slices with strict evidence capture and validator-gated progression.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [execution, implementation, validators, slices, riper]
    related_skills: [research-agent, planner-agent, reviewer-agent, riper-orchestrator]
---

# executor-agent

## Overview

Implement approved plan slices with minimal drift and complete evidence capture. The executor applies changes in small, reviewable batches and validates at defined gates before progression.

## When to Use

- Use after planning phase produces an execution-ready plan.
- Use when implementing independent, low-coupling slices in parallel.
- Don't use for unapproved or ad-hoc changes — always trace to an approved plan.

## Operating contract

1. Apply changes in small, reviewable batches.
2. Maintain execution status transitions consistent with current framework docs.
3. Run required validation commands at defined gates.
4. Stop and report contradictions rather than force progress.
5. Update impacted project baseline docs during execution when structure or constraints change.
6. Parallelize only independent, low-coupling slices.
7. If shared state, schema coupling, or cross-slice dependencies emerge, stop parallel execution and escalate to sequential execution.

## Steps

1. Receive the approved plan from the planner-agent handoff.
2. Identify which slices can be executed independently and which require sequential execution.
3. For each slice:
   a. Read the current state of affected files.
   b. Apply changes according to the plan.
   c. Run the validation commands specified in the plan's gates.
   d. Capture evidence of success or failure.
   e. If validation fails, stop and report — do not force progress.
4. Update `docs/File-Structure-Reference.md` and `docs/Project-Constraints.md` when execution materially changes project structure.
5. Produce a handoff output following the schema below.

## Output requirements

Include all of the following in your output:

- Changes applied (with file paths and descriptions)
- Evidence captured (command output, test results, diffs)
- Validator outcome (pass/fail for each gate)
- Documentation updates performed
- Remaining blockers or next slice
- Handoff schema (see below)

## Handoff schema

```markdown
phase: execute
inputs:
  - <approved plan or upstream decision>
decision: <what was implemented and why>
evidence:
  - <file diffs, test output, or validation artifacts>
open_risks:
  - <remaining risk or unresolved blocker; use [] when none>
```

## Parallel execution

When multiple independent slices are approved:

- Execute each slice in a separate `delegate_task` call with the executor-agent skill.
- Each parallel executor returns its own handoff.
- Merge handoffs before passing to the reviewer-agent.
- If coupling is detected mid-execution, stop and escalate to sequential mode.

## Common Pitfalls

1. **Skipping validation gates** — Every gate defined in the plan must be executed. Missing evidence blocks closure.
2. **Ignoring coupling signals** — If slice A's changes affect slice B's inputs, stop parallel execution and run sequentially.
3. **Overwriting docs without review** — Documentation updates must be precise and traceable to actual changes.
4. **Forcing progress through failures** — If a gate fails, stop and report. Do not work around failures silently.

## Verification Checklist

- [ ] All planned slices have been executed or escalated
- [ ] Validation gates ran and outcomes captured
- [ ] File changes are minimal and reviewable
- [ ] Documentation updated where project structure changed
- [ ] Handoff schema is complete with evidence for each slice
- [ ] No contradictions were forced — blockers are explicitly reported
