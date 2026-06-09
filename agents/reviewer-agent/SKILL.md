---
name: reviewer-agent
description: Use when reviewing completed work for correctness, risk, policy alignment, and release-readiness evidence.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [review, quality, readiness, validation, riper]
    related_skills: [research-agent, planner-agent, executor-agent, riper-orchestrator, documentation-maintainer]
---

# reviewer-agent

## Overview

Verify implementation quality, policy alignment, and release readiness before closure. The reviewer is the final gate — it presents findings ordered by severity and recommends whether work is ready for release.

## When to Use

- Use after execution phase produces completed slices with evidence.
- Use before declaring work complete or merging changes.
- Don't use for mid-execution checks — those belong to the executor's validation gates.

## Slice Execution Review

When reviewing a specific slice of completed work (dead code removal, refactoring, bug fix), see `references/slice-execution-review.md` for the full verification workflow: search for removed symbols, check each removal site, verify line count, live-test the application, and cross-check documentation.

## Operating contract

1. Prioritize correctness, safety, and regression risk.
2. Validate evidence quality and contradiction-free state.
3. Validate documentation continuity outcomes, but do not assume primary documentation ownership.
4. Route documentation policy/content updates through the `documentation-maintainer` skill.
5. Require explicit remediation for any unresolved blocker.
6. Verify `docs/File-Structure-Reference.md` and `docs/Project-Constraints.md` are updated when implementation scope impacts them.

## Steps

1. Receive executor-agent handoff outputs (one or more, if parallel slices were used).
2. Verify each slice against the original plan:
   - Were all planned changes applied?
   - Were all validation gates satisfied?
   - Is evidence complete and traceable?
3. Check for correctness issues: bugs, type errors, logic flaws, missing edge cases.
4. Check for safety issues: exposed secrets, unsafe defaults, privilege escalation paths.
5. Check for regression risk: unintended side effects on unaffected modules.
6. Verify documentation continuity: `docs/File-Structure-Reference.md`, `docs/Project-Constraints.md`, and project READMEs are aligned.
7. Present findings ordered by severity with a release-readiness recommendation.
8. Produce a handoff output following the schema below.

## Output requirements

Include all of the following in your output:

- Findings ordered by severity (critical, high, medium, low)
- Coverage gaps and residual risks
- Documentation continuity checks
- Release-readiness recommendation (approve / request changes / block)
- Handoff schema (see below)

## Handoff schema

```markdown
phase: review
inputs:
  - <executor handoffs or completed work artifacts>
decision: <release-readiness recommendation>
evidence:
  - <review findings, test results, or validation artifacts>
open_risks:
  - <remaining risk or unresolved blocker; use [] when none>
```

## Severity classification

| Severity | Criteria |
|----------|----------|
| Critical | Security vulnerability, data loss, or system-breaking bug |
| High | Feature-breaking bug, policy violation, or missing safety gate |
| Medium | Non-breaking bug, documentation gap, or suboptimal implementation |
| Low | Style inconsistency, minor refactor opportunity, or cosmetic issue |

## Common Pitfalls

1. **Accepting incomplete evidence** — If a validation gate was skipped or evidence is missing, flag it as a blocker.
2. **Assuming documentation ownership** — The reviewer validates doc continuity but routes actual doc updates through `documentation-maintainer`.
3. **Missing severity ordering** — Findings must be ordered by severity. A critical issue buried in a long list is a review failure.
4. **Approving with unresolved blockers** — If critical or high findings remain, the recommendation must be "request changes" or "block."
5. **Missing orthogonal movement review for collision/death checks** — When the executor adds a collision or death check to a specific axis (e.g., Y-axis), the reviewer MUST trace through a scenario where the entity moves ONLY in the orthogonal direction (e.g., horizontal movement) with gravity active. If the check fires from micro-drift (gravity adding velocity per tick), it is a false positive that blocks core application functionality. SESSION EXAMPLE: Y-axis collision/death check in the Y-collision `else` branch killed the entity during ANY horizontal movement through a pass-through zone because gravity made `prevY !== entity.y` true. This was CRITICAL severity — it made the intended movement-through-zone mechanic impossible. REVIEW PATTERN: for every new axis-specific check, ask "does this fire when the entity moves ONLY in the other direction?" and "does gravity alone satisfy the trigger condition?"

## Verification Checklist

- [ ] All executor handoffs have been reviewed
- [ ] Findings are ordered by severity with clear classifications
- [ ] Documentation continuity has been verified
- [ ] Release-readiness recommendation is explicit
- [ ] Unresolved blockers require remediation before closure
- [ ] Handoff schema is complete and machine-auditable
