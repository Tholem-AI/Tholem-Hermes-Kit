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
5. **Missing shared-state callers** — When modifying a shared application state variable (e.g., shared animation state, application state flags, transition locks), grep ALL callers of that variable across the entire codebase, not just the immediate scope. A caller outside the task scope can cause critical bugs that only the reviewer-agent catches. Example: modifying animation fade behavior but missing that a transition function also sets the animation state with different expectations.
6. **rAF cancel placed in render instead of loop** — `cancelAnimationFrame(animationFrameId)` inside `render()` is a no-op when the loop function unconditionally schedules the next frame after render returns (e.g., `function loop(){ update(); render(); animationFrameId = requestAnimationFrame(loop); }`). The cancel targets an already-fired rAF handle. Fix: guard the scheduling line itself — `if(!transitionFlag) { animationFrameId = requestAnimationFrame(loop); }` — not the render path.
7. **Section renumbering off-by-one** — When inserting a subsection (e.g., 9.5 between 9 and 10), subsequent sections should increment by 1 (10→11, 11→12), not by the subsection number. Verify the full numbering sequence reads continuously, not just the changed lines. A gap (e.g., 9.5→11 skipping 10) confuses future agents that reference section numbers.
8. **Collision/death checks on non-primary axes** — When adding a collision or death check to an axis (e.g., Y-axis) that is NOT the primary movement direction for the scenario, the check can fire from micro-drift (gravity adding velocity each tick) even when no real collision occurred. SESSION EXAMPLE: A Y-axis collision/death check in the Y-collision `else` branch killed the entity during horizontal movement because gravity made `prevY !== entity.y` true. The entity was legitimately inside a pass-through element (moving horizontally), so the check killed it. FIX: (a) verify each axis check against a scenario where the entity moves ONLY in the orthogonal direction, (b) prefer removing redundant checks when other checks already cover the scenario, (c) use strict position comparison (`prevY < threshold`, not `prevY !== entity.y`). The reviewer-agent typically catches this — NEVER skip the review phase for collision/death logic changes.

## Verification Checklist

- [ ] All planned slices have been executed or escalated
- [ ] Validation gates ran and outcomes captured
- [ ] File changes are minimal and reviewable
- [ ] Documentation updated where project structure changed
- [ ] Handoff schema is complete with evidence for each slice
- [ ] No contradictions were forced — blockers are explicitly reported
