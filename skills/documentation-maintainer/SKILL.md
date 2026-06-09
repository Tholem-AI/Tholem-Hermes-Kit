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

## Doc Lifecycle

Every doc has a lifecycle. Manage docs accordingly:

| Stage | Purpose | Retention |
|-------|---------|-----------|
| **Planning** | Execution plans, research reports, proposals | DELETE when work is complete or superseded by ROADMAP |
| **Active** | Runtime reference: architecture, constraints, API docs, guides | KEEP and update with each relevant change |
| **Condensed** | Distill lasting knowledge from planning docs into reference docs | REPLACE the planning doc with the condensed version |
| **Stale** | Docs with invalid line numbers, dead code references, or outdated content | DELETE or UPDATE before marking work complete |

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
7. **Post-completion cleanup:** After any RIPER phase completes, delete planning docs (execution plans, review reports, research reports) unless they contain lasting reference material — in which case condense into an active reference doc.
8. **Doc count discipline:** Aim for <= 5 active docs in `docs/`. If count exceeds this, audit for consolidation or deletion.

## Guardrails

- Prefer precise updates over broad rewrites.
- Preserve authority order references when documenting policy decisions.
- Do not claim validation outcomes without command evidence.

## Systematic Doc-vs-Code Audit

When reviewing a design document against actual implementation, follow this cross-referencing pattern:

1. **Read the design doc fully first** — understand its claims before checking code.
2. **Read the source code section-by-section** — note actual values, constants, and structures.
3. **Cross-reference systematically:**
   - **Line numbers:** Every line reference must match current file. Add a version note if line counts are expected to drift.
   - **Color values:** Trace each palette color through the entire doc AND code. Check for:
     - Colors defined in palette tables but never used in code (dead entries)
     - Colors specified in doc that differ from what code actually renders (e.g., wrong color name in palette table vs. actual rendered color)
     - Standalone constants vs. centralized objects (e.g., `SOME_STANDALONE_COLOR` outside `COLORS_OBJECT`)
   - **Data structures:** Verify tables reference the actual JS objects/arrays (check object keys, array contents).
   - **API signatures:** Function names, parameter counts, and return types must match.
4. **Classify findings by severity:** Critical (wrong code), High (missing coverage or contradictions), Medium (omitted details), Low (formatting or minor syntax).
5. **Apply fixes in priority order** — critical and high first, then medium, then low.

## Common Pitfalls

1. **Broad rewrites instead of targeted updates** — Fix only the docs that drifted. Do not rewrite unrelated documentation.
2. **Removing authority references** — When docs reference governance rules or policy decisions, preserve those cross-references.
3. **Claiming validation without evidence** — Do not state "tests pass" without including actual command output as evidence.
4. **Ignoring reviewer escalation** — When the reviewer flags doc issues, route them through this skill rather than handling ad-hoc.
5. **Missing cascading model/provider references** — When model, provider, context length, or hardware changes, stale references spread across config.yaml, SOUL.md, design docs, state reports, README, ROADMAP, File-Structure-Reference, and Project-Constraints. Always verify with: `grep -rn "old_model_name|old_provider|old_context" --include="*.md" --include="*.yaml" .` before declaring docs aligned.
6. **Doc bloat from planning artifacts** — Execution plans, review reports, and research docs accumulate in `docs/` after their work is complete. These are planning artifacts, not reference docs. Delete them or condense lasting knowledge into active reference docs.
7. **Stale line number references** — Docs that reference specific line numbers in source files become invalid after any code change. Prefer section-level references (e.g., "Section 5") over line numbers. If line numbers are necessary, update them as part of the doc alignment pass.
8. **Color/palette contradictions** — Design docs often define colors in palette tables that are never used in code, or specify wrong colors for elements (e.g., wrong color name in palette table vs. actual rendered color). Always trace every palette color through the entire doc AND the actual rendering code to catch dead entries and wrong assignments. Also check for standalone color constants that exist outside centralized color objects.
9. **Missing standalone constants** — Code often has color/behavior constants outside centralized objects (e.g., `SOME_STANDALONE_COLOR` separate from `COLORS_OBJECT`). When auditing, search for ALL instances of a concept, not just the obvious centralized definition.
10. **Stale references to removed code** — After removing functions or constants from source files, grep across ALL docs for those names: `grep -rn "removed_func_name|removed_const" --include="*.md" .`. The documentation maintainer commonly misses cross-references in secondary docs (Project-Reference.md, domain-specific design docs, etc.) that still mention removed helpers. Run this after every dead-code removal pass.
11. **search_files glob vs regex** — `target='files'` uses glob patterns (wildcards like `*.md`, `*ROADMAP*`), NOT regex. The `|` alternation operator does NOT work in glob mode — it's treated as a literal filename character. Use multiple separate searches or `target='content'` for regex patterns.

12. **Secondary reference docs have stale cross-references** — When updating documentation for a change, the execution plan typically names primary docs (ROADMAP.md, Project-Constraints.md) but misses secondary reference docs (Project-Reference.md, File-Structure-Reference.md, domain-specific reference docs) that also reference the changed concepts. These secondary docs can have 20+ stale references (e.g., `docs/Project-Reference.md` had 20+ stale references that weren't in the execution plan scope). FIX: the documentation audit must grep ALL `.md` files, not just the ones in the plan: `grep -rn 'SEARCH_TERM' --include='*.md' .` after executing changes. Include `grep -rn` of all removed constant/function names across all `.md` files as a final validation step before declaring docs aligned.

## Verification Checklist

- [ ] Impacted docs identified and updated
- [ ] `docs/File-Structure-Reference.md` aligned with current structure
- [ ] `docs/Project-Constraints.md` aligned with current constraints
- [ ] Evidence pointers in docs are valid and specific
- [ ] No stale or contradictory guidance remains
- [ ] Updates are precise (not broad rewrites)
- [ ] Planning artifacts (execution plans, review reports, research docs) deleted or condensed
- [ ] `docs/` file count is reasonable (<= 5 active reference docs + 1 File-Structure-Reference)
- [ ] No duplicate tracking systems created in `docs/` (ROADMAP.md is canonical)
- [ ] Secondary reference docs (Project-Reference.md, File-Structure-Reference.md, etc.) verified with `grep -rn 'REMOVED_SYMBOL' --include='*.md' .` — no stale cross-references remain
