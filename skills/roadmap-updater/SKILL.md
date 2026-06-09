---
name: roadmap-updater
description: Use when maintaining ROADMAP.md checkpoints and status progression when implementation planning or progress reconciliation is requested.
version: 1.0.0
author: Tholem Labs
license: MIT
metadata:
  hermes:
    tags: [roadmap, lifecycle, checkpoints, status, tracking]
    related_skills: [bootstrap-project, riper-orchestrator, documentation-maintainer]
---

# roadmap-updater

## Overview

Maintain `ROADMAP.md` as the canonical deterministic task lifecycle artifact. This skill converts approved work into explicit roadmap checkpoints and tracks status progression without losing decision context.

## When to Use

- Use when approved work must be translated into roadmap checkpoints or status updates.
- Use when reconciling roadmap state with implementation evidence.
- Don't use for ad-hoc task lists — the roadmap is the canonical lifecycle surface.

## Required behavior

1. Convert approved work into explicit roadmap checkpoints.
2. Update status progression without losing prior decision context.
3. Keep entries concise, actionable, and traceable to implementation evidence.
4. Flag contradictions between roadmap state and manifest/runtime state.
5. **Staging gate:** When doc audits or cleanup surface candidate items NOT explicitly requested by the user, stage them in a document (e.g., `docs/potential-roadmap-items.md`) for user review. Do NOT add them directly to ROADMAP.md.
6. **Verify before adding:** When pulling items from deleted planning docs, research reports, or review reports, check the actual source code to confirm the item was NOT already implemented. Stale planning docs often describe work that was completed but the doc was never deleted.

## Status transitions

The roadmap tracks work through these states:

- `Not Started` — Approved but not yet begun
- `In Research` — Discovery phase underway
- `In Planning` — Plan being developed (includes innovate checkpoint)
- `In Execution` — Implementation in progress
- `Ready for Review` — Execution complete, awaiting reviewer-agent
- `Complete` — Review passed, user confirmed, validation evidence present

Agents may move work to `Ready for Review` but must not mark `Complete` unless:

1. Explicit user confirmation is received, AND
2. Validation evidence required by quality policy is present

## Guardrails

- Avoid creating duplicate task systems — `ROADMAP.md` is the canonical lifecycle surface.
- Preserve chronological auditability of updates.
- Escalate unresolved blockers instead of masking them.
- **Staging gate:** Candidate items discovered during doc cleanup or audits that are NOT explicit user requests go to a staging document (e.g., `docs/potential-roadmap-items.md`) for user review. Do NOT add them to ROADMAP.md until approved.
- **Verify before adding:** When pulling items from deleted planning docs or research reports, check the actual source code to confirm the item was NOT already implemented. Stale planning docs often describe completed work.

## Common Pitfalls

1. **Creating duplicate tracking systems** — `ROADMAP.md` is the canonical lifecycle surface. Do not maintain parallel task lists.
2. **Marking Complete without validation** — Work is not complete without both user confirmation and validation evidence.
3. **Losing decision context** — When updating status, preserve the reasoning for previous decisions in the entry.
4. **Masking blockers** — If a task is blocked, flag it explicitly. Do not leave it in an ambiguous state.
5. **Stale "Remaining Work" entries** — After completing fixes, check ROADMAP.md remaining work section for items that were just resolved. Remove them or move to Completed. Planning docs often describe bugs that the completed work already addressed.

## Verification Checklist

- [ ] ROADMAP.md updated with new checkpoints or status changes
- [ ] Prior decision context preserved in entries
- [ ] Status transitions follow allowed progression
- [ ] Blockers are explicitly flagged, not masked
- [ ] Entries are traceable to implementation evidence
- [ ] No duplicate task systems created
- [ ] Stale "Remaining Work" items from just-completed fixes removed
