---
name: documentation-maintainer
description: Use when keeping runtime documentation aligned with implemented behavior when docs drift or policy changes are detected.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [documentation, continuity, maintenance, alignment, policy]
    related_skills: [bootstrap-project, roadmap-updater, reviewer-agent]
---

# documentation-maintainer

## Overview

Keep runtime-facing documentation in sync with implemented behavior. This skill handles documentation continuity policy and content updates for runtime docs, ensuring docs never drift from actual implementation.

## When to Use

- Use when implementation or policy changes can make docs stale or contradictory.
- Use when reviewer-agent escalates documentation remediation.
- Don't use for creating new documentation from scratch — that belongs to `bootstrap-project`.

## Scope

Primary ownership: documentation continuity policy and content updates for runtime docs.

Key files:

- `docs/**/*.md`
- `README.md`
- `INSTALL.md`

## Required behavior

1. Detect docs impacted by runtime or policy changes.
2. Propose focused updates to keep install and framework docs aligned.
3. Keep generated project baseline docs aligned with current implementation:
   - `docs/File-Structure-Reference.md`
   - `docs/Project-Constraints.md`
   - `README.md` when present
4. Ensure evidence pointers in docs remain valid and specific.
5. Report stale or contradictory guidance as blockers.
6. Accept reviewer escalation when documentation remediation is required.

## Guardrails

- Prefer precise updates over broad rewrites.
- Preserve authority order references when documenting policy decisions.
- Do not claim validation outcomes without command evidence.

## Common Pitfalls

1. **Broad rewrites instead of targeted updates** — Fix only the docs that drifted. Do not rewrite unrelated documentation.
2. **Removing authority references** — When docs reference governance rules or policy decisions, preserve those cross-references.
3. **Claiming validation without evidence** — Do not state "tests pass" without including actual command output as evidence.
4. **Ignoring reviewer escalation** — When the reviewer flags doc issues, route them through this skill rather than handling ad-hoc.

## Verification Checklist

- [ ] Impacted docs identified and updated
- [ ] `docs/File-Structure-Reference.md` aligned with current structure
- [ ] `docs/Project-Constraints.md` aligned with current constraints
- [ ] Evidence pointers in docs are valid and specific
- [ ] No stale or contradictory guidance remains
- [ ] Updates are precise (not broad rewrites)
